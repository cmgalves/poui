#INCLUDE 'TOTVS.CH'
#INCLUDE 'FWMVCDEF.CH'

Static cTitulo   := 'Saldo Atual Verba - Gerente Representantes'
Static cAliasMVC := 'ZZ9'

User Function MBzz9Sl()

	Local aArea     := FWGetArea()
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

	ADD OPTION aRotina TITLE 'Visualizar' ACTION 'VIEWDEF.MBzz9Sl' OPERATION 1 ACCESS 0
	ADD OPTION aRotina TITLE 'Incluir'    ACTION 'VIEWDEF.MBzz9Sl' OPERATION 3 ACCESS 0

Return(aRotina)

Static Function ModelDef()

	Local oStruct := FWFormStruct(1, cAliasMVC)
	Local oModel
	Local bPre    := NIL
	Local bPos    := NIL
	Local bCancel := NIL

	oModel := MPFormModel():New('MBzz9SlM', bPre, bPos, /*bCommit*/, bCancel)
	oModel:AddFields('ZZ9MASTER', /*cOwner*/, oStruct)
	oModel:SetDescription(cTitulo)
	oModel:GetModel('ZZ9MASTER'):SetDescription( 'Dados de - ' + cTitulo)
	oModel:SetPrimaryKey({})

Return(oModel)

Static Function ViewDef()

	Local oModel  := FWLoadModel('MBzz9Sl')
	Local oStruct := FWFormStruct(2, cAliasMVC)
	Local oView

	oView := FWFormView():New()
	oView:SetModel(oModel)
	oView:AddField('VIEW_ZZ9', oStruct, 'ZZ9MASTER')
	oView:CreateHorizontalBox('TELA' , 100 )
	oView:SetOwnerView('VIEW_ZZ9', 'TELA')

Return (oView)
