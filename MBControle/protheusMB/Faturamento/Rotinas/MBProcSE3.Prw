#include "Protheus.ch"

User Function MBProcSE3()

If Empty(FunName())
    MsgRun("Preparando Ambiente","Dev" , { || RPCSetEnv( '01', '01', ,,,, {}) } ) 
EndIf

If cFilAnt == "01"
    FwMsgRun(NIL, {|| SE3Guarani() }, "Processando", "Gerando Lançamento de licenças Guarani")
EndIf

//FwMsgRun(NIL, {|| SE3Revisa() }, "Processando", "Revisando Lançamentos de comissão")

Return()

Static Function SE3Guarani()

Local dDataProc := FirstDay(Date())-1
Local dDataVenc := FirstDay(Date())+14
Local cQuery := ""
Local cAlias := ""
Local cMes := Strzero(Month(dDataProc),2)
Local cAno := StrZero(Year(dDataProc)-2000,2)

cQuery :="SELECT DISTINCT "
cQuery += "	A3_COD RCA, "
cQuery += "	'ADGUARANI' NUM, "
cQuery += " A3_XGUARAN * ("+Replace(Transform(GetNewPar("MV_MENSAFV",75.52),'@E 999.99'),',','.')+"*-1) VALOR, A3_XGUARAN LICENCAS "
cQuery += " FROM "
cQuery += "SA3010 SA3 "
cQuery += "WHERE A3_FILIAL = ' ' AND A3_XGUARAN > 0 AND D_E_L_E_T_=' ' AND A3_MSBLQL !='1' ORDER BY A3_COD "

cAlias := MpSysOpenQuery(cQuery) 

While !(calias)->(Eof())

    cObs := 'REF. A FORCA DE VENDAS MES '+StrZero(Month(dDataProc),2)+'/'+STRZERO(YEAR(dDataProc),4)+' '+STRZERO((calias)->LICENCAS,2)+' LICENCA(S)'
    dbSelectArea('SE3')
    dbSetOrder(1)
    cKey := xFilial('SE3')+'FV ADGUARANI'+cMes+cAno+(cAlias)->RCA
    //"01FV ADGUARANI0424813"
    If !dbSeek(cKey)
        RecLock('SE3',.T.)
        Replace SE3->E3_FILIAL With xFilial('SE3')
        Replace SE3->E3_VEND With (calias)->RCA
        Replace SE3->E3_NUM With (cAlias)->NUM
        Replace SE3->E3_EMISSAO With dDataProc
        Replace SE3->E3_CODCLI With "001951"
        Replace SE3->E3_LOJA With "1"
        Replace SE3->E3_BASE With (cAlias)->VALOR
        Replace SE3->E3_PORC With 100
        Replace SE3->E3_COMIS With (cAlias)->VALOR
        Replace SE3->E3_PREFIXO With "FV "
        Replace SE3->E3_TIPO With "COM"
        Replace SE3->E3_VENCTO With dDataVenc
        Replace SE3->E3_ZZHIST With cObs
        Replace SE3->E3_MOEDA With "01"
        MsUnlock('SE3')
    EndIf
    (cAlias)->(dbSkip())
Enddo
(cAlias)->(dbCloseArea())

Return()

Static Function SE3Revisa()
    
Local cQuery1 := ""
Local cAlias1 := ""
Local cQuery2 := ""
Local cAlias2 := ""

//Primeira Etapa: Ajusta percentual de pedidos de acordo com expecificações alinhadas com setor responsável:
//- Vendedor 791: Comissao Fixa: 8%
//- Vendedor 798: Comissao Fixa: 5%
//- Vendedor 156: Fixo 5% ; 4% para Comercial Ipanema
//- Vendedor 801: Fixo 5%
//- Vendedor 519 - 5% Fixo para rede tubarão
//- Vendedor 988 - 7% Fixo para Itens nacionais
//- Vendedor 727 - 6% Fixo para grupo 002331 (Nagumo) - Email Cris em 20/11/2024

