#INCLUDE 'TOTVS.CH'
#INCLUDE 'FWMVCDEF.CH'

Static cTitulo   := 'Transações Verbas - Guarani AFV.'
Static cAliasMVC := 'ZZ6'

User Function MBVbGua()

	Local aArea   := FWGetArea()
	Local oBrowse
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

	ADD OPTION aRotina TITLE 'Visualizar' ACTION 'VIEWDEF.MBVbGua' OPERATION 1 ACCESS 0
	ADD OPTION aRotina TITLE 'Incluir'    ACTION 'VIEWDEF.MBVbGua' OPERATION 3 ACCESS 0

Return(aRotina)

Static Function ModelDef()

	Local oStruct := FWFormStruct(1, cAliasMVC)
	Local oModel
	Local bPre    := NIL
	Local bPos    := NIL
	Local bCancel := NIL

	oModel := MPFormModel():New('MBVbGuaM', bPre, bPos, /*bCommit*/, bCancel)
	oModel:AddFields('ZZ6MASTER', /*cOwner*/, oStruct)
	oModel:SetDescription(cTitulo)
	oModel:GetModel('ZZ6MASTER'):SetDescription( 'Dados de - ' + cTitulo)
	oModel:SetPrimaryKey({})
Return(oModel)

Static Function ViewDef()

	Local oModel  := FWLoadModel('MBVbGua')
	Local oStruct := FWFormStruct(2, cAliasMVC)
	Local oView

	oView := FWFormView():New()
	oView:SetModel(oModel)
	oView:AddField('VIEW_ZZ6', oStruct, 'ZZ6MASTER')
	oView:CreateHorizontalBox('TELA' , 100 )
	oView:SetOwnerView('VIEW_ZZ6', 'TELA')

Return(oView)
