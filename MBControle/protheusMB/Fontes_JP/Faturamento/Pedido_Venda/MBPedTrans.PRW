#INCLUDE 'TOTVS.CH'

/* Se o Tipo de Frete for 1, e ou 2... (Frete CIF), Pegamos a Transportadora Principal Cadastrada na CC2,
    Vinculada ao Estado (A1_EST) + Munícipio (A1_COD_MUN). Caso CC2_ZTRANS Estiver Vazia, Trago a Transportadora Padrão MB (000136). */

User Function MBPedTrans()

    Local aArea   := FWGetArea() // Busca à Área da Janela. (SC5)
    Local cCodCli := ''         // Variável Para Armazenar o Código do Cliente no Pedido de Venda.        (C5_CLIENTE) 
    Local cLojCli := ''        // Variável Para Armazenar o Código da Loja do Cliente no Pedido de Venda. (C5_LOJACLI)
    Local cTpFret := ''       // Variável Para Armazenar o Tipo de Frete do Pedido de Venda.              (C5_FRETEMB)
    Local cTransp := ''      // Variável Para Armazenar a Transportada Final do Pedido de Venda.          (C5_TRANSP)

    Local cEstCli := ''  // Variável Para Armazenar o Estado do Cliente.   (A1_EST)
    Local cMunCli := '' // Variável Para Armazenar o Munícipio do Cliente. (A1_COD_MUN)

    Local cNmTran := '' // Variável Para Armazenar o Nome da Transportadora no Pedido de Venda.

    Local lRet    := .T. // Variável Para Armazenar a Saída da Verificação da Transportadora do Pedido de Venda.

    // Selecionando à Tabela de Pedidos de Vendas MB.
    DBSelectArea('SC5')
    DBSetOrder(1) // C5_FILIAL + C5_NUM

    cTpFret := M->C5_FRETEMB // Variável Armazenando o que o Usuário Inserir no Tipo de Frete no Pedido de Venda.

    IF cTpFret == '1' .OR. cTpFret == '2' // Se o Tipo de Frete for 1 ou 2. (Frete CIF)
        cCodCli := M->C5_CLIENTE         // Variável Armazenando o que o Usuário Inserir no Cliente no Pedido de Venda.
        cLojCli := M->C5_LOJACLI        // Variável Armazenando o que o Usuário Inserir na Loja do Cliente no Pedido de Venda.

        // Selecionando à Tabela de Clientes Para Podermos Verificar o Estado + Município do Cliente.
        DBSelectArea('SA1')
        DBSetOrder(1) // A1_FILIAL + A1_COD + A1_LOJA
        IF DBSeek(xFilial('SA1') + cCodCli + cLojCli) // Se Ele Achar Registros no Cadastro de Clientes.
            cEstCli := AllTrim(SA1->A1_EST)      // Variável Armazenando o Estado do Cliente.
            cMunCli := AllTrim(SA1->A1_COD_MUN) // Variável Armazenando o Município do Cliente.

            IF !Empty(AllTrim(cEstCli)) .AND. !Empty(AllTrim(cMunCli)) // Se os Campos Não Estiverem Vazios, ele Buscará na CC2 a Transportada Principal do Estado + Município
                DBSelectArea('CC2')
                DBSetOrder(1) // CC2_FILIAL + CC2_EST + CC2_CODMUN
                DBSeek(xFilial('CC2') + cEstCli + cMunCli)

                cTransp      := CC2->CC2_ZTRANS  // Variável Armazenando à Transportadora Principal do Estado + Município.
                M->C5_TRANSP := cTransp         // O campo do Pedido de Venda Recebendo essa Transportadora Principal.

                DBSelectArea('SA4')
                DBSetOrder(1) // A4_FILIAL + A4_COD
                IF DBSeek(xFilial('SA4') + cTransp)   // Se Encontrar o Código da Transportadora no Cadastro de Transportadoras.
                    cNmTran := AllTrim(SA4->A4_NOME) // Trás o Nome da Transportadora Para à Tela do Pedido de Venda.
                EndIF

                MsgInfo('Transportada Alterada Para ' + cTransp + ' - ' + cNmTran,'Troca de Transportadora - MB') // Mostra a Mensagem na Tela do Pedido de Venda.

            Else
                MsgInfo('O Estado e/ou Munícipio Não Possui Transportada Principal Cadastrada... Inserindo Transportadora Padrão MB', 'Atenção - MB')
            EndIF

        Else
            MsgAlert('Não existe Estado e/ou Munícipio no Cadastro do Cliente.','Atenção - MB')
        EndIF
    Else
        M->C5_TRANSP := SA1->A1_TRANSP // Se o Tipo de Frete for Diferente de 1 ou 2, ele Trará a Transportadora do Cliente.
    EndIF

    FWRestArea(aArea)
    
Return(lRet)
