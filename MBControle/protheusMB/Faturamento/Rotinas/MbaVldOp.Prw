#include "Protheus.ch"

User Function MbVldBon()

Local lRet := .T.

If (M->C5_ZZTPOPER == "04" .and. Empty(M->C5C5_XTPBONI))
    MsgAlert('Obritarório informar o tipo de bonificação para o pedido','Controle de Pedidos MB')
    lRet := .F.
EndIf

Return(lRet)
