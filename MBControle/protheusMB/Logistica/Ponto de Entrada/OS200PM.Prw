#Include "Protheus.ch"

User Function OS200PM()

FWMsgRun(, {|| Mb200DelRes() }, "Processando Manutencao de Carga", "Analisando Estoques / Empenhos / Reservas...")        

Return()

Static Function Mb200DelRes()

Local nPosPed := AScan( aHeader ,{|x|Alltrim(x[2])=="DAI_PEDIDO"} )
Local nUsado  := Len(aHeader)+1
Local nElem   := 0

Begin Transaction
For nElem := 1 to Len(aCols)

    If aCols[nElem][nUsado]
        dbSelectArea('SC5')
        dbSetOrder(1)
        If dbSeek(xFilial('SC5')+aCols[nElem][nPosPed])
            RecLock('SC5',.F.)
            Replace SC5->C5_ZCARGA With "      "
            MsUnlock('SC5')
            //Alterando Reservas de estoque...
            dbSelectArea('SC9')
            dbSetOrder(1)
            If dbSeek(xFilial('SC9')+aCols[nElem][nPosPed])
                While !SC9->(Eof()) .And. SC9->C9_FILIAL+SC9->C9_PEDIDO == xFilial('SC6')+aCols[nElem][nPosPed]

                    //ALTERADO POR TIAGO STOCCO - OBIFY TRATAMENTO DA B2 RESERVA - 08-04-22
                    dbSelectArea('SB2')
                    SB2->(dbSetOrder(1))
                    If SB2->(dbSeek(xFilial("SB2")+SC9->C9_PRODUTO+SC9->C9_LOCAL))
                        SB2->(RecLock("SB2",.F.))
                            SB2->B2_RESERVA := SB2->B2_RESERVA-SC9->C9_QTDLIB
                            SB2->B2_RESERV2 := SB2->B2_RESERV2-ConvUm(SC9->C9_PRODUTO,SC9->C9_QTDLIB,0,2)
                            SB2->B2_QPEDVEN := SB2->B2_QPEDVEN+SC9->C9_QTDLIB
                            SB2->B2_QPEDVE2 := SB2->B2_QPEDVE2+ConvUm(SC9->C9_PRODUTO,SC9->C9_QTDLIB,0,2)
                        SB2->(MsUnlock())
                    EndIf            

                    RecLock('SC9',.F.)
                    SC9->(dbDelete())
                    MsUnlock('SC9')

                    SC9->(dbSkip())
                Enddo
            EndIf
        EndIf
    EndIf

Next nElem
End Transaction
Return()
