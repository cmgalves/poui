#Include "Totvs.ch"

User function MBC7DtPr()

Local nPosPrf := aScan(aHeader,{|x| AllTrim(x[2]) == "C7_DATPRF"})
Local lRet    := .T.
Local nLinha  := n

If nLinha == 1
    If MsgYesNo('Altera todas previsões de entrega do pedido ?')
        dDtAj := M->C7_DATPRF
        For l := 2 to Len(aCols)
            aCols[l][nPosPrf] := dDtAj
            GetDRefresh()
        next l
    EndIf
EndIf

Return(lRet)