If cFilAnt == "01"
    cQuery1 := "SELECT C5_FILIAL, C5_NUM, C5_VEND1, C5_CLIENT, C5_LOJACLI, C5_COMIS1, "
    cQuery1 += " (SELECT ISNULL(A1_GRPVEN,'      ') FROM SA1010 SA1 WHERE A1_FILIAL = '  ' AND A1_COD+A1_LOJA = C5_CLIENT+C5_LOJACLI AND SA1.D_E_L_E_T_= ' ')GRUPO "
    cQuery1 += " FROM SC5010  WITH (NOLOCK) WHERE C5_FILIAL = '01' AND C5_VEND1 IN('093','791','798','156','801','519','988') AND C5_EMISSAO >='20240801' AND D_E_L_E_T_ =' ' "
    cAlias1 := MpSysOpenQuery(cQuery1) 

    While !(calias1)->(Eof())
        
        Do Case

        Case Trim((cAlias1)->C5_VEND1) == "093" .And. (cAlias1)->GRUPO =="000049" //Comercial Max Fixo 5%
            dbSelectArea('SC5')
            If dbSeek((cAlias1)->C5_FILIAL+(cAlias1)->C5_NUM)
                RecLock('SC5',.F.)
                Replace SC5->C5_COMIS1 With 5
                MsUnlock('SC5')
                dbSelectArea('SD2')
                dbSetOrder(8)
                If dbSeek(SC5->C5_FILIAL+SC5->C5_NUM)
                    While !SD2->(Eof()).And. SD2->D2_FILIAL+SD2->D2_PEDIDO == SC5->C5_FILIAL+SC5->C5_NUM
                        RecLock('SD2',.F.)
                        Replace SD2->D2_COMIS1 With 5
                        MsUnlock('SD2')
                        SD2->(DbSkip())
                     EndDo
                EndIf
            EndIf

            Case Trim((cAlias1)->C5_VEND1) == "727" .And. (cAlias1)->GRUPO =="002331" //Comercial Max Fixo 6% - Grupo Nagumo
            dbSelectArea('SC5')
            If dbSeek((cAlias1)->C5_FILIAL+(cAlias1)->C5_NUM)
                RecLock('SC5',.F.)
                Replace SC5->C5_COMIS1 With 6
                MsUnlock('SC5')
                dbSelectArea('SD2')
                dbSetOrder(8)
                If dbSeek(SC5->C5_FILIAL+SC5->C5_NUM)
                    While !SD2->(Eof()).And. SD2->D2_FILIAL+SD2->D2_PEDIDO == SC5->C5_FILIAL+SC5->C5_NUM
                        RecLock('SD2',.F.)
                        Replace SD2->D2_COMIS1 With 6
                        MsUnlock('SD2')
                        SD2->(DbSkip())
                     EndDo
                EndIf
            EndIf

            Case Trim((cAlias1)->C5_VEND1) == "791" .And. (cAlias1)->C5_COMIS1 != 8 .And. (cAlias1)->C5_FILIAL =='01'
                dbSelectArea('SC5')
                dbSetOrder(1)
                If dbSeek((cAlias1)->C5_FILIAL+(cAlias1)->C5_NUM)
                    RecLock('SC5',.F.)
                    Replace SC5->C5_COMIS1 With 8
                    MsUnlock('SC5')
                    dbSelectArea('SD2')
                    dbSetOrder(8)
                    If dbSeek(SC5->C5_FILIAL+SC5->C5_NUM)
                        While !SD2->(Eof()).And. SD2->D2_FILIAL+SD2->D2_PEDIDO == SC5->C5_FILIAL+SC5->C5_NUM
                            RecLock('SD2',.F.)
                            Replace SD2->D2_COMIS1 With 8
                            MsUnlock('SD2')
                            SD2->(DbSkip())
                        EndDo
                    EndIf
                EndIf

            Case Trim((cAlias1)->C5_VEND1) == "798" .And. (cAlias1)->C5_COMIS1 != 5
                /*dbSelectArea('SC5')
                dbSetOrder(1)
                If dbSeek((cAlias1)->C5_FILIAL+(cAlias1)->C5_NUM)
                    RecLock('SC5',.F.)
                    Replace SC5->C5_COMIS1 With 5
                    MsUnlock('SC5')
                EndIf*/

            Case Trim((cAlias1)->C5_VEND1) == "156"

                If (cAlias1)->C5_CLIENT == '000194'
                    dbSelectArea('SC5')
                    If dbSeek((cAlias1)->C5_FILIAL+(cAlias1)->C5_NUM)
                        RecLock('SC5',.F.)
                        Replace SC5->C5_COMIS1 With 4
                        MsUnlock('SC5')
                    EndIf
                Else
                    dbSelectArea('SC5')
                    If dbSeek((cAlias1)->C5_FILIAL+(cAlias1)->C5_NUM)
                        RecLock('SC5',.F.)
                        Replace SC5->C5_COMIS1 With 5
                        MsUnlock('SC5')
                    EndIf
                EndIf

            Case Trim((cAlias1)->C5_VEND1) == "801" .And. (cAlias1)->C5_COMIS1 != 5
                dbSelectArea('SC5')
                If dbSeek((cAlias1)->C5_FILIAL+(cAlias1)->C5_NUM)
                    RecLock('SC5',.F.)
                    Replace SC5->C5_COMIS1 With 5
                    MsUnlock('SC5')
                EndIf

            Case Trim((cAlias1)->C5_VEND1) == "519" .And. (cAlias1)->GRUPO == "000840" //Grupo Multi-atacado
                dbSelectArea('SC5')
                If dbSeek((cAlias1)->C5_FILIAL+(cAlias1)->C5_NUM)
                    RecLock('SC5',.F.)
                    Replace SC5->C5_COMIS1 With 5
                    MsUnlock('SC5')
                EndIf

            Case Trim((cAlias1)->C5_VEND1) == "988" .And. (cAlias1)->C5_FILIAL == '01'
                dbSelectArea('SC5')
                If dbSeek((cAlias1)->C5_FILIAL+(cAlias1)->C5_NUM)
                    RecLock('SC5',.F.)
                    Replace SC5->C5_COMIS1 With 7
                    MsUnlock('SC5')
                EndIf

        EndCase

        (calias1)->(DbSkip())
    EndDo

    (cAlias1)->(dbCloseArea())
