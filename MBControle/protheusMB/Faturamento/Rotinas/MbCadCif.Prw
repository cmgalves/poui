#Include "Protheus.ch"
#INCLUDE 'FWMVCDEF.CH'

User Function MBCadcif()


Private oSay2
Private oSay1
Private cTitulo
Private cDispos
Private cQuery := ""
Private calias := ""

oSize := FWDefSize():New(.T.)
oSize:AddObject("MASTER" ,100,100,.T.,.T.)
oSize:AddObject("TOP" ,020,100,.T.,.T.)
oSize:AddObject("BROWSER" ,070,100,.T.,.T.)
oSize:AddObject("BOTTON" ,010,100,.T.,.T.)
oSize:lLateral := .F.				
oSize:lProp := .T.
oSize:Process()

oFont1 := TFont():New("Arial",,018,,.F.,,,,,.F.,.F.)
cAlias := GetNextAlias()

cQuery := "select X5_CHAVE UF, X5_DESCRI FRETE, R_E_C_N_O_ REC FROM SX5010 SC5 WHERE X5_FILIAL = '  ' AND X5_TABELA = 'ZY' ORDER BY X5_CHAVE"

cTitulo := "Cadastro Fretes CIF X UF"

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Cadastro Frete CIF UFs") PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

//cQuery := GrQuery()
//cAlias := GetNextAlias()

@ 001, 001 GROUP oGroup1 TO 020, oSize:aWindSize[4]/2 OF oDlg COLOR 0, 16777215 PIXEL
@ 021, 001 GROUP oGroup2 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2 OF oDlg COLOR 0, 16777215 PIXEL

@ 002, 005 SAY oSay1 PROMPT cTitulo  SIZE 850, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL

oBrowse := FWFormBrowse():New()
//oBrowse:SetDescription(cIdEvento+"-"+cEvento) // "Contas Bancárias Unidade Gestora"
oBrowse:SetAlias(cAlias)
oBrowse:SetDataQuery()
oBrowse:SetQuery(cQuery)
oBrowse:SetOwner(oGroup2)
oBrowse:ExecuteFilter(.T.)
oBrowse:DisableDetails()
//oBrowse:DisableReport()
oBrowse:AddButton("Altera Frete CIF",{|| fAltReg() },,,,.F.,1)  
//oBrowse:AddButton("Segunda Via Ficha Atendimento",{|| f2vFicha() },,,,.F.,1)  
//oBrowse:AddButton("Histórico Dispositivo",{|| fHistTab((calias)->DISPO) },,,,.F.,1)  

		
aCampos := {}
aAdd(aCampos,{'UF','UF' ,'C',50 ,0,''})
aAdd(aCampos,{'FRETE'  ,'% Frete'     ,'C',50,0,'@E 99% '})
//aAdd(aCampos,{'REC'  ,'REC'  ,'C',50,0,'@!'})

//ADD STATUSCOLUMN oColumn DATA { || If(Empty((cAlias)->RCA),'BR_VERDE','BR_VERMELHO') } of oBrowse

For nI := 1 To Len( aCampos )
	ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  PICTURE aCampos[nI][6] Of oBrowse
Next
//oBrowse:aColumns[3]:nSize := 150
//oBrowse:SetDetails(.T.,{||Redraw()})
//oBrowse:bHeaderClick := {|| Redraw() }
oBrowse:Activate()

//oTimer:= TTimer():New((10000),{|| Redraw() },oDlg) // Ativa timer
//oTimer:Activate()

ACTIVATE MSDIALOg oDlg CENTERED

Return()

Static function fAltReg()

Local cRet := ""

dbSelectArea('SX5')
dbSetOrder(1)
cCadastro := "Frete CIF"
If dbSeek(xFilial('SX5')+'ZY'+(cAlias)->UF)
    nOpc := AxAltera('SX5',SX5->(Recno()),4)
EndIf

Return()
