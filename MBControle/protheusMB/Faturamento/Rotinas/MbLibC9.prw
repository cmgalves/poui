#Include 'TOTVS.CH'

User Function MbLibC9()

dbSelectArea('SC9')
dbSetOrder(1)
If dbSeek(SC5->C5_FILIAL+SC5->C5_NUM)
    While !SC9->(Eof()) .and. SC9->C9_FILIAL+SC9->C9_PEDIDO == SC5->C5_FILIAL+SC5->C5_NUM
        If Empty(SC9->C9_NFISCAL)
            Reclock('SC9',.f.)
            Replace SC9->C9_BLCRED with '  '
            Replace SC9->C9_BLEST with '  '
            MsUnLock('SC9') 
        Endif
        SC9->(dbSkip())
    EndDo
    MsgInfo('Pedido Liberado')
Else
EndIf  
Return()
