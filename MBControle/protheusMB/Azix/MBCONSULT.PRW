#include 'protheus.ch'
#include 'parmtype.ch'
#INCLUDE 'tbiconn.ch'
#INCLUDE 'topconn.ch'

#DEFINE _OPC_cGETFILE ( GETF_RETDIRECTORY + GETF_LOCALHARD )

user function MBCONSULT(cTipo,cCNPJ,cEst)
	//local cUrl := 'http://app2.azix.com.br/AzixWS2/Servicos.asmx/Consulta?usuario=plasticosmb@azix.ws2&token=98879W7E8HWOEW8EWE78WEGWIEGIW7GEW78EGWOEW8EW9EHOWE98WEEE&codigoServico='+alltrim(cTipo)+'&parametro1='+alltrim(cCNPJ)+'&parametro2='+alltrim(cEst)+'&parametro3=string&parametro4=string&parametro5=string&TamRazaoSocial=string&TamNomeFantasia=string&TamLogradouro=string&TamComplemento=string&TamBairro=string&TamMunicipio=string'
	local cUrl 	   := Alltrim(GetMv("ZZ_URLAZIX"))+'/Consulta?usuario=plasticosmb@azix.ws2&token=98879W7E8HWOEW8EWE78WEGWIEGIW7GEW78EGWOEW8EW9EHOWE98WEEE&codigoServico='+alltrim(cTipo)+'&parametro1='+alltrim(cCNPJ)+'&parametro2='+alltrim(cEst)+'&parametro3=string&parametro4=string&parametro5=string&TamRazaoSocial=string&TamNomeFantasia=string&TamLogradouro=string&TamComplemento=string&TamBairro=string&TamMunicipio=string'
	local nTimeout := 120
	Local cHeadRet := ""
	Local cRetGet := ""
	lOCAL aHeadOut := {}
	Local cError := ""
	Local cWarning := ""

	DbSelectArea("SA1")
	DbSetOrder(3)
	DbSeek(xFilial("SA1")+cCNPJ)
	If cTipo == '4' .and. !Alltrim(SA1->A1_EST) $ ('AM|RR|AP|AC|RO') //Suframa
		MsgAlert("UF (Unidade Feder5ativa) inv lida para consulta.","Atencao!")
		RETURN
	EndIf
	aadd(aHeadOut , 'Content-Type: text/xml' )
	cRetGet := httpget(cUrl, "", nTimeOut, aHeadOut,@cHeadRet)
	oXml := XmlParser( cRetGet, "_", @cError, @cWarning )
	if !empty(cRetGet) .and. oXml:_RETORNOCONSULTA:_DADOSCONSULTA:_CODIGO:TEXT <> "009"
		GravaSA1(cTipo,cCNPJ)
		GravaXML(cRetGet,cTipo,cCNPJ)
		conout("HttpGet Ok ")
	else
		MsgAlert("Erro ao executar a consulta!!", "Atencao!")
		conout("HttpGet Failed.")
	Endif
Return

