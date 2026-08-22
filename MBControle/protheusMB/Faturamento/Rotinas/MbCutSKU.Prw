#Include "protheus.ch"

//ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
//±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
//±±ÉÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
//±±ºPrograma  ³ MBCutSKU ³ Autor ³ Wheber Bogdanavicius  ³ Data ³ 26/10/20 º±±
//±±ÌÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
//±±ºDescricao ³ Rotina para Corte de SKUs                                 º±±
//±±ºÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄº±±
//±±ºModulos   ³ Faturamento MB                                            º±±
//±±ÈÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
//±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
//ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß

User Function MbCutSKU()                         


Local oGroup1
Local oGroup2
Local oSay1
Local oSay2
Local oSay3
Local oSay4
Local oSButton1 
Private aArea := GetArea()
Private oDlg := Nil            
Private nValRec    := 0
Private cGetReceb  := "0"
Private oGetSaldo
Private cGetSaldo  := "0"
Private oGetValPed
Private cGetValPed := "0"
Private oGetParc
Private oGetReceb         
Private oGetDigi
Private cGetDigi 
Private aHeadNeg    := {}
Private aColsNeg    := {}
Private cGetParc    := "0"
Private oGreen      := LoadBitmap( GetResources(), "BR_VERDE")
Private oRed        := LoadBitmap( GetResources(), "BR_VERMELHO")
Private oBlue       := LoadBitmap( GetResources(), "BR_AZUL")
Private oCanc       := LoadBitmap( GetResources(), "BR_CANCEL")
Private cPref       := Padr(GetNewPar('MV_UPREFNG','PV'),TamSX3( "E1_PREFIXO" )[1])
Private cTipo       := GetNewPar('MV_UTIPONG','BOL')
Private cNatx       := GetNewPar('MV_UNATNEG','NEGOCIA')
Private cParc       := "01"      
Private M->E1_VEND1 := CriaVar("E1_VEND1")
Private M->E1_VEND2 := CriaVar("E1_VEND2")
Private M->E1_VEND3 := CriaVar("E1_VEND3")
Private M->E1_VEND4 := CriaVar("E1_VEND4")
Private M->E1_VEND5 := CriaVar("E1_VEND5")
Private cNumPed     := SC5->C5_NUM
Private cNumTit     := PadL( SC5->C5_NUM , TamSX3( "E1_NUM" )[ 1 ],"0" ) 
Private aInfo       := {0,0,0}//_fSaldoPed()
Private aParcs      := {}//Condicao(aInfo[1],SCJ->CJ_CONDPAG,,RetField('SCK',1,xFilial('SCK')+SCj->CJ_NUM+'01','SCK->CK_DT1VEN')-1)
Private cGetParc    := ''//Transform(Len(aParcs),'@E 999')

Private cGetValPed  := AllTrim(Transform(aInfo[1],'@E 999,999,999.99'))
Private cGetSaldo   := AllTrim(Transform(aInfo[1],'@E 999,999,999.99'))
Private cGetCorte   := AllTrim(Transform(aInfo[3],'@E 999,999,999.99'))    
Private nGetSaldo   := 0
Private nGetCorte   := 0
Private cNum        := cNumTit
Private cHtml       := ''
private cDestMail   := ''
Private cNumOrig    := ''
//cPref := PadR( cPref , TamSX3( "E1_PREFIXO" )[1] )

cGetDigi := cGetValPed
lAltPed := .T.

Private lSaldo	 := .F.
Private cClassif := ''
Private cMotivo := ''

//Alterado por Tiago H Stocco - 04/05/22 - Adicionado validação da SC9
//caso exista o Pedido na SC9 nao deixa cortar
/*
DbSelectArea("SC9")
DbSetOrder(1)
If Dbseek(xFilial("SC9")+cNumPed)
	Alert('Pedido com Carga ou Liberacao (SC9), exclua a carga antes de efetuar o Corte!', 'ALERTA MbCutSKU')
    RestArea(aArea)
    Return
EndIf*/

DEFINE MSDIALOG oDlg TITLE "Corte de Itens Pedido - "+SC5->C5_NUM FROM 000, 000  TO 570, 980 COLORS 0, 16777215 PIXEL

