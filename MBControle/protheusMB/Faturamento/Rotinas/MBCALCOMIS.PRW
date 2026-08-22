#Include "Protheus.ch"

User function MBCALCOMIS()

local NBASCOM := 0
local NVLCOM := 0
Local aArea := GetArea()

Conout('[Debug] -  MbCalcomis Iniciado Processo no pedido '+SC5->C5_FILIAL+SC5->C5_NUM )

dbselectarea("SA3")
DBSETORDER(1)
DBSEEK(XFILIAL("SA3")+SC5->C5_VEND1)

dbSelectArea('SA1')
dbSetOrder(1)
dbSeek(xFilial('SA1')+SC5->C5_CLIENT+SC5->C5_LOJACLI)

Conout('[mbcalcomis] Inicio')

dbSelectArea('SC6')
dbSetOrder(1)
If dbSeek(SC5->C5_FILIAL+SC5->C5_NUM)
    While !SC6->(EOF()) .and. SC5->C5_FILIAL+SC5->C5_NUM==SC6->C6_FILIAL+SC6->C6_NUM
        
        Conout('[Comissao MB 2025] Atualizando Comissao base produto... ' +SC6->C6_PRODUTO)
        cObs := ""
        
        dbSelectArea('SB1')
        dbSetOrder(1)
        dbSeek('01'+SC6->C6_PRODUTO)

        If SC6->C6_ZTABELA == "001"
            cGrCom := If (Empty(SB1->B1_ZRGCOM),'C05',SB1->B1_ZRGCOM)
            npCom := Val(SubStr(cGrCom,2))
        Else
            DbSelectArea('DA0')
            dbSetOrder(1)
            If DbSeek(xFilial('DA0')+SC6->C6_ZTABELA)
                nPcom := DA0->DA0_ZCOMIS
            EndIf

            //Tratamento de Regras específicas...
            Do Case
                Case AllTrim(SC5->C5_VEND1) == "798" 
                    nPcom := 5
                    cObs := "COMISSAO FIXA 5% VENDEDOR"
                Case AllTrim(SC5->C5_VEND1) == "791" 
                    npCom := 8
                    cObs := "COMISSAO FIXA 8% VENDEDOR"
                Case Trim(SC5->C5_VEND1) == "156"
                    nPcom := If(SC5->C5_CLIENT == '000194',4,5)
                    cObs := "COMISSAO FIXA DE ACORDO COM CLIENTE"
                Case Trim(SC5->C5_VEND1) == "801"
                    nPcom := 5
                    cObs := "COMISSAO FIXA 5% VENDEDOR"
                Case Trim(SC5->C5_VEND1) == "519" .And. SA1->A1_GRPVEN == "000840"
                    nPcom := 5
                    cObs := "COMISSAO FIXA 5% VENDEDOR PARA O GRUPO TUBARAO (000840)"
                Case Trim(SC5->C5_VEND1) == "988" .And. SB1->B1_XTPROD !='I'
                    nPCom := 7
                    cObs := "COMISSAO FIXA 7% VENDEDOR PARA PRODUTOS NACIONAIS"
                Case Trim(SC5->C5_VEND1) == "727" .And. SA1->A1_GRPVEN == "002331"
                    nPCom := 6
                    cObs := "COMISSAO FIXA 7% VENDEDOR GRUPO NAGUMO"
            EndCase

        EndIf

        RecLock('SC6',.F.)
        SC6->C6_COMIS1 := nPcom
        SC6->C6_ZVALCOM := (SC6->C6_ZBASCOM) * (npCom / (100))
        SC6->C6_ZPCOMIS := SC6->C6_COMIS1
        If !Empty(cObs)
            SC6->C6_XOBSIMP := cObs
        EndIf
        MsUnlock('SC6')
        NBASCOM += SC6->C6_ZBASCOM
        NVLCOM += SC6->C6_ZVALCOM

        SC6->(dbSkip())
    EndDo

    Conout('[Calculo Comissao 2025] - Ajustado Pedido')
    NCOMPED := ((NVLCOM) / (NBASCOM)) * (100)
    RECLOCK("SC5", .F. )
    SC5->C5_COMIS1 := NCOMPED
    SC5->C5_XVLCOMI := NVLCOM

    SC5->C5_XPDESC := U_MBCALCDES(SC5->C5_FILIAL, SC5->C5_NUM)

    MsUnlock('SC5')
    nRecSE3 := fRecSE3()
    If nRecSe3 > 0
        dbSelectArea('SE3')
        SE3->(dbGoto(nRecSE3))
        RecLock('SE3',.F.)
        Replace SE3->E3_PORC With SC5->C5_COMIS1
        Replace SE3->E3_COMIS With SE3->E3_BASE * (SE3->E3_PORC/100)
        Replace SE3->E3_COMISPV With SC5->C5_COMIS1
        Replace SE3->E3_ZLOG With 'REPROC_'+dtoc(Date())+ '|'+time()+'|'+FwGetUserName(RetCodUsr())+'|'+GetComputerName()
        Msunlock('SE3')
    EndIf

