#include "Protheus.ch"

User function MT010ALT()

Local aArea:= GetArea()

Local cSeekB1 := SB1->B1_FILIAL+SB1->B1_COD

_aStruSB1  := SB1->(DbStruct())
_aSB1Clone := Array(1,Len(_aStruSB1))
cFilSb1 := "01"

For _ni:=1 To Len(_aStruSB1)
	_cCampo := "SB1->"+_aStruSB1[_ni][1]
	If _cCampo == "SB1->B1_FILIAL"
        _aSB1Clone[1][_ni] :=  cFilSb1
    Else
        _aSB1Clone[1][_ni] :=  &_cCampo
    EndIf
Next _ni

/*
If cFilAnt == "02"
    dbSelectArea('SB1')
    dbSetOrder(1)
    cDescri := SB1->B1_DESC
    If dbSeek('01'+SB1->B1_COD)
        
        RecLock('SB1',.F.)
        Replace SB1->B1_DESC With cDescri
        MsUnlock('SB1')

        dbSeek('02'+SB1->B1_COD)

    EndIf
    RestArea(aArea)
EndIf
*/

Return()
