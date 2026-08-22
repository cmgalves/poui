#Include "Protheus.ch"
#Include "Topconn.ch"
#INCLUDE "FWPrintSetup.ch"
#INCLUDE "RptDef.ch"

#define PAD_LEFT	0
#define PAD_RIGHT	1
#define PAD_CENTER	2




User Function xfBolBB()
	local aSize     	:= 	FWGetDialogSize( oMainWnd )
	local cCabecalho	:= 	"SELECIONAR TÍTULOS A PAGAR PARA LIBERAR O PAGAMENTO"
	local lOK       	:= 	.F.
	local xcNumDe   	:= 	Space(9)
	local xcNumTe   	:= 	Space(9)
	local lInvert   	:= 	.F.
	local aCampos 		:= {{"OK","",""},{"TIPO","","Tipo"},{"PREFIXO","","Prefixo"},{"NUM","","Título"},{"PARCELA","","Parcela"},{"CLIENTE","","Cliente"},{"LOJA","","Loja"},{"NOMCLI","","Nome"},{"NATUREZ","","Natureza"},{"EMISSAO","","Emissao"},{"VENCTO","","Vencimento"},{"VENCREA","","Venc Real"},{"VALOR","","Valor Título"},{"SDACRES","","Acrescimo"},{"SDDECRE","","Desconto"},{"SALDO","","Saldo"},{"PEDIDO","","Pedido"},{"NUMBCO","","Nosso Numero"}}
	private cArqOP
	Private xaAlias 	:= { {Alias()},{"SE2"}}
	Private xcQuery		:=	""
	Private xcR			:=	Char(13) + Char(10)
	Private aCores		:=	{}
	private cMarca    	:= 	""
	private oDlg, oObserv, oMarkF


//Marck Browse Linha.
	aStrut := {}

	Aadd( aStrut , { "OK"   	, "C" , 02 , 0 } )
	Aadd( aStrut , { "TIPO"		, "C" , 02 , 0 } )
	Aadd( aStrut , { "PREFIXO"	, "C" , 03 , 0 } )
	Aadd( aStrut , { "NUM"  	, "C" , 09 , 0 } )
	Aadd( aStrut , { "PARCELA"	, "C" , 02 , 0 } )
	Aadd( aStrut , { "CLIENTE"  , "C" , 06 , 0 } )
	Aadd( aStrut , { "LOJA"		, "C" , 02 , 0 } )
	Aadd( aStrut , { "NOMCLI"	, "C" , 60 , 0 } )
	Aadd( aStrut , { "NATUREZ"  , "C" , 12 , 0 } )
	Aadd( aStrut , { "EMISSAO" 	, "D" , 08 , 0 } )
	Aadd( aStrut , { "VENCTO"  	, "D" , 08 , 0 } )
	Aadd( aStrut , { "VENCREA"  , "D" , 08 , 0 } )
	Aadd( aStrut , { "VALOR" 	, "N" , 12 , 2 } )
	Aadd( aStrut , { "SDACRES" 	, "N" , 12 , 2 } )
	Aadd( aStrut , { "SDDECRE"  , "N" , 12 , 2 } )
	Aadd( aStrut , { "SALDO" 	, "N" , 12 , 2 } )
	Aadd( aStrut , { "PEDIDO"	, "C" , 06 , 0 } )
	Aadd( aStrut , { "NUMBCO" 	, "C" , 15 , 0 } )
	Aadd( aStrut , { "LEG" 		, "N" , 01 , 0 } )
	Aadd( aStrut , { "RECNOE1"  , "N" , 20 , 0 } )


	cArqOP := CriaTrab(aStrut)

	if select("XTIT") > 0
		XTIT->(dbclosearea())
	endif

	dbUseArea(.T.,,cArqOP,"XTIT",.F.,.F.)

// ******************** Monta query para selecao de dados no banco
	cMarca := XTIT->(GetMark())
	Processa( { || xfBuscaTit() })

	Aadd(aCores, {'XTIT->LEG == 0 ',"BR_VERDE"	})	//RISCO C
	Aadd(aCores, {'XTIT->LEG == 1 ',"BR_VERMELHO"	})	//"Risco não Preenchido



	DbSelectArea( "XTIT" )
	XTIT->( DbGoTop() )



	oFont20  := TFont():New("Arial",9,20,.T.,.T.,5,.T.,5,.T.,.F.)

	PRIVATE aButtons :=	{}
	Aadd(aButtons, {"Legend", {|| MBLegen()} , "Legend...", "Legenda      "		, {|| .T.}} )
// ******************** Interface com usuario
	Define MsDialog oDlg Title cCabecalho From aSize[1], aSize[2] To aSize[3], aSize[4] Pixel


	oMarkF := MsSelect():New( "XTIT","OK",,aCampos,@lInvert,@cMarca ,{34,05,(oDlg:nHeight/2)-120,(oDlg:nWidth/2)-05},,,,,aCores)
	oMarkF:oBrowse:blDbLClick := {|| nRec := XTIT->(Recno()), RecLock("XTIT", .F.), XTIT->OK := Iif( XTIT->OK == cMarca, ' ', cMarca), MsUnLock(),XTIT->(DbGoTo(nRec)), oMarkF:oBrowse:Refresh() }
	oMarkF:oBrowse:bAllMark   := {|| nRec := XTIT->(Recno()), XTIT->(DbEval( {|| (RecLock("XTIT", .F.), XTIT->OK := Iif( XTIT->OK == cMarca, ' ', cMarca), MsUnLock()) })), XTIT->(DbGoTo(nRec)), oMarkF:oBrowse:Refresh() }

	@ (oDlg:nHeight/2)-88, 005 SAY oSay1 PROMPT "Titulo De"  SIZE 60, 15 OF oDlg COLORS 0, 16777215 FONT oFont20 PIXEL
	@ (oDlg:nHeight/2)-80, 005 MSGET  oObserv VAR xcNumDe	 SIZE 60,015  OF oDlg FONT oFont20 PIXEL

	@ (oDlg:nHeight/2)-88, 91 SAY oSay1 PROMPT "Titulo Ate"  SIZE 60, 15 OF oDlg COLORS 0, 16777215 FONT oFont20 PIXEL
	@ (oDlg:nHeight/2)-80, 91 MSGET  oObserv VAR xcNumTe	 SIZE 60,015  OF oDlg FONT oFont20 PIXEL

	@ (oDlg:nHeight/2)-80, 250 BUTTON "Filtrar" SIZE 060, 017 PIXEL OF oDlg ACTION (xfBuscar(xcNumDe, xcNumTe))

	Activate MsDialog oDlg ON INIT EnchoiceBar(oDlg,{|| Processa( {||impBolet(cMarca)})},{|| lOK := .F., oDlg:End()},,@aButtons) Centered
	// ACTIVATE MSDIALOG oDlg ON INIT EnchoiceBar(oDlg,{||lOK:=.T., Alert(                },{||           , oDlg:End()},,@aButtons)


Return()