@ 265, 002 GROUP oGroup3 TO 284, 377 PROMPT "Legenda" OF oDlg COLOR 0, 16777215 PIXEL
@ 002, 002 GROUP oGroup1 TO 227, 493 PROMPT "Itens do Pedido" OF oDlg COLOR 0, 16777215 PIXEL
@ 228, 002 GROUP oGroup2 TO 266, 423 PROMPT "Informações do Pedido" OF oDlg COLOR 0, 16777215 PIXEL
@ 237, 005 SAY oSay1 PROMPT "Itens" SIZE 023, 007 OF oDlg COLORS 0, 16777215 PIXEL
@ 243, 005 MSGET oGetParc VAR cGetParc SIZE 024, 010 OF oDlg COLORS 0, 16777215 READONLY PIXEL
@ 237, 038 SAY oSay2 PROMPT "Valor do Pedido" SIZE 041, 007 OF oDlg COLORS 0, 16777215 PIXEL
@ 243, 038 MSGET oGetValPed VAR cGetValPed SIZE 060, 010 OF oDlg COLORS 0, 16777215 READONLY PIXEL
@ 237, 108 SAY oSay3 PROMPT "Valor após corte" SIZE 042, 007 OF oDlg COLORS 0, 16777215 PIXEL
@ 243, 108 MSGET oGetReceb VAR cGetCorte SIZE 060, 010 OF oDlg COLORS 0, 16777215 READONLY PIXEL
@ 237, 180 SAY oSay4 PROMPT "Valor Saldo" SIZE 046, 007 OF oDlg COLORS 0, 16777215 PIXEL
@ 243, 180 MSGET oGetSaldo VAR cGetSaldo SIZE 060, 010 OF oDlg COLORS 0, 16777215 READONLY PIXEL
/*                                                                                              
@ 237, 250 SAY oSay4 PROMPT "Total Corte" SIZE 046, 007 OF oDlg COLORS 0, 16777215 PIXEL
@ 243, 250 MSGET oGetDigi VAR cGetDigi SIZE 060, 010 OF oDlg COLORS 0, 16777215 READONLY PIXEL
*/
@ 274, 017 SAY oSay5 PROMPT "Disponibilidade Total"   SIZE 060, 007 OF oDlg COLORS 0, 16777215 PIXEL
@ 274, 087 SAY oSay6 PROMPT "Dispon. Parcial"         SIZE 060, 007 OF oDlg COLORS 0, 16777215 PIXEL     
@ 274, 157 SAY oSay6 PROMPT "Análise de Corte"        SIZE 060, 007 OF oDlg COLORS 0, 16777215 PIXEL     
@ 274, 227 SAY oSay6 PROMPT "Sem Estoque"             SIZE 060, 007 OF oDlg COLORS 0, 16777215 PIXEL     

@ 274, 008 Bitmap oBtpm1 Size 10,10 Of Odlg NOBORDER PIXEL Resource "BR_VERDE"   
@ 274, 078 Bitmap oBtpm2 Size 10,10 Of Odlg NOBORDER PIXEL Resource "BR_AZUL"   
@ 274, 148 Bitmap oBtpm3 Size 10,10 Of Odlg NOBORDER PIXEL Resource "BR_VERMELHO"  
@ 274, 218 Bitmap oBtpm4 Size 10,10 Of Odlg NOBORDER PIXEL Resource "BR_CANCEL"  

DEFINE SBUTTON oSButton1 FROM 271, 396 TYPE 01 OF oDlg ENABLE Action (GrvCorte(),oDlg:End())
//DEFINE SBUTTON oSButton1 FROM 271, 416 TYPE 02 OF oDlg ENABLE Action (BrwPed())
@ 271, 425 BUTTON oButton9 PROMPT "Ver Pedidos" SIZE 037, 012 OF oDlg PIXEL  Action (BrwPed())  
fMSNewGe1()

ACTIVATE MSDIALOG oDlg CENTERED
  
Return()

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºPrograma ³ fMsNewGe1 ºAutor ³Wheber Bogdanavicius       º Data ³ 29/10/14 º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.³ Função responsável pela montagem da GetDados                       º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
*/
Static Function fMSNewGe1()

Local oGreen       := LoadBitmap( GetResources(), "BR_VERDE")
Local oRed         := LoadBitmap( GetResources(), "BR_VERMELHO")  
Local nX
Local aFieldFill   := {}
Local nParcs       := 1
Local nItens := 0
//                      1    2           3            4            5            6            7            8            9            10
Local aFields      := {"OK","C6_PRODUTO","C6_DESCRI","C6_QTDVEN"}//{"OK","SKU","DESCRICAO","QTDPED","SALDO","PEDIDOS","LIBPED"}
Local aAlterFields := {"LIBER"}
Local cAlias := GetNextAlias()
Static oMSNewGe1
Private lAltera := .T.


Aadd(aHeadNeg, {" "         , "COR"       , "@BMP"        , 1,  0, .T. , "" , "" , ""  , "R", "", ""})

Aadd(aHeadNeg, {"SKU"         , "SKU"       , " "           , 15, 0, .T. , "" ,"C" , ""  , "R", "", ""})
Aadd(aHeadNeg, {"Descrição"   ,"DESCR"      , " "           , 40, 0, .T. , "" ,"C",  ""  , "R", "", ""})
Aadd(aHeadNeg, {"Qt.Pedido"   ,"QTDPED"     , "@E 999,999"   , 7,  0, .T. , "" ,"N" , ""  , "R", "", ""})
Aadd(aHeadNeg, {"Estoque"     ,"EST"        , "@E 999,999"   , 7,  0, .T. , "" ,"N" , ""  , "R", "", ""})
Aadd(aHeadNeg, {"Ped.Abertos" ,"PED"        , "@E 999,999"   , 7,  0, .T. , "" ,"N" , ""  , "R", "", ""})
Aadd(aHeadNeg, {"Ped.Aprov"   ,"PEDAPV"     , "@E 999,999"   , 7,  0, .T. , "" ,"N" , ""  , "R", "", ""})
Aadd(aHeadNeg, {"Reserva"     ,"RESERV"     , "@E 999,999"   , 7,  0, .T. , "" ,"N" , ""  , "R", "", ""})
Aadd(aHeadNeg, {"Saldo"       ,"SALDO"      , "@E 999,999"   , 7,  0, .T. , "" ,"N" , ""  , "R", "", ""})
Aadd(aHeadNeg, {"Liberado"    ,"LIBER"      , "@E 999,999"   , 7,  0, "U_VldLib()" , "" ,"N" , ""  , "R", "", ""})


FWMsgRun(, {|| VerEst(SC5->C5_NUM, @cAlias) }, "Processando", "Consultando Estoque/Pedidos/Empenhos...")


