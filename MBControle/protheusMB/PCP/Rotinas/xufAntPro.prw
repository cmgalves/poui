#include "Protheus.ch"
#include "rwmake.ch"
#Include "Topconn.ch"

User Function xufAntPro()

	if __cUserID $ GetMV("MB_APT1013")
		if M->D3_TM == "013"
			if MsgBox('CONFIRMA SE O LANÇAMENTO É ANTECIPAÇÃO!!!', 'AVISO MB', 'YESNO')
				Return .T.
			Else
				M->D3_TM := '   '
			endif
			//		Alert('CONFIRMA SE O LANÇAMENTO É ANTECIPAÇÃO!!!', 'AVISO MB')
		Elseif M->D3_TM == "010"
			if MsgBox('CONFIRMA SE O LANÇAMENTO É PRODUÇÃO!!!', 'AVISO MB', 'YESNO')
				Return .T.
			Else
				M->D3_TM := '   '
			endif
			//		Alert('CONFIRMA SE O LANÇAMENTO É PRODUÇÃO!!!', 'AVISO MB')
		endif
	Elseif !(__cUserID $ GetMV("MB_APT1013")) .AND. M->D3_TM == "013"
		MsgBox('USUÁRIO SEM ACESSO PARA ANTECIPAÇÕES', 'AVISO MB')
		Return .F.
	endif


Return .T.
