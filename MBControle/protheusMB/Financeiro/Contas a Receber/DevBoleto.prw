#Include "Protheus.ch"
#Include "Topconn.ch"
#INCLUDE "FWPrintSetup.ch"
#INCLUDE "RptDef.ch"

#define RECNO_SELECIONADO 6


Class DevBoleto
    data aTitulos

    public method New() 
	public method impBoleto()
	public method xfMontaRel()
	public method printRel()
	public method sendMail(cCc,cBcc,xcAssunto,xcTitulo,cNomeCli)
	public method getTitulo()
	public method CodBarra()
	public method RetNossoNro()
EndClass


method new(aTitulos) class DevBoleto
	self:aTitulos := aTitulos
return self



method impBoleto(lSendMail) class DevBoleto
	local xlOpc			:=	.T.
	local xcTitulo		:=	''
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
	Local cCc			:= getNewPar("ZZ_CCBOL","cob03@plasticosmb.com.br")
	Local cBcc			:= ""
	local nI 			:=0 
	&& Atributos para Seleçço dos Dados a Imprimir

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
	lSendMail := getNewPar("ZZ_ENVMAL", .F.)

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


	if !ExistDir( 'c:\pdf' )
		MakeDir( 'c:\pdf' )
	endif
	self:aTitulos :=  aSort(self:aTitulos, , , {|x, y| x[1] > y[1]})
	for nI := 1 to Len(self:aTitulos)

		if self:aTitulos[nI,1] ==.f.
			exit 
		endIf
		//nReg := self:getTitulo()
		DbSelectArea("SE1")
		SE1->(DbSetOrder(1))
		if SE1->(DbSeek(self:aTitulos[nI,RECNO_SELECIONADO]))
		
		  while SE1->(!EOF() .and. SE1->E1_FILIAL + SE1->E1_PREFIXO + SE1->E1_NUM == self:aTitulos[nI,RECNO_SELECIONADO])
			
			if SE1->E1_SALDO <= 0
				SE1->(dbSkip())
				loop
			endIf

			cNossoNum := allTrim(SE1->E1_NUMBCO)

			if 	xcTitulo != SE1->E1_NUM
				if priImpress
					//cNossoNum := allTrim(SE1->E1_NUMBCO)
					oReport := FWMSPrinter():New(allTrim(SE1->E1_NUM), IMP_PDF, .T.,"\pdf\",.T.,,,,.F.,.F.,.F.,.F.)
					oReport:SetPortrait()
					oReport:SetPaperSize(9)
					oReport:cPathPDF := 'c:\pdf\'
					oReport:GetViewPDF()
					priImpress := .F.
				endif
			endIf	
				oReport:StartPage()
				aDadosEmp   :=	{}
				aDadosTit   :=	{}
				aDadosBanco :=	{}
				aDadosSac   :=	{}
				aFrases	  	:=	{}
				Self:xfMontaRel()
				oReport:EndPage()
					

				xcTitulo := allTrim(SE1->E1_NUM)
				xdVencrea := DTOC(SE1->E1_VENCREA)
				xnValor := Transform(SE1->E1_SALDO,"999,999,999.99")
				cNomeCli := allTrim(SE1->E1_NOMCLI)

			
			if 	xcTitulo != SE1->E1_NUM	
				if lSendMail==.F.
					oReport:Preview()
				else 
					oReport:print()
					Self:sendMail(cCc,cBcc,xcAssunto+"-"+xcTitulo,xcTitulo,cNomeCli)
				endIf
			endIf
		  SE1->(dbSkip())
		  endDo	
		  priImpress := .t.
		  if lSendMail==.F.
		  	oReport:Preview()
		  else 
		    oReport:print()
			Self:sendMail(cCc,cBcc,xcAssunto+"-"+xcTitulo,xcTitulo,cNomeCli)
		  endIf  

		endIf

	next nI

	 
	 

	

	
Return xlOpc





method xfMontaRel() class DevBoleto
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
		if SA1->(FIELDPOS("A1_ZZTXBOL")) > 0
			If SA1->A1_ZZTXBOL == "1"
				nTaxa := GetMv("ZZ_TXBOL")
			Endif
		else 
			nTaxa :=0
		endIf 

		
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
	aAdd(aDadosBanco,iif( SEE->(FIELDPOS("EE_ZZCART")) > 0 ,alltrim(SEE->EE_ZZCART),"" ) )									&& [7]Carteira - Campo Pers. no SEE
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
		aAdd(aDadosSac,iif( ACN->(FIELDPOS("ACN_DESFIN")) > 0 ,alltrim(ACN->ACN_DESFIN),"" ))								    	&& [9]TX FIN BOLETO
		aAdd(aDadosSac,iif( ACN->(FIELDPOS("ACN_TEXBOL")) > 0 ,alltrim(ACN->ACN_TEXBOL),"" ))								    	&& [10]TEXTO BOLETO
	else
		aAdd(aDadosSac,alltrim(SA1->A1_NOME))		    		                && [1]Razço Social
		aAdd(aDadosSac,alltrim(SA1->A1_COD)+"-"+SA1->A1_LOJA)		    		&& [2]Código
		aAdd(aDadosSac,alltrim(SA1->A1_ENDCOB)+"-"+alltrim(SA1->A1_BAIRROC)) 	&& [3]Endereço
		aAdd(aDadosSac,alltrim(SA1->A1_MUNC))							    	&& [4]Cidade
		aAdd(aDadosSac,SA1->A1_ESTC)											&& [5]Estado
		aAdd(aDadosSac,SA1->A1_CEPC) 											&& [6]CEP
		aAdd(aDadosSac,SA1->A1_CGC) 									    	&& [7]CNPJ
		aAdd(aDadosSac,SA1->A1_PESSOA)								    		&& [8]PESSOA
		aAdd(aDadosSac,iif( ACN->(FIELDPOS("ACN_DESFIN")) > 0 ,alltrim(ACN->ACN_DESFIN),"" ))								    	&& [9]TX FIN BOLETO
		aAdd(aDadosSac,iif( ACN->(FIELDPOS("ACN_TEXBOL")) > 0 ,alltrim(ACN->ACN_TEXBOL),"" ))								    	&& [10]TEXTO BOLETO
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
	if SEE->EE_CODIGO =="001"
		aAdd(aFrases,'JUROS: Taxa Mensal - 6.00 % A PARTIR DE '+dtoc(SE1->E1_VENCREA+1))
		aAdd(aFrases,'MULTA DE 5.00 % A PARTIR DE '+dtoc(SE1->E1_VENCREA+1))	
		aAdd(aFrases,"//// ATENÇÃO //// ->SEGUNDA-VIA")
		aAdd(aFrases,"PROCEDA OS AJUSTES DE VALORES PERTINENTES")
		aAdd(aFrases,"NAO RECEBER APOS 360 DIA(S) DO VENCIMENTO")
		aAdd(aFrases,"PROTESTO "+ dtoc(u_DateWorkDay(SE1->E1_VENCREA,SEE->EE_DIASPRT))+" A PARTIR DESSA DATA COSULTE O BB P/PGTO")
	else
		aAdd(aFrases,"Juros de R$ "+Transform(SE1->E1_VALJUR,"999,999,999.99")+" ao dia")
    	aAdd(aFrases,"Multa de R$ "+Transform( ((6/100) * SE1->E1_VALOR),"999,999,999.99")+" após vencimento")	
		aAdd(aFrases,"Negativação após 4 dias do vencimento")
		aAdd(aFrases,"")
		aAdd(aFrases,"")
		aAdd(aFrases,"") 
	endIf

	aAdd(aFrases,"PARCELA N.: " + SE1->E1_PARCELA )
	If !Empty(aDadosSac[10])
		aAdd(aFrases,"Valor Original: "+Transform(aDadosTit[5]+nDesc,"@E 99,999,999.99")+" "+Alltrim(aDadosSac[10])+Transform(nDesc,"@E 99,999,999.99") )
	else
		aAdd(aFrases,"")
	EndIf

	 self:CodBarra()


	self:PrintRel()






return 



method printRel() class DevBoleto

	local oFont8   :=	TFont():new("Arial",9,8,.T.,.F.,5,.T.,5,.T.,.F.)
	local oFont10  :=	TFont():new("Arial",9,10,.T.,.T.,5,.T.,5,.T.,.F.)
	local oFont11c :=	TFont():new("Courier New",9,11,.T.,.T.,5,.T.,5,.T.,.F.)
	local oFont21  :=	TFont():new("Arial",9,21,.T.,.T.,5,.T.,5,.T.,.F.)
	local oFont15n :=	TFont():new("Arial",9,15,.T.,.F.,5,.T.,5,.T.,.F.)
	local aBitmap  :=	{"System\Bitmaps\"+Iif (Alltrim(FWFilial()) == '02',"LOGOBRA.BMP","LOGOBB.PNG")}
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
	oReport:say(nRow1+nC+0075,513,aDadosBanco[1]+"-9",oFont21)
	oReport:say(nRow1+nR+0084,1900,"Comprovante de Entrega",oFont10)
	oReport:line(nRow1+0150,100,nRow1+0150,2300)
	oReport:say(nRow1+nR+0150,100 ,"Cedente",oFont8)
	oReport:say(nRow1+nR+0200,100 ,aDadosEmp[1],oFont10)

	oReport:say(nRow1+nR+0150,1060,"Agência/Código Cedente",oFont8)
	oReport:say(nRow1+nR+0200,1060,aDadosBanco[3]+"/"+aDadosBanco[4] + IIF(EMPTY(aDadosBanco[5]) ," ", "-"+aDadosBanco[5])  ,oFont10)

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
	cString += if(empty(Subs(aDadosBanco[3],5,1)),"","-"+Subs(aDadosBanco[3],5,1))+"/"+aDadosBanco[4]+ IIF(EMPTY(aDadosBanco[5]) ," ", "-"+aDadosBanco[5]) 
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
	cString:= self:RetNossoNro()
	nCol := 1850+(374-(len(cString)*22))+20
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
		oReport:say(nRow2+nR+1085, 100,aFrases[1],oFont10)
		oReport:say(nRow2+nR+1120, 100,aFrases[2],oFont10)
		oReport:say(nRow2+nR+1155, 100,aFrases[3],oFont10)
		oReport:say(nRow2+nR+1190, 100,aFrases[4],oFont10)
		oReport:say(nRow2+nR+1225, 100,aFrases[5],oFont10)
		oReport:say(nRow2+nR+1260, 100,aFrases[6],oFont10)
		oReport:say(nRow2+nR+1295, 100,aFrases[7],oFont10)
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
	cString  += if(empty(Subs(aDadosBanco[3],5,1)),"","-"+Subs(aDadosBanco[3],5,1))+"/"+aDadosBanco[4]+ IIF(EMPTY(aDadosBanco[5]) ," ", "-"+aDadosBanco[5])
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
	cString  := self:RetNossoNro()
	nCol 	 := 1850+(374-(len(cString)*22))+20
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
		oReport:say(nRow2+nR+2375, 100,aFrases[1],oFont10)
		oReport:say(nRow2+nR+2410, 100,aFrases[2],oFont10)
		oReport:say(nRow2+nR+2445, 100,aFrases[3],oFont10)
		oReport:say(nRow2+nR+2480, 100,aFrases[4],oFont10)
		oReport:say(nRow2+nR+2515, 100,aFrases[5],oFont10)
		oReport:say(nRow2+nR+2550, 100,aFrases[6],oFont10)
		oReport:say(nRow2+nR+2585, 100,aFrases[7],oFont10)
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


method sendMail(cCc,cBcc,xcAssunto,xcTitulo,cNomeCli) class DevBoleto
	local aAttach   :=	{}
	local xcR	    :=	"<br/>"
	local xcMensage := ""
	local cMsg := "", cFile := ""
	local cUser := "", cPass := ""
	local xRet
	local oServer, oMessage

	xcMensage	:=	'Prezado Cliente,' + xcR 
	xcMensage	+=	cNomeCli + xcR + xcR + xcR
	xcMensage	+=	'Para sua comodidade e com o objetivo de facilitar o recebimento dos boletos de' + xcR
	xcMensage	+=	'cobrança evitando possíveis problemas com atrasos no seu recebimento, segue' + xcR
	xcMensage	+=	'boleto em anexo.' + xcR + xcR
	xcMensage	+=	'Caso deseje alterar o e-mail cadastrado ou em caso de dúvidas, gentileza entrar em' 
	xcMensage	+=	'contato através dos canais abaixo:' + xcR + xcR + xcR 
	xcMensage	+=	'1. E-mail: <a href="mailto:cob03@plasticosmb.com.br">cob03@plasticosmb.com.br</a>' + xcR 
	xcMensage	+=	'2. Telefone: <strong>19 3852 9082</strong>' + xcR
	xcMensage	+=	'3. WhatsApp: (19) 99224-7775.' + xcR
	xcMensage	+=	'Esta é uma mensagem automática. Favor não responder.' + xcR
	

	xcFileLoc	:=	'c:\pdf\' + xcTitulo + '.pdf'
	xcFileNet	:=	'\pdf\' + xcTitulo + '.pdf'
	xcFileEnv	:=	'\pdf\enviados\' + xcTitulo + '.pdf'
	Aadd(aAttach,xcFileNet)
	cpyT2S(xcFileLoc,'\pdf')
	oMessage := TMailMessage():New()
    oMessage:Clear()
   
	oMessage:cDate := cValToChar( Date() )
	oMessage:cFrom := getNewPar("ZZ_FROMBOL","infra@plasticosmb.com.br")
	oMessage:cTo   := SA1->A1_EMAIL
	oMessage:cCC   := cCc
	oMessage:cSubject := xcAssunto
	oMessage:cBody := xcMensage
	xRet := oMessage:AttachFile( xcFileNet )
	if xRet < 0
		cMsg := "Could not attach file " + cFile
		FWAlertError( cMsg )
		return
	endif
	
	oServer := tMailManager():New()
	oServer:SetUseSSL( .T. )
	
	cUser := getNewPar("ZZ_USRBOL","infra@plasticosmb.com.br") //"infra@plasticosmb.com.br"
	cPass := getNewPar("ZZ_PASBOL","Infra@mb2025")

	xRet := oServer:Init( "", getNewPar("ZZ_HOSTBOL","email-ssl.com.br"), cUser, cPass, 0, getNewPar("ZZ_PORTBOL",465) )
	if xRet != 0
		cMsg := "Could not initialize SMTP server: " + oServer:GetErrorString( xRet )
		FWAlertError( cMsg )
		return
	endif
	
	xRet := oServer:SetSMTPTimeout( 60 )
	if xRet != 0
		cMsg := "Could not set " + cProtocol + " timeout to " + cValToChar( nTimeout )
		FWAlertError( cMsg )
	endif
	
	xRet := oServer:SMTPConnect()
	if xRet <> 0
		cMsg := "Could not connect on SMTP server: " + oServer:GetErrorString( xRet )
		FWAlertError( cMsg )
		return
	endif
	
	xRet := oServer:SmtpAuth( cUser, cPass )
	if xRet <> 0
		cMsg := "Could not authenticate on SMTP server: " + oServer:GetErrorString( xRet )
		FWAlertError( cMsg )
		oServer:SMTPDisconnect()
		return
	endif
	
	xRet := oMessage:Send( oServer )
	if xRet <> 0
		cMsg := "Could not send message: " + oServer:GetErrorString( xRet )
		FWAlertError( cMsg )
	endif
	
	xRet := oServer:SMTPDisconnect()
	if xRet <> 0
		cMsg := "Could not disconnect from SMTP server: " + oServer:GetErrorString( xRet )
		FWAlertError( cMsg )
	endif

	
return 


method getTitulo() class DevBoleto
	local cAlias := getNextAlias()
	local cSql   := ""	
	local nRet   := 0

	cSql := "SELECT R_E_C_N_O_ AS REG FROM " + RetSqlName('SE1') + " SE1 (nolock) WHERE SE1.E1_PREFIXO+SE1.E1_NUM = '"+self:cNumTitulo+"' and  SE1.D_E_L_E_T_ = ' '"
	TcQuery cSql NEW Alias &cAlias

	if (cAlias)->(!EOF())
		nRet:= (cAlias)->REG
	endIf
	(cAlias)->(DbCloseArea())


return nRet


method CodBarra() class DevBoleto
    local cBanco      := aDadosBanco[1]
    local cAgencia    := aDadosBanco[3]
    local cConta      := aDadosBanco[4] // Sem DAC
    local cCarteira   := aDadosBanco[7]
    local nDigConv    := aDadosBanco[9]
    local cMoeda      := "9" // Código da Moeda no Banco - 9 = Real
    local cNNumSemDV  := ""
    local cCampoLivre := ""
    local cFator      := ""
    local cDigBarra   := ""
    local cParte1     := ""
    local cDig1       := ""
    local cParte2     := ""
    local cDig2       := ""
    local cParte3     := ""
    local cDig3       := ""
    local cParte4     := ""
    local cParte5     := ""
    Local nDiasFator  := aDadosTit[4] - ctod("07/10/97")
    local aApi := {}
    
    aApi := u_getSEA(SE1->E1_PREFIXO,SE1->E1_NUM,SE1->E1_PARCELA,SE1->E1_TIPO)

    // Ajusta a Agencia para 4 Dígitos
    cAgencia:=left(cAgencia,4)

    // Define o Nosso Número sem DV e Parte do Campo Livre
    // Variável para Cada Banco e cada Tipo de Convênio
    if cBanco == "001" // Banco do Brasil
        if nDigConv == 4 // Dígitos do Convênio de 4 Dígitos (Com DV)
            cNNumSemDV  := left(cNossoNum,11)
            cCampoLivre := cNNumSemDV+cAgencia+strZero(val(cConta),8)+cCarteira // 11 + 4 + 8 + 2 = 25

        elseif nDigConv == 6 // Dígitos do Convênio de 6 Dígitos (Com DV)
            cNNumSemDV  := left(cNossoNum,11)
            cCampoLivre := cNNumSemDV+cAgencia+strZero(val(cConta),8)+cCarteira // 11 + 4 + 8 + 2 = 25

        elseif nDigConv == 7 // Dígitos do Convênio de 7 Dígitos (Sem DV) - Faixa Acima de 1.000.000 - Somente para Carteiras 16 e 18
            cNNumSemDV  := cNossoNum
            //cCampoLivre := "000000"+cNNumSemDV+cCarteira // 6 + 17 + 2 = 25
            cCampoLivre := padl("0",11,"0")+cNNumSemDV+cCarteira // 6 + 17 + 2 = 25
        else
            cNNumSemDV:= cNossoNum
            cCampoLivre := cNNumSemDV+cAgencia+strZero(val(cConta),8)+cCarteira // 11 + 4 + 8 + 2 = 25
        endif

        // Banco Bradesco
    elseif cBanco == "237"
        cNNumSemDV  := left(cNossoNum,11)
        cCampoLivre := cAgencia+cCarteira+cNNumSemDV+strZero(val(cConta),7)+"0" // 4 + 2 + 11 + 7 + 1 = 25

        // Banco Safra
    elseif cBanco == "422"
        cNNumSemDV  := left(cNossoNum,13)
        cCampoLivre := cAgencia+cNNumSemDV+strZero(val(cConta),7) +"0" // 4 + 2 + 11 + 7 + 1 = 25

        // Banco Itaú ou Votorantim
    elseif cBanco == "341" .or. cBanco == "655"
        cNNumSemDV  := left(cNossoNum,11)
        cCampoLivre := cNNumSemDV+Right(cNossoNum,1)+cAgencia+strZero(val(cConta),5)+U_xfMod10(cAgencia+cConta,2,1,"Divisor")+"000" // 11 + 1 + 4 + 5 + 1 + 3 = 25

    else // Para outros Bancos - Estudar as Especificações de Outros Bancos
        cNNumSemDV:= cNossoNum
        cCampoLivre := cNNumSemDV+cAgencia+strZero(val(cConta),8)+cCarteira // 11 + 4 + 8 + 2 = 25
    endif

    IF nDiasFator > 9999
        nDiasFator := nDiasFator - 9000 //Subtrair 9000 para ele voltar para 1000 igual banco pediu
        cFator     := strzero(nDiasFator,4)
    Else
        cFator     := strzero(nDiasFator,4)
    EndIf

    cFator += strZero(aDadosTit[5]*100,10) // Valor = 10 Dígitos
    cCampoLivre := cBanco+cMoeda+cFator+cCampoLivre

    // Dígito Verificador do Campo Livre
    If cBanco == "237"
        cDigBarra   := Alltrim(Str(Modulo11B(cCampoLivre)))
    Else
        cDigBarra   := U_xfMod11(cCampoLivre,2,9,cBanco,2)
    EndIf

    // Composição Final do Código de Barra (Cálculo Manual)
    cCodBarra := subStr(cCampoLivre,1,4)+cDigBarra+subStr(cCampoLivre,5,Len(cCampoLivre))

    // Composição da Linha Digitável (Cálculo Manual)
    cParte1 := cBanco

    cParte1  := cParte1 + cMoeda
    cParte1  := cParte1 + subStr(cCodBarra,20,5) // Posição 20 a 24 do Cód. de Barras
    cDig1    := U_xfMod10(cParte1,2,1) // xfMod10, alternando com bases de 2 e 1 - DAC
    cParte2  := subStr(cCodBarra,25,10) // Posição 25 a 34 do Cód. de Barras
    cDig2    := U_xfMod10(cParte2,2,1) // xfMod10, alternando com bases de 2 e 1 - DAC
    cParte3  := subStr(cCodBarra,35,10) // Posição 35 a 44 do Cód. de Barras
    cDig3    := U_xfMod10(cParte3,2,1) // xfMod10, alternando com bases de 2 e 1 - DAC
    cParte4  := cDigBarra // DV do Cód. de Barra Em xfMod11 Calculado Previamente
    cParte5  := cFator // Fator de Vencto + Valor

    // Montagem Final da Linha Digitável (Cálculo Manual)
    cLinhaDig := subStr(cParte1,1,5)+"."+subStr(cparte1,6,4)+cDig1+" "+;
                 subStr(cParte2,1,5)+"."+subStr(cparte2,6,5)+cDig2+" "+;
                 subStr(cParte3,1,5)+"."+subStr(cparte3,6,5)+cDig3+" "+;
                 cParte4+" "+;
                 cParte5

    // Se a API retornou dados, sobrescrevemos as variáveis usando os dados da API formatados
    if len(aApi) > 0
        cCodBarra    := aApi[1]
        cNossoNum    := aApi[3] 
        aDadosTit[5] := aApi[4]
        
        // Formata a linha digitável vinda da API (aApi[2] possui os 47 dígitos cruos)
        cLinhaDig := SubStr(aApi[2],  1, 5) + "." + SubStr(aApi[2],  6, 5) + " " + ;
                     SubStr(aApi[2], 11, 5) + "." + SubStr(aApi[2], 16, 6) + " " + ;
                     SubStr(aApi[2], 22, 5) + "." + SubStr(aApi[2], 27, 6) + " " + ;
                     SubStr(aApi[2], 33, 1) + " " + ;
                     SubStr(aApi[2], 34, 14)
    endIf

    // Gravação Única: Grava a linha digitável no banco de forma segura
    If !Empty(cLinhaDig)
        If SE1->(RecLock("SE1", .F.))
            SE1->E1_XLINHAD := cLinhaDig 
            SE1->(MsUnlock())
        EndIf
    EndIf

return


method RetNossoNro() class DevBoleto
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


user Function DateWorkDay( dDate1 , nDias )

Local nRet		:= 0
Local aHoliday	:=	RetFeriados()

Default lSaturday := .T.
Default lSunday   := .T.
Default lHoliday  := .T.

While .T.
	If nRet == val(nDias)
		Exit
	endif
	If   Dow(dDate1) == 1  .or. ;
		 Dow(dDate1) == 7  .or. ;
		 Ascan(aHoliday,DTOS(dDate1)) > 0 
		dDate1++
		loop	
	Endif
	nRet++
	dDate1++
	
Enddo

Return dDate1



user function getSEA(cPref, cNum,cParcela,cTipo)

  local cAlias := ""
  local cQuery  := ""
  local aRet :={}
   local jDados  := JsonObject():New()



  cAlias := getNextAlias()
  cQuery:= "SELECT EA_FILIAL,EA_PREFIXO,EA_NUM,EA_PARCELA,EA_TIPO, EA_APIMSG,R_E_C_N_O_ as RECNO FROM "+retSqlName("SEA")+" WHERE D_E_L_E_T_='' AND EA_APIMSG!='' AND EA_FILIAL='"+xFilial("SEA")+"' and EA_NUM='"+cNum+"' AND EA_PREFIXO='"+cPref+"' AND EA_PARCELA='"+cParcela+"' AND EA_TIPO='"+cTipo+"'"
  tcQuery cQuery New Alias (cAlias)

  if (cAlias)->(!EOF())
   
        dbSelectArea("SEA")
        SEA->(dbSetOrder(1))
        SEA->(dbgoto((cAlias)->RECNO))
		cJsoSEA := SEA->EA_APIMSG
		if !empty(cJsoSEA)
			cError  := jDados:FromJson(cJsoSEA)

			IF ! Empty(cError)
					FWAlertError("Houve um erro na conversão do texto para objeto: " + cErro, "Falha no 'parse' do JSON")
			endIf 
			aadd(aRet,jDados["response"]["codigoBarraNumerico"])
			aadd(aRet,jDados["response"]["linhaDigitavel"])
			aadd(aRet,jDados["response"]["numero"])
			aadd(aRet,SEA->EA_SALDO)

		ENDiF  

   

    (cAlias)->(dbSkip())
  endIf
    (cAlias)->(dbCloseArea())
return aRet