Static Function GravaSA1(cTipo,cCNPJ)
	Local cCodcli 	:= ""
	Local cCEP 	  	:= ""
	//Local lconsulta := .T.
	DbSelectArea("SA1")
	DbSetOrder(3)
	DbSeek(xFilial("SA1")+cCNPJ)
	cCodcli := SA1->A1_COD+SA1->A1_LOJA
	RecLock("SA1", .F.)
	If cTipo == "1" //Receita Federal
		If XmlChildEx( OXML:_RETORNOCONSULTA:_DADOSRETORNO , "_UF" ) <> Nil
			If Alltrim(SA1->A1_EST) <> Alltrim(OXML:_RETORNOCONSULTA:_DADOSRETORNO:_UF:TEXT) .or.  Alltrim(SA1->A1_MUN) <> Alltrim(OXML:_RETORNOCONSULTA:_DADOSRETORNO:_Municipio:TEXT)
				Alert("Cliente Mudou de Estado ou Cidade, n o sera atualizado o cadastro,   necessario um novo cadastro!!! ")
			Else
				//<SituacaoCadastral>ATIVA</SituacaoCadastral>
				If FwCutOff(OXML:_RETORNOCONSULTA:_DADOSRETORNO:_CODIGOSITUACAOCADASTRAL:TEXT,.T.) == '0'
					SA1->A1_XATSIMP := "S"
					SA1->A1_NOME 	:= OXML:_RETORNOCONSULTA:_DADOSRETORNO:_NomeEmpresarial:TEXT
					If OXML:_RETORNOCONSULTA:_DADOSRETORNO:_NomeFantasia:TEXT $ "********"
						SA1->A1_NREDUZ	:= OXML:_RETORNOCONSULTA:_DADOSRETORNO:_NomeEmpresarial:TEXT//OXML:_RETORNOCONSULTA:_DADOSRETORNO:_NomeFantasia:TEXT""
					Else
						SA1->A1_NREDUZ	:= OXML:_RETORNOCONSULTA:_DADOSRETORNO:_NomeFantasia:TEXT
					EndIf
					SA1->A1_CNAE	:= OXML:_RETORNOCONSULTA:_DADOSRETORNO:_CodigoAtividadeEconomicaPrincipal:TEXT
					SA1->A1_DTNASC	:= cTOD(OXML:_RETORNOCONSULTA:_DADOSRETORNO:_DataAbertura:TEXT)
					SA1->A1_END		:= OXML:_RETORNOCONSULTA:_DADOSRETORNO:_Logradouro:TEXT+","+OXML:_RETORNOCONSULTA:_DADOSRETORNO:_Numero:TEXT
					SA1->A1_MUN		:= OXML:_RETORNOCONSULTA:_DADOSRETORNO:_Municipio:TEXT
					SA1->A1_BAIRRO	:= OXML:_RETORNOCONSULTA:_DADOSRETORNO:_Bairro:TEXT
					cCEP			:= StrTran(OXML:_RETORNOCONSULTA:_DADOSRETORNO:_CEP:TEXT,".","")
					cCEP 			:= StrTran(cCEP,"-","")
					SA1->A1_CEP		:= cCEP
					SA1->A1_EST		:= OXML:_RETORNOCONSULTA:_DADOSRETORNO:_UF:TEXT
				else
					SA1->A1_XATSIMP := "N"
				EndIf
			EndIf
		EndIf
	ElseiF cTipo == "2" // Simples Nacional

		SA1->A1_SIMPNAC := IIF(FwCutOff(oXml:_RETORNOCONSULTA:_DADOSRETORNO:_SITUCAOSIMPLES:TEXT,.T.) == 'NAO optante pelo Simples Nacional',"2","1")
		//SA1->A1_XATSIMP := IIF(FwCutOff(oXml:_RETORNOCONSULTA:_DADOSRETORNO:_SITUCAOSIMPLES:TEXT,.T.) == 'NAO optante pelo Simples Nacional',"N","S")
		SA1->A1_UDTSIMP := dDatabase

	ElseIf cTipo == "3" // Sintegra
		//<SituacaoCadastral>ATIVO</SituacaoCadastral>
		If FwCutOff(OXML:_RETORNOCONSULTA:_DADOSRETORNO:_CODIGOSITUACAOCADASTRAL:TEXT) == '0'
			SA1->A1_CONTRIB := IIF(!empty(OXML:_RETORNOCONSULTA:_DADOSRETORNO:_InscricaoEstadualTratada:text),"1","2")
			SA1->A1_ZZDTCON := dDatabase
			SA1->A1_XATSINT := "S"
			SA1->A1_INSCR	:= OXML:_RETORNOCONSULTA:_DADOSRETORNO:_InscricaoEstadualTratada:text
		Else
			SA1->A1_XATSINT := "N"
			SA1->A1_ZZDTCON := dDatabase
		EndIf
	ElseIf cTipo == "4" // Suframa
		//<SituacaoCadastral>ATIVA</SituacaoCadastral>
		If FwCutOff(OXML:_RETORNOCONSULTA:_DADOSRETORNO:_CODIGOSITUACAOCADASTRAL:TEXT) == '0'
			SA1->A1_SUFRAMA := OXML:_RETORNOCONSULTA:_DADOSRETORNO:_INSCRICAOSUFRAMA:TEXT
			SA1->A1_ZZDTSUF := dDatabase
		EndIf
	EndIf

	MsUnlock()
Return

