#INCLUDE 'TOTVS.CH'

// Programa Desenvolvido para Alteração da Tabela de Preços no Pedido de Venda.
User Function MBTabAlt()

    Local aArea   := FWGetArea()

    Local lRet    := .T. // Variável que Verifica se a Condição Irá Alterar a Tabela de Preço do Pedido de Venda.

    Local cClient := '' // Variável que Armazenará o Cliente do Pedido de Venda.
    Local cLojaCl := '' // Variável que Armazenará a Loja do Cliente do Pedido de Venda.
    Local cPedido := '' // Variável que Armazenará o Número do Pedido de Venda.
    Local cTabPed := '' // Variável que Armazenará a Tabela de Preço do Pedido de Venda.
    Local cMsg    := '' // Variável que Armazenará a Mensagem.
    Local nOpc    := 0  // Variável que Armazenará o que o Usuário Selecionar na Mensagem da Troca da Tabela de Preço.

    Local aPergs  := {}                              // Variável que Armazenará a Pergunta do ParamBox.
    Local cTabPrc := Space(TamSX3('DA0_CODTAB')[01]) // Por Padrão, Pesquisar na DA0 -> Tabela de Preços.
    
    Local aItens := {} // Variável que Armazenará os Itens do Pedido de Venda.

    Local nInici := 0 
    Local nTotal := 0 // Variável que Verificará se Achou Itens no Pedido de Venda.

    DBSelectArea('SC5')
    SC5->(DBSetOrder(1))

    cClient := AllTrim(SC5->C5_CLIENTE)
    cLojaCl := AllTrim(SC5->C5_LOJACLI)
    cPedido := AllTrim(SC5->C5_NUM)
    cTabPed := AllTrim(SC5->C5_TABELA)

    aAdd(aPergs, { 1, 'Escolha a Tabela de Preço', cTabPrc, '', '.T.', 'DA0', '.T.',80, .F. })
    ParamBox(aPergs,  'Informe a Tabela de Preço')

    // Validação se a Tabela de Preço Digitada Existe nas Tabelas de Preço.
    IF ExistCPO('DA0', AllTrim(MV_PAR01))
    
        // Validação se a Tabela de Preço Digitada não é a Mesma do Pedido de Venda.
        IF cTabPed == MV_PAR01
            FWAlertHelp('A Tabela Digitada é a mesma que está Vinculada ao Pedido de Venda','Altere a Tabela de Preço...')
            lRet := .F.
        Else
            cMsg := '<b><h3>A Tabela Digitada foi : ' + cValToChar(MV_PAR01) + '... Deseja Realizar a Troca da Tabela de Preço do Pedido? <br>' + CRLF +;
                    '<center><font color="#FF0000"><h2> Atenção! </h2></font></center>'                                                       + CRLF +;
                    'Essa ação irá alterar a Tabela de Todos os Itens do Pedido...</h3></b>'

            nOpc := Aviso('<center><b><h2><font color="#FF0000"> Plásticos MB </font></h2></b></center>',cMsg, { 'Não', 'Sim' }, 3, '')

            IF nOpc == 2 // Sim.

                DBSelectArea('SC6')
                SC6->(DBSetOrder(1))

                IF SC6->(DBSeek(FWxFilial('SC6') + cPedido ))

                    While SC6->C6_FILIAL == SC5->C5_FILIAL .AND. SC6->C6_NUM == cPedido .AND. SC6->C6_CLI == cClient .AND. SC6->C6_LOJA == cLojaCl .AND. SC6->(!EoF())

                    IF nTotal > 0
                        Reclock('SC5', .F.)
                        M->C5_TABELA := MV_PAR01
                        
                        SC5->(MsUnLock())
                    EndIF

                        nTotal++
                        aAdd(aItens, { SC6->C6_ZTABELA, SC6->C6_PRODUTO, SC6->C6_DESCRI, SC6->C6_QTDVEN, SC6->C6_ZPRCUNI, SC6->C6_VALOR })

                        For nInici := 1 To nTotal
                            DBSelectArea('DA1')
                            DBSetOrder(1) // FILIAL + CODTABELA + CODPRODUTO

                            IF DBSeek((FWxFilial('DA1') + MV_PAR01 + SC6->C6_PRODUTO))

                                Reclock('SC6', .F.)
                                M->C6_ZTABELA := MV_PAR01
                                M->C6_PRODUTO := M->C6_PRODUTO
                                M->C6_QTDVEN  := M->C6_QTDVEN
                                M->C6_ZPRCUNI := DA1->DA1_PRCVEN
                                M->C6_PRCVEN  := DA1->DA1_PRCVEN

                                SC6->(MsUnLock())
                                
                                oGetDad:Refresh()
                            Else
                                //FWAlertHelp('O Pedido de Venda Possui algum Produto que não está na Tabela de Preço informada...','Adicione o Item na Tabela de Preço')
                                //lRet := .F.
                            EndIF

                            SC6->(DBSkip())
                        Next

                    EndDo

                    FWAlertSuccess('A Tabela de Preços do Cabeçalho do Pedido foi Alterada para ' + AllTrim(MV_PAR01))
                    FWAlertSuccess('A Tabela de Preços dos Itens do Pedido foram Alteradas para ' + AllTrim(MV_PAR01) + ' e os preços dos Produtos Recalculados...')

                EndIF
            EndIF
        EndIF
    EndIF

    FWRestArea(aArea)

Return(lRet)
