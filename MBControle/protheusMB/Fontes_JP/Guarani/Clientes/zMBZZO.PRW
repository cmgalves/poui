#INCLUDE 'TOTVS.CH'
#INCLUDE 'FWMVCDEF.CH'

User Function zMBZZO()

    Local aArea := FWGetArea()

    Local oDlgAux
    Local nJanAltu   := 80
    Local nJanLarg   := 250
    Local cJanTitulo := 'Informações Adicionais de Clientes'

    oDlgAux := FWDialogModal():New()
    oDlgAux:SetTitle(cJanTitulo)
    oDlgAux:SetSize(nJanAltu, nJanLarg)
    oDlgAux:EnableFormBar(.T.)
    oDlgAux:CreateDialog()
    oDlgAux:CreateFormBar()
    oDlgAux:AddButton('Inserção de Informações Adicionais'    , { || zMBZZOIn() },'Inserção de Informações Adicionais'    ,,.T.,.F.,.T.,)
    oDlgAux:AddButton('Visualização de Informações Adicionais', { || zMBZZOVi() },'Visualização de Informações Adicionais',,.T.,.F.,.T.,)

    oDlgAux:Activate()

    FWRestArea(aArea)

Return()

// Programa Desenvolvido à Pedido de Victor Witzler para Acessar Diretamente à Tela de Contatos Adicionais dos Clientes. (Inserção)
Static Function zMBZZOIn()

    Local aArea    := FWGetArea()
    Local aAreaSA1 := SA1->(FWGetArea())

    FWExecView('Informações Adicionais','MBZZOCL', MODEL_OPERATION_INSERT,, { || .T. } )

    FWRestArea(aAreaSA1)
    FWRestArea(aArea)

Return() 

Static Function zMBZZOVi()

    Local aArea    := FWGetArea()
    Local aAreaSA1 := SA1->(FWGetArea())
    Local aAreaZZO := ZZO->(FWGetArea())

    Local cCodCli := ''
    Local cLojCli := ''

    cCodCli := SA1->A1_COD
    cLojCli := SA1->A1_LOJA

    DBSelectArea('ZZO')
    DBSetOrder(1) // ZZO_FILIAL + ZZO_COD + ZZO_LOJA

    IF DBSeek(FWxFilial('ZZO') + cCodCli + cLojCli)
        FWExecView('Informações Adicionais','MBZZOCL', MODEL_OPERATION_VIEW,, { || .T. } )
    Else
        FWAlertHelp('Cliente não possui informações adicionais cadastradas...','Cadastre as informações adicionais para este cliente.')
    EndIF

    FWRestArea(aAreaZZO)
    FWRestArea(aAreaSA1)
    FWRestArea(aArea)

Return() 