While !(cAlias)->(Eof())
    aAdd(aColsNeg,Array(Len(aHeadNeg)+1))    
    aColsNeg[Len(aColsNeg)][1] := If((cAlias)->ESTOQUE <= 0, oCanc, If((cAlias)->DISPON >= (cAlias)->QPED, oGreen,;
                                    If((cAlias)->DISPON >= 0 .And. (cAlias)->DISPON < (calias)->QPED, oBlue, oRed )))
    aColsNeg[Len(aColsNeg)][2] := (cAlias)->SKU
    aColsNeg[Len(aColsNeg)][3] := (calias)->DESCRI
    aColsNeg[Len(aColsNeg)][4] := (cAlias)->QPED
    aColsNeg[Len(aColsNeg)][5] := (cAlias)->ESTOQUE
    aColsNeg[Len(aColsNeg)][6] := (cAlias)->PEDIDO-(cAlias)->RESERVA
    aColsNeg[Len(aColsNeg)][7] := 0//(cAlias)->RESERVA
    aColsNeg[Len(aColsNeg)][8] := (cAlias)->RESERVA
    aColsNeg[Len(aColsNeg)][9] := (calias)->DISPON
    aColsNeg[Len(aColsNeg)][10] := (calias)->QPED
    aColsNeg[Len(aColsNeg)][Len(aHeadNeg)+1] := .F.
    nItens++
    (cAlias)->(DbSkip())
EndDo
(cAlias)->(dbCloseArea())
cLinOk  := "U_CutLinok()"
cTudoOk := "U_CutTOK()"   
cChange := "U_CutCHANGE()"
cAltLn  := "U_CutAlt()"
cVldDel := "U_CutDEL()"

cGetParc   := Transform(nItens, '@E 9,999' )
cGetValPed := Transform(SC5->C5_ZTOTPED, '@E 999,999.99' )
cGetCorte  := cGetValPed
nGetCorte  := SC5->C5_ZTOTPED

oMSNewGe1 := MsNewGetDados():New( 009, 004, 224, 490, GD_DELETE+GD_UPDATE, cLinOK, cTudoOk, "", aAlterFields,, 999, cChange, "", cVldDel, oDlg, aHeadNeg, aColsNeg)

Return()

Static Function BrwPed()
    U_MbViewSku(oMSNewGe1:aCols[oMsNewGe1:nAT][2])
Return()

User Function VldLib()

Local lRet := .T.
Local q
dbSelectArea('SB1')
dbSetOrder(1)
dbSeek(SC5->C5_FILIAL+aCols[n][2])

nCaixa := SB1->B1_CONV
nQtd := M->LIBER

If M->LIBER > acols[n][4]
    MsgInfo('Não é possível utilizar quantidade maior do que o pedido original.')
    Return(.F.)
EndIf

nRest := Mod(nQtd,nCaixa)
If nRest > 0
    cMsg := ''
    lRet := .F.
    For q := 1 To 6
        cMsg += AllTrim(Str(q*nCaixa))+If(q<6,' \ ','...')
    Next q
    MsgInfo('Utilize os múltiplos: '+cMsg,'Embalagens com '+allTrim(Str(nCaixa)))
Else
    dbSelectArea('SC6')
    dbSetOrder(2)
    If dbSeek(SC5->C5_FILIAL+aCols[n][2]+SC5->C5_NUM)
        nVlUni    := SC6->C6_VALOR/SC6->C6_QTDVEN
        nQtdAj    := aCols[n][10]-M->LIBER
        If M->LIBER < aCols[n][10]
            nGetSaldo += nVlUni*nQtdAj
            nGetCorte -= nVlUni*nQtdAj
            cGetCorte := Transform(nGetCorte,'@E 999,999.99')
            cGetSaldo := Transform(nGetSaldo,'@E 999,999.99')
        Else
            nGetSaldo += nVlUni*nQtdAj
            nGetCorte -= nVlUni*nQtdAj
            cGetCorte := Transform(nGetCorte,'@E 999,999.99')
            cGetSaldo := Transform(nGetSaldo,'@E 999,999.99')
        EndIf
        oGetReceb:Refresh()
        oGetSaldo:Refresh()
    EndIf
EndIf

Return(lRet)

User Function CutLinOk()

Return(.t.)

User function CutTok()

Return(.T.)

User function CutChange()

Return(.T.)

User Function Cutalt()

Return(.T.)

