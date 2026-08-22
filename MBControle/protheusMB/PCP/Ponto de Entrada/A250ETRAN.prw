/*
Ponto Entrada Apos a Inclusao de 
Apontamento Simples
*/
User Function A250ETRAN()

Local nSaldo    := 0
Local lSaldo    := .T.
Private cCod    := SD3->D3_COD
Private cTM     := "580" // Baixa de Antecipacao
Private cLocal  := SD3->D3_LOCAL
Private nQtde   := SD3->D3_QUANT

If !l250Auto
	DbSelectArea("SB2")
	DbSetOrder(1)
	If DBSEEK(xFILIAL("SB2")+cCod+cLocal)
		nSaldo := SB2->B2_ECSALDO
	EndIf
    If nSaldo > 0
        msgalert('Existe saldo antecipado de '+cvaltochar(nSaldo)+ ', e será abatido do apontamento!')
	    
        If nSaldo > nQtde
            lSaldo := fIncMov(cTm, ddataBase, cCod, nQtde, cLocal)		 //Baixa Via Mov Interno e não mais como perda porque estava dando estouro no custo do Produto
            nSaldo := nSaldo - nQtde
        Else
            lsaldo := fIncMov(cTm, ddataBase, cCod, nSaldo, cLocal)		        //Baixa Via Mov Interno e não mais como perda porque estava dando estouro no custo do Produto 
            nSaldo := 0
        EndIf
        If lsaldo
            DBSEEK(xFILIAL("SB2")+cCod+cLocal)
            reclock("SB2",.F.)
            SB2->B2_ECSALDO := nSaldo
            MsUnlock()
        Else
            msgalert('Houve problema para baixar o saldo de '+cvaltochar(nSaldo)+ ', da antecipação !')
        EndIf
	EndIf
EndIf
Return


Static Function fIncMov(cTm, dEmissao, cCod, nQuant, cLocal)
Local aDados := {}	
Local aArea := GetArea()
Local aCabec	:= {}
Local aItens 	:= {}         
Local aLinha 	:= {}


Private lMsErroAuto := .f. 
Private lRet		:= .T.

	
aadd(aCabec,{"D3_TM"		,cTm						,Nil})
aadd(aCabec,{"D3_EMISSAO"	,dEmissao					,Nil})
aadd(aCabec,{"D3_CC"		,""							,Nil})
aadd(aCabec,{"D3_DOC"		,GETSXENUM("SD3","D3_DOC")	,Nil})


aadd(aLinha,{"D3_COD"			,cCod		,Nil})
aadd(aLinha,{"D3_QUANT"			,nQuant		,Nil})
aadd(aLinha,{"D3_LOCAL"			,cLocal		,Nil})
aadd(aLinha,{"D3_LOTECTL"		,""		    ,Nil})


aadd(aItens,aLinha)

MSExecAuto({|x,y,z| MATA241(x,y,z)},aCabec,aItens,3)
If lMsErroAuto  
	lRet := .F.
	DisarmTransaction()
	MostraErro()
Endif

RestArea(aArea)
return lRet 


Static Function VerificaSaldo()
	Local nSaldo := 0

	DbSelectArea("SB2")
	DbSetOrder(1)
	If DBSEEK(xFILIAL("SB2")+M->D3_COD+M->D3_LOCAL )
		nSaldo := SB2->B2_ECSALDO
	EndIf

	If nSaldo > 0
        msgalert('Existe saldo antecipado de '+cvaltochar(nSaldo)+ ', e o mesmo será abatido do apontamento!')
		iF nSaldo <= M->D3_QUANT
			M->D3_PERDA := nSaldo
			M->D3_QUANT -= nSaldo
			reclock("SB2",.F.)
			SB2->B2_ECSALDO := 0
			MsUnlock()
		else
			M->D3_PERDA := M->D3_QUANT
			nSaldo -= M->D3_QUANT
			M->D3_QUANT := 0
			RecLock("SB2", .F.)
			SB2->B2_ECSALDO := nSaldo
			MsUnlock()
		EndIf
	EndIf
Return 
