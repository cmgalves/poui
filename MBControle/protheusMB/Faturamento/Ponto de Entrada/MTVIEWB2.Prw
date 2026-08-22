#Include "Protheus.ch"

User Function MTVIEWB2()

Local lRet := .T.

nTela := Aviso("Seleção de Visualização", "Selecione a opção para visualização.",{"Modelo Padrão","Modelo MB","Visão Gerencial"},3 )

If nTela == 2
    U_MBProdVw()
    lRet := .F.
ElseIf nTela == 3
    U_MBProdGer(SB1->B1_COD)
    lRet := .F.
EndIf

Return(lRet)
