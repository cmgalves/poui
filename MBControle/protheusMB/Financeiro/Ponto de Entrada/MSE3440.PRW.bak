/*
revisões
20140226 --> Ajuste das notas de faturamento e exclusões.
20151028 --> Cálculo de comissão para representante exportação + dolar.
*/
#INCLUDE "PROTHEUS.CH"
#INCLUDE "TOPCONN.CH"

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºPrograma  ³MSE3440   ºAutor  ³ Cláudio & Victor   º Data ³  02/09/10   º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Ponto de entrada para o cálculo da comissão na rotina de   º±±
±±º          ³ recalculo da comissão.                                     º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºUso       ³ SIGAFIN - FINA440.                                         º±±
±±ÈÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
*/
User Function MSE3440()
//Variaveis locais do sistema
Local aArea    	:=	GetArea()
Local aAreaSF1 	:=	GetArea('SF1')
Local aAreaSF2 	:=	GetArea('SF2')
Local aAreaSE5 	:=	GetArea('SE5')
Local aAreaSA3 	:=	GetArea('SA3')
Local aAreaSC5  :=  GetArea('SC5')
Local aAreaSA1  :=  GetArea('SA1')
Local xnVlrTit	:=	0
Local xcPara	:=	'tic01@plasticosmb.com.br'
Local xcMensag	:=	''
Local xcR		:=	Char(13) + Char(10)

//Variaveis Privates do sistema
Private nValorBco 	:=	0
Private nValDesc	:=	0
Private	cTpDocE5	:=	''

SE3->E3_ZLOG := dtoc(Date())+ '|'+time()+'|'+FwGetUserName(RetCodUsr())+'|'+GetComputerName()
SE3->E3_ROTINA := FunName()

if empty(alltrim(SE1->E1_VEND1)) .or. FunName() == "MATA460B"
	return()
endif

dbSelectArea('SA1')
dbSetOrder(1)
If dbSeek(xFilial('SA1')+SE3->E3_CODCLI+SE3->E3_LOJA)
	If !Empty(SA1->A1_GRPVEN)
		SE3->E3_GRPCLI := SA1->A1_GRPVEN
	EndIf
EndIf

//CONSIDERA O VALOR
dbSelectArea('SA3')
SA3->(dbSetOrder(1))

xcMensag	+= 'Neste recálculo da comissão, o Vendedor: ' + SE1->E1_VEND1 + xcR

If SA3->(DBSEEK(xFilial('SA3') + SE1->E1_VEND1))
	If SA3->A3_ZZEXPOR == '1'
		xnVlrTit	:=	SE1->E1_VALOR + SE1->E1_SDACRES - SE1->E1_SDDECRE
	Else
		xnVlrTit	:=	SE1->E1_VALOR
	EndIf
Else
	  	xcMensag += 'Não foi encontrado no cadastro de vendedores, tabela SA3' + xcR
	  	xcMensag += 'Verifique.' + xcR
	  	xcMensag += 'Este email foi enviado no cálculo do título: ' + SE3->(E3_NUM+E3_SERIE+E3_CODCLI+E3_LOJA) + xcR + xcR + xcR
	  	xcMensag += 'Atenciosamente.' + xcR
//	  	NGSendMail(,xcPara,"ti@plasticosmb.com.br",,'Recálculo da Comissão - MSE3440',,xcMensag,,'controle@plasticosmb.com.br',,,,)
EndIF