// Função Desenvolvida por JP Para Tratar a Exclusão de Itens Normais + Itens com Segregação.
User function CutDel()

    Local lRet    := .F.
    Local cSegreg := '' // Variável que Armazenará se o Item Possui Segregação ou Não.

    IF MsgYesNo('Confirma ' + IF( oMsNewGe1:aCols[n][Len(aHeadNeg) + 1], 'Retornar','Excluir') + ' o Item ' + AllTrim(oMSNewGe1:aCols[n][2]) + ' - ' + AllTrim(oMSNewGe1:aCols[n][3]) + ' ?')

        DBSelectArea('SC6')
        DBSetOrder(2)

        IF DBSeek(SC5->C5_FILIAL + aCols[n][2] + SC5->C5_NUM)
            nVlUni := SC6->C6_VALOR / SC6->C6_QTDVEN
            nQtdAj := aCols[n][10]
        EndIF

        IF oMsNewGe1:aCols[n][Len(aHeadNeg) + 1] //Retorna
            nGetSaldo -= nVlUni * nQtdAj
            nGetCorte += nVlUni * nQtdAj
            cGetCorte := Transform(nGetCorte,'@E 999,999.99')
            cGetSaldo := Transform(nGetSaldo,'@E 999,999.99')
        Else //Deleta
            nGetSaldo += nVlUni * nQtdAj
            nGetCorte -= nVlUni * nQtdAj
            cGetCorte := Transform(nGetCorte,'@E 999,999.99')
            cGetSaldo := Transform(nGetSaldo,'@E 999,999.99')
        EndIF

        oGetReceb:Refresh()
        oGetSaldo:Refresh()

        DBSelectArea('SB1')
        DBSetOrder(1) // B1_FILIAL + B1_COD

        IF DBSeek(FWxFilial('SB1') + oMSNewGe1:aCols[n][2])
            cSegreg := SB1->B1_XPAI

            IF !Empty(cSegreg)
                FWAlertInfo('<h2><font color="#FF0000">OBS : Você está removendo peças de um Produto que possui Segregação.' + CRLF + CRLF + 'Não se esqueça de Remover também do Produto Pai : ' + AllTrim(SB1->B1_XPAI) + '</font></h2>','Remoção de Quantidade - Segregação')
            EndIF

        EndIF
        
        lRet := .T.

    EndiF

Return(lRet)


Static Function VerEst(cPed, cAlias)

Local cQuery := ""

cQuery := "	SELECT SKU, DESCRI, QPED,ESTOQUE, PEDIDO, RESERVA, "
cQuery += "	(ESTOQUE-PEDIDO-RESERVA) DISPON "
cQuery += "	 FROM ( "
cQuery += "	SELECT C6_PRODUTO SKU,C6_DESCRI DESCRI, C6_QTDVEN QPED, "
cQuery += "	( "
cQuery += "SELECT B2_QATU ESTOQUE "
cQuery += "			FROM SB2010 SB2	WHERE B2_FILIAL = '"+SC5->C5_FILIAL+"' "
cQuery += "			AND B2_LOCAL ='10' AND B2_COD = C6_PRODUTO AND SB2.D_E_L_E_T_ = ' ' "
cQuery += "	)ESTOQUE, "
cQuery += "	( "
cQuery += "		SELECT "
cQuery += "		ISNULL(SUM(C6_QTDVEN),0) " 
cQuery += "		FROM "
cQuery += "		SC6010 A "
cQuery += "		WHERE A.D_E_L_E_T_ = ' '  AND C6_FILIAL = '"+SC5->C5_FILIAL+"' AND C6_LOCAL = '10' AND "
cQuery += "		C6_NOTA = '' AND A.C6_PRODUTO = SC6.C6_PRODUTO "
cQuery += "		AND A.C6_NUM !='"+cPed+"' "
cQuery += "	)PEDIDO, "
cQuery += "	( "
cQuery += "		SELECT 	ISNULL(SUM(C9_QTDLIB),0)  "	 
cQuery += "		FROM SC9010 A INNER JOIN SB1010 B ON	C9_PRODUTO = B1_COD "
cQuery += "	WHERE 	A.R_E_C_D_E_L_ = 0 AND 	B.R_E_C_D_E_L_ = 0 AND 	C9_FILIAL = '"+SC5->C5_FILIAL+"' AND "
cQuery += "		B1_FILIAL = '"+SC5->C5_FILIAL+"' AND C9_NFISCAL = '' AND C9_BLEST = '' AND	C9_LOCAL = '10' AND	C9_PRODUTO = C6_PRODUTO "
cQuery += "	)RESERVA "
cQuery += "	FROM SC6010 SC6 "
cQuery += "	WHERE C6_FILIAL = '"+SC5->C5_FILIAL+"' "
cQuery += "	AND C6_NUM = '"+cPed+"' "
cQuery += "	AND SC6.D_E_L_E_T_= ' ' "
cQuery += "	)"
cQuery += "	AS RESULT "
cQuery += "	ORDER BY (ESTOQUE-PEDIDO-RESERVA)"
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)

Return()

Static Function GrvCorte()

    If InfParam()
        Processa({||AvalCut()},,'Avalidando corte de pedido')
        If MsgYesNo('<b>Envia e-mail com dados do corte ?</b>')
            FWMsgRun(, {|| U_MBEnvMail('Corte de Pedido Guarani [Pedido Totvs '+AllTrim(cNumOrig)+']',cDestMail,,cHtml,'',.T.) }, "Processando", "Enviando e-mail informativo de corte...")
        EndIf
    Else
        MsgInfo('Operação Cancelada. Nenhuma Informação será gravada/alterada')
    EndIf
    
Return()

Static Function AvalCut()
    Local lin
    Private aItemCut := {}
    ProcRegua(Len(oMSNewGe1:aCols))
    
    For lin := 1 To Len(oMSNewGe1:aCols)
        IncProc('Avaliando '+Trim(oMSNewGe1:aCols[lin][2])+'-'+AllTrim(oMSNewGe1:aCols[lin][3]))
        If oMSNewGe1:aCols[Lin][4]!=oMSNewGe1:aCols[Lin][10] .Or. oMSNewGe1:aCols[lin][Len(aHeadNeg)+1]  
            aAdd(aItemCut, { oMSNewGe1:aCols[Lin][2], If(oMSNewGe1:aCols[lin][Len(aHeadNeg)+1],0,oMSNewGe1:aCols[Lin][10]),oMSNewGe1:aCols[Lin][4] })
        EndIf
    Next lin
    GrvItemC6(aItemCut)
