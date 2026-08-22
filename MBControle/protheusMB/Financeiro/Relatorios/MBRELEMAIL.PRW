#include 'rwmake.ch'
#include 'ap5mail.ch'
#include 'topconn.ch'
#include 'FWPrintSetup.ch'
#include 'protheus.ch'

#Define ENTER  Chr(10) + Chr (13)
/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºPrograma  ³MBCOMISS  ºAutor  ³ Rafael Moraes Rosa º Data ³ 30/07/22    º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Relatorio de Comissoes                                     º±±
±±ÈÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
*/

User Function MBRELEMAIL(_cVend,_dDtDe,_dDtAte)

	Local aRelComs  		:= {}
	Local nCont    			:= 0
	Local nContArray		:= 0
	Local nCol     			:= "A"
	Local nLimite			:= 35
	Local lAdjustToLegacy 	:= .T.
	Local lDisableSetup  	:= .T.
	//Local cDtDe				:= SUBSTR(_cDTDE,7,4) + SUBSTR(_cDTDE,4,2) + SUBSTR(_cDTDE,1,2)
	//Local cDtAte			:= SUBSTR(_cDTATE,7,4) + SUBSTR(_cDTATE,4,2) + SUBSTR(_cDTATE,1,2)

	Private nCnt2    		:= 0
	Private nConV    		:= 1100
	Private nPag				:= 1

	Private nTotCom			:= 0
	Private cNomVend		:= ""
	Private nPorcIRF		:= 0
	Private nPorcISS		:= 0
	Private nReceb			:= 0
	Private nAdiant			:= 0
	Private nPortGua		:= 0
	Private nLicGua			:= 0 //Numero licenças do Guarani do SA3
	Private cPara			:= ""

	aRelComs    := U_GerArray(_cVend,_dDtDe,_dDtAte)

	IF Len(aRelComs) = 0
		MsgBox("Comissoes nao encontrada. Verifique os paramentros informados na geracao do relatorio.")
		Return

	ELSE

		oFont1 :=     TFont():New("Arial"      		,09,09,,.F.,,,,,.F.)
		oFont2 := 	  TFont():New("Arial"      		,09,10,,.F.,,,,,.F.)
		oFont3 := 	  TFont():New("Arial"      		,09,14,,.T.,,,,,.F.)
		oFont4 := 	  TFont():New("Arial"      		,09,16,,.T.,,,,,.F.)
		oFont5Bold := TFont():New("Arial Black"		,09,17,,.T.,,,,,.F.)


		oPrn:=TAvPrinter():New()

		//oPrn:Setup() //--Exibe Configuracoes da Impressao
		oPrn:= FWMSPrinter():New(_cVend + " (" + DTOS(_dDtDe) + " - " + DTOS(_dDtAte) + ")", 6, lAdjustToLegacy, ,lDisableSetup)
		oPrn:SetViewPDF(.F.)
		oPrn:cPathPDF := "c:\temp\"
		oPrn:lServer := .T.

		oPrn:SetLandscape()

		U_HDResu()

		U_HDComiss()

		U_HDGrid("E1")

		nCol		:= "A"
		nConV		:= 0300

		For nCont := 1 To Len(aRelComs)

			If nCont == nLimite

				nLimite := nLimite+34

				oPrn:EndPage()

				nCol  := "A"
				nCnt2 := 0
				nConV		:= 0200

				U_HDComiss()

				U_HDGrid("E1")

				nCnt2 += 100
			Endif

			If 	nCol == "A"

				nCnt2 += 50

				oPrn:Say(nConV+(nCnt2),0110,aRelComs[nCont][01],oFont2,100) //Pedido
				oPrn:Say(nConV+(nCnt2),0210,aRelComs[nCont][02],oFont2,100) //Titulo + Parcela
				oPrn:Say(nConV+(nCnt2),0380,aRelComs[nCont][03],oFont2,100) //Tipo Titulo
				oPrn:Say(nConV+(nCnt2),0430,aRelComs[nCont][04],oFont2,100) //Cliente
				oPrn:Say(nConV+(nCnt2),1110,aRelComs[nCont][05],oFont2,100) //Tipo Frete
				oPrn:Say(nConV+(nCnt2),1330,Transform(aRelComs[nCont][06],"@E 999,999,999.99"),oFont2,100) //Vlr Frete
				oPrn:Say(nConV+(nCnt2),1505,Transform(aRelComs[nCont][07],"@E 999,999,999.99"),oFont2,100) //ICMS ST
				oPrn:Say(nConV+(nCnt2),1680,Transform(aRelComs[nCont][08],"@E 999,999,999.99"),oFont2,100) //IPI
				oPrn:Say(nConV+(nCnt2),1855,Transform((aRelComs[nCont][09]+aRelComs[nCont][06]+aRelComs[nCont][07]+aRelComs[nCont][08]),"@E 999,999,999.99"),oFont2,100) //Vlr Titulo
				oPrn:Say(nConV+(nCnt2),2030,Transform(aRelComs[nCont][09],"@E 999,999,999.99"),oFont2,100) //Vlr BC
				oPrn:Say(nConV+(nCnt2),2205,Transform(aRelComs[nCont][10],"@E 99.99"),oFont2,100) //% Comissao
				oPrn:Say(nConV+(nCnt2),2275,Transform(aRelComs[nCont][11],"@E 999,999,999.99"),oFont2,100) //Vlr COmissao
				oPrn:Say(nConV+(nCnt2),2450,aRelComs[nCont][12],oFont2,100) //B/E
				oPrn:Say(nConV+(nCnt2),2515,Dtoc(aRelComs[nCont][13]),oFont2,100) //Data Emissao

				nCol  := "A"
			EndIf

		Next nCont

		nVlrFrt		:= 0
		nICMST		:= 0
		nIPI		:= 0
		nBC			:= 0
		nContArray	:= Len(aRelComs)
		nPorc		:= 0
		nVlrComis	:= 0

		aEval(aRelComs,{ |x| nVlrFrt	+= x[06] })
		aEval(aRelComs,{ |x| nICMST		+= x[07] })
		aEval(aRelComs,{ |x| nIPI		+= x[08] })
		aEval(aRelComs,{ |x| nBC		+= x[09] })
		aEval(aRelComs,{ |x| nPorc		+= x[10] })
		aEval(aRelComs,{ |x| nVlrComis	+= x[11] })

		oPrn:Box(nConV+(nCnt2)+100,0100,nConV+(nCnt2)+102,2665)

		oPrn:Say(nConV+(nCnt2)+130,1330,Transform(nVlrFrt,"@E 999,999,999.99"),oFont2,100)
		oPrn:Say(nConV+(nCnt2)+130,1505,Transform(nICMST,"@E 999,999,999.99"),oFont2,100)
		oPrn:Say(nConV+(nCnt2)+130,1680,Transform(nIPI,"@E 999,999,999.99"),oFont2,100)
		oPrn:Say(nConV+(nCnt2)+130,1855,Transform((nBC + nVlrFrt + nIPI + nICMST),"@E 999,999,999.99"),oFont2,100)
		oPrn:Say(nConV+(nCnt2)+130,2030,Transform(nBC,"@E 999,999,999.99"),oFont2,100)
		oPrn:Say(nConV+(nCnt2)+130,2205,Transform((nPorc / nContArray),"99.99"),oFont2,100)
		oPrn:Say(nConV+(nCnt2)+130,2275,Transform(nVlrComis,"@E 999,999,999.99"),oFont2,100)

		IF (nConV+(nCnt2)+100 >= 1800)

			oPrn:EndPage()

			nCnt2 := 0

			U_HDComiss()

			oPrn:Say(2000,1800,"TOTAL COMISSAO: R$" + Transform(nVlrComis,"@E 999,999,999.99"),oFont5Bold,100)

			oPrn:Say(2100,0100,"Plasticos MB",oFont1,100)
			oPrn:Say(2100,1460,"Rua Miguel Marcelino Boneti, nº 401 - Bairro Cascalho CEP 13920-318 - Pedreira - SP Atendimento ao Cliente PABX: (19) 3852-9082",oFont1,100)
			oPrn:Box(2150,0100,2152,2665)

		ELSE

			oPrn:Say(nConV+(nCnt2)+250,1800,"TOTAL COMISSAO: R$" + Transform(nVlrComis,"@E 999,999,999.99"),oFont5Bold,100)

			oPrn:Say(nConV+(nCnt2)+350,0100,"Plasticos MB",oFont1,100)
			oPrn:Say(nConV+(nCnt2)+350,1460,"Rua Miguel Marcelino Boneti, nº 401 - Bairro Cascalho CEP 13920-318 - Pedreira - SP Atendimento ao Cliente PABX: (19) 3852-9082",oFont1,100)
			oPrn:Box(nConV+(nCnt2)+360,0100,nConV+(nCnt2)+362,2665)

		ENDIF

		oPrn:EndPage()

		oPrn:Preview()
		cDirPDF 	:= "c:\temp\"
		cArquivo 	:= _cVend + " (" + DTOS(_dDtDe) + " - " + DTOS(_dDtAte) + ")"+".pdf"
		cDirEmail	:= "\pdfcomissao\"
		CpyT2S(cDirPDF+cArquivo,cDirEmail)
		If FILE(cDirEmail+cArquivo)
			sendMail(cDirEmail, cArquivo,_cVend)
		else
			MsgBox(OemtoAnsi("E-Mail não enviado ! erro ao anexar o PDF ") , OemToAnsi("Envio de documentos por E-Mail") , "ALERT")
		EndIf

		//--Enviar a Impressora
		//oPrn:Print()

		//oPrn:End()
		FreeObj(oPrn)

		Ms_Flush()

	ENDIF

