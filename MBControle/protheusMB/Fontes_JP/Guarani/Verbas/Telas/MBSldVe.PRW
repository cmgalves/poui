#INCLUDE 'TOTVS.CH'
#INCLUDE 'FWMVCDEF.CH'

Static cTitulo   := 'Saldo Atual Verba - Representantes'
Static cAliasMVC := 'ZZ8'

User Function MBSldVe()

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

	ADD OPTION aRotina TITLE 'Visualizar' ACTION 'VIEWDEF.MBSldVe' OPERATION 1 ACCESS 0
	ADD OPTION aRotina TITLE 'Incluir'    ACTION 'VIEWDEF.MBSldVe' OPERATION 3 ACCESS 0

Return(aRotina)

Static Function ModelDef()

	Local oStruct := FWFormStruct(1, cAliasMVC)
	Local oModel
	Local bPre    := NIL
	Local bPos    := NIL
	Local bCancel := NIL

	oModel := MPFormModel():New('MBSldVeM', bPre, bPos, /*bCommit*/, bCancel)
	oModel:AddFields('ZZ8MASTER', /*cOwner*/, oStruct)
	oModel:SetDescription(cTitulo)
	oModel:GetModel('ZZ8MASTER'):SetDescription( 'Dados de - ' + cTitulo)
	oModel:SetPrimaryKey({})

Return(oModel)

Static Function ViewDef()

	Local oModel  := FWLoadModel('MBSldVe')
	Local oStruct := FWFormStruct(2, cAliasMVC)
	Local oView

	oView := FWFormView():New()
	oView:SetModel(oModel)
	oView:AddField('VIEW_ZZ8', oStruct, 'ZZ8MASTER')
	oView:CreateHorizontalBox('TELA' , 100 )
	oView:SetOwnerView('VIEW_ZZ8', 'TELA')

Return (oView)