Return()

Static Function GrvItemC6(aItemCut)
    Local ncab
    Local it := 0
    //Local lSaldo := .T.//MsgYesNo('Gera pedido de saldo ?')
    Local nC5
    Local _ni
    Local nItSld
    cNumSaldo := NumPedSld()
    cNumOrig := SC5->C5_NUM
	
	dbSelectArea('SA3')
	dbSetOrder(1)
	dbSeek(xFilial('SA3')+SC5->C5_VEND1)

	cDestMail := AllTrim(SA3->A3_EMAIL)
	cDestMail += ';suportevj@plasticosmb.com.br;suporte@plasticosmb.com.br'
	
	cHtml := '<p align="center"><font face="arial" size="5">Corte de Pedido Guarani</font></p>'
	cHtml += '<img src ="http://plasticosmb.com.br/images/png/logo.png" width="140">'
    cHtml += '<table width="100%" height="234" border="0">
    cHtml += '<tbody>
    cHtml += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Cliente</b></font></td><td bgcolor="#F0F0F0" width="508"><font face="arial">020598/01</font></td></tr>'
    cHtml += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Razão Social</b></font></td><td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_ZZNOMFC+'</font></td></tr>'
    cHtml += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Pedido Guarani</b></font></td><td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_XPEDEMP+'</font></td></tr>'
    cHtml += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Pedido Totvs</b></font></td><td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_NUM+'</font></td></tr>'
    cHtml += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Pedido Saldo</b></font></td><td bgcolor="#F0F0F0" width="508"><font face="arial">'+If(lSaldo, cNumSaldo,'Não foi gerado saldo para o pedido.')+'</font></td></tr>'
    cHtml += '</tbody>'
    cHtml += '</table>'
    cHtml += '<table width="100%" height="" border="0">'
    cHtml += '<tr>'
    cHtml += '<td bgcolor="#A52A2A" width=""><font face="arial" color="#FFFFFF"><b>SKU</b></font></td>'
    cHtml += '<td bgcolor="#A52A2A" width=""><font face="arial" color="#FFFFFF"><b>DESCRICAO</b></font></td>'
    cHtml += '<td bgcolor="#A52A2A" width=""><font face="arial" color="#FFFFFF"><b>QTD PEDIDO</b></font></td>'
    cHtml += '<td bgcolor="#A52A2A" width=""><font face="arial" color="#FFFFFF"><b>QTD CORTADA</b></font></td>'
    cHtml += '<td bgcolor="#A52A2A" width=""><font face="arial" color="#FFFFFF"><b>SALDO</b></font></td></tr>'
    
    dbSelectArea('SC5')
    aStruSC5 := dbStruct()
    aContSC5 := Array(1,Len(aStruSC5))
    aSaldSC5 := aContSC5

    dbSelectArea('SC6')
    aStruSC6 := dbStruct()
    aContSC6 := Array(Len(aItemCut),Len(aStruSC6))
    aC6Saldo := Array(Len(aItemCut),Len(aStruSC6))
    aC6Saldo := Array(Len(aItemCut),Len(aStruSC6))
    dbSetOrder(2)
    
    //Copia Dados SC5
    For ncab := 1 To Len(aStruSC5)
        _cCampo := "SC5->"+aStruSC5[nCab][1]
        aContSC5[1][nCab] := &_cCampo    
    Next nCab    
    
    If lSaldo
        RecLock('SC5',.T.)
        For nC5 := 1 To Len(aStruSC5)
            If aStruSC5[nC5][1]=="C5_NUM"
                FieldPut(FieldPos(aStruSC5[nC5][1]),cNumSaldo)
            ElseIf aStruSC5[nC5][1]=="C5_XOUTROP"
                FieldPut(FieldPos(aStruSC5[nC5][1]),cNumOrig)
            ElseIf aStruSC5[nC5][1]=="C5_ZMENSTA"
                FieldPut(FieldPos(aStruSC5[nC5][1]),'SALDO GERADO A PARTIR DO PEDIDO '+cNumOrig)
            ElseIf aStruSC5[nC5][1]=="C5_ZZOBPED"
                FieldPut(FieldPos(aStruSC5[nC5][1]),'SALDO GERADO A PARTIR DO PEDIDO '+cNumOrig)
            Else
                FieldPut(FieldPos(aStruSC5[nC5][1]),aSaldSc5[1][nC5])
            EndIf
        Next nC5
        MsUnlock('SC5')
    EndIf
    //Copia dados SC6
    dbSelectArea('SC6')
    dbSetOrder(2)
    For it := 1 To Len(aItemCut)
        If dbSeek(SC5->C5_FILIAL+aItemCut[it][1]+cNumOrig)

            //Gravacao do Hitorico de cortes (ZBR)
            dbSelectArea('ZBR')
            dbSetOrder(1)
            RecLock('ZBR',.T.)
            Replace ZBR->ZBR_FILIAL With SC5->C5_FILIAL
            Replace ZBR->ZBR_SKU With SC6->C6_PRODUTO
            Replace ZBR->ZBR_DESCRI With SC6->C6_DESCRI
            Replace ZBR->ZBR_PEDIDO With SC6->C6_NUM
            Replace ZBR->ZBR_QTDORI With aItemCut[it][3]
            Replace ZBR->ZBR_QTDLIB With aItemCut[it][2]
            Replace ZBR->ZBR_QTDCOR With ZBR->ZBR_QTDORI - ZBR->ZBR_QTDLIB
            Replace ZBR->ZBR_DTCORT With Date()
            Replace ZBR->ZBR_USUCOR With cUserName
            Replace ZBR->ZBR_SALDO With If(lSaldo,'S','N')
            Replace ZBR->ZBR_VRUNIT With SC6->C6_PRCVEN
            Replace ZBR->ZBR_VCORTE With ZBR->ZBR_VRUNIT*ZBR->ZBR_QTDCOR
            Replace ZBR->ZBR_CATEGO With cClassif
            Replace ZBR->ZBR_JUSTIF With cMotivo
            MsUnlock('ZBR')
            If ZBR->ZBR_QTDCOR > 0
                cHtml += '<tr>'
                cHtml += '<td bgcolor="#F0F0F0" width=""><font face="arial">'+ZBR->ZBR_SKU+'</font></td>'
                cHtml += '<td bgcolor="#F0F0F0" width=""><font face="arial">'+ZBR->ZBR_DESCRI+'</font></td>
                cHtml += '<td bgcolor="#F0F0F0" width=""><font face="arial">'+Transform(ZBR->ZBR_QTDORI,'@E 999,999')+'</font></td>
                cHtml += '<td bgcolor="#F0F0F0" width=""><font face="arial">'+Transform(ZBR->ZBR_QTDLIB,'@E 999,999')+'</font></td>
                cHtml += '<td bgcolor="#F0F0F0" width=""><font face="arial">'+Transform(ZBR->ZBR_QTDCOR,'@E 999,999')+'</font></td>
                cHtml += '</tr>
            EndIf
            dbSelectArea('SC6')
			For _ni:=1 To Len(aStruSC6)
				_cCampo := "SC6->"+aStruSC6[_ni][1]
				Do Case
                Case _cCampo $ 'SC6->C6_VALOR/SC6->C6_XVLRBRU/SC6->C6_ZBASCOM/SC6->C6_XVLCOMD/SC6->C6_XVLDESC/SC6->C6_ZFRETE/SC6->C6_XCUSTOS/SC6->C6_XDESPFX/SC6->C6_XIRCSLL/SC6->C6_XMANGA/SC6->C6_XMGERRO/SC6->C6_XMARKET/SC6->C6_XVLPIS/SC6->C6_XVLCOFI/SC6->C6_XVLICMS/SC6->C6_ZZCUBA/SC6->C6_ZVALCOM/SC6->C6_QTDEMP/SC6->C6_QTDEMP2'
					nValCpo := &_cCampo
                    aContSC6[it][_ni] := Round((nValCpo/aItemCut[it][3]*aItemCut[It][2]),2)
                    aC6Saldo[It][_ni] := Round((nValCpo/aItemCut[it][3]*(aItemCut[It][3]-aItemCut[It][2])),2)
                Case _cCampo == "SC6->C6_QTDVEN"
                    aC6Saldo[it][_ni] := aItemCut[it][3]-aItemCut[it][2]
                    aContSC6[it][_ni] := aItemCut[it][2]
				OtherWise
					aContSC6[it][_ni] := &_cCampo
                    aC6Saldo[it][_ni] := &_cCampo
				End Case
			Next _ni                
        Endif
    Next It
    cHtml += '</table>

    If Len(aC6Saldo) > 0
        For nItSld := 1 To Len(aC6Saldo)
            
            //Altera Pedido Origem.
            _nPosFil  := FieldPos("C6_FILIAL")
            _nPosNum  := FieldPos("C6_NUM")
            _nPosItem := FieldPos("C6_ITEM")
            _nPosProd := FieldPos("C6_PRODUTO")
            _nPosQtd  := FieldPos("C6_QTDVEN")
            
            dbSelectArea('SC6')
            dbSetOrder(1)
            If dbSeek(aContSC6[nItsld][_nPosFil]+aContSC6[nItsld][_nPosNum]+aContSC6[nItsld][_nPosItem]+aContSC6[nItsld][_nPosProd])
                RecLock('SC6',.F.)
                If aContSc6[nItSld][_nposQtd] == 0
                    Replace SC6->C6_XOBSIMP With 'Item excluído por corte'
                    SC6->(dbDelete())
                Else
                    For _ni:=1 To Len(aStruSC6)
                        If aStruSC6[_ni][1] == "C6_XOBSIMP"
                            FieldPut(FieldPos(aStruSC6[_ni][1]),'Item Cortado')
                        Else
                            FieldPut(FieldPos(aStruSC6[_ni][1]),aContSc6[nItSld][_ni])
                        EndIf
                    Next
                Endif
                MsUnlock('SC6')
                //Alterado por Tiago 04/05/22 - Nao mexer na SC9
                /*
                //Ajuste SC9
                dbSelectArea('SC9')
                dbSetOrder(1)
                If dbSeek(xFilial('SC9')+aContSC6[nItSld][_nPosNum]+aContSC6[nItSld][_nPosItem])
                    If aContSc6[nItSld][_nposQtd] == 0
                        RecLock('SC9',.F.)
                        SC9->(dbDelete())
                        MsUnlock('SC9')
                    Else
                        nConv := RetField('SB1',1,xFilial('SB1')+aContSC6[nItSld][_nPosProd],'B1_CONV')
                        RecLock('SC9',.F.)
                        Replace SC9->C9_QTDLIB With aContSC6[nItSld][_nposQtd]
                        If nConv > 0
                            Replace SC9->C9_QTDLIB2 With SC9->C9_QTDLIB/nConv
                        EndIf
                        Replace SC9->C9_BLCRED With ' '
                    EndIf
                Else
                    RecLock('SC9',.T.)
                    Replace SC9->C9_FILIAL With xFilial( 'SC9' )
                    Replace SC9->C9_PEDIDO With aContSC6[nItSld][_nPosNum]
                    Replace SC9->C9_ITEM With aContSC6[nItSld][_nPosItem]
                    Replace SC9->C9_CLIENTE With SC6->C6_CLI
                    Replace SC9->C9_LOJA With SC6->C6_LOJA
                    Replace SC9->C9_PRODUTO With SC6->C6_PRODUTO
                    Replace SC9->C9_QTDLIB With SC6->C6_QTDVEN
                    Replace SC9->C9_DATALIB With Date()
                    Replace SC9->C9_SEQUEN With "01"
                    Replace SC9->C9_GRUPO With SB1->B1_GRUPO
                    Replace SC9->C9_PRCVEN With SC6->C6_PRCVEN
                    Replace SC9->C9_LOCAL With '10'
                    Replace SC9->C9_TPCARGA With '1'
                    Replace SC9->C9_RETOPER With '2'
                    Replace SC9->C9_DATENT With Date()
                    Replace SC9->C9_SOLFLG With 0
                    MsUnlock('SC9')
                EndIf
                //----- final ajuste sc9
                */
                dbSelectArea('SC6')
            EndIf
            If lSaldo
                //Grava Pedido de Saldo...
                RecLock("SC6",.T.)
                For _ni:=1 To Len(aStruSC6)
                    If  aStruSC6[_ni][1] == "C6_NUM"
                        FieldPut(FieldPos(aStruSC6[_ni][1]),cNumSaldo)
                    ElseIf aStruSC6[_ni][1] == "C6_XOBSIMP"
                        FieldPut(FieldPos(aStruSC6[_ni][1]),'ITEM GERADO POR SALDO')
                    Else
                        FieldPut(FieldPos(aStruSC6[_ni][1]),aC6Saldo[nItSld][_ni])
                    EndIf
                Next
                MsUnlock()
            EndIf
        Next nItsld
    EndIf    