Static Function impBolet(cMarca)
	local xlOpc			:=	.T.
	/* local xcTitulo		:=	''
	local xdVencrea		:=	''
	local xnValor		:=	''
	local xcAssunto		:=	'Boletos, NF: '
	local xcMensage		:=	'Boletos enviados com Sucesso'
	local xcFileLoc		:=	''
	local xcFileNet		:=	''
	local xcFileEnv		:=	''
	local priImpress	:=	.T.
	local xaMail		:=	strtokarr(SuperGetMV('MB_MAILAUT', .F., 'smtp.plasticosmb.com.br:587|automatico@plasticosmb.com.br|Mb#2020a'), '|')
	local xcR			:=	Char(13) + Char(10)
	Local aAttach		:= {}
	Local cFrom 		:= Nil
	Local cCc			:= ""
	Local cBcc			:= ""
	&& Atributos para Seleçço dos Dados a Imprimir */

	private cAlias
	private cCpoMark
	private cIndexName
	private cIndexKey
	private cFilter
	private lFiltrado

	private cBanco
	private aCampos
	private aDadosEmp
	private aDadosSel
	private aDadosTit
	private aDadosBanco
	private aDadosSac
	private cNossoNum
	private cCodBarra
	private cLinhaDig
	private aFrases
	private cProtesto

	private oReport
	// private aLogoBco
	private lMostraPrg
	private cGrpPerg
	private aPergs
	private cTamanho
	private ctitulo
	private cDesc1
	private cDesc2
	private cDesc3
	private wnrel
	private areturn
	private nLastKey
	private nModelo

	//Dados para Conta da MB Importados
	Private	_cBanco	:= "237"
	Private	_cAgen 	:= "3368 "
	Private	_cConta := "000664    "

	default lPrgOnInit :=	.F.
	default cCodBanco  :=	"001" && Banco do Brasil
	default cFiltro    :=	""
	default nModelo    :=	1

	lMostraPrg  :=	lPrgOnInit && Indica se irç abrir as Perguntas na Inicializaçço
	cBanco	  	:=	cCodBanco && Informa o Código do Banco a ser gerado o Boleto
	cNossoNum	:=	""
	cCodBarra   :=	""
	cLinhaDig	:=	""
	aCampos	  	:=	{}
	aDadosSel   :=	{}
	aDadosEmp   :=	{}
	aDadosTit   :=	{}
	aDadosBanco :=	{}
	aDadosSac   :=	{}
	aFrases	  	:=	{}
	aPergs	  	:=	{}
	cTamanho 	:=	"M"
	ctitulo  	:=	"Impressao de Boleto com Codigo de Barras"
	cDesc1   	:=	"Este programa destina-se a impressao do Boleto Bancario com Codigo de Barras."
	cDesc2   	:=	"Serç impresso somente os tçtulos transferidos para Cobrança Simples."
	cDesc3   	:=	"Especifico para o Banco do Brasil."
	cAlias  	:=	"SE1"
	cCpoMark	:=	"E1_OK"
	wnrel    	:=	"BOLETO"
	nModelo	  	:=	nModelo
	areturn  	:=	{"Zebrado", 1,"Administracao", 2, 2, 1, "",1 }
	nLastKey 	:=	0


	/* if !ExistDir( 'c:\pdf' )
		MakeDir( 'c:\pdf' )
	endif */


	XTIT->(dbGoTop())

	While !(XTIT->(EOF()))
		if alltrim(XTIT->OK) != cMarca
			XTIT->(dbSkip())
			Loop
		endif
		DbSelectArea("SE1")
		SE1->(DBGOTO(XTIT->RECNOE1))

		marcaTitulComoBoletoMB()

		XTIT->(dbSkip())
		
		/* //if SE1->(dbSeek(xFilial("SE1") + XTIT->PREFIXO + XTIT->NUM + XTIT->PARCELA ))
			if empty(xcTitulo) .or. xcTitulo == XTIT->NUM
				if priImpress
					oReport := FWMSPrinter():New(XTIT->NUM, IMP_PDF, .T.,"\",.T.,,,,.F.,.F.,.F.,.F.)
					oReport:SetPortrait()
					oReport:SetPaperSize(9)
					oReport:cPathPDF := 'c:\pdf\'
					oReport:GetViewPDF()
					priImpress := .F.
				endif
				oReport:StartPage()
				xfMontaRel()
				oReport:EndPage()
			else
				oReport:EndPage()
				oReport:Preview()
				Ms_Flush()

				xcMensage	:=	'Prezado Cliente,' + xcR 
				xcMensage	+=	SE1->E1_NOMCLI + xcR + xcR + xcR
				xcMensage	+=	'Para sua comodidade e com o objetivo de facilitar o recebimento dos boletos de' + xcR
				xcMensage	+=	'cobrança evitando possíveis problemas com atrasos no seu recebimento, segue' + xcR
				xcMensage	+=	'boleto em anexo.' + xcR + xcR
				xcMensage	+=	'Caso deseje alterar o e-mail cadastrado ou em caso de dúvidas, gentileza entrar em' + xcR 
				xcMensage	+=	'contato através dos canais abaixo:' + xcR + xcR + xcR 
				xcMensage	+=	'1. E-mail: <a href="mailto:cadastro@plasticosmb.com.br">cadastro@plasticosmb.com.br</a>' + xcR 
				xcMensage	+=	'2. Telefone: <strong>19 3852 9082</strong>' + xcR
				xcMensage	+=	'Esta é uma mensagem automática. Favor não responder.' + xcR

				xcFileLoc	:=	'c:\pdf\' + xcTitulo + '.pdf'
				xcFileNet	:=	'\pdf\' + xcTitulo + '.pdf'
				xcFileEnv	:=	'\pdf\enviados\' + xcTitulo + '.pdf'
				Aadd(aAttach,xcFileNet)
				cpyT2S(xcFileLoc,'\pdf') */
				// fErase(xcFileLoc)
				/*
				if U_fSendMail(cFrom,'fin01@plasticosmb.com.br',cCc,cBcc,xcAssunto+xcTitulo,xcMensage,aAttach)
					//NGSendMail('Cláudio Alves','cmgalves@gmail.com','fin01@plasticosmb.com.br','majic@majic.com.br', xcAssunto+xcTitulo, xcFileNet , xcMensage, xaMail[1], xaMail[2], xaMail[3],,,)
					// fErase(xcFileEnv)
					fRename(xcFileNet,xcFileEnv)
				endif
				*/
				/* oReport := FWMSPrinter():New(XTIT->NUM, IMP_PDF, .T.,"\",.T.,,,,.F.,.F.,.F.,.F.)
				oReport:SetPortrait()
				oReport:SetPaperSize(9)
				oReport:cPathPDF := 'c:\pdf\'
				oReport:GetViewPDF()
				oReport:StartPage() 
				xfMontaRel()
				//oReport:EndPage()
				//oReport:Preview()
				//Ms_Flush()
				aAttach := {}
			endif

//		else
//			XTIT->(dbSkip())
//			Loop
//		endif

		xcTitulo := XTIT->NUM
		xdVencrea := DTOC(XTIT->VENCREA)
		xnValor := Transform(XTIT->SALDO,"999,999,999.99")

		XTIT->(dbSkip())*/

		/*
		if XTIT->(EOF())
			oReport:EndPage()
			oReport:Preview()
			Ms_Flush()

			xcFileLoc	:=	'c:\pdf\' + xcTitulo + '.pdf'
			xcFileNet	:=	'\pdf\' + xcTitulo + '.pdf'
			xcFileEnv	:=	'\pdf\enviados\' + xcTitulo + '.pdf'
			Aadd(aAttach,xcFileNet)
			cpyT2S(xcFileLoc,'\pdf')
			// fErase(xcFileLoc)
			/*
			if U_fSendMail(cFrom,'fin01@plasticosmb.com.br',cCc,cBcc,xcAssunto+xcTitulo,xcMensage,aAttach)
				aAttach := {}
				//NGSendMail('Cláudio Alves','cmgalves@gmail.com','fin01@plasticosmb.com.br',, xcAssunto+xcTitulo, xcFileNet , xcMensage, xaMail[1], xaMail[2], xaMail[3],,,)
				// fErase(xcFileEnv)
				fRename(xcFileNet,xcFileEnv)
			endif
			*/
		//endif
	Enddo
	/* oReport:EndPage()
	oReport:Preview()
	Ms_Flush()

	xcFileLoc	:=	'c:\pdf\' + xcTitulo + '.pdf'
	xcFileNet	:=	'\pdf\' + xcTitulo + '.pdf'
	xcFileEnv	:=	'\pdf\enviados\' + xcTitulo + '.pdf'
	Aadd(aAttach,xcFileNet)
	cpyT2S(xcFileLoc,'\pdf') */
	XTIT->(dbGoTop())
	// oMarkF:oBrowse:Refresh()

Return xlOpc




static function xfMontaRel()
	local nTaxa := 0
	Local nDesc := 0


	aAdd(aDadosEmp,SM0->M0_NOMECOM) 															&& [1]Nome da Empresa
	aAdd(aDadosEmp,SM0->M0_ENDCOB) 																&& [2]Endereço
	aAdd(aDadosEmp,alltrim(SM0->M0_BAIRCOB)+", "+alltrim(SM0->M0_CIDCOB)+", "+SM0->M0_ESTCOB) 	&& [3]Complemento
	aAdd(aDadosEmp,"CEP: "+Subs(SM0->M0_CEPCOB,1,5)+"-"+Subs(SM0->M0_CEPCOB,6,3)) 				&& [4]CEP
	aAdd(aDadosEmp,"PABX/FAX: "+SM0->M0_TEL) 													&& [5]Telefones
	aAdd(aDadosEmp,"CNPJ: "+Transform(SM0->M0_CGC,"@R 99.999.999/9999-99"))  					&& [6]CNPJ
	aAdd(aDadosEmp,"I.E.: "+Transform(SM0->M0_INSC,"@R 999.999.999.999")) 						&& [7]I.E

	SA1->(dbSetOrder(1))
	SA1->(dbSeek( xFilial("SA1") + SE1->E1_CLIENTE + SE1->E1_LOJA  ))
	If Alltrim(FWFilial()) == '01' //Somente Plasticos MB 
		If SA1->A1_ZZTXBOL == "1"
			nTaxa := GetMv("ZZ_TXBOL")
		Endif
	EndIf
	dbSelectArea("SA6")
	dbSetOrder(1)
	If Alltrim(FWFilial()) == '02'
		dbSeek(xFilial("SA6")+_cBanco+_cAgen+_cConta, .T.)
	Else
		dbSeek(xFilial("SA6")+'0013362680677-3   ', .T.)
	EndIf

	dbSelectArea("SEE")
	dbSetOrder(1)
	If Alltrim(FWFilial()) == '02'
		dbSeek(xFilial("SEE")+_cBanco+_cAgen+_cConta, .T.)
	Else
		dbSeek(xFilial("SEE")+'0013362680677-3   003', .T.)
	EndIf

	dbSelectArea("SA1")
	dbSetOrder(1)
	dbSeek(xFilial("SA1")+SE1->E1_CLIENTE+SE1->E1_LOJA)

	If !EMPTY(SA1->A1_GRPVEN)
		//Regras de negocio buscar descontos financeiros do grupo
		dbSelectArea("ACS")
		ACS->(DbSetorder(3))
		ACS->(dbSeek(xfilial("ACS")+SA1->A1_GRPVEN))
	else
		//Regras de negocio buscar descontos financeiros por cliente
		dbSelectArea("ACS")
		DbSetorder(2)
		dbSeek(xfilial("ACS")+SA1->A1_COD+SA1->A1_LOJA)
	EndIf
	dbSelectArea("ACN")
	DbSetOrder(1)
	DBSEEK(xFilial("ACN")+ACS->ACS_CODREG)
	aDadosBanco := {}
	aAdd(aDadosBanco,SA6->A6_COD)												&& [1]Numero do Banco
	aAdd(aDadosBanco,SA6->A6_NREDUZ)											&& [2]Nome do Banco
	aAdd(aDadosBanco,subStr(SA6->A6_AGENCIA, 1, 5))								&& [3]Agência
	aAdd(aDadosBanco,subStr(SA6->A6_NUMCON,1,Len(alltrim(SA6->A6_NUMCON)))) 	&& [4]Conta Corrente
	aAdd(aDadosBanco,subStr(SA6->A6_DVCTA,Len(alltrim(SA6->A6_DVCTA)),1))		&& [5]Dçgito da conta corrente
	aAdd(aDadosBanco,"17-019") 													&& [6]Codigo da Carteira Completo
	aAdd(aDadosBanco,alltrim(SEE->EE_ZZCART))									&& [7]Carteira - Campo Pers. no SEE
	aAdd(aDadosBanco,alltrim(SEE->EE_CODEMP)) 									&& [8]Convçnio do Banco
	aAdd(aDadosBanco,Len(alltrim(SEE->EE_CODEMP))) 								&& [9]Nç de Dçgitos do Convçnio do Banco
	aAdd(aDadosBanco,SEE->EE_FAXATU) 											&& [10]Nç Seq. Interno para Uso com o Boleto
	aAdd(aDadosBanco,"")

	aDadosSac:={}
	if Empty(SA1->A1_ENDCOB)
		aAdd(aDadosSac,alltrim(SA1->A1_NOME))   		    		            && [1]Razço Social
		aAdd(aDadosSac,alltrim(SA1->A1_COD)+"-"+SA1->A1_LOJA)		    		&& [2]Código
		aAdd(aDadosSac,alltrim(SA1->A1_END)+"-"+alltrim(SA1->A1_BAIRRO)) 		&& [3]Endereço
		aAdd(aDadosSac,alltrim(SA1->A1_MUN))							    	&& [4]Cidade
		aAdd(aDadosSac,SA1->A1_EST)											&& [5]Estado
		aAdd(aDadosSac,SA1->A1_CEP) 											&& [6]CEP
		aAdd(aDadosSac,SA1->A1_CGC) 									    	&& [7]CNPJ
		aAdd(aDadosSac,SA1->A1_PESSOA)								    	&& [8]PESSOA
		aAdd(aDadosSac,ACN->ACN_DESFIN)								    	&& [9]TX FIN BOLETO
		aAdd(aDadosSac,ACN->ACN_TEXBOL)								    	&& [10]TEXTO BOLETO
	else
		aAdd(aDadosSac,alltrim(SA1->A1_NOME))		    		                && [1]Razço Social
		aAdd(aDadosSac,alltrim(SA1->A1_COD)+"-"+SA1->A1_LOJA)		    		&& [2]Código
		aAdd(aDadosSac,alltrim(SA1->A1_ENDCOB)+"-"+alltrim(SA1->A1_BAIRROC)) 	&& [3]Endereço
		aAdd(aDadosSac,alltrim(SA1->A1_MUNC))							    	&& [4]Cidade
		aAdd(aDadosSac,SA1->A1_ESTC)											&& [5]Estado
		aAdd(aDadosSac,SA1->A1_CEPC) 											&& [6]CEP
		aAdd(aDadosSac,SA1->A1_CGC) 									    	&& [7]CNPJ
		aAdd(aDadosSac,SA1->A1_PESSOA)								    		&& [8]PESSOA
		aAdd(aDadosSac,ACN->ACN_DESFIN)								    	&& [9]TX FIN BOLETO
		aAdd(aDadosSac,ACN->ACN_TEXBOL)								    	&& [10]TEXTO BOLETO
	endif

	aDadosTit:={}
	aAdd(aDadosTit,alltrim(SE1->E1_NUM)+alltrim(SE1->E1_PARCELA))				&& [1] Número do tçtulo
	aAdd(aDadosTit,SE1->E1_EMISSAO)											&& [2] Data da emissço do tçtulo
	aAdd(aDadosTit,dDataBase)													&& [3] Data da emissço do boleto
