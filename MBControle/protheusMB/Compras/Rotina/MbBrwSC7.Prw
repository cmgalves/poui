#Include "Totvs.ch"
#INCLUDE 'FWMVCDEF.CH'
User Function MbBrwSC7()

oSize := FWDefSize():New(.T.)
oSize:AddObject("MASTER" ,100,100,.T.,.T.)
oSize:AddObject("TOP" ,100,010,.T.,.T.)
oSize:AddObject("BROWSER" ,100,040,.T.,.T.)
oSize:AddObject("BOTTON" ,100,050,.T.,.T.)
oSize:lLateral := .F.				
oSize:lProp := .T.
oSize:Process()

nAltura := oSize:aWindSize[3]/2

Private oBrwSC71
Private oBrwSC72
Private aBrwSC71
Private aBrwSC72
Private aFornec :={'Todos' }
Private aSolic  :={'Todos' }
Private aAprov  :={'Todos' }
nCmbForn        := 1
nCmbSolic       := 1
nCmbAprov       := 1
Private aStatus := FWGetSX5('ZD')

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Gestão de Pedidos de Compras MB") PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

oPan1 := tPanel():New(001, 001, "Filtros", oDlg, , , , RGB(000,000,000), RGB(254,254,254),  oSize:aWindSize[4]/2, 30 )

oPan2 := tPanel():New(31, 001, "Pedidos", oDlg, , , , RGB(100,000,000), RGB(054,054,054),  oSize:aWindSize[4]/2, nAltura*0.5 )

oPan3 := tPanel():New(1+((oSize:aWindSize[3]/2)*0.6), 001, "Itens do Pedido", oDlg, , , , RGB(100,100,100), RGB(054,054,054),  oSize:aWindSize[4]/2, (nAltura*0.5)-30 )

aComboSit := {'Todos','Em Aberto','Finalizados'}
nCombosit := 1

aComboSta := {'Todos'}
nCombosta := 1

aEval(aStatus,{|x| aAdd(aComboSta, x[3] + ' ' + Capital( x[4]) ) } )

dEntDe := Date()-90
dentAte := Date()+90

aSc72 := {{'','','',0,0,0,Stod('')}}

oBrwIC7 := FWFormBrowse():New()
oBrwIC7:SetDataArray()
oBrwIC7:SetArray( aSC72 )
oBrwIC7:SetOwner(oPan3)
oBrwIC7:DisableDetails()
oBrwIC7:DisableReport()
oBrwIC7:SetInsert(.F.)

aCampos := {}   
aadd(aCampos, {'aSC72[oBrwIC7:nat,1]', 'Pedido'        , 'C', 05, 1, '@!'           , 'PEDIDO'})
aadd(aCampos, {'aSC72[oBrwIC7:nat,2]', 'Código'        , 'C', 20, 1, '@!'           , 'FORNECEDOR'})
aadd(aCampos, {'aSC72[oBrwIC7:nat,3]', 'Descrição'     , 'C', 20, 1, '@!'           , 'Status'})
aadd(aCampos, {'aSC72[oBrwIC7:nat,4]', 'Quant.Ped'     , 'N', 05, 1, '@E 999,999.99', 'Data'})
aadd(aCampos, {'aSC72[oBrwIC7:nat,5]', 'Quant.Entregue', 'N', 05, 1, '@E 999,999.99', 'Data'})
aadd(aCampos, {'aSC72[oBrwIC7:nat,6]', 'Saldo'         , 'N', 05, 1, '@E 999,999.99', 'Data'})
aadd(aCampos, {'aSC72[oBrwIC7:nat,7]', 'Entrega'       , 'D', 05, 1, ''             , 'ENTREGA'})

For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwIC7
Next nI

FWMsgRun(, {|| oBrwIC7:Activate(oPan3)  }, "Processando...", "Iniciando Históricos" )

//----------- browser inicial - Pedidos

aSc71 := fQrySC71()