FWMsgRun(, {|| GrvTotal(cNumOrig) }, "Processando", "Calculando valores do pedido de Origem...")
If lSaldo
    FWMsgRun(, {|| GrvTotal(cNumSaldo) }, "Processando", "Calculando valores do pedido de saldo...")
EndIf

MsgAlert('Processo Finalizado. '+Chr(13)+chr(10)+If(lSaldo,'Gerado pedido saldo: '+cNumSaldo,''),'Corte Pedido '+cNumOrig)



Return()

Static Function GrvTotal(cNumPed)

Local nC5Valor := nC5VlrBut := nC5XCustos := nC5XvlDesc := nC5ZFrete := nC5DespFx := nC5XvlIcms := nC5xVlPis := nC5XVlCofi := nC5XIRCSLL := nC5XMGerro := nC5XMARKET := nC5xVerba := nC5XManga := nC5ZBasCom := ;
        nC5ZValCom := nC5xVlComG := nC5XlvComd := nC5PesBru := nC5Peso := nC5Volume := nC5ZZCuba := 0    

dbSelectArea('SC5')
dbSetOrder(1)
dbSeek(SC5->C5_FILIAL+cNumPed)

dbSelectArea('SC6')
dbSetOrder(1)

If dbSeek(SC5->C5_FILIAL+SC5->C5_NUM)
    While !SC6->(Eof()) .And. SC6->C6_FILIAL+SC6->C6_NUM == SC5->C5_FILIAL+SC5->C5_NUM
            
        dbSelectArea('SB1')
        dbSetOrder(1)
        dbSeek(SC5->C5_FILIAL+SC6->C6_PRODUTO)

        nC5Valor   += SC6->C6_VALOR
		nC5VlrBut  += SC6->C6_XVLRBRU
		nC5XCustos += SC6->C6_XCUSTOS
		nC5XvlDesc += SC6->C6_XVLDESC
		nC5ZFrete  += SC6->C6_ZFRETE
		nC5DespFx  += SC6->C6_XDESPFX
		nC5XvlIcms += SC6->C6_XVLICMS
		nC5xVlPis  += SC6->C6_XVLPIS
		nC5XVlCofi += SC6->C6_XVLCOFI
		nC5XIRCSLL += SC6->C6_XIRCSLL
		nC5XMGerro += SC6->C6_XMGERRO
		nC5XMARKET += SC6->C6_XMARKET
		nC5xVerba  += SC6->C6_XVERBA
		nC5XManga  += SC6->C6_XMANGA
		nC5ZBasCom += SC6->C6_ZBASCOM
		nC5ZValCom += SC6->C6_ZVALCOM
		nC5xVlComG += SC6->C6_XVLCOMG
		nC5XlvComd += SC6->C6_XVLCOMD
		nC5PesBru  += (SC6->C6_QTDVEN * SB1->B1_PESBRU )
		nC5Peso    += (SC6->C6_QTDVEN * SB1->B1_PESO )
		nC5Volume  += (SC6->C6_QTDVEN / SB1->B1_CONV) * If( Trim(SB1->B1_ZZADD) == '', 1, 2)
		nC5ZZCuba  += Round(SC6->C6_ZZCUBA,2)    
       SC6->(dbSkip())
    EndDo

    RecLock('SC5',.F.)
    Replace SC5->C5_ZTOTPED With nC5Valor
    Replace SC5->C5_XVLRBRU With nC5VlrBut
    Replace SC5->C5_XCUSTO  With nC5XCustos
    Replace SC5->C5_XVLDESC With nC5XvlDesc
    Replace SC5->C5_ZFRETE  With nC5ZFrete
    Replace SC5->C5_XDESPFX  With nC5DespFx
    Replace SC5->C5_XICMS   With nC5XvlIcms
    Replace SC5->C5_XPIS    With nC5xVlPis
    Replace SC5->C5_XCOFINS With nC5XVlCofi
    Replace SC5->C5_XIRCSLL  With nC5XIRCSLL
    Replace SC5->C5_XMGERRO With nC5XMGerro
    Replace SC5->C5_XMARKET With nC5XMARKET
    Replace SC5->C5_XVERBA  With nC5xVerba
    Replace SC5->C5_XMANGA  With nC5XManga
    Replace SC5->C5_XBASCOM With nC5ZBasCom
    Replace SC5->C5_XVLCOMI With nC5ZValCom
    Replace SC5->C5_XVLCOMG With nC5xVlComG
    Replace SC5->C5_XVLCOMD	With nC5XlvComd
    Replace SC5->C5_PBRUTO With nC5PesBru
    Replace SC5->C5_PESOL   With nC5Peso
    Replace SC5->C5_VOLUME1 With nC5Volume
    Replace SC5->C5_ZZCUBA  With nC5ZZCuba
    //Replace SC5->C5_COMIS1 With ROUND((SC5->C5_XVLCOMI / SC5->C5_XBASCOM) * 100,2)
    //Replace SC5->C5_XRESULT With ROUND((SC5->C5_ZTOTPED - (SC5->C5_XFRETE+SC5->C5_XVLCOMI+SC5->C5_XVLCOMG+SC5->C5_XVLCOMD+;
				//SC5->C5_XCUSTO+SC5->C5_XICMS+SC5->C5_XPIS+SC5->C5_XCOFINS+SC5->C5_XDESPFX+SC5->C5_XIRCSLL+SC5->C5_XVERBA+;
				//SC5->C5_XMANGA+SC5->C5_XMGERRO+SC5->C5_XMARKET)) / C5_ZTOTPED*100,2)        
    MsUnlock('SC5')
    FWMsgRun(, {|| U_MbCalComis() }, "Validando Pedido "+SC5->C5_NUM, "Validando Comissoes...")                
    FWMsgRun(, {|| RefazCuba() }, "Validando Pedido "+SC5->C5_NUM, "Recalculando Cubagem...")                
    //xaRet := TCSPEXEC("sp_cubagemItens", SC5->C5_NUM)