/*
	Ajustado para venvimento real, como está no cnab
	Delatorre 18/04/2022

	aAdd(aDadosTit,SE1->E1_VENCTO)                 							&& [4] Data do vencimento

*/	aAdd(aDadosTit,SE1->E1_VENCREA)                 							&& [4] Data do vencimento real
	//Desconto Financeiro
	If Alltrim(FWFilial()) == '01' //Regra Exclusiva da Plasticos MB
		nDesc := SE1->E1_DECRESC //Round((SE1->E1_SALDO + nTaxa) * (aDadosSac[9]/100),2)
		//If !Empty(aDadosSac[10])
		aAdd(aDadosTit,((SE1->E1_SALDO + nTaxa - nDesc) - SomaAbat(SE1->E1_PREFIXO,SE1->E1_NUM,SE1->E1_PARCELA,"R",1,,SE1->E1_CLIENTE,SE1->E1_LOJA)))&& [5] Valor do tçtulo
	else
		aAdd(aDadosTit,((SE1->E1_SALDO + nTaxa) - SomaAbat(SE1->E1_PREFIXO,SE1->E1_NUM,SE1->E1_PARCELA,"R",1,,SE1->E1_CLIENTE,SE1->E1_LOJA)))&& [5] Valor do tçtulo
	Endif
	
	aAdd(aDadosTit,SE1->E1_PREFIXO )     										&& [6] Prefixo do Tçtulo
	aAdd(aDadosTit,"DM")	      												&& [7] Tipo do Titulo Espécie de Docto Padrao (DM=DUPLICATA MERCANTIL, DS=DUPLICATA DE SERVIçO, RC=RECIBO)

	aFrases := {}

	//aAdd(aFrases,'Juros de R$ '+AllTrim(Transform(Round(((SE1->E1_SALDO + nTaxa) - SomaAbat(SE1->E1_PREFIXO,SE1->E1_NUM,SE1->E1_PARCELA,"R",1,,SE1->E1_CLIENTE,SE1->E1_LOJA)) * GetMV('MB_TXJUROS'),2),"999,999,999.99")) + ' ao dia')
	//aAdd(aFrases,'Multa de R$ '+AllTrim(Transform(Round(((SE1->E1_SALDO + nTaxa) - SomaAbat(SE1->E1_PREFIXO,SE1->E1_NUM,SE1->E1_PARCELA,"R",1,,SE1->E1_CLIENTE,SE1->E1_LOJA)) * GetMV('MB_TXMULTA'),2),"999,999,999.99")) + ' apçs vencimento')
	aAdd(aFrases,'Juros de R$ '+AllTrim(Transform(Round(aDadosTit[5]  * GetMV('MB_TXJUROS'),2),"999,999,999.99")) + ' ao dia')
	aAdd(aFrases,'Multa de R$ '+AllTrim(Transform(Round(aDadosTit[5]  * GetMV('MB_TXMULTA'),2),"999,999,999.99")) + ' apos vencimento')	
	
	aAdd(aFrases,'Negativação após 04 dias do vencimento')

	aAdd(aFrases,"PARCELA N.: " + SE1->E1_PARCELA )
	If !Empty(aDadosSac[10])
		aAdd(aFrases,"Valor Original: "+Transform(aDadosTit[5]+nDesc,"@E 99,999,999.99")+" "+Alltrim(aDadosSac[10])+Transform(nDesc,"@E 99,999,999.99") )
	else
		aAdd(aFrases,"")
	EndIf

	nossoNro()

	CodBarra()

	PrintRel()


return


static function nossoNro()

	local cBase		:=	""
	local cDV		:=	""
	local cNossoNro	:=	""

	local cBanco	:=	alltrim(aDadosBanco[1])
	local cCarteira :=	alltrim(aDadosBanco[7])
	local cConvenio	:=	alltrim(aDadosBanco[8])
	local nDigConv	:=	aDadosBanco[9]
	local cCodSeq	:=	alltrim(aDadosBanco[10])

	cNossoNro	:=	alltrim(replace(SE1->E1_NUMBCO, '-', ''))

	if Empty(cNossoNro)
		if cCarteira == "17"
			if nDigConv == 7
				cBase := alltrim(cConvenio)+right(alltrim(cCodSeq),10)
				cDV	  := ""
			elseif nDigConv == 6

				cBase := alltrim(cConvenio)+right(alltrim(cCodSeq),5)
				cDV	  := U_xfMod11(cBase,9,2,cBanco)
			endif
			cNossoNro  := cBase + cDV
			GrvNumSeq(Soma1(alltrim(cCodSeq)))
		ElseIf cCarteira == '09'
			cNossoNro  := FINRL1B()
		endif
	endif

	cNossoNum := Alltrim(cNossoNro)
	GrvNossNum()

return


Static Function GrvNumSeq(cCodSeq)
	dbSelectArea("SEE")
	dbSetOrder(1)
	If Alltrim(FWFilial()) == '02'
		dbSeek(xFilial("SEE")+_cBanco+_cAgen+_cConta, .T.)
	Else
		dbSeek(xFilial("SEE")+'0013362680677-3   003', .T.)
	EndIf
	RecLock("SEE")
	SEE->EE_FAXATU := cCodSeq
	MsUnLock()
return

static function grvNossNum()
	dbSelectArea("SE1")
	RecLock("SE1",.f.)
	SE1->E1_NUMBCO := cNossoNum
	SE1->E1_ZZBLT := .T.
	MsUnlock()
return

static function retNossoNro()
	local nDigConv	:= aDadosBanco[9]
	local cNossoNro := cNossoNum


	if nDigConv == 6
		cNossoNro:= left(cNossoNro,Len(cNossoNro)-1) + "-" + Right(cNossoNro,1)
	elseif nDigConv == 7
		cNossoNro:= cNossoNro
	else
		cNossoNro:= cNossoNro
	endif


return (cNossoNro)