IF Upper(SE3->E3_BAIEMI) == 'B'
	
	/*PegaValor()  //abaixo foi trocado o camopo se1->e1_valor por xnVlrTit
	SE3->E3_ZZFRETE	:= Round((SE1->E1_ZFRETE  * (nValorBco / xnVlrTit)),2)//Calcula o Frete Proporcional em caso de baixa parcial
	SE3->E3_ZVALIPI	:= Round((SE1->E1_ZVALIPI * (nValorBco / xnVlrTit)),2)//Calcula o IPI Proporcional em caso de baixa parcial
	SE3->E3_ZICMRET	:= Round((SE1->E1_ZICMRET * (nValorBco / xnVlrTit)),2)//Calcula o ICMSST Proporcional em caso de baixa parcial
	SE3->E3_BASE	:= Round(((SE1->E1_BASCOM1 * (nValorBco / xnVlrTit) - SE3->E3_ZZFRETE - nValDesc)), 2  )
	SE3->E3_PORC	:= SE1->E1_COMIS1
	SE3->E3_COMIS	:= Round( (SE3->E3_BASE * (SE3->E3_PORC/100)), 2  ) //ROUND(((SE3->E3_BASE * SE3->E3_PORC) / 100), 2)
	SE3->E3_VRTITE1 := nValorBco*/
	//Alterado por Wheber em 10/09/2024 após alinhamento com Cris/Paula e Lucilene -- Para pagamento na baixa, considerar o IPI / ST INTEGRAL!
	PegaValor()  //abaixo foi trocado o camopo se1->e1_valor por xnVlrTit
	SE3->E3_ZZFRETE	:= Round(SE1->E1_ZFRETE,2)//Calcula o Frete Proporcional em caso de baixa parcial
	SE3->E3_ZVALIPI	:= Round(SE1->E1_ZVALIPI ,2)//Calcula o IPI Proporcional em caso de baixa parcial
	SE3->E3_ZICMRET	:= Round(SE1->E1_ZICMRET ,2)//Calcula o ICMSST Proporcional em caso de baixa parcial
	SE3->E3_BASE	:= nValorBco-nValDesc-SE3->E3_ZVALIPI-SE3->E3_ZICMRET//Round(((SE1->E1_BASCOM1 * (nValorBco / xnVlrTit) - SE3->E3_ZZFRETE - nValDesc)), 2  )
	SE3->E3_PORC	:= SE1->E1_COMIS1
	SE3->E3_COMIS	:= Round( (SE3->E3_BASE * (SE3->E3_PORC/100)), 2  ) //ROUND(((SE3->E3_BASE * SE3->E3_PORC) / 100), 2)
	SE3->E3_VRTITE1 := nValorBco-nValDesc

ELSE
	If SE3->E3_ORIGEM == 'F'
		SF2->(DbSetOrder(2))
		If SF2->(DbSeek(xFilial("SF2")+SE3->E3_CODCLI+SE3->E3_LOJA+SE3->E3_NUM+SE3->E3_PREFIXO))
			SE3->E3_ZZFRETE	:=	SF2->F2_ZFRETE
			SE3->E3_ZVALIPI	:=	SF2->F2_VALIPI
			SE3->E3_ZICMRET	:=	SF2->F2_ICMSRET
			SE3->E3_BASE	:=	SF2->(F2_VALMERC - F2_ZFRETE)
		Else
			SE3->E3_ZZFRETE	:=	99
			SE3->E3_ZVALIPI	:=	99
			SE3->E3_ZICMRET	:=	99
			SE3->E3_BASE	:=	99
		EndIf
	Else
		SF1->(DbSetOrder(1))
		If SF1->(DbSeek(xFilial("SF1")+SE3->E3_NUM+SE3->E3_SERIE+SE3->E3_CODCLI+SE3->E3_LOJA+'D'))
			SE3->E3_ZZFRETE	:=	SF1->F1_ZFRETE * (-1)
			SE3->E3_ZVALIPI	:=	SF1->F1_VALIPI * (-1)
			SE3->E3_ZICMRET	:=	SF1->F1_ICMSRET * (-1)
			SE3->E3_BASE	:=	SF1->(F1_VALMERC - F1_ZFRETE) * (-1)
		Else //Caso Não encontre o faturamento, gravar os valores abaixo para análise
			SE3->E3_ZZFRETE	:=	99 * (-1)
			SE3->E3_ZVALIPI	:=	99 * (-1)
			SE3->E3_ZICMRET	:=	99 * (-1)
			SE3->E3_BASE	:=	99 * (-1)
		EndIf
	EndIf
	SE3->E3_COMIS	:= 	ROUND((((SE3->E3_BASE) * SE3->E3_PORC) / 100), 2)
