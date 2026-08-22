#Include "Protheus.ch"

User Function MbBrwZBD()
aCores := {}
cFiltro := ''
cCadastro := 'RC X Tabelas MB - Guarani X ERP'
Private aRotina := {	{"Pesquisar"	,"AxPesqui",0,1} ,;
		            	{"Visualizar"	,"AxVisual",0,2} ,;
       		      		{"Incluir"		,"AxInclui",0,3} ,;
           			  	{"Alterar"		,"AxAltera",0,4} ,;
             			{"Excluir"		,"AxDeleta",0,5} }

mBrowse( 6, 1,22,75,"ZBD",,,,,,aCores,,,,,,,,cFiltro)

Return()
