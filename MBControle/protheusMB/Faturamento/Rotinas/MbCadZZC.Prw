#Include "Protheus.ch"

User Function MbCadZZC()

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Declaracao de Variaveis                                             ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

/*Private cCadastro := "Cadastro de Porcentagem do Frete"
Private aRotina := {	{"Pesquisar"	,"AxPesqui",0,1} ,;
		            	{"Visualizar"	,"AxVisual",0,2} ,;
       		      		{"Incluir"		,"AxInclui",0,3} ,;
           			  	{"Alterar"		,"AxAltera",0,4} ,;
             			{"Excluir"		,"AxDeleta",0,5} }
Private cDelFunc := ".T." // Validacao para a exclusao. Pode-se utilizar ExecBlock
Private cString := "SZ1"

dbSelectArea(cString)
dbSetOrder(1)
mBrowse( 6,1,22,75,cString)*/

Local cVldAlt := ".T." // Validacao para permitir a alteracao. Pode-se utilizar ExecBlock.
Local cVldExc := ".F." // Validacao para permitir a exclusao. Pode-se utilizar ExecBlock.

Private cString := "ZZC"

dbSelectArea("ZZC")
dbSetOrder(1)

//AxCadastro(cString,"Movimentação de Catalogos MB",cVldExc,cVldAlt, '')
AxCadastro(cString,"Movimentação de Catalogos MB",cVldExc,cVldAlt,/*aRotAdic*/,/*bPre*/,/*bOK*/,{|| U_ZZCATUVND() }) //"Itens de Precificação"

Return()

User Function ZZCAtuVnd()

dbSelectArea('SA3')
dbSetOrder(1)
If dbSeek(xFilial('SA3')+M->ZZC_REPRES)
	RecLock('SA3',.F.)
	Replace SA3->A3_XNUNCAT With SA3->A3_XNUNCAT - M->ZZC_QTD
	MsUnlock('SA3')
	MsgInfo('Alterado Saldo de Catálogos para o vendedor '+SA3->A3_NOME)
EndIf

Return()