Return

/**
* Envia o e-mail
**/
Static Function sendMail( cDirEmail, cFilePrint,_cVend)

Local cServer  := GetMV("MV_RELSERV")			//"smtp.suaconta.com.br"
Local cAccount	:= GetMV("MV_RELACNT")
Local cPass		:= GetMV("MV_RELPSW")

Local cUserAut :=  GetMV("MV_RELACNT")//Usuário para Autenticação no Servidor de Email
Local cPassAut := GetMV("MV_RELPSW")	//Senha para Autenticação no Servidor de Email
Local lAutentica  := GetMV("MV_RELAUTH") 		//Determina se o Servidor de Email necessita de Autenticação
Local cPara    := ""
Local cMsg     := ""
Local cAssunto := "COMISSOES DE VENDAS"

Local cCopia   := "fin01@plasticosmb.com.br,dir02@plasticosmb.com.br"
Local lOk 	   := .F.

	DbSelectArea("SA3")
	DbSetOrder(1)
	DbSeek(xFilial("SA3")+_cVend)
	cPara	:= SA3->A3_EMAIL
	cMsg 	:= 'Caro RCA. '+Alltrim(SA3->A3_NOME)+ENTER+ENTER+ENTER

	cMsg += 'Segue anexo relatório referente as comissões.'+ENTER+ENTER+ENTER
	
	cMsg += 'Abaixo segue informações importantes para o envio da NF.'+ENTER+ENTER+ENTER

	cMsg += 'Seguindo estes passos evitamos atrasos quanto ao recebimento dos valores.'+ENTER+ENTER+ENTER

	cMsg += 'Prazos e datas:'+ENTER+ENTER+ENTER
	AlteraMsg()

	cMsg += '	• NF que chegarem até o dia 08 de cada mês, serão pagas no dia 15 ou próximo dia útil do mês;'+ENTER+ENTER
	cMsg += '	• NF que chegarem a partir do dia 09 até o dia 14 de cada mês serão pagas no dia 25 ou próximo dia útil do mês;'+ENTER+ENTER
	cMsg += '	• NF que chegarem após o dia 14 de cada mês, serão pagas no mês subsequente, portanto agilizem o envio.'+ENTER+ENTER+ENTER
	
	cMsg += 'Enviar a nota para o e-mail a baixo'+ENTER+ENTER+ENTER

	cMsg += '	• E-mail: xml@treespace.com.br'+ENTER+ENTER
	cMsg += '	• Enviar a NF em PDF, pois alguns links não conseguimos visualizar;'+ENTER+ENTER
	cMsg += '	• Cadastrar o e-mail: xml@treespace.com.br  para envio da nota fiscal eletrônica, qualquer outro e-mail podemos não receber a nota e ter atrasos nos pagamentos;'+ENTER+ENTER+ENTER
	

	cMsg += 'Dados:'+ENTER+ENTER+ENTER

	cMsg += 'É de suma importância que a NF seja emitida com todas as informações corretas.'+ENTER+ENTER+ENTER

	cMsg += '	• CNPJ: 00.570.834/0001-32'+ENTER+ENTER
	cMsg += '	• I.E: 519021319117'+ENTER+ENTER         
	cMsg += '	• IM:14000003720'+ENTER+ENTER
	//cMsg += '	• Endereço: Rodovia SP 95 KM 54,9, Sitio São José – Bairro Cascalho, Cx. Postal 72'+ENTER+ENTER
	cMsg += '	• Endereço: Rua Miguel Marcelino Boneti, nº 401 - Bairro Cascalho - Atendimento ao Cliente PABX: (19) 3852-9082.'+ENTER+ENTER
	cMsg += '	• Município: Pedreira/SP – CEP: 13.920-318'+ENTER+ENTER
	cMsg += '	• Tel.: (19) 3852-9082'+ENTER+ENTER
	cMsg += ' 	• No corpo da nota descrever:  “TIPO DA PRESTAÇÃO DE SERVIÇO DE ACORDO COM SUA ATIVIDADE CNAE (COMISSÃO OU PROMOÇÃO DE VENDAS) referente período informado no relatório “'+ENTER+ENTER+ENTER

	cMsg += 'Atenção:'+ENTER+ENTER+ENTER

	cMsg += '	• Os dados para a emissão da nota contém na 1ª pagina do relatório anexo, O valor da nota é somente a terceira LINHA  “TOTAL NOTA” e destacar o I.R se necessário. '+ENTER+ENTER
	cMsg += '	• Adiantamento e Recibos – R$ - (não há necessidade de mencionar na nota fiscal) Favor enviar o recibo assinado junto com a N.F.'+ENTER+ENTER
	cMsg += '	• Valor total da nota não deve ser deduzido nenhum tipo de encargo, ou seja, o valor deve ser bruto'+ENTER+ENTER
	cMsg += '	• Quando não tiver IR destacado é porque o representante é isento;'+ENTER+ENTER
	cMsg += '	• Representantes com pendência de documentação (comissão anterior) o pagamento será efetuado somente mediante a regularização dos documentos.'+ENTER+ENTER
	cMsg += '	• Mês de competência deve ser o mesmo da data de emissão'+ENTER+ENTER+ENTER

	cMsg += 'Qualquer dúvida entre em contato com:'+ENTER+ENTER

	cMsg += '19-997598856 – Ana Paula'+ENTER+ENTER