EndIf

RestArea(aArea)
Conout('[Debug] - 2025 finalizado Processo no pedido '+SC5->C5_FILIAL+SC5->C5_NUM )

Return()

Static function MBCOMISFLEX(NDESC)

local CQUERY := ""
local CALIAS := GETNEXTALIAS()
local NDESCAPL := iif(NDESC>0,NDESC,(NDESC) * (- (1)))
local NPERCOM := 0

if NDESCAPL==100
    NDESCAPL := SC6->C6_XPERDES
endif

if NDESC>=0
    CQUERY := "	SELECT "
    CQUERY += " ZB2_COMINI COMISSINI, "
    CQUERY += "	ROUND((ZB2_COMINI-ZB2_COMFIN)/(ZB2_FXFIN-ZB2_FXINI),2)FATORX, "
    CQUERY += "	(ZB2_COMINI-ZB2_COMFIN) INTERVALO, "
    CQUERY += "	(ZB2_FXFIN-ZB2_FXINI)PASSOS, "
    CQUERY += "	ZB2_FXFIN FXFIM, "
    CQUERY += "	ZB2_FXINI FAIXAINICIAL, ZB2_FXFIN FAIXAFINAL,  ZB2_COMFIN COMISSAOFINAL, "
    CQUERY += "	(ZB2_COMINI-ZB2_COMFIN) INTERVALO "
    CQUERY += "	FROM ZB2010 ZB2 WHERE ZB2_FILIAL = '01' "
    CQUERY += "	AND ZB2_REGRA = '"+SC6->C6_XREGRAC+"' AND ZB2_TIPO = 'D' AND ZB2_FXINI <= "+ alltrim(STR(INT(NDESCAPL)))+"  AND ZB2_FXFIN >= "+ alltrim(STR(INT(NDESCAPL)))+" "
    CQUERY += "	AND ZB2.D_E_L_E_T_ = ' ' "
else 
    CQUERY := "	SELECT "
    CQUERY += " ZB2_COMINI COMISSINI, "
    CQUERY += "	ROUND((ZB2_COMINI-ZB2_COMFIN)/(ZB2_FXFIN-ZB2_FXINI),2)FATORX, "
    CQUERY += "	(ZB2_COMINI-ZB2_COMFIN) INTERVALO, "
    CQUERY += "	(ZB2_FXFIN-ZB2_FXINI)PASSOS, "
    CQUERY += "	ZB2_FXFIN FXFIM, "
    CQUERY += "	ZB2_FXINI FAIXAINICIAL, ZB2_FXFIN FAIXAFINAL,  ZB2_COMFIN COMISSAOFINAL, "
    CQUERY += "	(ZB2_COMINI-ZB2_COMFIN) INTERVALO "
    CQUERY += "	FROM ZB2010 ZB2 WHERE ZB2_FILIAL = '01' "
    CQUERY += "	AND ZB2_REGRA = '"+SC6->C6_XREGRAC+"' AND ZB2_TIPO = 'A' AND ZB2_FXINI < "+ alltrim(STR(INT(NDESCAPL)))+"  AND ZB2_FXFIN >= "+ alltrim(STR(INT(NDESCAPL)))+" "
    CQUERY += "	AND ZB2.D_E_L_E_T_ = ' ' "
endif
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)

if .not. ((CALIAS)->(EOF()))    
    NPERCOM :=  round( (CALIAS)->COMISSINI- ( NDESCAPL-(CALIAS)->FAIXAINICIAL) * (CALIAS)->FATORX , 2)
else 
    CONOUT("[CALCOMIS] == VERIFICAR PEDIDO "+SC5->C5_NUM)
endif

(CALIAS)->(DBCLOSEAREA())

return  round(NPERCOM,2)

User function RECALCOM()

local CALIAS := GETNEXTALIAS()
local CQUERY := ""

MSGRUN("Preparando Ambiente","Calculo Comissoes...",{||RPCSETENV("01","01",,,,,{})})

CQUERY := "SELECT C5_NUM PEDIDO FROM SC5010 "
CQUERY += "WHERE C5_FILIAL = '01' "