static function CodBarra()
	local cBanco	  := aDadosBanco[1]
	local cAgencia    := aDadosBanco[3]
	local cConta      := aDadosBanco[4] && Sem DAC
	local cCarteira   := aDadosBanco[7]
	local nDigConv	  := aDadosBanco[9]
	local cVencto	  := DTOS(aDadosTit[4]) && Converte para AAAAMMDD
	local cMoeda	  := "9" && Código da Moeda no Banco - 9 = Real
	local cNNumSemDV  := ""
	local cCampoLivre := ""
	local cFator	  := ""
	local cDigBarra	  := ""
	local cParte1	  := ""
	local cDig1		  := ""
	local cParte2	  := ""
	local cDig2		  := ""
	local cParte3	  := ""
	local cDig3		  := ""
	local cParte4	  := ""
	local cParte5	  := ""
	Local nDiasFator  := aDadosTit[4] - ctod("07/10/97")

	&& Ajusta a Agencia para 4 Dçgitos
	cAgencia:=left(cAgencia,4)

	&& Define o Nosso Número sem DV e Parte do Campo Livre
	&& Variçvel para Cada Banco e cada Tipo de Convçnio
	if cBanco == "001" && Banco do Brasil
		if nDigConv == 4 && Dçgitos do Convçnio de 4 Dçgitos (Com DV)
			cNNumSemDV  := left(cNossoNum,11)
			cCampoLivre := cNNumSemDV+cAgencia+strZero(val(cConta),8)+cCarteira	&& 11 + 4 + 8 + 2 = 25

		elseif nDigConv == 6 && Dçgitos do Convçnio de 6 Dçgitos (Com DV)
			cNNumSemDV  := left(cNossoNum,11)
			cCampoLivre := cNNumSemDV+cAgencia+strZero(val(cConta),8)+cCarteira && 11 + 4 + 8 + 2 = 25

		elseif nDigConv == 7 && Dçgitos do Convçnio de 7 Dçgitos (Sem DV) - Faixa Acima de 1.000.000 - Somente para Carteiras 16 e 18
			cNNumSemDV  := cNossoNum
/*
A carteira estava chumabada em 21, e nos outros está com a variável cCarteira
No boleto gerado pelo banco está 17
Na SEE está 17
Alterado para usar a cCarteira
Delatorre, 19/04/2022

			cCampoLivre := "000000"+cNNumSemDV+"21" && 6 + 17 + 2 = 25
*/

			cCampoLivre := "000000"+cNNumSemDV+cCarteira && 6 + 17 + 2 = 25

		else
			cNNumSemDV:= cNossoNum
			cCampoLivre := cNNumSemDV+cAgencia+strZero(val(cConta),8)+cCarteira && 11 + 4 + 8 + 2 = 25
		endif

		&& Banco Bradesco
	elseif cBanco == "237"
		cNNumSemDV  := left(cNossoNum,11)
		cCampoLivre := cAgencia+cCarteira+cNNumSemDV+strZero(val(cConta),7)+"0" && 4 + 2 + 11 + 7 + 1 = 25

		&& Banco Safra
	elseif cBanco == "422"
		cNNumSemDV  := left(cNossoNum,13)
		cCampoLivre := cAgencia+cNNumSemDV+strZero(val(cConta),7) +"0" && 4 + 2 + 11 + 7 + 1 = 25

		&& Banco Itaç ou Votorantim
	elseif cBanco == "341" .or. cBanco == "655"
		cNNumSemDV  := left(cNossoNum,11)
		cCampoLivre := cNNumSemDV+Right(cNossoNum,1)+cAgencia+strZero(val(cConta),5)+U_xfMod10(cAgencia+cConta,2,1,"Divisor")+"000"	&& 11 + 1 + 4 + 5 + 1 + 3 = 25

	else && Para outros Bancos - Estudar as Especificaççes de Outros Bancos
		cNNumSemDV:= cNossoNum
		cCampoLivre := cNNumSemDV+cAgencia+strZero(val(cConta),8)+cCarteira && 11 + 4 + 8 + 2 = 25
	endif

	&& Define o Fator de Vencimento com o Valor do Tçtulo

	&& Banco do Brasil
	&& Regra: Deduzir do Vencto a Data Base de 03/07/2000 e Acrescer a 1000
	// Regra do Fator de Vencimento para voltar para 4 digitos tanto BB com Bradesco a regra é a mesma
	// voltar o numerador para 1000 com 4 digitos
	/*
	If cBanco == "001" //BB
		cFator := Str(1000+(STOD(cVencto)-STOD("20000703")),4) && Fator = 4 Dçgitos
	elseif cBanco == "237"
		IF nDiasFator > 9999
			nDiasFator := nDiasFator - 9000 //Subtrair 9000 para ele voltar para 1000 igual banco pediu
			cFator 	   := strzero(nDiasFator,4)
		Else	
			cFator 	   := strzero(nDiasFator,4)
		EndIf
	EndIf
	*/
	IF nDiasFator > 9999
		nDiasFator := nDiasFator - 9000 //Subtrair 9000 para ele voltar para 1000 igual banco pediu
		cFator 	   := strzero(nDiasFator,4)
	Else	
		cFator 	   := strzero(nDiasFator,4)
	EndIf

	cFator += strZero(aDadosTit[5]*100,10) && Valor = 10 Dçgitos	
	cCampoLivre := cBanco+cMoeda+cFator+cCampoLivre

	&& Dçgito Verificador do Campo Livre
	If cBanco == "237"
		cDigBarra   := Alltrim(Str(Modulo11B(cCampoLivre)))
	Else
		cDigBarra   := U_xfMod11(cCampoLivre,2,9,cBanco,2)
	EndIf

	&& Composiçço Final do Código de Barra
	cCodBarra := subStr(cCampoLivre,1,4)+cDigBarra+subStr(cCampoLivre,5,Len(cCampoLivre))

	&& Composiçço da Linha Digitável
	cParte1 := cBanco

	cParte1  := cParte1 + cMoeda
	cParte1  := cParte1 + subStr(cCodBarra,20,5) && Posiçço 20 a 24 do Cçd. de Barras
	cDig1    := U_xfMod10(cParte1,2,1) && xfMod10, alternando com bases de 2 e 1 - DAC
	cParte2  := subStr(cCodBarra,25,10) && Posiçço 25 a 34 do Cçd. de Barras
	cDig2    := U_xfMod10(cParte2,2,1) && xfMod10, alternando com bases de 2 e 1 - DAC
	cParte3  := subStr(cCodBarra,35,10) && Posiçço 35 a 44 do Cçd. de Barras
	cDig3    := U_xfMod10(cParte3,2,1) && xfMod10, alternando com bases de 2 e 1 - DAC
	cParte4  := cDigBarra && DV do Cçd. de Barra Em xfMod11 Calculado Previamente
	cParte5  := cFator && Fator de Vencto + Valor

	&& Montagem Final da Linha Digitçvel
	cLinhaDig := 	subStr(cParte1,1,5)+"."+subStr(cparte1,6,4)+cDig1+" "+;
		subStr(cParte2,1,5)+"."+subStr(cparte2,6,5)+cDig2+" "+;
		subStr(cParte3,1,5)+"."+subStr(cparte3,6,5)+cDig3+" "+;
		cParte4+" "+;
		cParte5

return


