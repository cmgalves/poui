#Include "Totvs.ch"

User function Mt120Brw()

AAdd( aRotina, { 'Documento', "MsDocument('SC7', SC7->(recno()), 4)", 0, 4 } )
AAdd( aRotina, { '[MB] Atualiza Status Pedido', 'U_MbStatSC7()', 0, 4 } )
AAdd( aRotina, { '[MB] Histórico de Status Pedido', 'U_MbBrwZZJ()', 0, 4 } )
AAdd( aRotina, { '[MB] Anexos Pedido', 'U_MbBrwZZK()', 0, 4 } )

Return()
