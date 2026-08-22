#INCLUDE "RWMAKE.CH"
#INCLUDE "protheus.CH"
#include 'parmtype.ch'
#INCLUDE 'topconn.ch'
#INCLUDE 'tbiconn.ch'

USER FUNCTION postserasa(cCliente,cLoja,cCgc)

	local cUrl := ""
	local cPostParms := ""
	local aHeadStr := ""
	local cHeaderGet := ""
	local cRetPost := ""
	Local aRet := {}
	Local _nX	:= 0
	Local _nY	:= 0
	Local nValScore 	:= 0
	Local nLimitCred 	:= 0
	Local nCapSocial	:= 0
	Local nValRefin		:= 0
	Local nQTDRefin		:= 0
	Local nValPefin		:= 0
	Local nQTDPefin		:= 0
	Local nValDivid		:= 0
	Local nQTDDivid		:= 0
	Local nValJudic		:= 0
	Local nQTDJudic		:= 0
	Local nValFalenc	:= 0
	Local nQTDFalenc	:= 0
	Local nValProt		:= 0
	Local nQTDProt		:= 0
	Local nQtdCheques	:= 0
	Local nQtdRecheq	:= 0
	Local nPercTit		:= 0
	Local cMsgFin		:= ""
	Local cMsgRet		:= ""
	Local cMsgAlerta	:= ""
	Local cOBS			:= "Socios: "
	Local cResumo		:= "Resumo: "
	Local cPefin		:= "Pefin: "
	Local cRefin		:= "Refin: "
	Local cDivVenc		:= "Dividas Venc: "
	Local cProtest		:= "Protestos: "
	Local cCheques		:= "Cheques: "
	Local dDataEnt		:= stod('//')
	Local cPswSera      := AllTrim(GetNewPar('MV_PSWSERA',''))
	Local cUsrSera      := AllTrim(GetNewPar('MV_USRSERA',''))


	Default cCliente := ""
	Default cLoja := ""
	Default cCgc := ""
	
	Private cRetPost := ''

	//cUrl := "https://mqlinuxext-2.serasa.com.br/Homologa/consultahttps?p=02139951mbplas@2"+escape("        IP20RPMES2        "+"000000112"+"22N            132E                                                                                    HPJ8                                                                                                                                                                                                                                                                 H")
	//cUrl := "https://sitenet43-2.serasa.com.br/Prod/consultahttps?p=32396437"+cPswSera+escape("        IP20RPMES2        "+"0"+substr(alltrim(cCgc),1,8)+"22N            132E                                                                                    HPJ8                                                                                                                                                                                                                                                                 H                                                                                                                      S")
	cUrl := "https://sitenet43-2.serasa.com.br/Prod/consultahttps?p="+cUsrSera+cPswSera+escape("        IP20RPMES2        "+"0"+substr(alltrim(cCgc),1,8)+"22N            132E                                                                                    HPJ8                                                                                                                                                                                                                                                                 H                                                                                                                      S")

	aHeadStr := {}

	//cRetPost := HTTPPost(cUrl, /*cGetParms*/, cPostParms, /*nTimeOut*/, aHeadStr, @cHeaderGet)
	FWMsgRun(, {|| cRetPost := HTTPPost(cUrl, /*cGetParms*/, cPostParms, /*nTimeOut*/, aHeadStr, @cHeaderGet) }, "Processando", "Realizando Consulta On-Line Serasa...")

	If !empty(cRetPost)
		GravaRet(cRetPost,cCgc)
	EndIf

	aRet := Separa(cRetPost,'#L',.f.)

	If Len(aret)== 1 .And. "PASSWORD INVAL" $ aRet[1]
		Conout('Falha de autenticação no serviço Serasa.')
		MsgInfo('Problema de autenticação na API Serasa.')
		Return()
	else
		Conout('[API Serasa] Retorno Ok na API!'+cPswSera)
	EndIf

	DbSelectArea( "SZQ" )
	DbSetOrder(1)
	RecLock("SZQ",.T.)
	SZQ->ZQ_FILIAL := xFILIAL( "SZQ" )
	SZQ->ZQ_CLIENTE := cCliente
	SZQ->ZQ_LOJA	:= cLoja
	SZQ->ZQ_DATA	:= dDataBase
	SZQ->ZQ_CPFCNPJ := substr(alltrim(cCgc),1,8)

	For _nX := 1 to len(aRet)
		If SUBSTR(aRet[_nX],1,6) == '010000'//situação CNPJ

			cSituac	:= ALLTRIM(SUBSTR(aRet[_nX],187))
			SZQ->ZQ_SITUAC	:= cSituac

		ElseIf SUBSTR(aRet[_nX],1,6) == '010105'//data fundação

			dDataFun	:= sTod(SUBSTR(aRet[_nX],07,8))
			SZQ->ZQ_DTFUND	:= dDataFun

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'070109' //valor score

			nValScore += val(SUBSTR(aRet[_nX],23,4))
			SZQ->ZQ_SCORE	:= nValScore

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'560102' //valor limite credito

			nLimitCred += val(SUBSTR(aRet[_nX],21,13))
			SZQ->ZQ_LIMCRED	:=  IIF (nLimitCred < 10, 0, nLimitCred)

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'010108' //valor capital social

			nCapSocial	+= val(SUBSTR(aRet[_nX],15,13))
			SZQ->ZQ_VALCAP	:= nCapSocial

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'010109' //Detalhes dos Sócios

			cPaisOri	:= 	SUBSTR(aRet[_nX],88,12) //Pais origem
			dDataEnt	:= 	iif (dDataEnt > STOD(SUBSTR(aRet[_nX],104,08)),dDataEnt,STOD(SUBSTR(aRet[_nX],104,08)))//data entrada
			cOBS 		+= +CRLF
			cOBS 		+=	"Nome: " +alltrim(SUBSTR(aRet[_nX],23,65))+" | CPF: "+iif (alltrim(SUBSTR(aRet[_nX],07,01)) =='F',Transform(alltrim(SUBSTR(aRet[_nX],08,09))+alltrim(SUBSTR(aRet[_nX],21,02)),"@R 999.999.999-99"),alltrim(SUBSTR(aRet[_nX],08,15)));
						+" | Data de Entrada: "+SUBSTR(aRet[_nX],110,2)+"/"+SUBSTR(aRet[_nX],108,2)+"/"+SUBSTR(aRet[_nX],104,4)
			SZQ->ZQ_PAIS := cPaisOri
			SZQ->ZQ_DTENTR	:= dDataEnt
			SZQ->ZQ_DTCONTR := dDataEnt

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'040102' //Vlr Refin

			nValRefin := val(SUBSTR(aRet[_nX],234,13)) //VALOR TOTAL Refin
			nQTDRefin :=  val(SUBSTR(aRet[_nX],07,09)) //QTD PEFIN
			SZQ->ZQ_REFIN  := nValRefin
			SZQ->ZQ_QTREFIN := nQTDRefin
			cRefin 		+= +CRLF
			cRefin += 'Data: '+alltrim(SUBSTR(aRet[_nX],25,8)) +'   Modalidade: '+alltrim(SUBSTR(aRet[_nX],33,12))+'   Valor: '+alltrim(cvaltochar(val(SUBSTR(aRet[_nX],46,13))))+'   Origem:'+alltrim(SUBSTR(aRet[_nX],75,20))

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'040101' //Vlr Pefin

			nValPefin := val(SUBSTR(aRet[_nX],234,13)) //VALOR TOTAL Pefin
			nQTDPefin := val(SUBSTR(aRet[_nX],07,09)) //QTD PEFIN
			SZQ->ZQ_PEFIN  := nValPefin
			SZQ->ZQ_QTPEFIN := nQTDPefin
			cPefin 		+= +CRLF
			cPefin += 'Data: '+alltrim(SUBSTR(aRet[_nX],25,8)) +'   Modalidade: '+alltrim(SUBSTR(aRet[_nX],33,12))+'   Valor: '+alltrim(cvaltochar(val(SUBSTR(aRet[_nX],46,13))))+'   Origem:'+alltrim(SUBSTR(aRet[_nX],75,20))

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'040701' //Dividas vencidas

			nValDivid += val(SUBSTR(aRet[_nX],42,13)) //VALOR TOTAL Dividas vencidas
			nQTDDivid := val(SUBSTR(aRet[_nX],07,09))
			//SZQ->ZQ_DIVVENC := nValDivid
			SZQ->ZQ_QTDIVVE := nQTDDivid
			cDivVenc 		+= +CRLF
			cDivVenc += 'Data: '+alltrim(SUBSTR(aRet[_nX],16,08))+'   Modalidade: '+alltrim(SUBSTR(aRet[_nX],24,15))+'   Valor: '+alltrim(cValTochar(val(SUBSTR(aRet[_nX],42,13))))

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'040401' //Ação jucidial

			nValJudic += val(SUBSTR(aRet[_nX],48,13)) //VALOR TOTAL Ação jucidial
			nQTDJudic++
			SZQ->ZQ_QTACOED := nQTDJudic
			//SZQ->ZQ_ACOES  := nValJudic

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'040501' //Falencia

			//nValFalenc += val(SUBSTR(aRet[_nX],07,02)) //VALOR TOTAL Falencia
			nQTDFalenc++
			SZQ->ZQ_FALENCI := nValFalenc
			SZQ->ZQ_QTFALEN := nQTDFalenc

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'040301' //Protestos

			nValProt += val(SUBSTR(aRet[_nX],27,13)) //VALOR TOTAL Protestos
			nQTDProt := val(SUBSTR(aRet[_nX],07,09))
			//SZQ->ZQ_PROTEST := nValProt
			SZQ->ZQ_QTPROTE := nQTDProt
			cProtest 		+= +CRLF
			cProtest += 'Data: '+alltrim(SUBSTR(aRet[_nX],16,08))+'   Valor: '+alltrim(cvaltochar(val(SUBSTR(aRet[_nX],27,13))))+'   Cartorio: '+alltrim(SUBSTR(aRet[_nX],40,02))+'   Cidade/UF: '+alltrim(SUBSTR(aRet[_nX],42,30))+alltrim(SUBSTR(aRet[_nX],72,02))

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'040901' //Cheques

			nQtdCheques += val(SUBSTR(aRet[_nX],30,05)) //VALOR TOTAL Cheques
			//SZQ->ZQ_CHEQUES := nQtdCheques
			SZQ->ZQ_QTCHEQU := nQtdCheques
			cCheques 		+= +CRLF
			cCheques += 'Data: '+alltrim(SUBSTR(aRet[_nX],16,08))+'   N do Cheque: '+alltrim(SUBSTR(aRet[_nX],24,06))+'   Qtdade: '+alltrim(cvaltochar(val(SUBSTR(aRet[_nX],30,05))))

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'041000' //RECheques

			nQtdRecheq += val(SUBSTR(aRet[_nX],40,13)) //Qtds ReCheques
			SZQ->ZQ_RECHEQU := nQtdRecheq
			SZQ->ZQ_QTRECHE := nQtdRecheq

		ElseIf SUBSTR(aRet[_nX],1,13) == '021108PONTUAL' //Historico de pagamentos

			nPercTit += val(SUBSTR(aRet[_nX],74,03))
			SZQ->ZQ_HISTPAG := nPercTit

		ElseIf SUBSTR(aRet[_nX],1,6) == '320104' //Historico de pagamentos

			nPercTit += val(SUBSTR(aRet[_nX],74,03))
			SZQ->ZQ_HISTPAG := nPercTit

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'010101' //Data alteração contratual

			dDtentrada := StOD(SUBSTR(aRet[_nX],129,08))
			//SZQ->ZQ_DTCONTR := dDtentrada

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'040202' //Resumo
			cResumo += +CRLF
			cResumo += 'Qtde: '+alltrim(cvaltochar(val(SUBSTR(aRet[_nX],07,09))))+'   Discriminacao: '+alltrim(SUBSTR(aRet[_nX],16,27))+'   Periodo:' +alltrim(SUBSTR(aRet[_nX],43,14))+;
				'   Valor: ' +alltrim(cvaltochar(val(SUBSTR(aRet[_nX],60,13))))+'   Origem: '+alltrim(SUBSTR(aRet[_nX],73,20))

			If SUBSTR(aRet[_nX],16,4) == 'DIVI'
				SZQ->ZQ_DIVVENC := VAL( SUBSTR(aRet[_nX],97,13) )
			ElseIf SUBSTR(aRet[_nX],16,4) == 'ACAO'
				SZQ->ZQ_ACOES := VAL( SUBSTR(aRet[_nX],97,13) )
			ElseIf SUBSTR(aRet[_nX],16,4) == 'PROT'
				SZQ->ZQ_PROTEST := VAL( SUBSTR(aRet[_nX],97,13) )
			ElseIf SUBSTR(aRet[_nX],16,4) == 'CHEQ'
				SZQ->ZQ_CHEQUES := VAL( SUBSTR(aRet[_nX],97,13) )
			EndIf


		ElseIf SUBSTR(aRet[_nX],1,6) ==	'040199' //Resumo

			cMsgFin := SUBSTR(aRet[_nX],07,79)
			SZQ->ZQ_MSGFIN := cMsgFin

		ElseIf SUBSTR(aRet[_nX],1,6) ==	'020199'

			cMsgRet += SUBSTR(aRet[_nX],07,80)

		ElseIf SUBSTR(aRet[_nX],1,6) == '030103'

			cMsgAlerta += ALLTRIM(SUBSTR(aRet[_nX],07,90))

		EndIf


	Next _nX

	aMeses	:= {}
	aMeses	:= Separa(cRetPost,'#L030101',.f.)

	If len(aMeses)>1

		For _nY := 2 to 12//ultimos 12 meses desconsiderando primeira linha do retorno

			cAno	:= SUBSTR(aMeses[_nY],01,02)//ano
			cMes 	:= SUBSTR(aMeses[_nY],03,02)//mes
			nQtd	:= val(SUBSTR(aMeses[_nY],8,03))//qtd consulta serasa

			If SUBSTR(aMeses[_nY],05,3) == "JAN"
				SZQ->ZQ_QTDC01 := nQtd
			elseif SUBSTR(aMeses[_nY],05,3) == "FEV"
				SZQ->ZQ_QTDC02 := nQtd
			elseif SUBSTR(aMeses[_nY],05,3) == "MAR"
				SZQ->ZQ_QTDC03 := nQtd
			elseif SUBSTR(aMeses[_nY],05,3) == "ABR"
				SZQ->ZQ_QTDC04 := nQtd
			elseif SUBSTR(aMeses[_nY],05,3) == "MAI"
				SZQ->ZQ_QTDC05 := nQtd
			elseif SUBSTR(aMeses[_nY],05,3) == "JUN"
				SZQ->ZQ_QTDC06 := nQtd
			elseif SUBSTR(aMeses[_nY],05,3) == "JUL"
				SZQ->ZQ_QTDC07 := nQtd
			elseif SUBSTR(aMeses[_nY],05,3) == "AGO"
				SZQ->ZQ_QTDC08 := nQtd
			elseif SUBSTR(aMeses[_nY],05,3) == "SET"
				SZQ->ZQ_QTDC09 := nQtd
			elseif SUBSTR(aMeses[_nY],05,3) == "OUT"
				SZQ->ZQ_QTDC10 := nQtd
			elseif SUBSTR(aMeses[_nY],05,3) == "NOV"
				SZQ->ZQ_QTDC11 := nQtd
			elseif SUBSTR(aMeses[_nY],05,3) == "DEZ"
				SZQ->ZQ_QTDC12 := nQtd
			EndIf

		Next _nY

	endIf

	SZQ->ZQ_USUARIO := UsrRetName(RetCodUsr())
	SZQ->ZQ_HORA	:= time()
	SZQ->ZQ_PEDIDO	:= "TESTE"
	SZQ->ZQ_OBS  	:= cOBS
	SZQ->ZQ_OBS1 	:= cResumo
	SZQ->ZQ_OBS2 	:= cPefin
	SZQ->ZQ_OBS3 	:= cDivVenc
	SZQ->ZQ_OBS4 	:= cProtest
	SZQ->ZQ_OBS5 	:= cCheques
	SZQ->ZQ_OBS6 	:= cMsgRet
	SZQ->ZQ_OBS7 	:= cRefin
	SZQ->ZQ_OBS10	:= cMsgAlerta

	MsUnlock()



return nil

Static Function GravaRet(cConteudo,cCgc)

	Local cDir    := "\system\serasa\"
	Local cArq    := "serasa_"+cCgc+Substr(FWTimeStamp(1),1,12)+".txt"
	Local nHandle := FCreate(cDir+cArq)

	If nHandle < 0
	Else		
		FWrite(nHandle, cConteudo)


		FClose(nHandle)
	EndIf

Return

User Function TstPstSer()

MsgRun("Preparando Ambiente","CREDLIB" , { || RPCSetEnv( '01', '01', ,,,, {}) } )

dbSelectArea('SA1')
dbSetOrder(1)
If dbSeek(xFilial('SA1')+'03108901')
	U_PostSerasa(SA1->A1_COD, SA1->A1_LOJA,SA1->A1_CGC)
EndIf


Return()

