#include "RWMAKE.CH"

/*ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณA410CONS  บAutor  ณClaudio Alves       บ Data ณ  20/03/2014 บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณLibera็ใo de Pedidos                                        บฑฑ
ฑฑบ          ณ                                                            บฑฑ	
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณSIGAFAT                                                     บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿*/

User Function A410CONS()

Local aBotoes:={}

AAdd(aBotoes,{ "NOTE", {|| Processa({|| U_MBRFAT01("DIRETO")},"Dados do Pedido","Processando...") }, "Impressใo Pedido" } )
AAdd(aBotoes,{ "NOTE", {|| Processa({|| U_xfItemPed('REFAZ','')},"Dados do Pedido","Processando...") }, "Refaz Valores" } )
AAdd(aBotoes,{ "NOTE", {|| Processa({|| U_MBCutSKU()},"Corte de Pedido","Processando...") }, "Corte Pedido" } )
AAdd(aBotoes,{ "NOTE", {|| Processa({|| U_MbpvHist()},"Hist๓rico Pedido","Processando...") }, "Hist๓rico Pedido" } )

AAdd(aBotoes,{ "NOTE", {|| Processa({|| U_MbProdVw()},"Consulta Produto","Processando...") }, "Consulta Produto" } )
AAdd(aBotoes,{ "NOTE", {|| Processa({|| U_MbConsCli()},"Consulta Cliente","Processando...") }, "Posicao Cliente" } )
AAdd(aBotoes,{ "NOTE", {|| Processa({|| U_MbImpPv01()},"Importa Planilha Pedido","Processando...") }, "Importa Planilha Pedido" } )

// Programa Desenvolvido para Edi็ใo da Tabela de Pre็o no Pedido de Venda - Joใo Pedro Baldasso.
aAdd(aBotoes, { 'NOTE', { ||  U_MBTabAlt()}, '* Altera Tabela de Pre็o' })

Return(aBotoes)	
