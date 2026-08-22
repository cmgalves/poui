#INCLUDE 'TOTVS.CH'
#INCLUDE 'TOPCONN.CH'
#INCLUDE 'FWMVCDEF.CH'

Static cTabPai    := 'ZZO'
Static cCamposChv := 'ZZO_COD ; ZZO_LOJA ; ZZO_DESC ; ZZO_ENDENT ; ZZO_NUMEND ; ZZO_CMPENT; ZZO_BAIENT ; ZZO_MUNENT ; ZZO_CEPENT ; ZZO_ESTENT ; ' +;
					 'ZZO_ENDCOB ; ZZO_NUMCOB ; ZZO_CMPCOB ; ZZO_BAICOB ; ZZO_MUNCOB ; ZZO_CEPCOB ; ZZO_ESTCOB ; ' +;
					 'ZZO_NMREF1 ; ZZO_TELRF1 ; ZZO_NMREF2 ; ZZO_TLREF2 ; ZZO_NMREF3 ; ZZO_TLREF3 ; '

/* Programa Desenvolvido à Pedido de Victor Witzler para Gerenciar Informações Adicionais dos Clientes. 
	(Modelo 2 - MVC (Inclusão, Alteração, Exclusão, Cópia e Visualização) ) - Dev : João Pedro Baldasso. */
User Function MBZZOCL()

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

	ADD OPTION aRotina TITLE 'Visualizar' ACTION 'VIEWDEF.MBZZOCL' OPERATION 1 ACCESS 0
	ADD OPTION aRotina TITLE 'Incluir'    ACTION 'VIEWDEF.MBZZOCL' OPERATION 3 ACCESS 0
	ADD OPTION aRotina TITLE 'Alterar'    ACTION 'VIEWDEF.MBZZOCL' OPERATION 4 ACCESS 0
	ADD OPTION aRotina TITLE 'Excluir'    ACTION 'VIEWDEF.MBZZOCL' OPERATION 5 ACCESS 0
	ADD OPTION aRotina TITLE 'Copiar'     ACTION 'VIEWDEF.MBZZOCL' OPERATION 9 ACCESS 0

Return(aRotina)


Static Function ModelDef()

    Local oModel
	Local oStruPai   := FWFormStruct(1, cTabPai, {|cCampo| Alltrim(cCampo) $ cCamposChv})
	Local oStruFilho := FWFormStruct(1, cTabPai)
	Local aRelation  := {}
	Local bPre       := NIL
	Local bPos       := NIL
	Local bCancel    := NIL


	oModel := MPFormModel():New('MBZZOCLM', bPre, bPos, /*bCommit*/, bCancel)
	oModel:AddFields('ZZOMASTER', /*cOwner*/, oStruPai)
	oModel:AddGrid('ZZODETAIL','ZZOMASTER',oStruFilho,/*bLinePre*/, /*bLinePost*/,/*bPre - Grid Inteiro*/,/*bPos - Grid Inteiro*/,/*bLoad - Carga do modelo manualmente*/)
	oModel:SetPrimaryKey({})

	aAdd(aRelation, {'ZZO_FILIAL', "FWxFilial('ZZO')" })
	aAdd(aRelation, {'ZZO_COD'   , 'ZZO_COD'		  })
	aAdd(aRelation, {'ZZO_LOJA'  , 'ZZO_LOJA'		  })
	aAdd(aRelation, {'ZZO_DESC'  , 'ZZO_DESC'		  })

	aAdd(aRelation, {'ZZO_ENDENT', 'ZZO_ENDENT'		  })
	aAdd(aRelation, {'ZZO_NUMEND', 'ZZO_NUMEND'		  })
	aAdd(aRelation, {'ZZO_CMPENT', 'ZZO_CMPENT'       })
	aAdd(aRelation, {'ZZO_BAIENT', 'ZZO_BAIENT'       })
	aAdd(aRelation, {'ZZO_MUNENT', 'ZZO_MUNENT'       })
	aAdd(aRelation, {'ZZO_CEPENT', 'ZZO_CEPENT'       })

	aAdd(aRelation, {'ZZO_ENDCOB', 'ZZO_ENDCOB'		  })
	aAdd(aRelation, {'ZZO_NUMCOB', 'ZZO_NUMCOB'		  })
	aAdd(aRelation, {'ZZO_CMPCOB', 'ZZO_CMPCOB'       })
	aAdd(aRelation, {'ZZO_BAICOB', 'ZZO_BAICOB'       })
	aAdd(aRelation, {'ZZO_MUNCOB', 'ZZO_MUNCOB'       })
	aAdd(aRelation, {'ZZO_CEPCOB', 'ZZO_CEPCOB'       })

	aAdd(aRelation, {'ZZO_NMREF1', 'ZZO_NMREF1'       })
	aAdd(aRelation, {'ZZO_TELRF1', 'ZZO_TELRF1'       })

	aAdd(aRelation, {'ZZO_NMREF2', 'ZZO_NMREF2'       })
	aAdd(aRelation, {'ZZO_TLREF2', 'ZZO_TLREF2'       })

	aAdd(aRelation, {'ZZO_NMREF3', 'ZZO_NMREF3'       })
	aAdd(aRelation, {'ZZO_TLREF3', 'ZZO_TLREF3'       })

	oModel:SetRelation('ZZODETAIL', aRelation, ZZO->(IndexKey(1)))

	oModel:GetModel('ZZODETAIL'):SetOptional(.T.)
	oModel:GetModel('ZZODETAIL'):SetUniqueLine({'ZZO_COD'})

Return(oModel)

Static Function ViewDef()

	Local oModel     := FWLoadModel('MBZZOCL')
	Local oStruPai   := FWFormStruct(2, cTabPai, {|cCampo|   AllTrim(cCampo) $ cCamposChv})
	Local oStruFilho := FWFormStruct(2, cTabPai, {|cCampo| ! AllTrim(cCampo) $ cCamposChv})
	Local oView      := NIL

	oView := FWFormView():New()
	oView:SetModel(oModel)
	oView:AddField('VIEW_ZZO', oStruPai  , 'ZZOMASTER')
	oView:AddGrid('GRID_ZZO' , oStruFilho, 'ZZODETAIL')

	oView:CreateHorizontalBox('CABEC', 60)
	oView:CreateHorizontalBox('GRID' , 40)
	oView:SetOwnerView('VIEW_ZZO', 'CABEC')
	oView:SetOwnerView('GRID_ZZO', 'GRID')

	oView:EnableTitleView('VIEW_ZZO', 'Dados - Cliente')
	oView:EnableTitleView('GRID_ZZO', 'Informações Adicionais')

Return(oView)