oBrwSC71 := FWFormBrowse():New()
//oBrowse:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrwSC71:SetDataArray()
oBrwSC71:SetArray( aSC71 )
oBrwSC71:SetOwner(oPan2)
oBrwSC71:DisableDetails()
//oBrwSC71:DisableReport()
//oBrowse:AddButton("Filt   ro Operadores",{|| FilOper() },,,,.F.,1)  
//oBrowse:AddButton("Imprimir Orçamento",{|| U_IsRped70() },,,,.F.,1)  
//oBrowse:AddButton("Gravar Alterações",{|| GrvPed() },,,,.F.,1)  
//oBrowse:SetEditCell( .T.,{||.T.} ) 
//oBrowse:SetPreEditCell( {||.T.}  )
oBrwSC71:AddStatusColumns( { || BrwSc7St() }, { || BrwLegSC7() } )
oBrwSC71:SetInsert(.F.)
//oBrwEst:BlDblClick := {|| FWMsgRun(, {|| fBrwPeds(aEst[oBrwEst:nAt][2])  }, "Processando...", "Consultando Pedidos em aberto" )}

aCampos := {}   

aadd(aCampos, {'aSC71[oBrwSC71:nat,1]', 'Filial'          , 'C', 05 , 1, '@!', 'FILIAL'})
aadd(aCampos, {'aSC71[oBrwSC71:nat,2]', 'Pedido'          , 'C', 05 , 1, '@!', 'PEDIDO'})
aadd(aCampos, {'aSC71[oBrwSC71:nat,3]', 'Fornecedor'  , 'C', 20 , 1, '@!', 'FORNECEDOR'})
aadd(aCampos, {'aSC71[oBrwSC71:nat,4]', 'Status', 'C', 20 , 1, '@!', 'Status'})
aadd(aCampos, {'aSC71[oBrwSC71:nat,5]', 'Emissão'          , 'D', 05, 1, '', 'Data'})
aadd(aCampos, {'aSC71[oBrwSC71:nat,6]', 'Entrega'       , 'D', 05, 1, '', 'ENTREGA'})
aadd(aCampos, {'aSC71[oBrwSC71:nat,7]', 'Itens', 'N', 05 , 1, '@E 999', 'Status'})
aadd(aCampos, {'aSC71[oBrwSC71:nat,8]', 'Valor', 'N', 05 , 1, '@E 999,999,999.99', 'VALOR'})
aadd(aCampos, {'aSC71[oBrwSC71:nat,9]', 'Solicitação', 'C', 05 , 1, '@!', 'SOLICITACAO'})
aadd(aCampos, {'aSC71[oBrwSC71:nat,10]', 'Emissão Solicitação', 'D', 05 , 1, '', 'Status'})
aadd(aCampos, {'aSC71[oBrwSC71:nat,11]', 'Solicitante', 'C', 10 , 1, '@!', 'Solicitante'})
aadd(aCampos, {'aSC71[oBrwSC71:nat,12]', 'Dt. Aprovação', 'D', 05 , 1, '', 'DTAPROVA'})
aadd(aCampos, {'aSC71[oBrwSC71:nat,13]', 'Aprovador', 'C', 10 , 1, '@!', 'DTAPROVA'})
aadd(aCampos, {'aSC71[oBrwSC71:nat,14]', 'Obs. Solicitação', 'C', 50 , 1, '@!', 'DTAPROVA'})

For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwSC71
Next nI

oBrwSC71:bChange   := {|| BrwDet() }
oBrwSC71:bGotFocus := {|| BrwDet() }

FWMsgRun(, {|| oBrwSC71:Activate(oPan2)  }, "Processando...", "Iniciando Históricos" )

@ 002, 025 SAY oSaySit PROMPT "Situação" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 025 MSCOMBOBOX oComboSit VAR nCombosit ITEMS aComboSit SIZE 50, 012 OF oDlg COLORS 0, 16777215 PIXEL

