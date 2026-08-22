#include "Protheus.ch"

User Function MbConsCli()


Local aArea := GetArea()
Local aParam := {}

Private aRotina :=	{{'Pesquisa', "AxPesqui" , 0 , 1},; //"Pesquisar"
						{'Consulta', "FC010CON" , 0 , 2},;  //"Consultar"
						{'Visualiza', "AxVisual" , 0 , 2},;  //"Visualizar"
						{'Imprime', "FC010IMP" , 0 , 2}}   //"Impressao"

Private nOpc := 2

Private cFilCorr := cFilAnt
dbSelectArea('SA1')
dbSetOrder(1)

If Pergunte("FIC010",.T.)
    
    aadd(aParam,MV_PAR01)
    aadd(aParam,MV_PAR02)
    aadd(aParam,MV_PAR03)
    aadd(aParam,MV_PAR04)
    aadd(aParam,MV_PAR05)
    aadd(aParam,MV_PAR06)
    aadd(aParam,MV_PAR07)
    aadd(aParam,MV_PAR08)
    aadd(aParam,MV_PAR09)
    aadd(aParam,MV_PAR10)
    aadd(aParam,MV_PAR11)
    aadd(aParam,MV_PAR12)
    aadd(aParam,MV_PAR13)
    aadd(aParam,MV_PAR14)
    aadd(aParam,MV_PAR15)
    aadd(aParam,MV_PAR16)
    aadd(aParam,MV_PAR17)
    Fc010Con('SA1',SA1->(Recno()),2)

EndIf
RestArea(aArea)

Return()