ENDIF
//Tratamento especifico para vendedores especiais
//Primeira Etapa: Ajusta percentual de pedidos de acordo com expecificações alinhadas com setor responsável:
//- Vendedor 791: Comissao Fixa: 8%
//- Vendedor 798: Comissao Fixa: 5%
//- Vendedor 156: Fixo 5% ; 4% para Comercial Ipanema
//- Vendedor 801: Fixo 5%
//- Vendedor 519 - 5% Fixo para rede tubarão
//- Vendedor 988 - 7% Fixo para Itens nacionais
//- Vendedor 093 - Fixo para cliente 020289/01 Fixo 5% -- Adicionado em 06/09/2024 por informação obtida com Paula
// -Vendedor 093 - Fixo para cliente 015498** Fixo 4%

If AllTrim(SE3->E3_VEND) == "093" .And. SE3->E3_CODCLI =='020289' .And. SE3->E3_FILIAL =="01"
	SE3->E3_PORC := 5
	SE3->E3_COMIS := SE3->E3_BASE*(5/100)
EndIf

If AllTrim(SE3->E3_VEND) == "093" .And. SE3->E3_CODCLI =='015498' .And. SE3->E3_FILIAL =="01"
	SE3->E3_PORC := 4
	SE3->E3_COMIS := SE3->E3_BASE*(4/100)
EndIf

If AllTrim(SE3->E3_VEND) == "791" .And. SE3->E3_FILIAL =="01"
	SE3->E3_PORC := 8
	SE3->E3_COMIS := SE3->E3_BASE*(8/100)
EndIf

If AllTrim(SE3->E3_VEND) == "798" .And. SE3->E3_FILIAL =="01"
	SE3->E3_PORC := 5
	SE3->E3_COMIS := SE3->E3_BASE*(5/100)
EndIf

If AllTrim(SE3->E3_VEND) == "156" .And. SE3->E3_FILIAL =="01"
	
	If SE3->E3_CODCLI == "000194"
		SE3->E3_PORC := 4
		SE3->E3_COMIS := SE3->E3_BASE*(4/100)
	Else
		SE3->E3_PORC := 5
		SE3->E3_COMIS := SE3->E3_BASE*(5/100)
	EndIf

EndIf

If AllTrim(SE3->E3_VEND) == "801" .And. SE3->E3_FILIAL =="01"
	SE3->E3_PORC := 5
	SE3->E3_COMIS := SE3->E3_BASE*(5/100)
EndIf

If AllTrim(SE3->E3_VEND) == "519" .And. SE3->E3_FILIAL =="01"
	
	dbSelectArea('SA1')
	dbSetOrder(1)
	dbSeek(xFilial('SA1')+SE3->E3_CODCLI+SE3->E3_LOJA)
	If SA1->A1_GRPVEN == "000840"//Rede Tubarão
		SE3->E3_PORC := 5
		SE3->E3_COMIS := SE3->E3_BASE*(5/100)
	EndIf

EndIf

If AllTrim(SE3->E3_VEND) == "988" .And. SE3->E3_FILIAL =="01"
	SE3->E3_PORC := 7
	SE3->E3_COMIS := SE3->E3_BASE*(7/100)
EndIf
//----------- FINAL DO TRATAMETO ESPECIFICO PARA VENDEDORES

//--- INICIO DO TRATAMENTO DE VERBAS...
IF Upper(SE3->E3_BAIEMI) == 'E'
	dbSelectArea('SE1')
	dbSetOrder(1)
	If dbSeek(xFilial('SE1')+SE3->E3_PREFIXO+SE3->E3_NUM+SE3->E3_PARCELA+SE3->E3_TIPO)
		If SE1->E1_DECRESC > 0 .And. !Empty(SE1->E1_ZZDCCOD)
			SE3->E3_ZVERBA := SE1->E1_DECRESC
			SE3->E3_BASE  := (SE3->E3_BASE-SE3->E3_ZVERBA)
			SE3->E3_COMIS := SE3->E3_BASE*(SE3->E3_PORC/100)
			SE3->E3_XOBS := "VERBA: "+ Transform((SE1->E1_DECRESC/SE1->E1_VALOR)*100,'@E 999.99%') +' '+ AllTrim(SE1->E1_ZZDCDES)
		EndIf
	ElseIf dbSeek(xFilial('SE1')+SE3->E3_PREFIXO+SE3->E3_NUM+"1 "+SE3->E3_TIPO)
		If SE1->E1_DECRESC > 0 .And. !Empty(SE1->E1_ZZDCCOD)
			SE3->E3_ZVERBA := SE1->E1_DECRESC
			SE3->E3_BASE  := (SE3->E3_BASE-SE3->E3_ZVERBA)
			SE3->E3_COMIS := SE3->E3_BASE*(SE3->E3_PORC/100)
			SE3->E3_XOBS := "VERBA: "+ Transform((SE1->E1_DECRESC/SE1->E1_VALOR)*100,'@E 999.99%') +' '+ AllTrim(SE1->E1_ZZDCDES)
		EndIf
	ElseIf dbSeek(xFilial('SE1')+SE3->E3_PREFIXO+SE3->E3_NUM+"01"+SE3->E3_TIPO)
		If SE1->E1_DECRESC > 0 .And. !Empty(SE1->E1_ZZDCCOD)
			SE3->E3_ZVERBA := SE1->E1_DECRESC
			SE3->E3_BASE  := (SE3->E3_BASE-SE3->E3_ZVERBA)
			SE3->E3_COMIS := SE3->E3_BASE*(SE3->E3_PORC/100)
			SE3->E3_XOBS := "VERBA: "+ Transform((SE1->E1_DECRESC/SE1->E1_VALOR)*100,'@E 999.99%') +' '+ AllTrim(SE1->E1_ZZDCDES)
		EndIf
	EndIf
