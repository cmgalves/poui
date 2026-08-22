#INCLUDE 'TOTVS.CH'
#INCLUDE 'FWMVCDEF.CH'

/* Programa Desenvolvido Para que na Hora do Cadastro do Produto, Abra Diretamente a Rotina de Inclusão / Visualização dos Produtos com Segregação Por meio da FWExecView.
    Dev : João Pedro Baldasso - 01/10/2025 */
User Function zMBPrSg()

    Local aArea      := FWGetArea()

    Local oDlgAux    := NIL
    Local nJanAltu   := 80
    Local nJanLarg   := 250
    Local cJanTitulo := 'Segregações - Produto' 

    oDlgAux := FWDialogModal():New()
    oDlgAux:SetTitle(cJanTitulo)
    oDlgAux:SetSize(nJanAltu, nJanLarg)
    oDlgAux:EnableFormBar(.T.)
    oDlgAux:CreateDialog()
    oDlgAux:CreateFormBar()
    oDlgAux:AddButton('Inserção de Segregações'    , { || zMBInPSg() },'Inserção de Segregações'    ,,.T.,.F.,.T.,)
    oDlgAux:AddButton('Visualização de Segregações', { || zMBViPSg() },'Visualização de Segregações',,.T.,.F.,.T.,)

    oDlgAux:Activate()

    FWRestArea(aArea)

Return()

// Função Desenvolvida Para Acessar Diretamente à Inserção de Segregações - Produtos.
Static Function zMBInPSg()

    Local aArea    := FWGetArea()
    Local aAreaSB1 := SB1->(FWGetArea())

    FWExecView(, 'MBSgPro', MODEL_OPERATION_INSERT,, { || .T. } )

    FWRestArea(aAreaSB1)
    FWRestArea(aArea)

Return()

Static Function zMBViPSg()

    Local aArea    := FWGetArea()
    Local aAreaSB1 := SB1->(FWGetArea())
    Local aAreaZZM := ZZM->(FWGetArea())

    Local cProduto := ''

    cProduto := SB1->B1_COD

    DBSelectArea('ZZM')
    DBSetOrder(1) // ZZM_FILIAL + ZZM_CODPAI 

    IF ZZM->(MsSeek(FWxFilial('ZZM') + cProduto ))
        FWExecView(, 'MBSgPro', MODEL_OPERATION_VIEW,, { || .T. } )
    Else
        FWAlertHelp('O Produto Não Possui Segregações Cadastradas...','Cadastre as Segregações para esse Produto.')
    EndIF

    FWRestArea(aAreaZZM)
    FWRestArea(aAreaSB1)
    FWRestArea(aArea)

Return()
