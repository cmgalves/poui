#include "Protheus.ch"
#include "rwmake.ch"
#Include "Topconn.ch"

user function xfApontaPA(tip)
	local xnQtde		:=	0
	local xnRet			:=	0
	local xcTip			:=	tip
	local xcTipoProd	:=	''
	local xnFator		:=	0
	local xnMDFator		:=	''
	local xcTm			:=	''
	local xnQtdeRet		:=	0

	xnQtdeRet := M->D3_QUANT
	
	SB1->(dbSetOrder(1))
	SB1->(dbGoTop())
	SB1->(dbSeek(xFilial('SB1') + M->D3_COD))
	
	xnFator 	:=	SB1->B1_CONV
	xnMDFator	:=	SB1->B1_TIPCONV
	xcTipoProd	:=	SB1->B1_TIPO
	xcTm		:=	M->D3_TM
	if xcTip == 'p'
		xnRet := M->D3_QUANT
	elseif xcTip == 's'
		if xnMDFator == 'D'
			xnRet := M->D3_QUANT / iif(xnFator == 0, 1, xnFator)
		else
			xnRet := M->D3_QUANT * iif(xnFator == 0, 1, xnFator)
		endif
	endif
	


	if FUNNAME() == 'MATA250' .AND. xcTipoProd == 'PA'
		if __cUserID $ GetMV("MB_APT1013")
			dbSelectArea('SC2')
			SC2->(dbSetOrder(1))
			SC2->(dbGoTop())
			SC2->(dbSeek(xFilial('SC2') + M->D3_OP))
			if xcTip = 's'
				if xnMDFator == 'D'
					xnQtde := (SC2->C2_QUANT - SC2->C2_QUJE) / iif(xnFator == 0, 1, xnFator)
				else
					xnQtde := (SC2->C2_QUANT - SC2->C2_QUJE) * iif(xnFator == 0, 1, xnFator)
				endif
				if xnQtde > 0 
					if xnQtde < M->D3_QTSEGUM
						alert('Qtde apontada maior que saldo de OP')
						xnQtdeRet	:=	0
					else
						if xcTm == '013' .AND. xnQtde == M->D3_QTSEGUM
							alert('Antecipação, não pode encerrar a OP')
							xnQtdeRet	:=	0
						endif
					endif
				endif
			else
				xnQtde := SC2->C2_QUANT - SC2->C2_QUJE
				if xnQtde > 0 
					if xnQtde < M->D3_QUANT
						alert('Qtde apontada maior que saldo de OP')
						xnQtdeRet	:=	0
					else
						if xcTm == '013' .AND. xnQtde == M->D3_QUANT
							alert('Antecipação, não pode encerrar a OP')
							xnQtdeRet	:=	0
						endif
					endif
				endif
			endif
		endif
	endif

Return xnQtdeRet
