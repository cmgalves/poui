#Include "Protheus.ch"

User Function MbBrwZBR()

/*/
+----------------------------------------------------------------+
|   Define Array contendo as Rotinas a executar do programa      +
|   ----------- Elementos contidos por dimensao ------------     +
|   1. Nome a aparecer no cabecalho                              +
|   2. Nome da Rotina associada                                  +
|   3. Usado pela rotina                                         +
|   4. Tipo de Transacao a ser efetuada                          +
|      1 - Pesquisa e Posiciona em um Banco de Dados             +
|      2 - Simplesmente Mostra os Campos                         +
|      3 - Inclui registros no Bancos de Dados                   +
|      4 - Altera o registro corrente                            +
|      5 - Remove o registro corrente do Banco de Dados          +
+----------------------------------------------------------------+
/*/
PRIVATE aRotina := { { "Pesquisar","AxPesqui", 0 , 1},;   //"Pesquisar"
{"Relatório de Cortes", "U_MbrFat16",0,1},;
{ "Visualizar","AxVisual", 0 , 2}}

Private aCores :={{ 'ZBR->ZBR_QTDLIB > 0  ' , 'BR_VERDE'},;
			   {'ZBR->ZBR_QTDLIB == 0 '     , 'BR_VERMELHO' }}

Private cFiltro := ''
/*
+----------------------------------------------------------------+
|   Define o cabecalho da tela de atualizacoes                   |
+----------------------------------------------------------------+
*/
Private cCadastro := "Histórico de Cortes MB" 
/*
+----------------------------------------------------------------+
|   Endereca funcao Mbrowse                                      |
+----------------------------------------------------------------+
*/
mBrowse( 6, 1,22,75,"ZBR",,,,,,aCores,,,,,,,,cFiltro)


Return()