@ 002, 077 SAY oSaySit PROMPT "Status" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 077 MSCOMBOBOX oComboSta VAR nComboSta ITEMS aComboSta SIZE 50, 012 OF oDlg COLORS 0, 16777215 PIXEL

@ 002, 127 SAY oSaySit PROMPT "Fornecedor" SIZE 100, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 127 MSCOMBOBOX oComboForn VAR nCmbForn ITEMS aFornec SIZE 150, 012 OF oDlg VALID VldFiltro() COLORS 0, 16777215 PIXEL

@ 002, 277 SAY oSaySit PROMPT "Solicitante" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 277 MSCOMBOBOX oComboSol VAR nCmbSolic ITEMS aSolic SIZE 100, 012 OF oDlg COLORS 0, 16777215 PIXEL

@ 002, 377 SAY oSaySit PROMPT "Aprovador" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 377 MSCOMBOBOX oComboApr VAR nCmbAprov ITEMS aAprov SIZE 100, 012 OF oDlg COLORS 0, 16777215 PIXEL

@ 002, 477 SAY oSaySit PROMPT "Entrega ate:" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 477 MSGET oGetEntDe VAR dEntDe SIZE 050, 010 OF oDlg VALID VldFiltro() COLORS 0, 16777215 PIXEL

@ 002, 527 SAY oSaySit PROMPT "Entrega ate:" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 527 MSGET oGetEntAte VAR dEntAte SIZE 050, 010 OF oDlg VALID VldFiltro() COLORS 0, 16777215 PIXEL

ACTIVATE MSDIALOG oDlg CENTERED

Return()

Static Function fQrySC71(lFiltra)
 
Local cQuery := ""
Local cAlias := ""
Local aRet := {}

Default lFiltra := .F.

cQuery += "SELECT CASE WHEN C7_FILIAL='01' THEN 'MATRIZ' ELSE 'MB-IMPORTADOS' END C7_FILIAL, C7_NUM, "
cQuery += " CASE WHEN C7_ENCER+C7_RESIDUO = '' THEN 'ABERTO' WHEN C7_ENCER !=' ' THEN 'ENCERRADO' WHEN C7_RESIDUO != ' ' THEN 'RESIDUO'END SITUA,"
cQuery += "(SELECT A2_COD+A2_LOJA+' '+A2_NOME FROM SA2010 WHERE A2_FILIAL = '  ' AND A2_COD = C7_FORNECE AND A2_LOJA = C7_LOJA AND D_E_L_E_T_ =' ') FORNECEDOR,  "
cQuery += "(SELECT A2_PAIS FROM SA2010 WHERE A2_FILIAL = '  ' AND A2_COD = C7_FORNECE AND A2_LOJA = C7_LOJA AND D_E_L_E_T_ =' ') PAIS, "
cQuery += "C7_USER, C7_APROV, C7_EMISSAO, C7_ZSTATUS+(SELECT RTRIM(X5_CHAVE)+' '+X5_DESCRI FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND X5_TABELA ='ZD' AND X5_CHAVE  =C7_ZSTATUS AND SX5.D_E_L_E_T_ =' ' ) STATUS, "
cQuery += "CASE WHEN SC7.C7_NUMSC='      ' THEN 'SEM SOLICITACAO' ELSE SC7.C7_NUMSC END SC, "
cQuery += "ISNULL((SELECT MAX(C1_EMISSAO) FROM SC1010 SC1 WHERE C1_FILIAL = C7_FILIAL AND C1_NUM = C7_NUMSC AND SC1.D_E_L_E_T_ =' ' ),' ') EMISSAOSC, "
cQuery += "ISNULL((SELECT MAX(UPPER(C1_SOLICIT)) FROM SC1010 SC1 WHERE C1_FILIAL = C7_FILIAL AND C1_NUM = C7_NUMSC AND SC1.D_E_L_E_T_ =' ' ),' ') SOLICITANTE, "
cQuery += "ISNULL((SELECT MAX(UPPER(C1_NOMAPRO)) FROM SC1010 SC1 WHERE C1_FILIAL = C7_FILIAL AND C1_NUM = C7_NUMSC AND SC1.D_E_L_E_T_ =' '  ),' ') APROVADOR, "
cQuery += "ISNULL((SELECT MAX(C1_XDTAPRO) FROM SC1010 SC1 WHERE C1_FILIAL = C7_FILIAL AND C1_NUM = C7_NUMSC AND SC1.D_E_L_E_T_ =' '  ),' ') DTAPROVA, "
cQuery += "ISNULL((SELECT MAX(UPPER(C1_OBS)) FROM SC1010 SC1 WHERE C1_FILIAL = C7_FILIAL AND C1_NUM = C7_NUMSC AND SC1.D_E_L_E_T_ =' '  ),' ') OBSSC, "
cQuery += "MIN(C7_DATPRF) C7_DATPRF, "
cQuery += "COUNT(C7_NUM) ITENS, "
cQuery += "SUM(C7_TOTAL) VALOR "
cQuery += "FROM SC7010 SC7 "
cQuery += "WHERE C7_FILIAL = '01' AND C7_EMISSAO >='20250101' "
cQuery += "AND SC7.C7_ENCER = ' ' AND SC7.C7_RESIDUO = ' ' AND SC7.C7_QUANT > SC7.C7_QUJE "
cQuery += "AND SC7.D_E_L_E_T_ =' '  "
If lFiltra
    cQuery += " AND C7_DATPRF >='"+Dtos(dEntDe)+"' AND C7_DATPRF <='"+dtos(dEntAte)+"' "
