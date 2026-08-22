#include "totvs.ch""

//----------------------
User Function MT110GRV()
//----------------------

local aAREA := GETAREA()
Local lExp1 := PARAMIXB[1]
If Inclui .or. Altera
    If RecLock("SC1" , .F. )
    SC1->C1_APROV    := 'B'
    EndIf 
EndIf
RESTAREA(aAREA)
Return(.T.)