EndIf

Return()



Static Function RefazCuba()

Local nCubaPv := 0
Local aArea := GetArea()
dbSelectArea('SC6')
dbSetOrder(1)
If dbSeek(SC5->C5_FILIAL+SC5->C5_NUM)
	While !SC6->(Eof()) .And. SC6->C6_FILIAL+SC6->C6_NUM == SC5->C5_FILIAL+SC5->C5_NUM
		nCubaPv += Round(U_MBCALCUB(SC6->C6_PRODUTO,SC6->C6_QTDVEN,.T.),2)
		SC6->(dbSkip())
	EndDo
EndIf

dbSelectArea('SC5')
RecLock('SC5',.F.)
Replace SC5->C5_ZZCUBA With nCubaPv
MsUnlock('SC5')

RestArea(aArea)
Return()

Static Function NumPedSld()

Local cQuery  := "SELECT ISNULL(MAX(C5_NUM),'S00000') NUMSLD FROM SC5010 WHERE C5_FILIAL = '"+SC5->C5_FILIAL+"' AND SUBSTRING(C5_NUM,1,1) ='S' AND D_E_L_E_T_ = ' '"
Local cAlias  := GetNextAlias()
Local cNumSld := ''

dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
cNumSld := Soma1((cAlias)->NUMSLD)
(cAlias)->(dbCloseArea())

Return(cNumSld)

User Function TstMail()

	MsgRun("Preparando Ambiente","Teste Envio E-Mail" , { || RPCSetEnv( '01', '01', ,,,, {}) } )
    cTitulo := 'Email Teste'
    cDestina := 'tic02@plasticos.com.br'
    cCco := ''
    cMensagem := '<h2>Mensagem Teste</h2>'
    cPath := ''
    lGuarani := .F.

    U_MBEnvMail(cTitulo,cDestina,cCco,cMensagem,cPath,lGuarani)

Return()


Static Function InfParam()
/*----------------------*/
Local aParamBox := {}
Local aRet    	:= {}
aAdd(aParamBox,{2,"Gera Saldo ?",1,{"Selecione...","Sim","Não"},60,,.F.})
aAdd(aParamBox,{1,"Classificação",Space(03),"","","ZC","",0,.T.}) 
aAdd(aParamBox,{11,"Informe o motivo","",".T.",".T.",.T.})

If ParamBox(aParamBox,"",@aRet)
	lSaldo	 := SubStr(aRet[1],1,1) == "S"	
	cClassif := aRet[2]
	cMotivo := aRet[3]
Else
    Return (.F.)
Endif   

Return(.T.)
