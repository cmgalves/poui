#include "Protheus.ch"

User Function MC030IDE()

Local aStruc := ParamIXB[1]

Return(aStruc)


User Function MC030GRV()

Local aInfo := ParamIXB[1]

Return()

User Function Mc030Prj()

Local axHeader := ParamIXB[2]
Local axACols  := ParamIXB[3]
Local nLinha := Len(aCols)

If nLinha == 1
    
    Aadd(aXHeader, {"Usuario", 'D3_USUARIO'     , '', 50, 0, , , 'C', 'SD3', ''}) 
    Aadd(aXHeader, {"Log Operação", 'D3_USROPER'     , '', 150, 0, , , 'C', 'SD3', ''}) 
    
    dbSelectArea('SD3')
    dbSetOrder(2)//FILIAL+DOC+COD
    If dbSeek(xFilial('SD3')+Trim(axACols[4])+SB1->B1_COD)
        aAdd(axACols,SD3->D3_USUARIO)
        aAdd(axACols,SD3->D3_USROPER)
    Else
        aAdd(axACols,' ')
        aAdd(axACols,' ')
    EndIf

Else
    dbSelectArea('SD3')
    dbSetOrder(2)//FILIAL+DOC+COD
    If dbSeek(xFilial('SD3')+Trim(axACols[4])+SB1->B1_COD)
        axACols[len(aXHeader)-1]:= SD3->D3_USUARIO
        axACols[len(aXHeader)]:= SD3->D3_USROPER
    Else
        axACols[len(aXHeader)-1]:= ' '
        axACols[len(aXHeader)]:= ' '
    EndIf

EndIf

Return( {axHeader, axACols} )
