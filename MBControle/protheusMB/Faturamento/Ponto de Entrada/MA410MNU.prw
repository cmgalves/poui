#include 'protheus.ch'
#include 'parmtype.ch'

user function MA410MNU()

AAdd(aRotina,{ 'Impressão Pedido', 'U_MBRFAT01("DIRETO")', 0,0,0,Nil } )
If (__cUserId $ AllTrim(GETMV("MB_CORTEPV"))) .Or. cUserName == "TIC04"
    aAdd(aRotina,{ 'Corte Pedido' ,"U_MbCutSku()",0,0,0 ,NIL} )
EndIf

aAdd(aRotina,{ 'Geração de Carga' ,"U_MbGrCarga()",0,0,0 ,NIL} )

aAdd(aRotina,{ 'Recalculo Comissao' ,"U_MbCalComis()",0,0,0 ,NIL} )

aAdd(aRotina,{ 'CockPit Pedidos' ,"U_MBPV001()",0,0,0 ,NIL} )

aAdd(aRotina,{ 'Histórico Pedidos' ,"U_MbpvHist()",0,0,0 ,NIL} )

aAdd(aRotina,{ 'Inicia Histórico Pedido' ,"U_MbpvIni()",0,0,0 ,NIL} )

aAdd(aRotina,{ 'Avaliação Pedido' ,"U_MbRegZZ5()",0,0,0 ,NIL} )

If (__cUserId $ AllTrim(GETMV("MB_LIBC5LB")))
    aAdd(aRotina,{ 'Libera Pedido [LB]' ,"U_MbLibLb()",0,0,0 ,NIL} )
EndIf

aAdd(aRotina,{ 'Simulação Aprovação Automática' ,"U_SmlApv()",0,0,0 ,NIL} )
aAdd(aRotina,{ 'Painel Gerêncial Pedido' ,"U_MBPvLbMc()",0,0,0 ,NIL} )

If (__cUserId $ AllTrim(GETNEWPAR("MB_LIBC9PV",'000385/000379/000471')))
    aAdd(aRotina,{ 'Libera Pedido Faturamento' ,"U_MbLibC9()",0,0,0 ,NIL} )
EndIf

aAdd(aRotina,{ 'Agrupa Pedidos' ,"U_MbAgrpPv()",0,0,0 ,NIL } )

Return()