While !lOk
	CONNECT SMTP SERVER cServer ACCOUNT cAccount PASSWORD cPass RESULT lOk
	If !lOk
		If MsgBox(OemtoAnsi("Falha na conexão com o servidor SMTP. Tenta novamente?") , OemToAnsi("Envio de documentos por E-Mail") , "YESNO")
			Sleep(1000)
			Loop
		Endif
	Endif
Enddo

If lOk .and. lAutentica
	If !MailAuth(cUserAut,cPassAut)
	    MsgBox(OemtoAnsi("Falha na autenticação do usuário.") , OemToAnsi("Envio de documentos por E-Mail") , "ALERT")
        DISCONNECT SMTP SERVER RESULT lOk
        If !lOk
        	GET MAIL ERROR cErrorMsg
			MsgBox(OemtoAnsi("E-Mail nãO enviado ! Código do erro: "+cErrorMsg) , OemToAnsi("Envio de documentos por E-Mail") , "ALERT")
		EndIf
        Return .F.
	EndIf
EndIf

If lOk
	ConfirmMailRead(.T.)
	SEND MAIL FROM cAccount TO cPara CC cCopia SUBJECT cAssunto BODY cMsg ATTACHMENT cDirEmail+cFilePrint RESULT lOk
Endif

If lOk
	
	MsgBox(OemtoAnsi("E-Mail enviado com sucesso.") , OemToAnsi("Envio de documentos por E-Mail") , "INFO")
	ConfirmMailRead(.F.)

