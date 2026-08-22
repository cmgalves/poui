#Include "totvs.ch"
#INCLUDE 'FWMVCDEF.CH'
#INCLUDE "FWBROWSE.CH"

User Function TesteTela()

oSize := FWDefSize():New(.T.)
oSize:AddObject("MASTER" ,100,100,.T.,.T.)
oSize:AddObject("TOP" ,020,100,.T.,.T.)
oSize:AddObject("BROWSER" ,070,100,.T.,.T.)
oSize:AddObject("BOTTON" ,010,100,.T.,.T.)
oSize:lLateral := .F.				
oSize:lProp := .T.
oSize:Process()

Private nComboRc := 1
Private aVendedor := {'000   Todos Vendedores'}
Private aComboSup := {'000   Todos Supervisores'}

Private nComboano := 1
Private nComboMes := 1
Private nComboPos := 2
Private nComboSit := 2
Private nComboTip := 1
Private nComboCob := 1
Private nComboSup := 1
Private nTotal := 0
Private cGetBusca := Space(100)

Private aComboMes := {'Todos', 'Janeiro'     , 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho', 'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'}
Private aComboPos := {'Todos', 'Vencidos'     , 'A Vencer'}
Private aComboSit := {'Todos', 'Abertos','Baixados'}
Private aComboTip := {'Todos', 'BOL','NCC','NF ','RA '}
Private aComboCob := {'000000-Todos' }

Private oSayAno
Private oSayMes
Private oSayPos
Private oSaySit
Private oSayTipo
Private oSayTotal
Private oGetBusca

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Gestão de Cobranças MB") PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

/*
@ 001, 001 GROUP oGroup1 TO 025, oSize:aWindSize[4]/2 Prompt "Filtros" OF oDlg COLOR 0, 16777215 PIXEL
@ 026, 001 GROUP oGroup2 TO (oSize:aWindSize[3]/2)*0.8, oSize:aWindSize[4]/2  PROMPT "Títulos para cobrança"  OF oDlg COLOR 0, 16777215 PIXEL
@ 1+((oSize:aWindSize[3]/2)*0.8), 001 GROUP oGroup3 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2  PROMPT "Histórico de cobrança"  OF oDlg COLOR 0, 16777215 PIXEL
*/

//@ 20,550 Button oBtn RESOURCE "S4WB008N" 	SIZE 25,25 ACTION Calculadora()
//@ 002, 005 SAY oSay1 PROMPT "Operador:" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 010, 005 SAY oSay1 PROMPT FwGetUserName(RetCodUsr()) SIZE 250, 020 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 015, 005 SAY oSay1 PROMPT "Origem:" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 025, 005 SAY oSay1 PROMPT "Linha:" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 035, 005 SAY oSay1 PROMPT "Tipo de Produto:" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 026, 001 MSPANEL oPanel2 PROMPT "Dados" SIZE (oSize:aWindSize[3]/2)*0.8, oSize:aWindSize[4]/2 OF oDlg COLORS 0, 16777215 RAISED


//@ 1+((oSize:aWindSize[3]/2)*0.8), 001 MSPANEL oPanel3 PROMPT "Resumo" SIZE (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2 OF oDlg COLORS 0, 16777215 RAISED

oPan1 := tPanel():New(001, 001, "Inicio", oDlg, , , , RGB(000,000,000), RGB(254,254,254),  oSize:aWindSize[4]/2, 26, .F., .T. )
oPan2 := tPanel():New(027, 001, "Titulos", oDlg, , , , RGB(000,000,000), RGB(254,254,254),  oSize:aWindSize[4]/2, (oSize:aWindSize[3]/2)*0.7, .F., .T. )
oPan3 := tPanel():New(2+((oSize:aWindSize[3]/2)*0.7), 001, "Detalhes", oDlg, , , , RGB(000,000,000), RGB(254,254,254),  oSize:aWindSize[4]/2, (oSize:aWindSize[3]/2) ,.T.,.F.)

@ 002, 155 SAY oSayAno PROMPT "Ano" SIZE 050, 013 OF oPan1 COLORS 0, 16777215 PIXEL
@ 010, 155 MSCOMBOBOX oComboAno VAR nComboAno ITEMS {'Todos','2024','2023','2022','2021','2020'} SIZE 50, 012 OF oPan1 COLORS 0, 16777215 PIXEL
@ 002, 205 SAY oSayMes PROMPT "Mês" SIZE 050, 013 OF oPan1 COLORS 0, 16777215 PIXEL
@ 010, 205 MSCOMBOBOX oComboMes VAR nComboMes ITEMS aComboMes SIZE 50, 012 OF oPan1 COLORS 0, 16777215 PIXEL
@ 002, 255 SAY oSayPos PROMPT "Posição" SIZE 050, 013 OF oPan1 COLORS 0, 16777215 PIXEL
@ 010, 255 MSCOMBOBOX oComboPos VAR nComboPos ITEMS aComboPos SIZE 50, 012 OF oPan1 COLORS 0, 16777215 PIXEL
@ 002, 305 SAY oSaySit PROMPT "Situação" SIZE 050, 013 OF oPan1 COLORS 0, 16777215 PIXEL
@ 010, 305 MSCOMBOBOX oComboSit VAR nCombosit ITEMS aComboSit SIZE 50, 012 OF oPan1 COLORS 0, 16777215 PIXEL
@ 002, 355 SAY oSayTipo PROMPT "Tipo" SIZE 050, 013 OF oPan1 COLORS 0, 16777215 PIXEL
@ 010, 355 MSCOMBOBOX oComboTip VAR nComboTip ITEMS aComboTip SIZE 50, 012 OF oPan1 COLORS 0, 16777215 PIXEL

//@ 002, 585 SAY oSayTotal PROMPT "Total: R$"+Transform(ntotal,'@E 99,999,999.99') +"   "+ Transform(Len(aTitulos),'@E 99,999')+" Títulos" SIZE 150, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 585 MSGET oGetBusca VAR cGetBusca SIZE 070, 010 OF oPan1 VALID xBusca() COLORS 0, 16777215 PIXEL


aTitulos := {}

//oBrwTit := FWFormBrowse():New()
If MsgYesNo('Adiciona Browser 1 ?')

    aDetalhes := {}
    oBrwDet := FWFormBrowse():New()
    oBrwDet:SetDataArray()
    oBrwDet:SetArray( aDetalhes )
    oBrwDet:SetOwner(oPan3)
    oBrwDet:DisableDetails()
    oBrwDet:DisableReport()
    oBrwDet:SetInsert(.F.)

    aCampos := {}   
    
    aadd(aCampos, {'aTitulos[oBrwTit:nat,2]' , 'Titulo'        , 'C', 20, 1, '@!', 'Titulo'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,3]' , 'Emissão'       , 'D', 08, 1, '@!', 'Emissao'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,4]' , 'Vencimento'    , 'D', 08, 1, '@!', 'vencto'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,6]' , 'Valor Original', 'N', 10, 1, '@E 999,999.99', 'valor'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,17]', 'Responsavel Cobrança' , 'C', 50, 1, '@!', 'Respons_Cob'})

    For nI := 1 To Len( aCampos )
        ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwDet
    Next nI
    
    aTitulos := {}
    oBrwTit := FWFormBrowse():New()
    oBrwTit:SetDataArray()
    oBrwTit:SetArray( atitulos )
    oBrwTit:SetOwner(oPan2)
    //oBrwTit:DisableDetails()
    //oBrwTit:DisableReport()
    oBrwTit:SetInsert(.F.)

    aCampos := {}   
    aadd(aCampos, {'aTitulos[oBrwTit:nat,1]' , 'Empresa'       , 'C', 10, 1, '@!', 'Empresa'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,2]' , 'Titulo'        , 'C', 20, 1, '@!', 'Titulo'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,3]' , 'Emissão'       , 'D', 08, 1, '@!', 'Emissao'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,4]' , 'Vencimento'    , 'D', 08, 1, '@!', 'vencto'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,5]' , 'Dias Atraso'   , 'N', 10, 1, '@E 9,999', 'dias'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,6]' , 'Valor Original', 'N', 10, 1, '@E 999,999.99', 'valor'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,7]' , 'Acréscimo', 'N', 10, 1, '@E 999,999.99', 'valor'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,8]' , 'Decréscimo', 'N', 10, 1, '@E 999,999.99', 'valor'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,9]' , 'Saldo'         , 'N', 10, 1, '@E 999,999.99', 'saldo'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,10]' , 'Tipo'          , 'C', 05, 1, '@!', 'tipo'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,11]' , 'Cliente'       , 'C', 50, 1, '@!', 'cliente'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,12]', 'Grupo'         , 'C', 50, 1, '@!', 'grupo'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,13]', 'Vendedor'      , 'C', 50, 1, '@!', 'vendedor'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,14]', 'Supervisão'       , 'C', 50, 1, '@!', 'vendedor'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,15]', 'Bordero'      , 'C', 50, 1, '@!', 'bordedor'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,16]', 'Pedido'      , 'C', 50, 1, '@!', 'Pedido'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,17]', 'Responsavel Cobrança' , 'C', 50, 1, '@!', 'Respons_Cob'})

    For nI := 1 To Len( aCampos )
        ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwtit
    Next nI

    oBrwDet:Activate(oPan3)
    oBrwTit:Activate(oPan2)