EndIf

cQuery2 := "SELECT * FROM ( "
cQuery2 += " SELECT E3_FILIAL, E3_VEND, E3_NUM, E3_PEDIDO, E3_PORC,E3_BASE, E3_COMIS,R_E_C_N_O_ RECSE3, "
cQuery2 += "(	"
cQuery2 += "	SELECT C5_COMIS1 FROM SC5010 WHERE C5_FILIAL = '"+cFilAnt+"' AND C5_NUM = E3_PEDIDO AND D_E_L_E_T_ = ' ')C5COMIS "
cQuery2 += "	FROM SE3010 WHERE E3_FILIAL = '"+cFilAnt+"' AND E3_DATA = ' ' AND D_E_L_E_T_ =' ' "
cQuery2 += "	AND E3_EMISSAO >='20240101' AND E3_TIPO = 'NF' "
cQuery2 += ") AS RESULT "
cQuery2 += "WHERE E3_VEND !='001' and E3_PORC != C5COMIS  AND E3_VEND !='001' "
cQuery2 += "AND E3_VEND IN('791','156','801','519','798','093','988' ) "
//cQuery2 += "AND E3_VEND IN('156','093' ) "
cQuery2 += "ORDER BY E3_VEND"
cAlias2 := MpSysOpenQuery(cQuery2) 

While !(cAlias2)->(Eof())
    
    dbSelectArea('SE3')
    SE3->( dbGoto((cAlias2)->RECSE3) )
    Reclock('SE3',.F.)
    Replace SE3->E3_PORC With (cAlias2)->C5COMIS
    Replace SE3->E3_COMIS With SE3->E3_BASE*((cAlias2)->C5COMIS/100)
    MsUnlock('SE3')
    
    (cAlias2)->(dbSkip())
Enddo

Return()

User Function ProcXRep()

If Empty(FunName())
    MsgRun("Preparando Ambiente","Dev" , { || RPCSetEnv( '01', '01', ,,,, {}) } ) 
EndIf

cQuery2 := "SELECT * FROM ( "
cQuery2 += " SELECT E3_FILIAL, E3_VEND, E3_NUM, E3_PEDIDO, E3_PORC,E3_BASE, E3_COMIS,R_E_C_N_O_ RECSE3, "
cQuery2 += "(	"
cQuery2 += "	SELECT C5_COMIS1 FROM SC5010 WHERE C5_FILIAL = '"+cFilAnt+"' AND C5_NUM = E3_PEDIDO AND D_E_L_E_T_ = ' ')C5COMIS "
cQuery2 += "	FROM SE3010 WHERE E3_FILIAL = '"+cFilAnt+"' AND E3_DATA = ' ' AND D_E_L_E_T_ =' ' "
cQuery2 += "	AND E3_EMISSAO >='20250201' AND E3_TIPO = 'NF' "
cQuery2 += ") AS RESULT "
cQuery2 += "WHERE E3_VEND !='001' and E3_PORC != C5COMIS  AND E3_VEND !='001' "
cQuery2 += "AND E3_VEND IN('334') "
//cQuery2 += "AND E3_VEND IN('156','093' ) "
cQuery2 += "ORDER BY E3_VEND"
cAlias2 := MpSysOpenQuery(cQuery2) 

While !(cAlias2)->(Eof())
    
    dbSelectArea('SE3')
    SE3->( dbGoto((cAlias2)->RECSE3) )
    Reclock('SE3',.F.)
    Replace SE3->E3_PORC With (cAlias2)->C5COMIS
    Replace SE3->E3_COMIS With SE3->E3_BASE*((cAlias2)->C5COMIS/100)
    MsUnlock('SE3')
    
    (cAlias2)->(dbSkip())
Enddo

Return()