static function printRel()

	local oFont8   :=	TFont():new("Arial",9,8,.T.,.F.,5,.T.,5,.T.,.F.)
	local oFont10  :=	TFont():new("Arial",9,10,.T.,.T.,5,.T.,5,.T.,.F.)
	local oFont11c :=	TFont():new("Courier New",9,11,.T.,.T.,5,.T.,5,.T.,.F.)
	local oFont21  :=	TFont():new("Arial",9,21,.T.,.T.,5,.T.,5,.T.,.F.)
	local oFont15n :=	TFont():new("Arial",9,15,.T.,.F.,5,.T.,5,.T.,.F.)
	local aBitmap  :=	{"System\Bitmaps\"+Iif (Alltrim(FWFilial()) == '02',"LOGOBRA.BMP","LOGOBB.BMP")}
	local cString  :=	""
	local nI 	   :=	0
	local nR	   :=	16
	local nC	   :=	50
	local nRow1	   :=	0
	local nRow2	   :=	0
	local nRow3	   :=	0


	nRow1 := 0

	oReport:line(nRow1+0150,500,nRow1+0070, 500)
	oReport:line(nRow1+0150,710,nRow1+0070, 710)
	oReport:sayBitMap(nRow1+0075,94,aBitMap[1],0400,0072)
	oReport:sayBitMap(nRow1+0075,94,aBitMap[1],0400,0072)
	oReport:say(nRow1+nC+0075,513,aDadosBanco[1]+"-9",oFont21)
	oReport:say(nRow1+nR+0084,1900,"Comprovante de Entrega",oFont10)
	oReport:line(nRow1+0150,100,nRow1+0150,2300)
	oReport:say(nRow1+nR+0150,100 ,"Cedente",oFont8)
	oReport:say(nRow1+nR+0200,100 ,aDadosEmp[1],oFont10)

	oReport:say(nRow1+nR+0150,1060,"Agência/Código Cedente",oFont8)
	oReport:say(nRow1+nR+0200,1060,aDadosBanco[3]+"/"+aDadosBanco[4]+"-"+aDadosBanco[5],oFont10)

	oReport:say(nRow1+nR+0150,1510,"Nro.Documento",oFont8)
	oReport:say(nRow1+nR+0200,1510,aDadosTit[6]+aDadosTit[1],oFont10)

	oReport:say(nRow1+nR+0250,100 ,"Sacado",oFont8)
	oReport:say(nRow1+nR+0300,100 ,SubStr(aDadosSac[1],1,56),oFont10) && Nome do Cliente

	oReport:say(nRow1+nR+0250,1060,"Vencimento",oFont8)
	oReport:say(nRow1+nR+0300,1060,strZero(Day(aDadosTit[4]),2) +"/"+ strZero(Month(aDadosTit[4]),2) +"/"+ Right(Str(Year(aDadosTit[4])),4),oFont10)

	oReport:say(nRow1+nR+0250,1510,"Valor do Documento",oFont8)
	oReport:say(nRow1+nR+0300,1550,Transform(aDadosTit[5],"@E 99,999,999.99"),oFont10)

	oReport:say(nRow1+nR+0400,0100,"Recebi(emos) o bloqueto/título",oFont10)
	oReport:say(nRow1+nR+0450,0100,"com as características acima.",oFont10)
	oReport:say(nRow1+nR+0350,1060,"Data",oFont8)
	oReport:say(nRow1+nR+0350,1410,"Assinatura",oFont8)
	oReport:say(nRow1+nR+0450,1060,"Data",oFont8)
	oReport:say(nRow1+nR+0450,1410,"Entregador",oFont8)

	oReport:line(nRow1+0250, 100,nRow1+0250,1900 ) && Linha Horizontal
	oReport:line(nRow1+0350, 100,nRow1+0350,1900 ) && Linha Horizontal
	oReport:line(nRow1+0450,1050,nRow1+0450,1900 ) && Linha Horizontal
	oReport:line(nRow1+0550, 100,nRow1+0550,2300 ) && Linha Horizontal

	oReport:line(nRow1+0550,1050,nRow1+0150,1050 ) && Linha Vertical
	oReport:line(nRow1+0550,1400,nRow1+0350,1400 ) && Linha Vertical
	oReport:line(nRow1+0350,1500,nRow1+0150,1500 ) && Linha Vertical
	oReport:line(nRow1+0550,1900,nRow1+0150,1900 ) && Linha Vertical

	oReport:say(nRow1+nR+0165,1910,"(  )Mudou-se"                                	,oFont8)
	oReport:say(nRow1+nR+0205,1910,"(  )Ausente"                                   ,oFont8)
	oReport:say(nRow1+nR+0245,1910,"(  )Não existe núm indicado"                  	,oFont8)
	oReport:say(nRow1+nR+0285,1910,"(  )Recusado"                                	,oFont8)
	oReport:say(nRow1+nR+0325,1910,"(  )Não procurado"                             ,oFont8)
	oReport:say(nRow1+nR+0365,1910,"(  )Endereço insuficiente"                  	,oFont8)
	oReport:say(nRow1+nR+0405,1910,"(  )Desconhecido"                            	,oFont8)
	oReport:say(nRow1+nR+0445,1910,"(  )Falecido"                                  ,oFont8)
	oReport:say(nRow1+nR+0485,1910,"(  )Outros(anotar no verso)"                  	,oFont8)



	nRow2 := 0

	&& Pontilhado Separador
	For nI := 100 to 2300 step 50
		oReport:Line(nRow2+0580, nI,nRow2+0580, nI+30)
	Next nI

	oReport:sayBitMap(nRow2+0635,94,aBitMap[1],0400,0072)

	oReport:line(nRow2+0710,100,nRow2+0710,2300) && Linha Horizontal
	oReport:line(nRow2+0710,500,nRow2+0630, 500) && Linha Vertical
	oReport:line(nRow2+0710,710,nRow2+0630, 710) && Linha Vertical

	oReport:say(nRow2+nC+0635,513,aDadosBanco[1]+"-9",oFont21)	&& [1]Numero do Banco
	oReport:say(nRow2+nR+0644,1755,"RECIBO DO SACADO",oFont10)		&& Descriçço da Seçço

	oReport:line(nRow2+0810,100,nRow2+0810,2300 ) && Linha Horizontal
	oReport:line(nRow2+0910,100,nRow2+0910,2300 ) && Linha Horizontal
	oReport:line(nRow2+0980,100,nRow2+0980,2300 ) && Linha Horizontal
	oReport:line(nRow2+1050,100,nRow2+1050,2300 ) && Linha Horizontal

	oReport:line(nRow2+0910,500,nRow2+1050,500)   && Linha Vertical
	oReport:line(nRow2+0980,750,nRow2+1050,750)	 && Linha Vertical
	oReport:line(nRow2+0910,1000,nRow2+1050,1000) && Linha Vertical
	oReport:line(nRow2+0910,1300,nRow2+0980,1300) && Linha Vertical
	oReport:line(nRow2+0910,1480,nRow2+1050,1480) && Linha Vertical

	oReport:say(nRow2+nR+0710,100 ,"local de Pagamento",oFont8)
	oReport:say(nRow2+nR+0750,100 ,"QUALQUER BANCO ATE O VENCIMENTO",oFont10)

	oReport:say(nRow2+nR+0710,1810,"Vencimento",oFont8)
	cString	:= strZero(Day(aDadosTit[4]),2) +"/"+ strZero(Month(aDadosTit[4]),2) +"/"+ Right(Str(Year(aDadosTit[4])),4)
	nCol := 1810+(374-(len(cString)*22))
	oReport:say(nRow2+nR+0750,nCol,cString,oFont11c)

	oReport:say(nRow2+nR+0810,100 ,"Cedente",oFont8)

	oReport:say(nRow2+nR+0850,100 ,aDadosEmp[1],oFont10)				&& Nome da Empresa

	oReport:say(nRow2+nR+0810,1810,"Agência/Código Cedente",oFont8)
	cString := alltrim(Subs(aDadosBanco[3],1,4))
	cString += if(empty(Subs(aDadosBanco[3],5,1)),"","-"+Subs(aDadosBanco[3],5,1))+"/"+aDadosBanco[4]+"-"+aDadosBanco[5]
	nCol := 1810+(374-(len(cString)*22))+40
	oReport:say(nRow2+nR+0850,nCol,cString,oFont11c)

	oReport:say(nRow2+nR+0910,100 ,"Data do Documento",oFont8)
	oReport:say(nRow2+nR+0940,100, strZero(Day(aDadosTit[2]),2) +"/"+ strZero(Month(aDadosTit[2]),2) +"/"+ Right(Str(Year(aDadosTit[2])),4),oFont10)

	oReport:say(nRow2+nR+0910,505 ,"Nro.Documento",oFont8)
	oReport:say(nRow2+nR+0940,605 ,aDadosTit[6]+aDadosTit[1],oFont10) && Prefixo+Numero+Parcela

	oReport:say(nRow2+nR+0910,1005,"Espécie Doc.",oFont8)
	oReport:say(nRow2+nR+0940,1050,aDadosTit[7],oFont10) && Tipo do Titulo

	oReport:say(nRow2+nR+0910,1305,"Aceite",oFont8)
	oReport:say(nRow2+nR+0940,1400,"N",oFont10)

	oReport:say(nRow2+nR+0910,1485,"Data do Processamento",oFont8)
	oReport:say(nRow2+nR+0940,1550,strZero(Day(aDadosTit[3]),2) +"/"+ strZero(Month(aDadosTit[3]),2) +"/"+ Right(Str(Year(aDadosTit[3])),4),oFont10) && Data de impressao

	oReport:say(nRow2+nR+0910,1810,"Nosso Número",oFont8)
	cString:= RetNossoNro()
	nCol := 1850+(374-(len(cString)*22))
	oReport:say(nRow2+nR+0940,nCol,cString,oFont11c)

	oReport:say(nRow2+nR+0980,100 ,"Uso do Banco",oFont8)

	oReport:say(nRow2+nR+0980,505 ,"Carteira",oFont8)
	oReport:say(nRow2+nR+1010,555 ,aDadosBanco[7],oFont10)

	oReport:say(nRow2+nR+0980,755 ,"Espécie",oFont8)
	oReport:say(nRow2+nR+1010,805 ,"R$",oFont10)

	oReport:say(nRow2+nR+0980,1005,"Quantidade",oFont8)
	oReport:say(nRow2+nR+0980,1485,"Valor",oFont8)

	oReport:say(nRow2+nR+0980,1810,"Valor do Documento",oFont8)
	cString:= Transform(aDadosTit[5],"@E 99,999,999.99")
	nCol := 1810+(374-(len(cString)*22))
	oReport:say(nRow2+nR+1010,nCol,cString,oFont11c)

	oReport:say(nRow2+nR+1050, 100,"Instruções (Todas informações deste bloqueto sço de exclusiva responsabilidade do cedente)",oFont8)
	If !Empty(aFrases)
		oReport:say(nRow2+nR+1150, 100,aFrases[1],oFont10)
		oReport:say(nRow2+nR+1200, 100,aFrases[2],oFont10)
		oReport:say(nRow2+nR+1250, 100,aFrases[3],oFont10)
		oReport:say(nRow2+nR+1300, 100,aFrases[4],oFont10)
		oReport:say(nRow2+nR+1350, 100,aFrases[5],oFont10)
	EndIf
	oReport:say(nRow2+nR+1050,1810,"(-)Desconto/Abatimento",oFont8)
	oReport:say(nRow2+nR+1120,1810,"(-)Outras Deduções",oFont8)
	oReport:say(nRow2+nR+1190,1810,"(+)Mora/Multa",oFont8)
	oReport:say(nRow2+nR+1260,1810,"(+)Outros Acréscimos",oFont8)
	oReport:say(nRow2+nR+1330,1810,"(=)Valor Cobrado",oFont8)

	oReport:say(nRow2+nR+1400,100 ,"Sacado",oFont8)
	oReport:say(nRow2+nR+1430,400 ,aDadosSac[1]+" ("+aDadosSac[2]+")",oFont10)
	oReport:say(nRow2+nR+1483,400 ,aDadosSac[3],oFont10)
	oReport:say(nRow2+nR+1536,400 ,aDadosSac[4]+" - "+aDadosSac[5] + " - " + aDadosSac[6],oFont10) && Cidade+Estado+CEP


	oReport:say(nRow2+nR+1605, 100,"Sacador/Avalista " + aDadosBanco[11],oFont8)
	oReport:say(nRow2+nR+1645,1810,"Autenticação Mecânica",oFont8)

	oReport:line(nRow2+0710,1800,nRow2+1400,1800)
	oReport:line(nRow2+1120,1800,nRow2+1120,2300)
	oReport:line(nRow2+1190,1800,nRow2+1190,2300)
	oReport:line(nRow2+1260,1800,nRow2+1260,2300)
	oReport:line(nRow2+1330,1800,nRow2+1330,2300)
	oReport:line(nRow2+1400, 100,nRow2+1400,2300)
	oReport:line(nRow2+1640, 100,nRow2+1640,2300)

	nRow3 := -50

	&& Pontilhado Separador
	For nI := 100 to 2300 step 50
		oReport:Line(nRow3+1880, nI, nRow3+1880, nI+30)
	Next nI

	oReport:line(nRow3+2000,100,nRow3+2000,2300) && Linha Horizontal
	oReport:line(nRow3+2000,500,nRow3+1920,0500) && Linha Vertical
	oReport:line(nRow3+2000,710,nRow3+1920,0710) && Linha Vertical

	oReport:sayBitMap(nRow3+1925,94,aBitMap[1],0400,0072) 	   && Logotipo do Banco
	oReport:say(nRow3+nC+1925,513,aDadosBanco[1]+"-9",oFont21)	&& [1]Numero do Banco
	oReport:say(nRow3+nR+1934,755,cLinhaDig,oFont15n)		   && Linha Digitavel do Codigo de Barras

	oReport:line(nRow3+2100,100,nRow3+2100,2300) && Linha Horizontal
	oReport:line(nRow3+2200,100,nRow3+2200,2300) && Linha Horizontal
	oReport:line(nRow3+2270,100,nRow3+2270,2300) && Linha Horizontal
	oReport:line(nRow3+2340,100,nRow3+2340,2300) && Linha Horizontal

	oReport:line(nRow3+2200, 500,nRow3+2340, 500) && Linha Vertical
	oReport:line(nRow3+2270, 750,nRow3+2340, 750) && Linha Vertical
	oReport:line(nRow3+2200,1000,nRow3+2340,1000) && Linha Vertical
	oReport:line(nRow3+2200,1300,nRow3+2270,1300) && Linha Vertical
	oReport:line(nRow3+2200,1480,nRow3+2340,1480) && Linha Vertical

	oReport:say(nRow3+nR+2000, 100,"local de Pagamento",oFont8)
	oReport:say(nRow3+nR+2055, 100,"QUALQUER BANCO ATE O VENCIMENTO",oFont10)

	oReport:say(nRow3+nR+2000,1810,"Vencimento",oFont8)
	cString  := strZero(Day(aDadosTit[4]),2) +"/"+ strZero(Month(aDadosTit[4]),2) +"/"+ Right(Str(Year(aDadosTit[4])),4)
	nCol	 	 := 1810+(374-(len(cString)*22))
	oReport:say(nRow3+nR+2040,nCol,cString,oFont11c)

	oReport:say(nRow3+nR+2100, 100,"Cedente",oFont8)

	oReport:say(nRow3+nR+2140,100 ,aDadosEmp[1],oFont10)				&& Nome da Empresa

	oReport:say(nRow3+nR+2100,1810,"Agência/Código Cedente",oFont8)
	cString  := alltrim(Subs(aDadosBanco[3],1,4))
	cString  += if(empty(Subs(aDadosBanco[3],5,1)),"","-"+Subs(aDadosBanco[3],5,1))+"/"+aDadosBanco[4]+"-"+aDadosBanco[5]
	nCol 	 := 1810+(374-(len(cString)*22))+40
	oReport:say(nRow3+nR+2140,nCol,cString ,oFont11c)

	oReport:say(nRow3+nR+2200, 100,"Data do Documento",oFont8)
	oReport:say(nRow3+nR+2230, 100, strZero(Day(aDadosTit[2]),2) +"/"+ strZero(Month(aDadosTit[2]),2) +"/"+ Right(Str(Year(aDadosTit[2])),4), oFont10)

	oReport:say(nRow3+nR+2200, 505,"Nro.Documento",oFont8)
	oReport:say(nRow3+nR+2230, 605,aDadosTit[6]+aDadosTit[1],oFont10) && Prefixo+Numero+Parcela

	oReport:say(nRow3+nR+2200,1005,"Espécie Doc.",oFont8)
	oReport:say(nRow3+nR+2230,1050,aDadosTit[7],oFont10) && Tipo do Titulo

	oReport:say(nRow3+nR+2200,1305,"Aceite",oFont8)
	oReport:say(nRow3+nR+2230,1400,"N",oFont10)

	oReport:say(nRow3+nR+2200,1485,"Data do Processamento",oFont8)
	oReport:say(nRow3+nR+2230,1550,strZero(Day(aDadosTit[3]),2) +"/"+ strZero(Month(aDadosTit[3]),2) +"/"+ Right(Str(Year(aDadosTit[3])),4),oFont10) && Data impressao

	oReport:say(nRow3+nR+2200,1810,"Nosso Número",oFont8)
	cString  := RetNossoNro()
	nCol 	 := 1850+(374-(len(cString)*22))
	oReport:say(nRow3+nR+2230,nCol,cString,oFont11c)

	oReport:say(nRow3+nR+2270, 100,"Uso do Banco",oFont8)

	oReport:say(nRow3+nR+2270, 505,"Carteira",oFont8)
	oReport:say(nRow3+nR+2300, 555,aDadosBanco[7],oFont10)

	oReport:say(nRow3+nR+2270, 755,"Espécie",oFont8)
	oReport:say(nRow3+nR+2300, 805,"R$",oFont10)

	oReport:say(nRow3+2270,1005,"Quantidade",oFont8)
	oReport:say(nRow3+2270,1485,"Valor",oFont8)

	oReport:say(nRow3+nR+2270,1810,"Valor do Documento",oFont8)
	cString  := Transform(aDadosTit[5],"@E 99,999,999.99")
	nCol 	 := 1810+(374-(len(cString)*22))
	oReport:say(nRow3+nR+2300,nCol,cString,oFont11c)

	oReport:say(nRow3+nR+2340, 100,"Instruções (Todas informações deste bloqueto são de exclusiva responsabilidade do cedente)",oFont8)
	If !Empty(aFrases)
		/*
		oReport:say(nRow2+nR+2440, 100,aFrases[1],oFont10)
		oReport:say(nRow2+nR+2490, 100,aFrases[2],oFont10)
		oReport:say(nRow2+nR+2540, 100,aFrases[3],oFont10)
		oReport:say(nRow2+nR+2590, 100,aFrases[4],oFont10)
		oReport:say(nRow2+nR+2640, 100,aFrases[5],oFont10)
		*/
		oReport:say(nRow2+nR+2410, 100,aFrases[1],oFont10)
		oReport:say(nRow2+nR+2460, 100,aFrases[2],oFont10)
		oReport:say(nRow2+nR+2510, 100,aFrases[3],oFont10)
		oReport:say(nRow2+nR+2560, 100,aFrases[4],oFont10)
		oReport:say(nRow2+nR+2610, 100,aFrases[5],oFont10)
	EndIf
	oReport:say(nRow3+nR+2340,1810,"(-)Desconto/Abatimento",oFont8)
	oReport:say(nRow3+nR+2410,1810,"(-)Outras Deduções",oFont8)
	oReport:say(nRow3+nR+2480,1810,"(+)Mora/Multa",oFont8)
	oReport:say(nRow3+nR+2550,1810,"(+)Outros Acréscimos",oFont8)
	oReport:say(nRow3+nR+2620,1810,"(=)Valor Cobrado",oFont8)

	oReport:say(nRow3+nR+2690, 100,"Sacado",oFont8)
	oReport:say(nRow3+nR+2700, 400,aDadosSac[1]+" ("+aDadosSac[2]+")",oFont10)

	oReport:say(nRow3+nR+2753, 400,aDadosSac[3],oFont10)
	oReport:say(nRow3+nR+2806, 400,aDadosSac[4]+" - "+aDadosSac[5]+" - "+aDadosSac[6],oFont10) && Cidade+Estado+CEP

	oReport:say(nRow3+nR+2868, 100,"Sacador/Avalista " + aDadosBanco[11],oFont8)
	oReport:say(nRow3+nR+2908,1810,"Autenticação Mecânica",oFont8)

	oReport:line(nRow3+2000,1800,nRow3+2690,1800) && Linha Vertical
	oReport:line(nRow3+2410,1800,nRow3+2410,2300) && Linha Horizontal
	oReport:line(nRow3+2480,1800,nRow3+2480,2300) && Linha Horizontal
	oReport:line(nRow3+2550,1800,nRow3+2550,2300) && Linha Horizontal
	oReport:line(nRow3+2620,1800,nRow3+2620,2300) && Linha Horizontal
	oReport:line(nRow3+2690, 100,nRow3+2690,2300) && Linha Horizontal

	oReport:line(nRow3+2905, 100,nRow3+2905,2300) && Linha Horizontal

	oReport:say(nRow3+nR+3060,1800,"FICHA DE COMPENSAÇÃO",oFont10)

	oReport:FwMsBar("INT25",67.5,2.5,cCodBarra,oReport,.F.,Nil,Nil,0.029,0.9,Nil,Nil,"A",.F.)

return



User Function xfMod10(cStr,nMultIni,nMultFim,cTipo)

	local nCont	  := 0
	local nSoma	  := 0
	local nRes	  := 0
	local cChar   := ""
	local nMult   := nMultIni
	local cRet	  := ""

	default nMultIni:= 2
	default nMultFim:= 1
	default cTipo   := "Dezena" && Tipo de Subtraçço Final "Dezena" ou "Divisor"

	&& Prepara a String
	cStr := alltrim(cStr)

	&& Percorre da Direita para a Esquerda
	For nCont := Len(cStr) to 1 Step -1
		&& Avalia se o Item ç um Número
		cChar := subStr(cStr,nCont,1)
		if isAlpha( cChar )
			Help(" ", 1, "ONLYNUM")
			return .f.
		End

		&& Calcula a multiplicaçço e se for maior que 9 soma os 2 algarismos para sempre retornar 1 dçgito
		nRes:= val(cChar) * nMult
		if nRes > 9
			nRes:= val(left(Str(nRes,2),1)) + val(Right(Str(nRes,2),1))
		endif

		&& Acumula a Soma da Multiplicaçço dos Elementos pelo Multiplicador
		nSoma += nRes

		&& Redefine o Novo Multiplicador
		nMult:= IIf(nMult==nMultfim,nMultIni,If(nMultIni>nMultfim,--nMult,++nMult))
	Next

	&& Calcula a Dezena imediatamente posterior a Soma Calculada
	nDezena := alltrim(Str(nSoma,12))
	nDezena := val(alltrim(Str(val(subStr(nDezena,1,1))+1,12))+"0")

	&& Calcula o Resto da Divisço
	nRest := Mod(nSoma,10)

	&& Calcula o DV Final
	if cTipo == "Dezena"
		cRet  := Right(Str(nDezena - nRest),1)
	elseif cTipo == "Divisor"
		if nRest == 0
			cRet := "0"
		else
			cRet := Right(Str(10 - nRest),1)
		endif
	endif

return (cRet)

	&& Funçço de xfMod11 do Padrço do Sistema (Fonte SM1M150) modificada para retorno do dçgito verificador de diversos bancos
	&& Uso de Exemplo:  Alert(U_xfMod11("28398200001",9,2,"001"))
User Function xfMod11(cStr,nMultIni,nMultFim,cBanco,nTipo)

	local nCont	  := 0
	local nSoma	  := 0
	local cChar   := ""
	local nMult   := nMultIni
	local cRet	  := ""

	default nMultIni:= 9
	default nMultFim:= 2
	default nTipo   := 1 && 1=Nosso Número / 2=Codigo de Barras

	&& Prepara a String
	cStr := alltrim(cStr)

	&& Percorre da Direita para a Esquerda
	For nCont := Len(cStr) to 1 Step -1
		&& Avalia se o Item ç um Número
		cChar := subStr(cStr,nCont,1)
		if isAlpha( cChar )
			Help(" ", 1, "ONLYNUM")
			return .f.
		End

		&& Acumula a Soma da Multiplicaçço dos Elementos pelo Multiplicador
		nSoma += val(cChar) * nMult

		&& Redefine o Novo Multiplicador
		nMult:= IIf(nMult==nMultfim,nMultIni,If(nMultIni>nMultfim,--nMult,++nMult))
	Next

	&& Calcula o Resto da Divisço
	nRest := Mod(nSoma,11)

	&& Define Como serç o Resultado do Dçgito Verificador

	&& Se for Banco do Brasil
	if cBanco == "001"
		if nTipo == 1 && Para Nosso Número
			if nRest < 10
				cRet:= Str(nRest,1)
			elseif nRest == 10
				cRet:= "X"
			endif

		elseif nTipo == 2 && Para Código de Barras
			nRest:= 11 - nRest
			if nRest == 0 .Or. nRest == 10 .Or. nRest == 11
				cRet:= "1"
			else
				cRet:= Str(nRest,1)
			endif
		endif

		&& Se for Bradesco
	elseif cBanco == "237" .or. (cBanco == "422" .and. nTipo == 2)
			if nRest == 0
				cRet := "0"
			elseif nRest == 1 //11 - 1 = 10 => P
				cRet := "P"
			else
				nRest := 11-nRest
				cRet  := Str(nRest,1)
			endif

		&& Se for Safra
	elseif cBanco == "422" .and. nTipo == 1
		if nRest == 0
			cRet := "1"
		elseif nRest == 1 && 11 - 1 = 10 => P
			cRet := "0"
		else
			nRest := 11-nRest
			cRet  := Str(nRest,1)
		endif

		&& Se for Itau ou Votorantim
	elseif cBanco == "341" .or. cBanco == "655"
		nRest := 11-nRest
		nRest := Iif (nRest == 0 .Or. nRest == 1 .Or. nRest == 10 .Or. nRest == 11, 1 , nRest)
		cRet  := Str(nRest,1)

		&& Se for Caixa Econçmica Federal
	elseif cBanco == "104"
		nRest := 11-nRest
		nRest := Iif (nRest > 9, 0 , nRest)
		cRet  := Str(nRest,1)

		&& Se Banco nço Especificado ou nço constar tratamento para o banco - Considera o Cçlculo Padrço
	else
		nRest := IIf(nRest==0 .or. nRest==1, 0 , 11-nRest)
		cRet  := Str(nRest,1)

	endif

return cRet





Static function xfBuscar(xTitDe, xTitTe)
	local titDe :=	xTitDe
	local titTe :=	xTitTe

	default titDe	:=	""
	default titTe	:=	""

	cQuery 	:= 		 "SELECT "
	cQuery  += xcR + "	* "
	cQuery 	+= xcR + "FROM "
	cQuery 	+= xcR + "	vw_boletoReceber "

	if empty(titDe) .and. empty(titTe)
		cQuery 	+= xcR + "WHERE "
		cQuery 	+= xcR + "	E1_EMISSAO >= CONVERT(VARCHAR(08), GETDATE()-4, 112) AND "
		cQuery 	+= xcR + "	E1_NUMBCO = '' "
	elseif empty(titTe)
		titDe := Right('000000000' + alltrim(titDe), 9)
		cQuery 	+= xcR + "WHERE "
		cQuery 	+= xcR + "	E1_NUM = '" + titDe + "' "
	elseif !empty(titDe) .and. !empty(titTe)
		if titDe > titTe
			titDe := Right('000000000' + alltrim(titDe), 9)
			titTe := Right('000000000' + alltrim(titTe), 9)
			cQuery 	+= xcR + "WHERE "
			cQuery 	+= xcR + "	E1_NUM between '" + titTe + "' and '" + titDe + "' "
		else
			titDe := Right('000000000' + alltrim(titDe), 9)
			titTe := Right('000000000' + alltrim(titTe), 9)
			cQuery 	+= xcR + "WHERE "
			cQuery 	+= xcR + "	E1_NUM between '" + titDe + "' and '" + titTe + "' "
		endif
	endif

	cQuery 	+= xcR + "ORDER BY "
	cQuery 	+= xcR + "	1,2,3,4 "

	MemoWrite("C:\erp\sql\Boletos_filtro.SQL",cQuery)


	if select("XTT") > 0
		XTT->(dbclosearea())
	endif

	TcQuery StrTran(cQuery,xcR,"") New Alias XTT

	XTIT->(dbGoTop())
	While !(XTIT->(EOF()))
		RecLock("XTIT",.F.,.T.)
		XTIT->(dbDelete())
		XTIT->(MsUnlOCK())

		XTIT->(dbSkip())
	Enddo


	XTT->(dbGoTop())
	While !(XTT->(EOF()))
		dbSelectArea("XTIT")
		RecLock("XTIT",.T.)
		XTIT->OK   			:=	iif(empty(XTT->E1_NUMBCO), cMarca, '')
		XTIT->TIPO   		:=	XTT->E1_TIPO
		XTIT->PREFIXO   	:=	XTT->E1_PREFIXO
		XTIT->NUM  			:=	XTT->E1_NUM
		XTIT->PARCELA   	:=	XTT->E1_PARCELA
		XTIT->CLIENTE 		:=	XTT->E1_CLIENTE
		XTIT->LOJA 			:=	XTT->E1_LOJA
		XTIT->NOMCLI 		:=	XTT->E1_NOMCLI
		XTIT->NATUREZ   	:=	XTT->E1_NATUREZ
		XTIT->EMISSAO 		:=	STOD(XTT->E1_EMISSAO)
		XTIT->VENCTO 		:=	STOD(XTT->E1_VENCTO)
		XTIT->VENCREA 		:=	STOD(XTT->E1_VENCREA)
		XTIT->VALOR 		:=	XTT->E1_VALOR
		XTIT->SDACRES 		:=	XTT->E1_SDACRES
		XTIT->SDDECRE 		:=	XTT->E1_SDDECRE
		XTIT->SALDO 		:=	XTT->E1_SALDO
		XTIT->PEDIDO  		:=	XTT->E1_PEDIDO
		XTIT->NUMBCO   		:=	XTT->E1_NUMBCO
		XTIT->LEG  			:=	XTT->LEG
		XTIT->RECNOE1		:=  XTT->RECNOE1
		dbSelectArea("XTT")
		XTT->(dbSkip())
	Enddo

	XTT->(dbCloseArea())
	XTIT->(dbGoTop())
	oMarkF:oBrowse:Refresh()
Return


Static function xfBuscaTit()
	If Alltrim(FWFilial()) <> '02'
		cQuery 	:= 		 "SELECT "
		cQuery  += xcR + "	* "
		cQuery 	+= xcR + "FROM "
		cQuery 	+= xcR + "	vw_boletoReceber "
		cQuery 	+= xcR + "WHERE "
		cQuery 	+= xcR + "	E1_EMISSAO = CONVERT(VARCHAR(08), GETDATE(), 112) AND "
		// cQuery 	+= xcR + "	E1_NUM BETWEEN '000107323' AND '000107369' "
		cQuery 	+= xcR + "	E1_NUMBCO = '' "
		cQuery 	+= xcR + "ORDER BY "
		cQuery 	+= xcR + "	1,2,3,4 "
	else
		cQuery 	:= " SELECT "
		cQuery 	+= " E1_TIPO, E1_PREFIXO, E1_NUM, E1_PARCELA, E1_CLIENTE, "
		cQuery 	+= " E1_LOJA, E1_NOMCLI, E1_NATUREZ, E1_EMISSAO, E1_VENCTO, E1_VENCREA, "
		cQuery 	+= " E1_VALOR, E1_SDACRES, E1_SDDECRE, E1_SALDO, E1_PEDIDO, "
		cQuery 	+= " E1_NUMBCO, "
		cQuery 	+= " E1_NUMBOR, "
		cQuery 	+= "	CASE "
		cQuery 	+= "		WHEN E1_NUMBCO = '' "
		cQuery 	+= "		THEN 0 "
		cQuery 	+= "		ELSE 1 "
		cQuery 	+= "	END LEG, E1_PORTADO, "
		cQuery 	+= "	E1_AGEDEP, E1_CONTA, "
		cQuery 	+= "	CONVERT(INT, CAST(E1_VENCREA AS DATETIME) - CAST(E1_EMISSAO AS DATETIME)) DIAS,"
		cQuery 	+= "	A1_ZZMAIL2,"
		cQuery 	+= "	A.R_E_C_N_O_ AS 'RECNOE1' "
		cQuery 	+= " FROM "
		cQuery 	+= RETSQLNAME("SE1")+" A WITH (NOLOCK) LEFT JOIN "
		cQuery 	+= RETSQLNAME("SC5")+" B WITH (NOLOCK) ON "
		cQuery 	+= "	E1_PEDIDO = C5_NUM "
		cQuery 	+= "	AND C5_FILIAL = E1_FILIAL "
		cQuery 	+= "	AND B.D_E_L_E_T_  = '' "
		cQuery 	+= "	AND C5_CONDPAG NOT IN ('001' ) "
		cQuery 	+= "	AND C5_FRETEMB NOT IN ('3' ) "
		cQuery 	+= "	LEFT JOIN "
		cQuery 	+= 	RETSQLNAME("SE4")+" C WITH (NOLOCK) ON "
		cQuery 	+= "	C5_CONDPAG = E4_CODIGO "
		cQuery 	+= "	AND C.D_E_L_E_T_  = '' "
		cQuery 	+= "	AND E4_DESCRI NOT LIKE '%CART%' "
		cQuery 	+= "	INNER JOIN "
		cQuery 	+= 	RETSQLNAME("SA1")+" D WITH (NOLOCK) ON "
		cQuery 	+= "	E1_CLIENTE = A1_COD "
		cQuery 	+= "	AND E1_LOJA = A1_LOJA "
		cQuery 	+= "	AND D.D_E_L_E_T_  = '' "
		cQuery 	+= " WHERE "
		cQuery 	+= "	E1_FILIAL ='"+ xFilial("SE1")+"'"
		cQuery 	+= "	AND A.D_E_L_E_T_ = '' "
		cQuery 	+= "	AND E1_SALDO > 0 "
		cQuery 	+= "	AND CAST(E1_VENCREA AS DATETIME) - CAST(E1_EMISSAO AS DATETIME) > 3 "
		//cQuery 	+= "	AND E1_NUMBCO = '' "
		cQuery 	+= " ORDER BY "
		cQuery 	+= " 1,2,3,4 "
	EndIf

	MemoWrite("C:\erp\sql\Boletos_inicial.SQL",cQuery)

	if select("XTT") > 0
		XTT->(dbclosearea())
	endif

//Gera o Arquivo de Trabalho
	TcQuery StrTran(cQuery,xcR,"") New Alias XTT

	XTT->(dbGoTop())
	While !(XTT->(EOF()))
		dbSelectArea("XTIT")
		RecLock("XTIT",.T.)
		XTIT->OK   			:=	iif(empty(XTT->E1_NUMBCO), cMarca, '')
		XTIT->TIPO   		:=	XTT->E1_TIPO
		XTIT->PREFIXO   	:=	XTT->E1_PREFIXO
		XTIT->NUM  			:=	XTT->E1_NUM
		XTIT->PARCELA   	:=	XTT->E1_PARCELA
		XTIT->CLIENTE 		:=	XTT->E1_CLIENTE
		XTIT->LOJA 			:=	XTT->E1_LOJA
		XTIT->NOMCLI 		:=	XTT->E1_NOMCLI
		XTIT->NATUREZ   	:=	XTT->E1_NATUREZ
		XTIT->EMISSAO 		:=	STOD(XTT->E1_EMISSAO)
		XTIT->VENCTO 		:=	STOD(XTT->E1_VENCTO)
		XTIT->VENCREA 		:=	STOD(XTT->E1_VENCREA)
		XTIT->VALOR 		:=	XTT->E1_VALOR
		XTIT->SDACRES 		:=	XTT->E1_SDACRES
		XTIT->SDDECRE 		:=	XTT->E1_SDDECRE
		XTIT->SALDO 		:=	XTT->E1_SALDO
		XTIT->PEDIDO  		:=	XTT->E1_PEDIDO
		XTIT->NUMBCO   		:=	XTT->E1_NUMBCO
		XTIT->LEG  			:=	XTT->LEG
		XTIT->RECNOE1		:=  XTT->RECNOE1
		dbSelectArea("XTT")
		XTT->(dbSkip())
	Enddo

	XTT->(dbCloseArea())
	XTIT->(dbGoTop())
Return

Static Function MBLegen()
	local aCores := {}

	Aadd(aCores, {"BR_VERMELHO"	,"Emitido"})
	Aadd(aCores, {"BR_VERDE"   	,"Emitir" })

	BrwLegenda("IMPRESSAO DE BOLETOS","LEGENDAS",aCores)//"Prepara‡„o dos Documentos de Sa¡da"/"Legenda"

Return(.T.)

Static Function FINRL1B()
Local aArea := GetArea()
Local i := 0

dbSelectArea("SEE")
DbSetOrder(1)
dbSeek(xFilial("SEE")+_cBanco+_cAgen+_cConta, .T.)
_cCart   := '09' //SEE->EE_CART
_cNumero := Right(Alltrim(SEE->EE_FAXATU),11)

// Garante que o numero tera 11 digitos

If Len(Alltrim(_cNumero)) <> 11
	_cNumero := Strzero(Val(_cNumero),11)
Endif

// Verifica se nao estourou o contador, se estourou reinicializa
// e grava o proximo numero
If Empty(SE1->E1_NUMBCO)
	dbSelectArea("SEE")
	RecLock("SEE",.F.)
	If _cNumero == "99999999999"
		Replace EE_FAXATU With "00000000001"
	Else
		_nFaxAtu := Val(_cNumero) + 1
		_nFaxAtu := Strzero(_nFaxAtu,11)
		Replace EE_FAXATU With _nFaxAtu
	Endif
	MsUnlock()
Else
	_cNumero := Right(Alltrim(SE1->E1_NUMBCO),11) //	_cNosNum := Left(Alltrim(SE1->E1_NUMBCO),11)
Endif
// Gera digito de controle para o numero sequencial

_nResult := 0
_nSoma   := 0
_cDc     := ""
_nTam    := 7
_nDc     := 0
_nNum    := substr('09',2,1) + _cNumero //SEE->EE_CART


_nSoma   := Val(Substr('09',1,1)) * 2 //SEE->EE_CART
_nResult := _nResult + _nSoma

For i := 1 to 12
	_nSoma  := Val(Substr(_nNum,i,1))*_nTam
	_nResult := _nResult + _nSoma
	_nTam := _nTam - 1
	if _nTam == 1
		_nTam := 7
	Endif
Next

_nDC  := MOD(_nResult,11)

If _nDC >= 1
	_nDC  := 11-_nDc
	IF _nDC < 10
		_cDig := STR(_nDC,1)
	Else
		_cDig := "P"
	Endif
ElseIF _nDC == 0
	_cDig := STR(_nDC,1)
Endif

_Nossonum := _cNumero +_cDig

RestArea(aArea)
Return(_Nossonum)

/*/
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÚÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄ¿±±
±±³Programa  ³ Modulo10 ³ Autor ³ Microsiga             ³ Data ³ 13/10/03 ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄ´±±
±±³Descri‡…o ³ IMPRESSAO DO BOLETO LASE DO HSBC COM CODIGO DE BARRAS      ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
±±³Uso       ³ Especifico para Clientes Microsiga                         ³±±
±±ÀÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
/*/
Static Function Modulo10(cData)
LOCAL L,D,P := 0
LOCAL B     := .F.
L := Len(cData)
B := .T.
D := 0
While L > 0
	P := Val(SubStr(cData, L, 1))
	If (B)
		P := P * 2
		If P > 9
			P := P - 9
		End
	End
	D := D + P
	L := L - 1
	B := !B
End
D := 10 - (Mod(D,10))
If D = 10
	D := 0
End
Return(D)

/*/
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÚÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄ¿±±
±±³Programa  ³ Modulo11 ³ Autor ³ Microsiga             ³ Data ³ 12/06/07 ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄ´±±
±±³Descri‡…o ³ Calculo do Modulo 11                                       ³±±
±±³          ³ para calcular o Dig Verificador do Codigo de Barras BB     ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
±±³Uso       ³ Especifico para Clientes Microsiga                         ³±±
±±ÀÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
/*/
Static Function Modulo11B(cData)
LOCAL L, D, P := 0
L := Len(cdata)
D := 0
P := 1
While L > 0
	P := P + 1
	D := D + (Val(SubStr(cData, L, 1)) * P)
	If P = 9
		P := 1
	End
	L := L - 1
End
D := 11 - (mod(D,11))
If (D == 0 .Or. D == 1 .Or. D == 10 .Or. D == 11)
	D := 1
End
Return(D)

static function marcaTitulComoBoletoMB()
	RecLock("SE1",.f.)
	SE1->E1_NUMBCO := cNossoNum
	SE1->E1_ZZBLT := .T.
	MsUnlock()	
return