EndIf

ACTIVATE MSDIALOG oDlg CENTERED

Return()



User Function TstTela2()

Local oDlgPrinc

oSize := FWDefSize():New(.T.)
oSize:AddObject("MASTER" ,100,100,.T.,.T.)
oSize:AddObject("TOP" ,020,100,.T.,.T.)
oSize:AddObject("BROWSER" ,070,100,.T.,.T.)
oSize:AddObject("BOTTON" ,010,100,.T.,.T.)
oSize:lLateral := .F.				
oSize:lProp := .T.
oSize:Process()

Define MsDialog oDlgPrinc Title 'Teste Tela' From 0, 0 To oSize:aWindSize[3], oSize:aWindSize[4] Pixel
//DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Gestão de Cobranças MB") PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] //OF oMainWnd

oFWLayer     := FWLayer():New()  

oFWLayer:init(oDlgPrinc )   


oFWLayer:addCollumn( "Col01", 20, .T. ) 
oFWLayer:addWindow( "Col01", "Win01", 'Entidade', 99.9, .F., .T., {|| },,) 

oWin01 := oFWLayer:getWinPanel('Col01','Win01')

oFWLayer:addCollumn( "Col02", 26, .F. )

oFWLayer:addWindow( "Col02", "Win02", 'Detalhes',45, .T., .T., {||},,) //"Detalhes"