Static Function GravaXML(cXML,cTipo,cCNPJ)
	Local cFileName	:= "" // Recebe o caminho e o arquivo a ser gravado
	Local nHandle 	:= 0
	Local cCaminho 	:= "c:\temp\"
	Local cDirDoc 	:= Alltrim(GetMv("MV_DIRDOC"))
	Local cProxObj
	Local cCodLoja
	Local cPathBco

	If cTipo == "1"
		cFileName := "Receita_"+StrTran(DToS(Date()) + "_" + Time() + "_"+alltrim(cCNPJ)+".xml", ":", "")
	elseif cTipo == "2"
		cFileName := "Simples_"+StrTran(DToS(Date()) + "_" + Time() + "_"+alltrim(cCNPJ)+".xml", ":", "")
	elseiF cTipo == "3"
		cFileName := "Sintegra_"+StrTran(DToS(Date()) + "_" + Time() + "_"+alltrim(cCNPJ)+".xml", ":", "")
	elseiF cTipo == "4"
		cFileName := "Suframa_"+StrTran(DToS(Date()) + "_" + Time() + "_"+alltrim(cCNPJ)+".xml", ":", "")
	EndIf
	/*
	cFile := Alltrim(MV_PAR04) + "NFSe_" + Alltrim(cSerie) + AllTrim(cNota) + ".XML"
									
	nHdl  := MsFCreate(cFile)

	If ( nHdl >= 0 )
		FWrite (nHdl, cXml)
		FClose (nHdl)					
		cProc += AllTrim(cNota) +" S rie: " + AllTrim(cSerie) +" | XML - Emiss o." + CRLF	
	EndIf						
	*/
	//cCaminho:= cGetFile( "Selecione o Diretorio | " , OemToAnsi( "Selecione Diretorio" ) , NIL , "" , .F. , _OPC_cGETFILE ) //cGetFile("Arquivo .TXT |*.TXT","Selecione o local ",0,"",lSalvar,GETF_LOCALFLOPPY + GETF_LOCALHARD + GETF_NETWORKDRIVE)
	nHandle := FCreate(cCaminho+cFileName)
	FWrite(nHandle, cXML)
	FClose(nHandle)

	If (!File(cCaminho+cFileName))
		Alert("N o foi possivel gerar o XML")
	else

		DbSelectArea("SA1")
		DbSetOrder(3)
		DbSeek(xFilial("SA1")+cCNPJ)
		cCodLoja := SA1->A1_COD+SA1->A1_LOJA

		//Se o ultimo caracter nao for uma \, acrescenta ela, e depois configura o diretorio com a subpasta co01\shared
		If SubStr(cDirDoc, Len(cDirDoc), 1) != '\'
			cDirDoc := cDirDoc + "\"
		EndIf
		cPathBco := cDirDoc + 'co01\shared\'

		//Faz a c pia da origem, para a pasta do banco de conhecimento
		Copy File &(cCaminho + cFileName) To &(cPathBco + cFileName)

		//Se n o conseguiu copiar, mostra um alerta
		If !File(cPathBco + cFileName)
			MsgAlert("Erro ao importar: " + cPathBco + cFileName, "Atencao!")
		else
			//Pega o pr ximo registro da ACB
			cProxObj := GETSXENUM("ACB","ACB_CODOBJ")
			BEGIN TRANSACTION
				DbSelectArea("ACB")
				//Se n o tiver o arquivo na ACB, ir  incluir
				//If !ACB->(DbSeek(FWxFilial('ACB') + cFileName))
				Reclock("ACB", .T.)
				ACB->ACB_FILIAL := FWxFilial('ACB')
				ACB->ACB_CODOBJ := cProxObj
				ACB->ACB_OBJETO := cFileName
				ACB->ACB_DESCRI := cFileName
				ACB->(MsUnlock())
				ConfirmSX8()

				//Se n o existir na tabela de vinculos, ir  criar
				DbSelectArea("AC9")
				AC9->(DbSetOrder(1))
				If !AC9->(DbSeek(FWxFilial('AC9') + cProxObj + cCodLoja))
					Reclock("AC9", .T.)
					AC9->AC9_FILIAL := FWxFilial('AC9')
					AC9->AC9_ENTIDA := 'SA1'
					AC9->AC9_CODENT := cCodLoja
					AC9->AC9_CODOBJ := cProxObj
					AC9->(MsUnlock())
				EndIf
				//EndIf
			END TRANSACTION
		EndIf

		//MsgInfo("Xml salvo no diretorio: " +cCaminho, "XML Salvo")
		MsgInfo("Consulta Efetuada com sucesso!! Utilize o banco de conhecimento","Azix")
	EndIf
Return
