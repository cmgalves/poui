#INCLUDE 'PROTHEUS.CH'
#INCLUDE 'RWMAKE.CH'
#INCLUDE 'TOPCONN.CH'
#INCLUDE 'TBICONN.CH'

// Programa Desenvolvido por JP - Realiza a Movimentação de Estoque dos Produtos Filhos Para o Produto Pai.
User Function MBTcProd()

    Local aArea      := FWGetArea() 

    Local aAreaSB1	 :=	SB1->(GetArea())
	Local aAreaSC5	 :=	SC5->(GetArea())
	Local aAreaSC9	 :=	SC9->(GetArea())
	Local aAreaSC6	 :=	SC6->(GetArea()) 
    
    Local aPedidos   := {}     // Armazena Pedidos Únicos Da Carga.
    Local aItens     := {}     // Armazena Pedido | Produto | Quantidade.
    Local aAuto      := {}     // Armazena Cabeçalho da SD3 (Transferência de Produtos).
    Local aLinha     := {}     // Armazena Itens da SD3 (Transferência de Produtos).
    
    Local nAtual     := 0      // Contador de Pedidos.
    Local nX         := 0      // Contador de Loops.
    Local nY         := 0      // Contador de Loops.
    Local nTotal     := 0      // Quantidade Total a Transferir.
    Local _nQtd      := 0      // Quantidade Total De Cada Produto.

    Local lRet       := .T.    // Indica sucesso da rotina.

    Local cDoc       := ''     // Armazena o Documento da Transferência dos Produtos.
    Local cProdOri   := ''     // Produto Filho (Segregação).
    Local _cLocOri   := '10'   // Armazém Origem.
    Local _cLocDes   := '10'   // Armazém Destino.
    Local _cEndOri   := ''     // Endereço Origem.
    Local _cEndDes   := ''     // Endereço Destino.
    Local cListPed   := ''     // Lista de Pedidos.
    Local cListItens := ''     // Lista de Produtos e Quantidades.
    Local cQuery     := ''     // Query para Excluir os Itens do Pedido.
    Local cAliasQry  := ''     // Alias da Query.

    Private lMsErroAuto := .F. // Verifica se a Transferência irá ser Realizada.
 
    DBSelectArea('SC5')
	DBSetOrder(1)
	DBGoTop()

	IF MsSeek(xFilial('SC5') + SC9->C9_PEDIDO)

		DBSelectArea('SC6') 
		DBSetOrder(1)
		DBGoTop()

		IF MsSeek(xFilial('SC6') + SC9->C9_PEDIDO)

			// Loop Pelos Itens do Pedido.
			While !SC6->(EoF()) .AND. SC6->C6_FILIAL == xFilial('SC6') .AND. SC6->C6_NUM == SC9->C9_PEDIDO .AND. SC6->C6_NUM == SC5->C5_NUM
				nAtual++

                // Evita Duplicar Pedidos.
                IF AScan(aPedidos, SC6->C6_NUM) == 0
                    aAdd(aPedidos, SC6->C6_NUM)
                EndIF

                // Verifica se o Produto é Filho (Segregação).
                DBSelectArea('SB1')
                DBSetOrder(1)

                IF MsSeek(xFilial('SB1') + SC6->C6_PRODUTO)

                    IF SB1->B1_XCOMPED == 'S'
                        aAdd(aItens, { SC6->C6_NUM, SC6->C6_PRODUTO, SC6->C6_QTDVEN })
                        nTotal += SC6->C6_QTDVEN
                    EndIF

                EndIF

				SC6->(DBSkip())
			EndDo

            // Monta Lista de Pedidos e Itens.
            For nX := 1 To Len(aPedidos)
                cListPed += 'Pedido: ' + AllTrim(aPedidos[nX]) + CRLF

                For nY := 1 To Len(aItens)
                    IF aItens[nY][1] == aPedidos[nX]
                        cListItens += 'Produto: ' + AllTrim(aItens[nY][2]) + ' - Qtde: ' + AllTrim(Str(aItens[nY][3],10)) + CRLF
                    EndIF
                Next
                cListItens += CRLF
            Next

            cListItens += 'Total : ' + AllTrim(Str(nTotal, 10)) + ' Peças.' + CRLF

            // Pergunta se Deseja Transferir as Quantidades Para o Item Pai.
			IF MsgYesNo(cListPed + CRLF + cListItens + CRLF + '<h4>Deseja Transferir a Quantidade Total para o Produto Pai ?</h4>', 'Segregação - Plásticos MB')

                // Inicia Transação de Transferência.
                BeginTran()

                cDoc := 'TM' + SC9->C9_PEDIDO
                aAdd(aAuto, { cDoc, dDatabase } )

                // Preenche Itens para a Transferência.
                For nY := 1 To Len(aItens)

                    cProdOri := aItens[nY][2]
                    _nQtd    := aItens[nY][3]

                    // Cria Saldo do Produto Pai, Caso não Tenha na SB2.
                    DBSelectArea('SB2')
                    DBSetOrder(1)
                    DBGoTop()

                    IF !MsSeek(xFilial('SB2') + PADR(SB1->B1_XPAI, GetSX3Cache('B2_COD', 'X3_TAMANHO')) + PADR(_cLocDes, GetSX3Cache('B2_LOCAL','X3_TAMANHO')))
                        CriaSB2(SB1->B1_XPAI, _cLocDes)
                    EndIF

                    DBSelectArea('SB1')
                    DBSetOrder(1)
                    DBGoTop()

                    IF MsSeek(xFilial('SB1') + AvKey(cProdOri, 'B1_COD') + AvKey(SB1->B1_XPAI, 'B1_COD')) // Verifica se Existe o Produto Filho + Produto Pai na SB1.

                        aLinha := {} // Limpeza do Array Antes do Próximo Item.

                        aAdd(aLinha, { 'ITEM' , StrZero(nX, 3) , NIL })

                        // Origem do Produto.
                        SB1->(MsSeek(xFilial('SB1') + PADR(cProdOri, TAMSX3('D3_COD') [1] )))

                        aAdd(aLinha, { 'D3_COD'     , cProdOri                                , NIL }) // Código do Produto Origem.
                        aAdd(aLinha, { 'D3_DESCRI'  , SB1->B1_DESC                            , NIL }) // Descrição do Produto Origem.
                        aAdd(aLinha, { 'D3_UM'      , SB1->B1_UM                              , NIL }) // Unidade de Medida do Produto Origem.
                        aAdd(aLinha, { 'D3_LOCAL'   , _cLocOri                                , NIL }) // Armazém Origem do Produto.
                        aAdd(aLinha, { 'D3_LOCALIZ' , PADR(_cEndOri, TamSX3('D3_LOCALIZ')[1]) , NIL }) // Endereço de Origem do Produto.

                        // Destino do Produto.
                        SB1->(MsSeek(xFilial('SB1') + PADR(cProdOri, TAMSX3('D3_COD') [1] )))

                        aAdd(aLinha, { 'D3_COD'     , SB1->B1_XPAI                            , NIL }) // Código do Produto Destino.
                        aAdd(aLinha, { 'D3_DESCRI'  , SB1->B1_DESC                            , NIL }) // Descrição do Produto Destino.
                        aAdd(aLinha, { 'D3_UM'      , SB1->B1_UM                              , NIL }) // Unidade de Medida do Produto Destino.
                        aAdd(aLinha, { 'D3_LOCAL'   , _cLocDes                                , NIL }) // Armazém Destino do Produto.
                        aAdd(aLinha, { 'D3_LOCALIZ' , PADR(_cEndDes, TamSX3('D3_LOCALIZ')[1]) , NIL }) // Endereço de Destino do Produto.

                        aAdd(aLinha, { 'D3_NUMSERI' , ''                                      , NIL })
                        aAdd(aLinha, { 'D3_LOTECTL' , ''                                      , NIL })
                        aAdd(aLinha, { 'D3_NUMLOTE' , ''                                      , NIL })
                        aAdd(aLinha, { 'D3_DTVALID' , ''                                      , NIL })
                        aAdd(aLinha, { 'D3_POTENCI' , 0                                       , NIL })
                        aAdd(aLinha, { 'D3_QUANT'   , _nQtd                                   , NIL })
                        aAdd(aLinha, { 'D3_QTSEGUM' , ConvUM(SB1->B1_XPAI, _nQtd, 0, 2)       , NIL })
                        aAdd(aLinha, { 'D3_ESTORNO' , ''                                      , NIL })
                        aAdd(aLinha, { 'D3_NUMSEQ'  , ''                                      , NIL })
                        aAdd(aLinha, { 'D3_LOTECTL' , ''                                      , NIL }) 
                        aAdd(aLinha, { 'D3_NUMLOTE' , ''                                      , NIL })
                        aAdd(aLinha, { 'D3_DTVALID' , ''                                      , NIL })
                        aAdd(aLinha, { 'D3_ITEMGRD' , ''                                      , NIL })
                        aAdd(aLinha, { 'D3_CODLAN'  , ''                                      , NIL })
                        aAdd(aLinha, { 'D3_CODLAN'  , ''                                      , NIL })

                        aAdd(aAuto, aLinha)
                    EndIF
                Next

                MSExecAuto({ |x,y| Mata261(x,y) }, aAuto, 3) // 3 - Incluir.

                // Finaliza à Transação de Transferência.
                IF lMsErroAuto
                    DisarmTransaction()
                    MostraErro()
                    lRet := .F.
                Else
                    FWAlertSuccess('Transferência realizada com sucesso!' + CRLF + 'Documento: ' + cDoc, 'Transferência - Segregação Plásticos MB')
                    lRet := .T.
                EndIF

                EndTran()
                MsUnlockAll()
            Else
                lRet := .F.
                FWAlertExitPage('Transferência não realizada.', 'Segregação - Plásticos MB')

            EndIF
		EndIF 

        /* Aqui Excluímos os Itens Filhos do Pedido de Venda.
            OBS : Não Fiz por ExecAuto (Mata410), pois há Customizações na Rotina, Então, "Forçamos" via Delete no Banco. */

        // Loop Pelos Itens do Pedido.
		While !SC6->(EoF()) .AND. SC6->C6_FILIAL == xFilial('SC6') .AND. SC6->C6_NUM == SC9->C9_PEDIDO .AND. SC6->C6_NUM == SC5->C5_NUM

            nAtual++

            // Evita Duplicar Pedidos.
            IF AScan(aPedidos, SC6->C6_NUM) == 0
                aAdd(aPedidos, SC6->C6_NUM)
            EndIF

            // Verifica se o Produto é Filho (Segregação).
            DBSelectArea('SB1')
            DBSetOrder(1)

            IF MsSeek(xFilial('SB1') + SC6->C6_PRODUTO)

                IF SB1->B1_XCOMPED == 'S'       
                    cQuery := " UPDATE FROM SC6010                                       " + CRLF
                    cQuery += "     SET D_E_L_E_T_ = '*'                                 " + CRLF 
                    cQuery += "     WHERE C6_FILIAL = '" + SC6->C6_FILIAL + "'           " + CRLF
                    cQuery += "     AND C6_NUM = '" + SC6->C6_NUM + "'                   " + CRLF
                    cQuery += "     AND C6_ITEM = '" + AllTrim(Str(SC6->C6_ITEM,3)) + "' " 
                    
                    TcSqlExec(cQuery)       
                EndIF

            EndIF

			SC6->(DBSkip())

        EndDo

	EndIF

    FWRestArea(aArea)
    FWRestArea(aAreaSB1)
    FWRestArea(aAreaSC5)
    FWRestArea(aAreaSC6)
    FWRestArea(aAreaSC9)

Return(lRet)