endIf

//Trata divergencia de calculo Pedido X comissao 
dbSelectArea('SC5')
dbSetOrder(1)
If dbSeek(SE3->E3_FILIAL+SE3->E3_PEDIDO)
	SE3->E3_COMISPV := SC5->C5_COMIS1
	If SE3->E3_PORC != SC5->C5_COMIS1	
		SE3->E3_PORC := SC5->C5_COMIS1
		SE3->E3_COMIS := SE3->E3_BASE*(SE3->E3_PORC/100)
		SE3->E3_XOBS := AllTrim(SE3->E3_XOBS)+" Ajuste Comissao Pedido "+Transform(SC5->C5_COMIS1,'@E 999.99%') 
	EndIf
Endif

RestArea(aAreaSA3)
RestArea(aAreaSE5)
RestArea(aAreaSF1)
RestArea(aAreaSF2)
RestArea(aAreaSC5)
RestArea(aAreaSA1)

RestArea(aArea)

Return()

Static Function PegaValor()

Local cQuery   := ""
Local nNumParc := 0

cQuery := "SELECT "
cQuery += "	(E5_VALOR - E5_VLJUROS - E5_VLMULTA - E5_VLCORRE + E5_VLDESCO) E5_VALOR, "
cQuery += "	E5_TIPODOC, E5_VLDESCO  "
cQuery += "FROM "
cQuery += "	" + RetSqlName("SE5") + " "
cQuery += "WHERE "
cQuery += "	E5_FILIAL = '" + xFilial("SE1") + "' AND "
cQuery += "	E5_PREFIXO = '" + SE3->E3_PREFIXO + "' AND "
cQuery += "	E5_NUMERO = '" + SE3->E3_NUM + "' AND "
cQuery += "	E5_PARCELA = '" + SE3->E3_PARCELA + "' AND "
cQuery += "	E5_TIPO = '" + SE3->E3_TIPO + "' AND "
cQuery += "	E5_CLIFOR = '" + SE3->E3_CODCLI + "' AND "
cQuery += "	E5_LOJA = '" + SE3->E3_LOJA + "' AND "
cQuery += "	E5_SEQ = '" + SE3->E3_SEQ + "' AND "
cQuery += "	E5_TIPODOC NOT IN ('JR', 'MT', 'DC') AND "
cQuery += "	E5_VALOR > 0 AND "
cQuery += "	D_E_L_E_T_ = ' ' "

TcQuery cQuery New Alias "TMP1"

If TMP1->(!Eof())
	nValorBco 	:=	TMP1->E5_VALOR
	cTpDocE5	:=	TMP1->E5_TIPODOC
	nValDesc	:=	TMP1->E5_VLDESCO
EndIf

TMP1->(DbCloseArea())

Return (nValorBco)


User Function TstSE3Rec()

MsgRun("Preparando Ambiente","Dev" , { || RPCSetEnv( '01', '01', ,,,, {}) } ) 

cAlias := "Teste"

Return()
