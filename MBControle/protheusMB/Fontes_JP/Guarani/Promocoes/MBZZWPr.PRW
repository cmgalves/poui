#INCLUDE 'TOTVS.CH'
#INCLUDE 'FWMVCDEF.CH'

Static cTitulo   := 'Promoções - Guarani AFV'
Static cAliasMVC := 'ZZW'

/* Programa Desenvolvido Para o Cadastro de Promoções no Guarani AFV.
    Dev : João Pedro Baldasso. 22/09/2025 Há Pedido de Victor Witzler. */
User Function MBZZWPr()

	Local aArea     := FWGetArea()
	Local oBrowse   := NIL
	Private aRotina := {}

	aRotina := MenuDef()

	oBrowse := FWMBrowse():New()
	oBrowse:SetAlias(cAliasMVC)
	oBrowse:SetDescription(cTitulo)
	oBrowse:DisableDetails()

	oBrowse:Activate()

	FWRestArea(aArea)

Return()

Static Function MenuDef()

	Local aRotina := {}

	ADD OPTION aRotina TITLE 'Visualizar' ACTION 'VIEWDEF.MBZZWPr' OPERATION 1 ACCESS 0
	ADD OPTION aRotina TITLE 'Incluir'    ACTION 'VIEWDEF.MBZZWPr' OPERATION 3 ACCESS 0
	ADD OPTION aRotina TITLE 'Alterar'    ACTION 'VIEWDEF.MBZZWPr' OPERATION 4 ACCESS 0
	ADD OPTION aRotina TITLE 'Excluir'    ACTION 'VIEWDEF.MBZZWPr' OPERATION 5 ACCESS 0
	ADD OPTION aRotina TITLE 'Copiar'     ACTION 'VIEWDEF.MBZZWPr' OPERATION 9 ACCESS 0

Return(aRotina)

Static Function ModelDef()

	Local oStruct := FWFormStruct(1, cAliasMVC)
	Local oModel  := NIL
	Local bPre    := NIL
	Local bPos    := NIL
	Local bCancel := NIL

	oModel := MPFormModel():New('MBZZWPrM', bPre, bPos, /*bCommit*/, bCancel)
	oModel:AddFields('ZZWMASTER', /*cOwner*/, oStruct)
	oModel:SetDescription(cTitulo)
	oModel:GetModel('ZZWMASTER'):SetDescription( 'Dados de - ' + cTitulo)
	oModel:SetPrimaryKey({})

Return(oModel)

Static Function ViewDef()

	Local oModel  := FWLoadModel('MBZZWPr')
	Local oStruct := FWFormStruct(2, cAliasMVC)
	Local oView   := NIL

	oView := FWFormView():New()
	oView:SetModel(oModel)
	oView:AddField('VIEW_ZZW', oStruct, 'ZZWMASTER')
	oView:CreateHorizontalBox('TELA', 100 )
	oView:SetOwnerView('VIEW_ZZW', 'TELA')

Return (oView)
