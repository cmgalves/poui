#Include "Totvs.ch"

User Function MA120BUT() 

Local aButtons := {} // Botoes a adicionar

aadd(aButtons,{'BUDGETY',    {|| U_MyProgram()},'Consulta Aprovacao','Consulta Aprovacao'}) 
aadd(aButtons,{ 'NOTE'   ,{||  U_Desconto() },'Anexos','Anexos' } )

Return (aButtons )
