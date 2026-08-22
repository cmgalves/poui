#INCLUDE 'TOTVS.CH'
#INCLUDE 'FWMVCDEF.CH'

Static cTitulo 	 := 'ForeCast - PPCP'
Static cAliasMVC := 'ZZI'

User Function zMBFCast()

	Local oBrowse
	Local aArea     := FWGetArea()
	Private aRotina := {}

	//Definicao do menu
	aRotina := MenuDef()

	//Instanciando o browse
	oBrowse := FWMBrowse():New()
	oBrowse:SetAlias(cAliasMVC)
	oBrowse:SetDescription(cTitulo)

	//Ativa a Browse
	oBrowse:Activate()

	FWRestArea(aArea)

Return

Static Function MenuDef()

	Local aRotina := {}

	//Adicionando opcoes do menu
	ADD OPTION aRotina TITLE 'Visualizar' ACTION 'VIEWDEF.MBFCast' OPERATION 1 ACCESS 0

Return(aRotina)

Static Function ModelDef()

	Local oModel
	Local oStruct := FWFormStruct(1,cAliasMVC)
	Local bPre 	  := NIL
	Local bPos 	  := NIL
	Local bCancel := NIL


	//Cria o modelo de dados para cadastro
	oModel := MPFormModel():New('MBFCastM',bPre,bPos,/*bCommit*/,bCancel)
	oModel:AddFields('ZZIMASTER',/*cOwner*/,oStruct)
	oModel:SetDescription('Modelo de dados - ' + cTitulo)
	oModel:GetModel('ZZIMASTER'):SetDescription( 'Dados de - ' + cTitulo)
	oModel:SetPrimaryKey({})
    
Return(oModel)

Static Function ViewDef()

	Local oModel  := FWLoadModel('MBFCast')
	Local oStruct := FWFormStruct(2,cAliasMVC)
	Local oView

	//Cria a visualizacao do cadastro
	oView := FWFormView():New()
	oView:SetModel(oModel)
	oView:AddField('VIEW_ZZI',oStruct,'ZZIMASTER')
	oView:CreateHorizontalBox('TELA',100)
	oView:SetOwnerView('VIEW_ZZI','TELA')

Return(oView)
