//Bibliotecas
#Include "Totvs.ch"
#Include "FWMVCDef.ch"

//Variveis Estaticas
Static cTitulo := "Faixa de Pedido "
Static cAliasMVC := "ZZN"

User Function zMBFxPe()

	Local aArea     := FWGetArea()
	Local oBrowse
	Private aRotina := {}

	//Definicao do menu
	aRotina := MenuDef()

	//Instanciando o browse
	oBrowse := FWMBrowse():New()
	oBrowse:SetAlias(cAliasMVC)
	oBrowse:SetDescription(cTitulo)
	oBrowse:DisableDetails()

	//Ativa a Browse
	oBrowse:Activate()

	FWRestArea(aArea)

Return

Static Function MenuDef()

	Local aRotina := {}

	//Adicionando opcoes do menu
	ADD OPTION aRotina TITLE "Visualizar" ACTION "VIEWDEF.zMBFxPe" OPERATION 1 ACCESS 0
	ADD OPTION aRotina TITLE "Incluir"    ACTION "VIEWDEF.zMBFxPe" OPERATION 3 ACCESS 0
	ADD OPTION aRotina TITLE "Alterar"    ACTION "VIEWDEF.zMBFxPe" OPERATION 4 ACCESS 0
	ADD OPTION aRotina TITLE "Excluir"    ACTION "VIEWDEF.zMBFxPe" OPERATION 5 ACCESS 0
	ADD OPTION aRotina TITLE "Copiar"     ACTION "VIEWDEF.zMBFxPe" OPERATION 9 ACCESS 0

Return(aRotina)

Static Function ModelDef()

	Local oStruct := FWFormStruct(1, cAliasMVC)
	Local oModel
	Local bPre    := NIL
	Local bPos    := NIL
	Local bCancel := NIL

	//Cria o modelo de dados para cadastro
	oModel := MPFormModel():New("zMBFxPeM", bPre, bPos, /*bCommit*/, bCancel)
	oModel:AddFields("ZZNMASTER", /*cOwner*/, oStruct)
	oModel:SetDescription(cTitulo)
	oModel:GetModel("ZZNMASTER"):SetDescription( "Dados de - " + cTitulo)
	oModel:SetPrimaryKey({})

Return(oModel)

Static Function ViewDef()

	Local oModel  := FWLoadModel("zMBFxPe")
	Local oStruct := FWFormStruct(2, cAliasMVC)
	Local oView

	//Cria a visualizacao do cadastro
	oView := FWFormView():New()
	oView:SetModel(oModel)
	oView:AddField("VIEW_ZZN", oStruct, "ZZNMASTER")
	oView:CreateHorizontalBox("TELA" , 100 )
	oView:SetOwnerView("VIEW_ZZN", "TELA")

Return(oView)
