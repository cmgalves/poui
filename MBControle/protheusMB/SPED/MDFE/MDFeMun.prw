#INCLUDE "PROTHEUS.CH"

/*Definir o código do município e trazer automático no momento da seleção da nota na MDF-e.*/
User Function MDFeMun()

Local cEntSai   := PARAMIXB[1] //1-Saída/2-Entrada
Local cSerie    := PARAMIXB[2] //Série da NF
Local cNota     := PARAMIXB[3] //Número da Nota da NF
Local cCliFor   := PARAMIXB[4] //Cliente/Fornecedor
Local cLoja     := PARAMIXB[5] //Loja

SA1->(dbSetOrder(1))
If SA1->(dbSeek(xFilial("SA1")+cCliFor+cLoja))
    cRetMun := SA1->A1_COD_MUN
EndIf

Return cRetMun
