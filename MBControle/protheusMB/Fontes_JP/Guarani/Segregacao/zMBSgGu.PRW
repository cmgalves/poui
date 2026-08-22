#INCLUDE 'TOTVS.CH'
#INCLUDE 'FWMVCDEF.CH'

// Variáveis Estáticas.
Static cTitulo   := 'Segregação - Guarani'
Static cAliasMVC := 'ZZM'

User Function zMBSgGu()

	Local aArea     := FWGetArea()
	Local oBrowse
	Private aRotina := {}

	// Definição do Menu.
	aRotina := MenuDef()

	// Instanciando o Browse.
	oBrowse := FWMBrowse():New()
	oBrowse:SetAlias(cAliasMVC)
	oBrowse:SetDescription(cTitulo)
	oBrowse:DisableDetails()

	// Ativando o Browse.
	oBrowse:Activate()

	FWRestArea(aArea)

Return

Static Function MenuDef()

	Local aRotina := {}

	// Adicionando Opções ao Menu.
	ADD OPTION aRotina TITLE 'Visualizar' ACTION 'VIEWDEF.zMBSgGu' OPERATION 1 ACCESS 0
	ADD OPTION aRotina TITLE 'Incluir'    ACTION 'VIEWDEF.zMBSgGu' OPERATION 3 ACCESS 0
	ADD OPTION aRotina TITLE 'Alterar'    ACTION 'VIEWDEF.zMBSgGu' OPERATION 4 ACCESS 0
	ADD OPTION aRotina TITLE 'Excluir'    ACTION 'VIEWDEF.zMBSgGu' OPERATION 5 ACCESS 0
	ADD OPTION aRotina TITLE 'Copiar'     ACTION 'VIEWDEF.zMBSgGu' OPERATION 9 ACCESS 0

Return(aRotina)


Static Function ModelDef()

    Local oModel
	Local oStruct := FWFormStruct(1, cAliasMVC)
	Local bPre    := NIL
	Local bPos    := NIL
	Local bCancel := NIL

	// Criando o Modelo de Dados para Cadastro.
	oModel := MPFormModel():New('zMBSgGuM',bPre,bPos, /*bCommit*/, bCancel)
	oModel:AddFields('ZZMMASTER', /*cOwner*/, oStruct)
	oModel:SetDescription(cTitulo)
	oModel:GetModel('ZZMMASTER'):SetDescription('Dados de - ' + cTitulo)
	oModel:SetPrimaryKey({})

Return(oModel)



Static Function ViewDef()

	Local oModel  := FWLoadModel('zMBSgGu')
	Local oStruct := FWFormStruct(2, cAliasMVC)
	Local oView

	// Criando a Visualização do Cadastro.
	oView := FWFormView():New()
	oView:SetModel(oModel)
	oView:AddField('VIEW_ZZM', oStruct, 'ZZMMASTER')
	oView:CreateHorizontalBox('TELA' , 100 )
	oView:SetOwnerView('VIEW_ZZM', 'TELA')

Return(oView)
