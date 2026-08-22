#Include "Protheus.ch"
#INCLUDE 'FWMVCDEF.CH'

User function MbPnlFin()

Local aFolders := {'Titulos em Aberto','Titulos Baixados','NCCs','Pedidos Em Aberto','Pedidos Faturados','Cobrança','Consultas Serasa','Protocolos SAC'}

oSize := FWDefSize():New(.T.)
oSize:AddObject("MASTER" ,100,100,.T.,.T.)
oSize:AddObject("TOP" ,020,100,.T.,.T.)
oSize:AddObject("BROWSER" ,070,100,.T.,.T.)
oSize:AddObject("BOTTON" ,010,100,.T.,.T.)
oSize:lLateral := .F.				
oSize:lProp := .T.
oSize:Process()

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Posição Cliente MB") PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

@ 001, 001 FOLDER Historicos SIZE oSize:aWindSize[4]/2, oSize:aWindSize[3]/2 OF oDlg ITEMS 'Titulos em Aberto','Titulos Baixados','NCCs','Pedidos Em Aberto','Pedidos Faturados','Cobrança','Consultas Serasa','Protocolos SAC' COLORS 0, 16777215 PIXEL

ACTIVATE MSDIALOG oDlg CENTERED

Return()