CQUERY += "AND SUBSTRING(C5_XPEDEMP,1,6) IN('230301','230302','230303','230304','230305','230306','230307') "

dbUseArea(.T.,"TOPCONN",TcGenQry(,,cquery),cAlias,.T.,.T.)

while .not. ((CALIAS)->(EOF())) 
    dbselectarea("SC5")
    DBSETORDER(1)
    if DBSEEK(XFILIAL("SC5")+CALIAS->PEDIDO)
        U_MBCALCOMIS()
    endif
    (CALIAS)->(DBSKIP()); end

(CALIAS)->(DBCLOSEAREA())
CONOUT("Processo Finalizado")

return() 

User function TSTCOMIS()

RPCSETTYPE(3)
MSGRUN("Preparando Ambiente","Calculo Comissoes...",{||RPCSETENV("01","01",,,,,{})})

dbselectarea("SC5")
DBSETORDER(1)

DBSEEK(XFILIAL("SC5")+"200920")
U_MBCALCOMIS()

Return()

User Function Recal2025()

Local cAlias := ""
Local cQuery := ""

If FunName()==Space(8)
    MSGRUN("Preparando Ambiente","Calculo Comissoes...",{||RPCSETENV("01","01",,,,,{})})
EndIf
/*
cQuery := "SELECT F2_EMISSAO, F2_DOC DOC, F2_FILIAL FILIAL,(SELECT MAX(D2_PEDIDO) FROM SD2010 WHERE D2_FILIAL = F2_FILIAL AND D2_DOC = F2_DOC AND D2_SERIE = F2_SERIE AND SD2010.D_E_L_E_T_ =' ') PEDIDO "
cQuery += "FROM SF2010 WHERE F2_FILIAL IN('01','02') "
cQuery += "AND F2_EMISSAO BETWEEN '20250301' AND '20250331' AND F2_VEND1 in('798','156','801','519','988','727') "
cQuery += "AND D_E_L_E_T_ =' ' AND F2_TIPO = 'N' AND F2_DUPL !='      ' "

*/

cQuery := "SELECT C5_FILIAL FILIAL, C5_NUM PEDIDO FROM SC5010 WHERE C5_FILIAL IN('01','02') AND C5_FILIAL+C5_NUM IN("
cQuery += "'02003308','01204768','01204777','01204894','01205047','02002879','02002964','02002964','01202563','02003334',"
cQuery += "'02003178','02003234','02003089','02003089','02003089','02003058','02003135','02003137','02003206','02003326',
cQuery += "'01204240','02003307','02003327','02003341','02003332','02003337','02003333','01204797','01204969','02003302',
cQuery += "'02003304','02003271','02003383','02003358','02003365','02003366','02003373','02003177','02003210','01201743',
cQuery += "'02003329','02002948','01204144','02003301','01199127','01S000ZA','01201574','01205035','01S0019T','01S0019U',
cQuery += "'02003238','01205246','01205254','01205303','01205308','02003357','02003364','02003372','02003387','02003335',
cQuery += "'02003367','02003166','01205309','02002834','02002836','02002843','02003303','02003359','01198367','01198368',
cQuery += "'01198369','01198370','01198371','01198373','01198451','01198452','01198454','01198455','01198456','01198457',
cQuery += "'01198585','01198586','01198587','01198588','01198589','01198590','01198621','01198622','01198623','01198624',
cQuery += "'01198625','01198626','01201150','01203983') AND D_E_L_E_T_ =' ' "

cAlias := MpSysOpenQuery(cQuery) 
While !(calias)->(Eof())
    dbSelectArea('SC5')
    dbSetOrder(1)
    If dbSeek((cAlias)->FILIAL+(cAlias)->PEDIDO)
        U_MBCALCOMIS()
    EndIf
    (calias)->(dbSkip())
Enddo

Return()

Static Function fRecSE3()
Local nRecSE3 := 0
Local cAlias := ""
Local cQuery := ""
Local aArea := GetArea()

cQuery := "SELECT R_E_C_N_O_ REC FROM SE3010 SE3 WHERE E3_FILIAL = '"+SC5->C5_FILIAL+"' AND E3_PEDIDO = '"+SC5->C5_NUM+"' AND E3_DATA = '      ' AND SE3.D_E_L_E_T_ = ' ' AND E3_VEND = '"+SC5->C5_VEND1+"' "
cAlias := MpSysOpenQuery(cQuery) 
If !(cAlias)->(Eof())
    nRecSE3 := (calias)->REC
EndIf
(cAlias)->(dbCloseArea())
RestArea(aArea)

Return(nRecSE3)