EndIf
cQuery += "GROUP BY C7_FILIAL, C7_NUM, C7_ENCER,C7_RESIDUO, C7_FORNECE, C7_LOJA, C7_EMISSAO, C7_USER, C7_APROV, C7_EMISSAO, C7_ZSTATUS,C7_NUMSC "
cQuery += "order by C7_NUM"

cAlias := MpSysOpenQuery(cQuery)

While !(calias)->(Eof())

    nPosForn := aScan(aFornec,{|x| AllTrim(x)==AllTrim((cAlias)->FORNECEDOR)})
    If nPosForn == 0
        aAdd(aFornec,Trim((calias)->FORNECEDOR))
    EndIf

    nPosSolic := aScan(aSolic,{|x| AllTrim(x)==AllTrim((cAlias)->SOLICITANTE)})
    If nPosSolic == 0
        aAdd(aSolic,Trim((calias)->SOLICITANTE))
    EndIf

    nPosAprov := aScan(aAprov,{|x| AllTrim(x)==AllTrim((cAlias)->APROVADOR)})
    If nPosAprov == 0
        aAdd(aAprov,Trim((calias)->APROVADOR))
    EndIf

    aAdd(aRet,{(cAlias)->C7_FILIAL,;
            (cAlias)->C7_NUM,;
            (calias)->FORNECEDOR,;
            (calias)->STATUS,;
            Stod((calias)->C7_EMISSAO),;
            Stod((calias)->C7_DATPRF),;
            (cAlias)->ITENS,;
            (cAlias)->VALOR,;
            (cAlias)->SC,;
            stod((calias)->EMISSAOSC),;
            (calias)->SOLICITANTE,;
            stod((calias)->DTAPROVA),;
            (cAlias)->Aprovador,;
            (calias)->OBSSC,;
            (cAlias)->PAIS,;
            trim((cAlias)->SITUA) })
    (cAlias)->(dbSkip())
    
EndDo

//aSort(aFornec)
aSort(aFornec,,,{ |x,y| SubStr(x,10)< SubStr(y,10) } )
aSort(aAprov)
aSort(aSolic)

(cAlias)->(dbClosearea())