Else
    GET MAIL ERROR cErrorMsg
	MsgBox(OemtoAnsi("E-Mail não enviado ! Código do erro: "+cErrorMsg) , OemToAnsi("Envio de documentos por E-Mail") , "ALERT")
Endif

DISCONNECT SMTP SERVER RESULT lOk

If !lOk
    GET MAIL ERROR cErrorMsg
	MsgBox(OemtoAnsi("Erro na desconexão ! "+cErrorMsg) , OemToAnsi("Envio de documentos por E-Mail") , "ALERT")
Endif

Return

Static Function AlteraMsg()
Local aPergs   := {}
Local cMsg1 := ""
Local cMsg2  := ""
Local cMsg3  := ""

	cMsg1 := '	• NF que chegarem até o dia 08 de cada mês, serão pagas no dia 15 ou próximo dia útil do mês;'+ENTER+ENTER
	cMsg2 := '	• NF que chegarem a partir do dia 09 até o dia 14 de cada mês serão pagas no dia 25 ou próximo dia útil do mês;'+ENTER+ENTER
	cMsg3 := '	• NF que chegarem após o dia 14 de cada mês, serão pagas no mês subsequente, portanto agilizem o envio.'+ENTER+ENTER+ENTER
 
aAdd(aPergs, {1, "MSG 01",  cMsg1, "", ".T.", "", ".T.", 200, .T.})
aAdd(aPergs, {1, "MSG 02",  cMsg2, "", ".T.", "", ".T.", 200,  .T.})
aAdd(aPergs, {1, "MSG 03", 	cMsg3, "", ".T.", "", ".T.", 200,  .T.})
 
If ParamBox(aPergs, "Informe os parâmetros")
    Alert(MV_PAR01)
    Alert(MV_PAR02)
    Alert(MV_PAR03)
EndIf
return
