#Include "Totvs.ch"
#INCLUDE 'FWMVCDEF.CH'


User Function MbProdVw()

//Local oFont1 := TFont():New("MS Sans Serif",,016,,.T.,,,,,.F.,.F.)
Local oFont1 := TFont():New("Arial",,018,,.F.,,,,,.F.,.F.)
Private aEst := {}
Private aTabs := {}

If FunName() == "MATA410"
    dbSelectArea('SB1')
    dbSetOrder(1)
    dbSeek(xFilial('SB1')+aCols[n,GDFieldPos("C6_PRODUTO")])
Else
    dbSelectArea('SB1')
    dbSetOrder(1)
    dbSeek(xFilial('SB1')+SB1->B1_COD)
EndIf

oSize := FWDefSize():New(.T.)
oSize:AddObject("MASTER" ,100,100,.T.,.T.)
oSize:AddObject("TOP" ,020,100,.T.,.T.)
oSize:AddObject("BROWSER" ,070,100,.T.,.T.)
oSize:AddObject("BOTTON" ,010,100,.T.,.T.)
oSize:lLateral := .F.				
oSize:lProp := .T.
oSize:Process()

SetKey( VK_F10,	{ || FWMsgRun(, {|| VwImg() }, "Processando", "Abrindo Imagem do Produto..." ) } )

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Visão Produto MB "+AllTrim(SB1->B1_COD) ) PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

@ 001, 001 GROUP oGroup1 TO 050, oSize:aWindSize[4]/2 OF oDlg COLOR 0, 16777215 PIXEL
@ 002, 005 SAY oSay1 PROMPT "Produto" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
@ 010, 005 SAY oSay1 PROMPT AllTrim(SB1->B1_COD+" "+SB1->B1_DESC) SIZE 250, 020 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
@ 015, 005 SAY oSay1 PROMPT "Origem:" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
@ 025, 005 SAY oSay1 PROMPT "Linha:" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
@ 035, 005 SAY oSay1 PROMPT "Tipo de Produto:" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL


@ 051, 001 GROUP oGroup2 TO (oSize:aWindSize[3]/2)*0.4, oSize:aWindSize[4]/2  PROMPT "Estoque X Pedidos"  OF oDlg COLOR 0, 16777215 PIXEL
//@ (oSize:aWindSize[3]/2)-69, 001 GROUP oGroup3 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2  PROMPT "Resumo Tabelas"  OF oDlg COLOR 0, 16777215 PIXEL
@ (oSize:aWindSize[3]/2)*0.4, 001 GROUP oGroup3 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/4  PROMPT "Tabelas de Preço"  OF oDlg COLOR 0, 16777215 PIXEL
@ (oSize:aWindSize[3]/2)*0.4, oSize:aWindSize[4]/4 GROUP oGroup4 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2  PROMPT "Imagem Produto"  OF oDlg COLOR 0, 16777215 PIXEL
aFiles := Directory("\\192.168.1.83\GuaraniIntegrador\Imagens\"+AllTrim(SB1->B1_COD)+"*.*")


oBrwEst := FWFormBrowse():New()
//oBrowse:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrwEst:SetDataArray()
oBrwEst:SetArray( aEst )
oBrwEst:SetOwner(oGroup2)
oBrwEst:DisableDetails()
oBrwEst:DisableReport()
//oBrowse:AddButton("Filt   ro Operadores",{|| FilOper() },,,,.F.,1)  
//oBrowse:AddButton("Imprimir Orçamento",{|| U_IsRped70() },,,,.F.,1)  
//oBrowse:AddButton("Gravar Alterações",{|| GrvPed() },,,,.F.,1)  
//oBrowse:lOptionReport := .T.
//oBrowse:SetEditCell( .T.,{||.T.} ) 
//oBrowse:SetPreEditCell( {||.T.}  )
//oBrowse:AddStatusColumns( { || BrwStatus() }, { || BrwLegend() } )
oBrwEst:SetInsert(.F.)
oBrwEst:BlDblClick := {|| FWMsgRun(, {|| fBrwPeds(aEst[oBrwEst:nAt][2], aEst[oBrwEst:nAt][1] )  }, "Processando...", "Consultando Pedidos em aberto" )}

FWMsgRun(, {|| fDadosEst()  }, "Processando...", "Consultando Estoque do Produto" )

aCampos := {}   

aadd(aCampos, {'aEst[oBrwest:nat,1]', 'Filial'        , 'C', 03, 1, '@!'        , 'FILIAL'})
aadd(aCampos, {'aEst[oBrwest:nat,2]', 'Armazem'       , 'C', 10, 1, '@!'        , 'LOCAL'})
aadd(aCampos, {'aEst[oBrwest:nat,3]', 'Estoque'       , 'N', 10, 1, '@E 999,999', 'EST'})
aadd(aCampos, {'aEst[oBrwest:nat,4]', '[10]Triagem'   , 'N', 10, 1, '@E 999,999', 'ST10'})
aadd(aCampos, {'aEst[oBrwest:nat,5]', '[20]Pendencia' , 'N', 10, 1, '@E 999,999', 'ST20'})
aadd(aCampos, {'aEst[oBrwest:nat,6]', '[30]Cad.Fiscal', 'N', 12, 1, '@E 999,999', 'ST30'})
aadd(aCampos, {'aEst[oBrwest:nat,7]', '[40]Crédito'   , 'N', 12, 1, '@E 999,999', 'ST40'})
aadd(aCampos, {'aEst[oBrwest:nat,8]', '[60]Logistica' , 'N', 12, 1, '@E 999,999', 'ST60'})
aadd(aCampos, {'aEst[oBrwest:nat,9]', 'Outros Status' , 'N', 12, 1, '@E 999,999', 'OUTROS'})
aadd(aCampos, {'aEst[oBrwest:nat,10]','Total Pedidos' , 'N', 12, 1, '@E 999,999', 'TOTAL'})
aadd(aCampos, {'aEst[oBrwest:nat,11]','Saldo'         , 'N', 12, 1, '@E 999,999', 'SALDO'})

For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwEst
Next nI

oBrwEst:Activate()

//-----------------------------------------------------
aTabs := {}

FWMsgRun(, {|| fDadosPrc()  }, "Processando...", "Consultando Preços do Produto" )

oBrwTab := FWFormBrowse():New()
//oBrowse:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrwTab:SetDataArray()
oBrwTab:SetArray( aTabs )
oBrwTab:SetOwner(oGroup3)
oBrwTab:DisableDetails()
oBrwTab:DisableReport()
//oBrowse:AddButton("Filt   ro Operadores",{|| FilOper() },,,,.F.,1)  
//oBrowse:AddButton("Imprimir Orçamento",{|| U_IsRped70() },,,,.F.,1)  
//oBrowse:AddButton("Gravar Alterações",{|| GrvPed() },,,,.F.,1)  
//oBrowse:lOptionReport := .T.
//oBrowse:SetEditCell( .T.,{||.T.} ) 
//oBrowse:SetPreEditCell( {||.T.}  )
//oBrowse:AddStatusColumns( { || BrwStatus() }, { || BrwLegend() } )
oBrwTab:SetInsert(.F.)

aCampos := {}   

aadd(aCampos, {'aTabs[oBrwTab:nat,1]', 'Tabela'         , 'C', 03, 1, '@!'       , 'TABELA'})
aadd(aCampos, {'aTabs[oBrwTab:nat,2]', 'Descrição'      , 'C', 10, 1, '@!'       , 'DESCRI'})
aadd(aCampos, {'aTabs[oBrwTab:nat,3]', 'Preço'          , 'N', 10, 1, '@E 999.99', 'PRC'})
aadd(aCampos, {'aTabs[oBrwTab:nat,4]', 'Início Vigência', 'C', 10, 1, '@E'       , 'INI'})
aadd(aCampos, {'aTabs[oBrwTab:nat,5]', 'Fim Vigência'   , 'C', 10, 1, '@E'       , 'FIM'})


For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwTab
Next nI

oBrwTab:Activate()

If File("IMGPROD\"+AllTrim(SB1->B1_COD)+".jpg")
    @ (oSize:aWindSize[3]/2)*0.4, oSize:aWindSize[4]/4 BITMAP oBitmap1 SIZE 200, 200 OF oGroup4 FILENAME "IMGPROD\"+AllTrim(SB1->B1_COD)+".jpg" NOBORDER ADJUST PIXEL 
else
    @ 010, 005 SAY oSay1 PROMPT "Imagem Não disponível." SIZE 250, 020 OF oGroup4 FONT oFont1 COLORS 0, 16777215 PIXEL
EndIf

ACTIVATE MSDIALOG oDlg CENTERED

Return()

Static Functio fDadosEst()
Local cQuery := ""
Local cAlias := ""


/*cQuery := "SELECT FILIAL, ARMAZEM, ESTOQUE, STATUS10, STATUS20, STATUS30, STATUS40, STATUS60, TOTAL , (ESTOQUE - (STATUS10+STATUS20+STATUS30+STATUS40+STATUS60))SALDO FROM ( "
cQuery += "SELECT B2_FILIAL FILIAL , B2_LOCAL ARMAZEM, B2_QATU  ESTOQUE , "
cQuery += "(SELECT ISNULL(SUM(C6_QTDVEN),0) FROM SC6010 SC6, SC5010 SC5 WHERE C5_FILIAL = B2_FILIAL AND C5_NUM = C6_NUM AND C6_FILIAL = C5_FILIAL AND C5_ZSTATUS = '10' AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_= ' ' AND C6_PRODUTO = B2_COD AND C6_LOCAL = B2_LOCAL AND C5_NOTA = '         ') STATUS10, "
cQuery += "(SELECT ISNULL(SUM(C6_QTDVEN),0) FROM SC6010 SC6, SC5010 SC5 WHERE C5_FILIAL = B2_FILIAL AND C5_NUM = C6_NUM AND C6_FILIAL = C5_FILIAL AND C5_ZSTATUS = '20' AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_= ' ' AND C6_PRODUTO = B2_COD AND C6_LOCAL = B2_LOCAL AND C5_NOTA = '         ') STATUS20, "
cQuery += "(SELECT ISNULL(SUM(C6_QTDVEN),0) FROM SC6010 SC6, SC5010 SC5 WHERE C5_FILIAL = B2_FILIAL AND C5_NUM = C6_NUM AND C6_FILIAL = C5_FILIAL AND C5_ZSTATUS = '30' AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_= ' ' AND C6_PRODUTO = B2_COD AND C6_LOCAL = B2_LOCAL AND C5_NOTA = '         ') STATUS30, "
cQuery += "(SELECT ISNULL(SUM(C6_QTDVEN),0) FROM SC6010 SC6, SC5010 SC5 WHERE C5_FILIAL = B2_FILIAL AND C5_NUM = C6_NUM AND C6_FILIAL = C5_FILIAL AND C5_ZSTATUS = '40' AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_= ' ' AND C6_PRODUTO = B2_COD AND C6_LOCAL = B2_LOCAL AND C5_NOTA = '         ') STATUS40, "
cQuery += "(SELECT ISNULL(SUM(C6_QTDVEN),0) FROM SC6010 SC6, SC5010 SC5 WHERE C5_FILIAL = B2_FILIAL AND C5_NUM = C6_NUM AND C6_FILIAL = C5_FILIAL AND C5_ZSTATUS = '60' AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_= ' ' AND C6_PRODUTO = B2_COD AND C6_LOCAL = B2_LOCAL AND C5_NOTA = '         ') STATUS60, "
cQuery += "(SELECT ISNULL(SUM(C6_QTDVEN),0) FROM SC6010 SC6, SC5010 SC5 WHERE C5_FILIAL = B2_FILIAL AND C5_NUM = C6_NUM AND C6_FILIAL = C5_FILIAL AND C5_ZSTATUS in('10','20','30','40','60') AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_= ' ' AND C6_PRODUTO = B2_COD AND C6_LOCAL = B2_LOCAL AND C5_NOTA = '         ') TOTAL "
cQuery += "FROM SB2010 WHERE B2_FILIAL IN('01','02') AND B2_LOCAL in('10','11','30') "*/

cQuery += "SELECT FILIAL, ARMAZEM, ESTOQUE, STATUS10, STATUS20, STATUS30, STATUS40, STATUS60, OUTROS,( STATUS10+STATUS20+STATUS30+STATUS40+STATUS60+OUTROS ) TOTAL , (ESTOQUE - (STATUS10+STATUS20+STATUS30+STATUS40+STATUS60+OUTROS))SALDO FROM ( "
cQuery += "SELECT B2_FILIAL FILIAL , B2_LOCAL ARMAZEM, B2_QATU  ESTOQUE , "
cQuery += "(SELECT ISNULL(SUM(C6_QTDVEN),0) FROM SC6010 SC6, SC5010 SC5 WHERE C5_FILIAL = B2_FILIAL AND C5_NUM = C6_NUM AND C6_FILIAL = C5_FILIAL AND C5_ZSTATUS = '10' AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_= ' ' AND C6_PRODUTO = B2_COD AND C6_LOCAL = B2_LOCAL AND C5_ZZTPOPE <> '13' AND C6_BLQ = '' AND C6_QTDVEN > C6_QTDENT) STATUS10, "
cQuery += "(SELECT ISNULL(SUM(C6_QTDVEN),0) FROM SC6010 SC6, SC5010 SC5 WHERE C5_FILIAL = B2_FILIAL AND C5_NUM = C6_NUM AND C6_FILIAL = C5_FILIAL AND C5_ZSTATUS = '20' AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_= ' ' AND C6_PRODUTO = B2_COD AND C6_LOCAL = B2_LOCAL AND C5_ZZTPOPE <> '13' AND C6_BLQ = '' AND C6_QTDVEN > C6_QTDENT) STATUS20, "
cQuery += "(SELECT ISNULL(SUM(C6_QTDVEN),0) FROM SC6010 SC6, SC5010 SC5 WHERE C5_FILIAL = B2_FILIAL AND C5_NUM = C6_NUM AND C6_FILIAL = C5_FILIAL AND C5_ZSTATUS = '30' AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_= ' ' AND C6_PRODUTO = B2_COD AND C6_LOCAL = B2_LOCAL AND C5_ZZTPOPE <> '13' AND C6_BLQ = '' AND C6_QTDVEN > C6_QTDENT) STATUS30, "
cQuery += "(SELECT ISNULL(SUM(C6_QTDVEN),0) FROM SC6010 SC6, SC5010 SC5 WHERE C5_FILIAL = B2_FILIAL AND C5_NUM = C6_NUM AND C6_FILIAL = C5_FILIAL AND C5_ZSTATUS = '40' AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_= ' ' AND C6_PRODUTO = B2_COD AND C6_LOCAL = B2_LOCAL AND C5_ZZTPOPE <> '13' AND C6_BLQ = '' AND C6_QTDVEN > C6_QTDENT) STATUS40, "
cQuery += "(SELECT ISNULL(SUM(C6_QTDVEN),0) FROM SC6010 SC6, SC5010 SC5 WHERE C5_FILIAL = B2_FILIAL AND C5_NUM = C6_NUM AND C6_FILIAL = C5_FILIAL AND C5_ZSTATUS = '60' AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_= ' ' AND C6_PRODUTO = B2_COD AND C6_LOCAL = B2_LOCAL AND C5_ZZTPOPE <> '13' AND C6_BLQ = '' AND C6_QTDVEN > C6_QTDENT) STATUS60, "
cQuery += "(SELECT ISNULL(SUM(C6_QTDVEN),0) FROM SC6010 SC6, SC5010 SC5 WHERE C5_FILIAL = B2_FILIAL AND C5_NUM = C6_NUM AND C6_FILIAL = C5_FILIAL AND C5_ZSTATUS NOT IN('10','20','30','40','50','60') AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_= ' ' AND C6_PRODUTO = B2_COD AND C6_LOCAL = B2_LOCAL AND C5_ZZTPOPE <> '13' AND C6_BLQ = '' AND C6_QTDVEN > C6_QTDENT) OUTROS "
cQuery += "FROM SB2010 WHERE B2_FILIAL IN('01','02') AND B2_LOCAL in('10','11','30') "
cQuery += "AND B2_COD = '"+SB1->B1_COD+"' AND D_E_L_E_T_ = ' ' "
cQuery += ") "
cQuery += "AS RESULT "
cQuery += "ORDER BY FILIAL, ARMAZEM"
cAlias := MpSysOpenQuery(cQuery)

While !(cAlias)->(Eof())
    aAdd(aEst,{(cAlias)->FILIAL, (cAlias)->ARMAZEM, (cAlias)->ESTOQUE, (cAlias)->STATUS10, (cAlias)->STATUS20, (cAlias)->STATUS30, (cAlias)->STATUS40, (cAlias)->STATUS60, (cAlias)->OUTROS, (cAlias)->TOTAL, (cAlias)->SALDO } )
    (cAlias)->(dbSkip())
EndDo
(cAlias)->(dbCloseArea())

Return()

Static Functio fDadosPrc()

Local cQuery := ""
Local cAlias := ""

cQuery := "SELECT DA0_CODTAB TABELA, DA0_DESCRI DESCRICAO, DA0_DATATE INICIO, DA0_DATATE FIM, DA1_PRCVEN PRECO "
cQuery += "FROM DA0010 A, DA1010 B "
cQuery += "WHERE DA0_FILIAL = '  ' "
cQuery += "AND A.DA0_DATDE <= REPLACE(CONVERT(char(10), GETDATE(), 102), '.', '') "
cQuery += "AND (A.DA0_DATATE  = '' OR A.DA0_DATATE >= REPLACE(CONVERT(char(10), GETDATE(), 102), '.', '')) "
cQuery += "AND A.DA0_CODTAB = B.DA1_CODTAB AND DA1_FILIAL = DA0_FILIAL "
cQuery += "AND B.DA1_CODPRO = '"+SB1->B1_COD+"' "
cQuery += "AND A.D_E_L_E_T_ = ' ' "
cQuery += "AND B.D_E_L_E_T_ = ' ' "
cAlias := MpSysOpenQuery(cQuery)

While !(cAlias)->(Eof())
    aAdd(aTabs,{(cAlias)->TABELA, (cAlias)->DESCRICAO, (cAlias)->PRECO, dtoc(stod((cAlias)->INICIO)), dtoc(stod((cAlias)->FIM)) } )
    (cAlias)->(dbSkip())
EndDo
(cAlias)->(dbCloseArea())

Return()

Static Function fBrwPeds(cArm, cFilPv)

Static oDlgPv

Local cQuery := ""
Local cAlias := ""
Local aPeds := {}
//cQuery += "AND C5_ZSTATUS IN('10','20','30','40','60') AND C5_NOTA = '         ' "

cQuery := "SELECT C5_NUM PEDIDO, C5_CLIENT+C5_LOJACLI+ ' '+ A1_NOME CLIENTE, RTRIM(C5_VEND1)+' '+A3_NOME RC, C6_QTDVEN QTD, C5_ZSTATUS STATUS " 
cQuery += "FROM SC5010 SC5, SC6010 SC6, SA1010 SA1, SA3010 SA3 "
cQuery += "WHERE C6_FILIAL = '"+cFilPv+"' AND C5_FILIAL = C6_FILIAL AND A1_FILIAL = '  ' "
cQuery += "AND A3_FILIAL = '  ' AND A3_COD = C5_VEND1 AND A1_LOJA = C5_LOJACLI AND A1_COD = C5_CLIENT "
cQuery += "AND C6_NUM = C5_NUM  AND C6_BLQ = '' AND C6_QTDVEN > C6_QTDENT "
cQuery += "AND C6_PRODUTO = '"+SB1->B1_COD+"' AND C6_LOCAL = '"+cArm+"' "
cQuery += "AND C6_BLQ = '' AND C6_QTDVEN > C6_QTDENT "
cQuery += "AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_  =' ' AND SA3.D_E_L_E_T_ = ' ' "
cQuery += "ORDER BY C5_ZSTATUS, C5_EMISSAO" 
cAlias := MpSysOpenQuery(cQuery)

While !(cAlias)->(Eof())
    aAdd(aPeds,{(cAlias)->PEDIDO, (cAlias)->CLIENTE, (cAlias)->RC, (cAlias)->QTD, (cAlias)->STATUS+' '+Tabela("Z0", (cAlias)->STATUS )  } )
    (cAlias)->(dbSkip())
EndDo
(cAlias)->(dbCloseArea())

DEFINE MSDIALOG oDlgPv TITLE OemTOAnsi("Analise de Pedidos com item "+AllTrim(SB1->B1_COD) +' '+ AllTrim(SB1->B1_DESC)+" Armazem "+cArm ) PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4]

oBrwPed := FWFormBrowse():New()
//oBrowse:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrwPed:SetDataArray()
oBrwPed:SetArray( aPeds )
oBrwPed:SetOwner(oDlgPv)
oBrwPed:DisableDetails()
//oBrwPed:DisableReport()
oBrwTab:SetInsert(.F.)

aCampos := {}   

aadd(aCampos, {'aPeds[oBrwPed:nat,1]', 'Pedido'       , 'C', 10 , 1, '@!'        , 'TABELA'})
aadd(aCampos, {'aPeds[oBrwPed:nat,4]', 'Qtd Pedido'   , 'C', 10 , 1, '@E 999,999', 'INI'})
aadd(aCampos, {'aPeds[oBrwPed:nat,2]', 'Cliente'      , 'C', 100, 1, '@!'        , 'DESCRI'})
aadd(aCampos, {'aPeds[oBrwPed:nat,5]', 'Status Pedido', 'C', 50 , 1, '@E'        , 'FIM'})
aadd(aCampos, {'aPeds[oBrwPed:nat,3]', 'Vendedor'     , 'N', 100, 1, '@E '       , 'PRC'})

For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwPed
Next nI

oBrwPed:Activate()

ACTIVATE MSDIALOG oDlgPv CENTERED

Return()


Static Function VwImg()                        
Local oBitmap1
Static oDlgImg

  DEFINE MSDIALOG oDlgImg TITLE "Imagem "+AllTrim(SB1->B1_COD) FROM 000, 000  TO 700, 700 COLORS 0, 16777215 PIXEL

    @ 000, 000 BITMAP oBitmap1 SIZE 349, 349 OF oDlgImg FILENAME "C:\Users\wbsln\OneDrive\Imagens\__custom_showroom_1677347531.jpg" NOBORDER ADJUST PIXEL

  ACTIVATE MSDIALOG oDlgImg CENTERED

Return()