Return(aRet)

Static Function fQrySC72()

Local cQuery := ""
Local cAlias := ""
Local aRet := {{'','','','','','','','','',''}}
Local cFilSC7 := aBrwSC71[oBrwSC71:nAt,1]
Local cPedSC7 := aBrwSC71[oBrwSC71:nAt,2]


cQuery += "Select C7_NUM, C7_PRODUTO, C7_DESCRI, C7_QUANT, C7_QUJE, (C7_QUANT-C7_QUJE) SALDO, C7_PRECO, C7_DATPRF, C7_TOTAL, C7_TXMOEDA,C7_OBS  FROM SC7010 WHERE C7_FILIAL = '"+cFilSC7+"' AND C7_NUM = '"+cPedSC7+"' AND D_E_L_E_T_ = ' '"
cAlias := MpSysOpenQuery(cQuery)
While !(calias)->(Eof())
    aRet := {}
    aAdd(aRet,{(cAlias)->C7_NUM,;
            (cAlias)->C7_PRODUTO,;
            (calias)->C7_DESCRI,;
            stod((calias)->C7_DATPRF),;
            (calias)->C7_QUANT,;
            (calias)->C7_QUJE,;
            (cAlias)->SALDO,;
            (calias)->C7_PRECO,;
            (cAlias)->C7_TOTAL,;
            (cAlias)->C7_TXMOEDA,;
            (cAlias)->C7_OBS;
    })
    (cAlias)->(dbSkip())
EndDo
(cAlias)->(dbClosearea())

Return(aRet)


Static Function BrwDet()

Local cQuery := ""
Local cAlias := ""

aSC72 := {{'','','',0,0,0,Stod('')}}

_cFilSC7 := If( Trim(aSC71[oBrwSC71:nat,1])=="MATRIZ", "01", "02" )

cquery := "SELECT C7_NUM, C7_PRODUTO, C7_DESCRI, C7_QUANT,C7_QUJE, (C7_QUANT-C7_QUJE)SALDO,  C7_PRECO, C7_EMISSAO, C7_DATPRF  FROM SC7010 WHERE C7_FILIAL = '"+_cFilSC7+"' AND C7_NUM = '"+aSC71[oBrwSC71:nat,2]+"' AND D_E_L_E_T_ = ' ' "

cAlias := MpSysOpenQuery(cQuery)
If !(cAlias)->(Eof())
    aSC72 := {}
    While !(calias)->(Eof())
        aadd(aSC72, {(cAlias)->C7_NUM,(calias)->C7_PRODUTO, (calias)->C7_DESCRI,(cAlias)->C7_QUANT,(cAlias)->C7_QUJE,(cAlias)->SALDO,Stod((cAlias)->C7_DATPRF)})
        (calias)->(dbSkip())
    EndDo
EndIf

(cAlias)->(DBCloseArea())

//oBrwIC7:SetDataArray()
oBrwIC7:SetArray( aSC72 )
oBrwIC7:Refresh()

Return(aSC72)

Static Function BrwSC7St()
Return Iif(aSc71[oBrwSC71:nAt][16]=="ABERTO","BR_VERDE","BR_VERMELHO")

Static Function BrwLegSC7()
Local oLegend := FWLegend():New()

oLegend:Add("Pedido aberto","BR_VERDE" , "VERDE" ) 
 oLegend:Add("Pedido Encerrado/Residuo","BR_VERMELHO", "VERMELHO" ) 
 oLegend:Activate()
 oLegend:View()
 oLegend:DeActivate()
Return()

Static Function VldFiltro()

Local lRet := .t.

If dEntDe> dEntAte
    MsgInfo('Informar data de inicio inferior ou igual a data final')
    Return(.F.)
EndIf

aSC71 := fQrySC71(.t.)

oBrwSC71:SetDataArray()
oBrwSC71:SetArray( aSC71 )
oBrwSC71:Refresh()

Return(lRet)
