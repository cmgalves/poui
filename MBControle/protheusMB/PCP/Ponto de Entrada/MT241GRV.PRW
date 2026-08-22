#include "protheus.ch"
#include "rwmake.ch"



User Function MT241GRV()

	Local cNumDOc  := PARAMIXB[1]
//	Local cCampos  := PARAMIXB[2]
	Local aArea    := Getarea()
	Local cTM	   := '080'

	DbSelectarea ('SD3')
	DbSetOrder(8)  //"D3_FILIAL+D3_DOC+D3_NUMSEQ"

	If SD3->(Dbseek(xFilial('SD3')+cNumDOc))
		while !EOF() .and. SD3->D3_DOC = cNumDOc  // Loop para varrer os itens
			If SD3->D3_TM == cTM
				dbselectarea ('SB2')
				dbsetorder(1)
				Dbseek(xfilial('SB2')+SD3->D3_COD+SD3->D3_LOCAL)
				RecLock("SB2", .F.)
				SB2->B2_ECSALDO += SD3->D3_QUANT
				MsUnlock()
			EndIf
			SD3->(Dbskip())
		EndDo
	EndIf


	restarea(aArea)
return