oWin02 := oFWLayer:getWinPanel('Col02','Win02')

oFWLayer:addWindow( "Col02", "Win03", 'Grupos', 23, .T., .F., {||/* */},,) 

oWin03 := oFWLayer:getWinPanel('Col02','Win03')

oFWLayer:addWindow("Col02", "Win04", 'Cadastros', 32, .F., .F.,{||},,) //"Cadastro"

oWin04 := oFWLayer:getWinPanel('Col02','Win04')

oWin04:Align:= CONTROL_ALIGN_ALLCLIENT

oFWLayer:addCollumn( "Col03",27, .T. )  

oFWLayer:addWindow( "Col03", "Win05", 'Entidade', 45, .F., .T., {|| },,) //"Entidade"

oWin05 := oFWLayer:getWinPanel('Col03','Win05') 

oFWLayer:addCollumn( "Col04",27, .T. )  

oFWLayer:addWindow( "Col04", "Win06", 'Status', 45, .F., .T., {|| },,) //"Status"

oWin06 := oFWLayer:getWinPanel('Col04','Win06') 

Activate MsDialog oDlgPrinc Centered     

return


 User Function TStGroup()
 
  DEFINE DIALOG oDlg TITLE "Exemplo TGroup" FROM 180,180 TO 950,1800 PIXEL
 
   // USANDO O NEW
   oGroup1:= TGroup():New(02,02,30,650,'Objeto TGroup 1',oDlg,,,.T.)
   oGroup2:= TGroup():New(32,02,290,650,'Objeto TGroup 2',oDlg,,,.T.)

    aTitulos := {}
    oBrwTit := FWFormBrowse():New()
    //oBrowse:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
    oBrwTit:SetDataArray()
    oBrwTit:SetArray( atitulos )
    oBrwTit:SetOwner(oGroup2)
    oBrwTit:DisableDetails()
    oBrwTit:DisableReport()
    oBrwTit:SetInsert(.F.)
  	
    aCampos := {}   

    aadd(aCampos, {'aTitulos[oBrwTit:nat,1]' , 'Empresa'       , 'C', 10, 1, '@!', 'Empresa'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,2]' , 'Titulo'        , 'C', 20, 1, '@!', 'Titulo'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,3]' , 'Emissão'       , 'D', 08, 1, '@!', 'Emissao'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,4]' , 'Vencimento'    , 'D', 08, 1, '@!', 'vencto'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,5]' , 'Dias Atraso'   , 'N', 10, 1, '@E 9,999', 'dias'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,6]' , 'Valor Original', 'N', 10, 1, '@E 999,999.99', 'valor'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,7]' , 'Acréscimo', 'N', 10, 1, '@E 999,999.99', 'valor'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,8]' , 'Decréscimo', 'N', 10, 1, '@E 999,999.99', 'valor'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,9]' , 'Saldo'         , 'N', 10, 1, '@E 999,999.99', 'saldo'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,10]' , 'Tipo'          , 'C', 05, 1, '@!', 'tipo'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,11]' , 'Cliente'       , 'C', 50, 1, '@!', 'cliente'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,12]', 'Grupo'         , 'C', 50, 1, '@!', 'grupo'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,13]', 'Vendedor'      , 'C', 50, 1, '@!', 'vendedor'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,14]', 'Supervisão'       , 'C', 50, 1, '@!', 'vendedor'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,15]', 'Bordero'      , 'C', 50, 1, '@!', 'bordedor'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,16]', 'Pedido'      , 'C', 50, 1, '@!', 'Pedido'})
    aadd(aCampos, {'aTitulos[oBrwTit:nat,17]', 'Responsavel Cobrança' , 'C', 50, 1, '@!', 'Respons_Cob'})

    For nI := 1 To Len( aCampos )
        ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwtit
    Next nI

    oBrwTit:Activate(oGroup2)
   /*
   cTGet1 := "Get dentro do TGroup"
   oTGet2 := TGet():New( 18,16,{||cTGet1},oGroup1,100,010,"@!",,0,,,.F.,,.T.,,.F.,,.F.,.F.,,.F.,.F.,,cTGet1,,,,)
   oTGet3 := TGet():New( 36,16,{||cTGet1},oGroup1,100,010,"@!",,0,,,.F.,,.T.,,.F.,,.F.,.F.,,.F.,.F.,,cTGet1,,,,)
 
   // USANDO CREATE
   oGroup2 := TGroup():Create(oDlg,02,140,130,260,'Objeto TGroup 2',,,.T.)
 
   cTGet4 := "Get dentro do TGroup"
   oTGet5 := TGet():New( 18,150,{||cTGet4},oGroup2,100,010,"@!",,0,,,.F.,,.T.,,.F.,,.F.,.F.,,.F.,.F.,,cTGet4,,,,)
   oTGet6 := TGet():New( 36,150,{||cTGet4},oGroup2,100,010,"@!",,0,,,.F.,,.T.,,.F.,,.F.,.F.,,.F.,.F.,,cTGet4,,,,)*/
 
ACTIVATE DIALOG oDlg CENTERED

Return()


User Function TstLayer()
		
        
        DEFINE DIALOG oDlg TITLE "Exemplo Layer" FROM 180,180 TO 950,1800 PIXEL
        
        //Inicializa o FWLayer
		oLayer := FWLayer():new()
		oLayer:Init(oDlg,.F.)

		// Adicionando linhas
		oLayer:AddLine("LIN1",40,.F.)
		oLayer:AddLine("LIN2",60,.F.)

		// Adicionando colunas nas linhas
		oLayer:AddCollumn("COL1",100,.F.,"LIN1")
		oLayer:AddCollumn("COL1",100,.F.,"LIN2")

		// Pega o painel
		oPnSaidInc := oLayer:getLinePanel("LIN1")
		oPnCredAcu := oLayer:getLinePanel("LIN2")

        ACTIVATE DIALOG oDlg CENTERED
Return()
