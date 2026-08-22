#INCLUDE 'TOTVS.CH'

/* Programa Desenvolvido para Importar à Tabela de Preços (Exclusiva) ao Cadastro de Clientes que Possuem o Estado Vinculado à Ela. 
    User : João Pedro Baldasso - 26/08/2025. (Há Pedido de Lucilene Boneti) */
User Function MBImpTab()

    Local lRet     := .T. // Variável de Retorno para o Usuário.

    Local aRetira  := {}  // Array que Armazenará os Caracteres a Serem Retirados do Campo de Estado ( * ).

    Local cEstado  := ''     // Variável que Armazenará o Estado Vinculado à Tabela de Preços.
    Local cEstExc  := ''    // Variável que Armazenará se a Tabela é Exclusiva de Estados.
    Local cImport  := ''   // Variável que Armazenará o que o Usuário Colocar no Campo de Importação da Tabela.
    Local cTabExp  := '' // Variável que Armazenará a Tabela de Preços que será Importada.

    Local cCliente := ''    // Variável que Armazenará o Cliente com o Estado Igual da Tabela de Preços.
    Local cLojaCli := ''   // Variável que Armazenará a Loja do Cliente com o Estado Igual da Tabela de Preços.
    Local cNomeCli := ''  // Variável que Armazenará o Nome do Cliente.
    Local cEstCli  := '' // Variável que Armazenará o Estado do Cliente com o Estado Igual da Tabela de Preços.

    Local cQry     := ''  // Variável que Armazenará a Query da Procura dos Clientes.
    Local cAlias   := '' // Variável que Armazenará o Alias do DBF que está sendo Trabalhado.

    Local nAtuali  := 0 // Variável que Armazenará Quantos Clientes Foram Atualizados com as Tabelas de Preços.

    DBSelectArea('DA0')
    DBSetOrder(1) // DA0_FILIAL + DA0_CODTAB

    cTabExp  := AllTrim(M->DA0_CODTAB)        // Pega a Tabela de Preços que está sendo Cadastrada/Alterada.
    cEstado  := M->DA0_XUFS                  // Pega o Campo dos Estados.
    cEstExc  := M->DA0_XESTAD               // Pega o Campo de Exclusividade de Estados.
    cImport  := M->DA0_XIMPOR              // Pega o Campo de Importação.

    IF !Empty(cEstado) .AND. cEstExc == 'S' .AND. cImport == 'S' // Condição de Verificação dos Campos Para Importação da Tabela de Preços.

        IF MsgYesNo('Deseja realizar a Importação da Tabela de Preços para todos o(s) Cliente(s) vinculados ao(s) Estado(s) cadastrados?','Importação - Tabela de Preços')

            aRetira := { '*' } 
            cEstado := AllTrim(StrDelChr( cEstado,aRetira )) // Retira o Asterisco (*) do Campo de Estado.

            IF Right(cEstado, 1) == '.' 
                cEstado := SubStr(cEstado, 1, Len(cEstado) - 1) // Retira o Ponto Final (.) do Campo de Estado.
            EndIF

            cEstado := FormatIn(cEstado, '.')

            cQry := " SELECT SA1.A1_COD AS CODIGO, SA1.A1_LOJA AS LOJA, SA1.A1_EST AS ESTADO, SA1.A1_TABELA AS TABPRIN,  " + CRLF
            cQry += "        SA1.A1_TAB1 AS TAB1, SA1.A1_TAB2 AS TAB2, SA1.A1_TAB3 AS TAB3, SA1.A1_TAB4 AS TAB4,         " + CRLF
            CQry += "        SA1.A1_XTAB6 AS TAB6, SA1.A1_XTAB7 AS TAB7, SA1.A1_XTAB8 AS TAB8, SA1.A1_XTAB9 AS TAB9      " + CRLF
            CQry += "   FROM SA1010 SA1 WITH (NOLOCK)                                                                    " + CRLF
            CQry += "       WHERE SA1.D_E_L_E_T_ = '' AND SA1.A1_XCLIS_N IN ('S','R')                                    " + CRLF
            CQry += "       AND SA1.A1_MSBLQL <> '1'                                                                     " + CRLF
            cQry += "       AND SA1.A1_VEND   != '' AND SA1.A1_ULTCOM >= '20240101'                                      " + CRLF
            cQry += "       AND SA1.A1_EST IN " + cEstado + "                                                            " + CRLF 

            CQry += "   ORDER BY SA1.A1_COD, SA1.A1_LOJA, SA1.A1_EST                                                     "       
            
            cAlias := MpSysOpenQuery(CQry)

            While !(cAlias)->(EoF())

                cCliente := (cAlias)->CODIGO
                cLojaCli := (cAlias)->LOJA
                cEstCli  := (cAlias)->ESTADO

                DBSelectArea('SA1')
               // SA1->(DBSetOrder(15)) // (Índice H) -> A1_FILIAL + A1_EST 

                IF SA1->(DBSeek(FWxFilial('SA1') + cCliente + cLojaCli + cEstCli))

                    IF SA1->(RecLock('SA1', .F.))

                        cNomeCli := AllTrim(SA1->A1_NOME)

                        IF Empty(SA1->A1_TABELA)
                            SA1->A1_TABELA := cTabExp 
                        ElseIF Empty(SA1->A1_TAB1) .AND. (cTabExp != SA1->A1_TABELA)
                            SA1->A1_TAB1 := cTabExp 
                        ElseIF Empty(SA1->A1_TAB2) .AND. (cTabExp != SA1->A1_TABELA) .AND. (cTabExp != SA1->A1_TAB1)
                            SA1->A1_TAB2 := cTabExp 
                        ElseIF Empty(SA1->A1_TAB3) .AND. (cTabExp != SA1->A1_TABELA) .AND. (cTabExp != SA1->A1_TAB1) .AND. (cTabExp != SA1->A1_TAB2)
                            SA1->A1_TAB3 := cTabExp
                        ElseIF Empty(SA1->A1_TAB4) .AND. (cTabExp != SA1->A1_TABELA) .AND. (cTabExp != SA1->A1_TAB1) .AND. (cTabExp != SA1->A1_TAB2) .AND. (cTabExp != SA1->A1_TAB3)
                            SA1->A1_TAB4 := cTabExp
                        ElseIF Empty(SA1->A1_XTAB6) .AND. (cTabExp != SA1->A1_TABELA) .AND. (cTabExp != SA1->A1_TAB1) .AND. (cTabExp != SA1->A1_TAB2) .AND. (cTabExp != SA1->A1_TAB3) .AND. (cTabExp != SA1->A1_TAB4)
                            SA1->A1_XTAB6 := cTabExp
                        ElseIF Empty(SA1->A1_XTAB7) .AND. (cTabExp != SA1->A1_TABELA) .AND. (cTabExp != SA1->A1_TAB1) .AND. (cTabExp != SA1->A1_TAB2) .AND. (cTabExp != SA1->A1_TAB3) .AND. (cTabExp != SA1->A1_TAB4) .AND. (cTabExp != SA1->A1_XTAB6)
                            SA1->A1_XTAB7 := cTabExp
                        ElseIF Empty(SA1->A1_XTAB8) .AND. (cTabExp != SA1->A1_TABELA) .AND. (cTabExp != SA1->A1_TAB1) .AND. (cTabExp != SA1->A1_TAB2) .AND. (cTabExp != SA1->A1_TAB3) .AND. (cTabExp != SA1->A1_TAB4) .AND. (cTabExp != SA1->A1_XTAB6) .AND. (cTabExp != SA1->A1_XTAB7)
                            SA1->A1_XTAB8 := cTabExp
                        ElseIF Empty(SA1->A1_XTAB9) .AND. (cTabExp != SA1->A1_TABELA) .AND. (cTabExp != SA1->A1_TAB1) .AND. (cTabExp != SA1->A1_TAB2) .AND. (cTabExp != SA1->A1_TAB3) .AND. (cTabExp != SA1->A1_TAB4) .AND. (cTabExp != SA1->A1_XTAB6) .AND. (cTabExp != SA1->A1_XTAB7) .AND. (cTabExp != SA1->A1_XTAB8)
                            SA1->A1_XTAB9 := cTabExp
                        EndIF

                        nAtuali++

                        SA1->(MsUnLock())

                        FWMsgRun(NIL, { || }, 'Realizando Importação da Tabela de Preços para os Clientes...','Processando')

                    EndIF
                    
                EndIF

                (cAlias)->(DBSkip())

            EndDo

            FWAlertSuccess('Importação de Tabelas Realizada com Sucesso.' + CRLF + 'Total de Clientes Atualizados : ' + AllTrim(Str(nAtuali)),'Importação - Tabela de Preços')

        Else
            FWAlertExitPage('A Importação da Tabela de Preço não foi Realizada para o Cadastro de Clientes','Atenção - Importação Tabela de Preços')
        EndIF

    EndIF

Return(lRet)

/* Após Toda Essa Rotina, se o lRet for .T. , a Importação Será Feita ao Cadastro do(s) Cliente(s) e Depois Realizamos o SQL no Guarani 
    Para à Tabela de Preços Aparecer Para os Representantes... */
