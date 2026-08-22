#INCLUDE 'TOTVS.CH'
#INCLUDE 'FWMVCDEF.CH'

Static cTitulo    := 'Segregação - Produtos'
Static cCamposChv := 'ZZM_CODPAI ; ZZM_DESCPA ; ZZM_IMPORT ;'
Static cTabPai    := 'ZZM'

User Function MBSgPro()

	Local aArea     := FWGetArea()
	Local oBrowse   := NIL
	Private aRotina := {}

	aRotina := MenuDef()

	oBrowse := FWMBrowse():New()
	oBrowse:SetAlias(cTabPai)
	oBrowse:DisableDetails()

	oBrowse:Activate()

	FWRestArea(aArea)

Return()

Static Function MenuDef()

	Local aRotina := {}

	ADD OPTION aRotina TITLE 'Visualizar' ACTION 'VIEWDEF.MBSgPro' OPERATION 1 ACCESS 0
	ADD OPTION aRotina TITLE 'Incluir'    ACTION 'VIEWDEF.MBSgPro' OPERATION 3 ACCESS 0
	ADD OPTION aRotina TITLE 'Alterar'    ACTION 'VIEWDEF.MBSgPro' OPERATION 4 ACCESS 0
	ADD OPTION aRotina TITLE 'Excluir'    ACTION 'VIEWDEF.MBSgPro' OPERATION 5 ACCESS 0
	ADD OPTION aRotina TITLE 'Copiar'     ACTION 'VIEWDEF.MBSgPro' OPERATION 9 ACCESS 0

Return(aRotina)

Static Function ModelDef()

	Local oStruPai   := FWFormStruct(1, cTabPai, {|cCampo| AllTrim(cCampo) $ cCamposChv})
	Local oStruFilho := FWFormStruct(1, cTabPai)
	Local oModel     := NIL
	Local bPre 		 := NIL
	Local bPos 		 := NIL
	Local bCancel 	 := NIL
	Local aRelation  := {}


	oModel := MPFormModel():New('MBSgProM', bPre, bPos, /*bCommit*/, bCancel)
	oModel:AddFields('ZZMMASTER', /*cOwner*/, oStruPai)
	oModel:AddGrid('ZZMDETAIL','ZZMMASTER',oStruFilho,/*bLinePre*/, /*bLinePost*/,/*bPre - Grid Inteiro*/,/*bPos - Grid Inteiro*/,/*bLoad - Carga do modelo manualmente*/)
	oModel:GetModel("ZZMMASTER"):SetDescription('Produto Pai')
	oModel:GetModel("ZZMDETAIL"):SetDescription('Produto Filho')
	oModel:SetPrimaryKey({})

	aAdd(aRelation, {'ZZM_FILIAL', "FWxFilial('ZZM')"} )
	aAdd(aRelation, {'ZZM_CODPAI', 'ZZM_CODPAI'})
	aAdd(aRelation, {'ZZM_DESCPA', 'ZZM_DESCPA'})
	aAdd(aRelation, {'ZZM_IMPORT', 'ZZM_IMPORT'})
	oModel:SetRelation('ZZMDETAIL', aRelation, ZZM->(IndexKey(1)))
	
	oModel:GetModel('ZZMDETAIL'):SetUniqueLine({'ZZM_CODFIL'})

Return(oModel)

Static Function ViewDef()

	Local oModel     := FWLoadModel('MBSgPro')
	Local oStruPai   := FWFormStruct(2, cTabPai, {|cCampo|   AllTrim(cCampo) $ cCamposChv})
	Local oStruFilho := FWFormStruct(2, cTabPai, {|cCampo| ! AllTrim(cCampo) $ cCamposChv})
	Local oView      := NIL

	oView := FWFormView():New()
	oView:SetModel(oModel)
	oView:AddField('VIEW_ZZM', oStruPai  , 'ZZMMASTER')
	oView:AddGrid('GRID_ZZM' , oStruFilho, 'ZZMDETAIL')

	//Partes da tela
	oView:CreateHorizontalBox('CABEC', 30)
	oView:CreateHorizontalBox('GRID' , 70)
	oView:SetOwnerView('VIEW_ZZM', 'CABEC')
	oView:SetOwnerView('GRID_ZZM', 'GRID')

	oView:EnableTitleView('VIEW_ZZM', 'Produto Pai')
	oView:EnableTitleView('GRID_ZZM', 'Produto Filho')

Return(oView)
