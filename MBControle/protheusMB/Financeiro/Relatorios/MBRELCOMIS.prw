#INCLUDE "PROTHEUS.CH"
#include "rwmake.ch"
#INCLUDE "COLORS.CH"
#INCLUDE "RPTDEF.CH"
#INCLUDE "FWPrintSetup.ch"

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

User Function MBRELCOMIS(_cVend,_dDtDe,_dDtAte,lAbrePDF)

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

	Private nTotCom  := 0
	Private cNomVend := ""
	Private nPorcIRF := 0
	Private nPorcISS := 0
	Private nReceb   := 0
	Private nAdiant  := 0
	Private nPortGua := 0
	Private nLicGua  := 0 //Numero licenças do Guarani do SA3
	Private cFilSA3  := ''
	Private cVend    := _cVend
	Private dDtDe    := _dDtDe
	Private dDtAte   := _dDtAte
	Private nSubFrt  := 0
	Private nSubICM  := 0
	Private nSubIPI  := 0
	Private nSubBC   := 0
	Private nSubPorc := 0
	Private nSubVrb  := 0
	Private nSubCms  := 0

	aRelComs    := U_GerArray(_cVend,_dDtDe,_dDtAte)

	IF Len(aRelComs) == 0
		MsgBox("Comissoes nao encontrada. Verifique os paramentros informados na geracao do relatorio.")
		Return
	ELSE

		oFont1 :=     TFont():New("Arial"      		,09,09,,.F.,,,,,.F.)
		oFont2 := 	  TFont():New("Arial"      		,09,10,,.F.,,,,,.F.)
		oFont2b := 	  TFont():New("Arial"      		,09,10,,.T.,,,,,.F.)
		oFont3 := 	  TFont():New("Arial"      		,09,14,,.T.,,,,,.F.)
		oFont4 := 	  TFont():New("Arial"      		,09,16,,.T.,,,,,.F.)
		oFont5Bold := TFont():New("Arial Black"		,09,17,,.T.,,,,,.F.)

		oPrn:=TAvPrinter():New()

		//oPrn:Setup() //--Exibe Configuracoes da Impressao
		oPrn:= FWMSPrinter():New(_cVend + " (" + DTOS(_dDtDe) + " - " + DTOS(_dDtAte) + ")", IMP_PDF, lAdjustToLegacy, ,lDisableSetup)
		If !lAbrePDF
			oPrn:SetViewPDF(.F.)
		EndIf
		//oPrn:cPathPDF := "c:\temp\"
		MakeDir("c:\temp\"+AllTrim(Str(Year(Date())))+'\')
		MakeDir("c:\temp\"+AllTrim(Str(Year(Date())))+'\'+StrZero(Month(Date()),2)+'\')
		oPrn:cPathPDF := "c:\temp\"+AllTrim(Str(Year(Date())))+'\'+StrZero(Month(Date()),2)+'\'
		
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

				If ( cFilSA3 != aRelComs[nCont][14] .And. !Empty(cFilSA3)) 
					
					oPrn:Box((nConV+(nCnt2))-30,100,(nConV+(nCnt2))-28,2665)
					oPrn:Say(nConV+(nCnt2),110, "Subtotal Venda "+If(aRelComs[nCont-1][14]=="01","Nacional","Importados"),oFont2b)

					nSubPorc := Round(nSubCms/nSubBC*100,3)

					oPrn:Say(nConV+(nCnt2),1330,Transform(nSubFrt,"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),1505,Transform(nSubICM,"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),1680,Transform(nSubIPI,"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),1855,Transform(nSubVrb,"@E 999,999,999.99"),oFont2b)				
					
					oPrn:Say(nConV+(nCnt2),2030,Transform((nSubBC + nSubIPI + nSubICM),"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),2205,Transform(nSubBC,"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),2380,Transform(nSubPorc ,"99.999"),oFont2b)
					oPrn:Say(nConV+(nCnt2),2445,Transform(nSubCms,"@E 999,999,999.99"),oFont2b)

					/*oPrn:Say(nConV+(nCnt2),1330,Transform(nSubFrt,"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),1505,Transform(nSubICM,"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),1680,Transform(nSubIPI,"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),1855,Transform((nSubBC + nSubIPI + nSubICM),"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),2030,Transform(nSubBC,"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),2205,Transform(nSubPorc ,"99.999"),oFont2b)
					oPrn:Say(nConV+(nCnt2),2275,Transform(nSubCms,"@E 999,999,999.99"),oFont2b)						
					*/
						
					nSubFrt  := 0
					nSubICM  := 0
					nSubIPI  := 0
					nSubBC   := 0
					nSubVrb  := 0
					nSubPorc := 0
					nSubCms  := 0
					nCnt2 += 50
					
				EndIf
				
				oPrn:Say(nConV+(nCnt2),0110,aRelComs[nCont][01],oFont2,100) //Pedido
				oPrn:Say(nConV+(nCnt2),0210,aRelComs[nCont][02],oFont2,100) //Titulo + Parcela
				oPrn:Say(nConV+(nCnt2),0380,aRelComs[nCont][03],oFont2,100) //Tipo Titulo
				oPrn:Say(nConV+(nCnt2),0430,aRelComs[nCont][04],oFont2,100) //Cliente
				oPrn:Say(nConV+(nCnt2),1110,aRelComs[nCont][05],oFont2,100) //Tipo Frete
				oPrn:Say(nConV+(nCnt2),1330,Transform(aRelComs[nCont][06],"@E 999,999,999.99"),oFont2,100) //Vlr Frete
				oPrn:Say(nConV+(nCnt2),1505,Transform(aRelComs[nCont][07],"@E 999,999,999.99"),oFont2,100) //ICMS ST
				oPrn:Say(nConV+(nCnt2),1680,Transform(aRelComs[nCont][08],"@E 999,999,999.99"),oFont2,100) //IPI

				oPrn:Say(nConV+(nCnt2),1855,Transform(aRelComs[nCont][15],"@E 999,999,999.99"),oFont2,100) //verbas
				
				oPrn:Say(nConV+(nCnt2),2030,Transform((aRelComs[nCont][09]+aRelComs[nCont][06]+aRelComs[nCont][07]+aRelComs[nCont][08]+aRelComs[nCont][15]),"@E 999,999,999.99"),oFont2,100) //Vlr Titulo
				oPrn:Say(nConV+(nCnt2),2205,Transform(aRelComs[nCont][09],"@E 999,999,999.99"),oFont2,100) //Vlr BC
				oPrn:Say(nConV+(nCnt2),2380,Transform(aRelComs[nCont][10],"@E 99.99"),oFont2,100) //% Comissao
				oPrn:Say(nConV+(nCnt2),2445,Transform(aRelComs[nCont][11],"@E 999,999,999.99"),oFont2,100) //Vlr COmissao
				oPrn:Say(nConV+(nCnt2),2620,aRelComs[nCont][12],oFont2,100) //B/E
				oPrn:Say(nConV+(nCnt2),2685,Dtoc(aRelComs[nCont][13]),oFont2,100) //Data Emissao

				/*oPrn:Say(nConV+(nCnt2),1855,Transform((aRelComs[nCont][09]+aRelComs[nCont][06]+aRelComs[nCont][07]+aRelComs[nCont][08]),"@E 999,999,999.99"),oFont2,100) //Vlr Titulo
				oPrn:Say(nConV+(nCnt2),2030,Transform(aRelComs[nCont][09],"@E 999,999,999.99"),oFont2,100) //Vlr BC
				oPrn:Say(nConV+(nCnt2),2205,Transform(aRelComs[nCont][10],"@E 99.99"),oFont2,100) //% Comissao
				oPrn:Say(nConV+(nCnt2),2275,Transform(aRelComs[nCont][11],"@E 999,999,999.99"),oFont2,100) //Vlr COmissao
				oPrn:Say(nConV+(nCnt2),2450,aRelComs[nCont][12],oFont2,100) //B/E
				oPrn:Say(nConV+(nCnt2),2515,Dtoc(aRelComs[nCont][13]),oFont2,100) //Data Emissao*/

				nSubFrt  += aRelComs[nCont][6]
				nSubICM  += aRelComs[nCont][7]
				nSubIPI  += aRelComs[nCont][8]
				nSubVrb  += aRelComs[nCont][15]
				nSubBC   += aRelComs[nCont][9]
				nSubPorc += aRelComs[nCont][10]
				nSubCms  += aRelComs[nCont][11]

				nCol  := "A"

				If nCont == Len(aRelComs)
					
					nCnt2 += 50
					oPrn:Box((nConV+(nCnt2))-30,100,(nConV+(nCnt2))-28,2665)
					If Len(aRelComs) == 1
						oPrn:Say(nConV+(nCnt2),110, "Subtotal Venda "+If(aRelComs[nCont][14]=="01","Nacional","Importados"),oFont2b)
					Else
						oPrn:Say(nConV+(nCnt2),110, "Subtotal Venda "+If(aRelComs[nCont][14]=="01","Nacional","Importados"),oFont2b)
					EndIf
										
					nSubPorc := Round(nSubCms/nSubBC*100,3)
					oPrn:Say(nConV+(nCnt2),1330,Transform(nSubFrt,"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),1505,Transform(nSubICM,"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),1680,Transform(nSubIPI,"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),1855,Transform(nSubVrb,"@E 999,999,999.99"),oFont2b)				
					
					oPrn:Say(nConV+(nCnt2),2030,Transform((nSubBC + nSubIPI + nSubICM),"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),2205,Transform(nSubBC,"@E 999,999,999.99"),oFont2b)
					oPrn:Say(nConV+(nCnt2),2380,Transform(nSubPorc ,"99.999"),oFont2b)
					oPrn:Say(nConV+(nCnt2),2445,Transform(nSubCms,"@E 999,999,999.99"),oFont2b)						
						
					nSubFrt  := 0
					nSubICM  := 0
					nSubIPI  := 0
					nSubVrb  := 0
					nSubBC   := 0
					nSubPorc := 0
					nSubCms  := 0
					
				EndIf

				cFilSA3  := aRelComs[nCont][14]

			EndIf

		Next nCont

		nVlrFrt		:= 0
		nICMST		:= 0
		nIPI		:= 0
		nBC			:= 0
		nContArray	:= Len(aRelComs)
		nPorc		:= 0
		nVlrComis	:= 0
		nVlrVerba	:= 0

		aEval(aRelComs,{ |x| nVlrFrt	+= x[06] })
		aEval(aRelComs,{ |x| nICMST		+= x[07] })
		aEval(aRelComs,{ |x| nIPI		+= x[08] })
		aEval(aRelComs,{ |x| nBC		+= x[09] })
		aEval(aRelComs,{ |x| nPorc		+= x[10] })
		aEval(aRelComs,{ |x| nVlrComis	+= x[11] })
		aEval(aRelComs,{ |x| nVlrVerba	+= x[15] })

		nPorc	:= Round(nVlrComis/nBC*100,3)

		oPrn:Box(nConV+(nCnt2)+100,0100,nConV+(nCnt2)+102,2665)

		oPrn:Say(nConV+(nCnt2)+130,110,"Total Final",oFont2b,100)	
		oPrn:Say(nConV+(nCnt2)+130,1330,Transform(nVlrFrt,"@E 999,999,999.99"),oFont2b,100)
		oPrn:Say(nConV+(nCnt2)+130,1505,Transform(nICMST,"@E 999,999,999.99"),oFont2b,100)
		oPrn:Say(nConV+(nCnt2)+130,1680,Transform(nIPI,"@E 999,999,999.99"),oFont2b,100)
				
		oPrn:Say(nConV+(nCnt2)+130,1855,Transform((nVlrVerba),"@E 999,999,999.99"),oFont2b,100)
		oPrn:Say(nConV+(nCnt2)+130,2030,Transform((nBC + nVlrFrt + nIPI + nICMST),"@E 999,999,999.99"),oFont2b,100)
		oPrn:Say(nConV+(nCnt2)+130,2205,Transform(nBC,"@E 999,999,999.99"),oFont2b,100)
		oPrn:Say(nConV+(nCnt2)+130,2380,Transform(nPorc ,"99.999"),oFont2b,100)
		oPrn:Say(nConV+(nCnt2)+130,2445,Transform(nVlrComis,"@E 999,999,999.99"),oFont2b,100)

		IF (nConV+(nCnt2)+100 >= 1800)

			oPrn:EndPage()

			nCnt2 := 0

			U_HDComiss()

			oPrn:Say(2000,1800,"TOTAL COMISSAO: R$" + Transform(nVlrComis,"@E 999,999,999.99"),oFont5Bold,100)

			oPrn:Say(2100,0100,"Plasticos MB",oFont1,100)
			oPrn:Say(2100,1460,"Rod. SP 95km 54,9 Cascalho CEP 13920-000 - Pedreira - SP Atendimento ao Cliente PABX: (19) 3852-9082",oFont1,100)
			oPrn:Box(2150,0100,2152,2665)

		ELSE

			oPrn:Say(nConV+(nCnt2)+250,1800,"TOTAL COMISSAO: R$" + Transform(nVlrComis,"@E 999,999,999.99"),oFont5Bold,100)

			oPrn:Say(nConV+(nCnt2)+350,0100,"Plasticos MB",oFont1,100)
			oPrn:Say(nConV+(nCnt2)+350,1460,"Rod. SP 95 km54,9 Cascalho CEP 13920-000 - Pedreira - SP Atendimento ao Cliente PABX: (19) 3852-9082",oFont1,100)
			oPrn:Box(nConV+(nCnt2)+360,0100,nConV+(nCnt2)+362,2665)

		ENDIF

		oPrn:EndPage()

		oPrn:Preview()

		//--Enviar a Impressora
		//oPrn:Print()

		//oPrn:End()
		FreeObj(oPrn)

		Ms_Flush()

	ENDIF

Return

/*************************************************************************************************************************************
User Function GerArray(_cCODVEND,_dDTDE,_dDTATE)

	Local aArray	:= {}
	Local cQuery    := ""
	Local cAliasQry := ""
	Local cTpFrete	:= ""
	Local cTipPag	:= ""

	cAliasQry := GetNextAlias()

	cQuery := "SELECT SE3.E3_FILIAL FILIALPV, SE3.E3_PEDIDO, SE3.E3_NUM, SE3.E3_PARCELA, SE3.E3_TIPO, SE3.E3_CODCLI, SE3.E3_LOJA, "
	cQuery += "SUBSTRING(SA1.A1_NOME,1,35) AS 'A1_NOME', "
	cQuery += "SC5.C5_FRETEMB, "
	cQuery += "SE3.E3_VEND, SA3.A3_NOME, SA3.A3_SALARIO, SA3.A3_ALEMISS, SA3.A3_ALBAIXA,SA3.A3_XGUARAN, "
	cQuery += "SA2.A2_SIMPNAC, SA2.A2_NATUREZ, SED.ED_CALCIRF, SED.ED_PERCIRF, "
	cQuery += "SE3.E3_ZZFRETE, SE3.E3_ZICMRET, SE3.E3_ZVALIPI, SE3.E3_BASE, SE3.E3_PORC, SE3.E3_COMIS, SE3.E3_EMISSAO, SE3.E3_ZVERBA  "
	cQuery += "	FROM  "+RetSqlName("SE3")+ " SE3 "
	cQuery += "INNER JOIN " +RetSqlName("SA1")+ " SA1 ON "
	cQuery += "		SE3.E3_CODCLI   = SA1.A1_COD    AND "
	cQuery += "		SE3.E3_LOJA     = SA1.A1_LOJA   AND "
	cQuery += "		SA1.D_E_L_E_T_	= '' "
	cQuery += "LEFT JOIN "+RetSqlName("SC5")+ " SC5 ON "
	cQuery += "		SE3.E3_FILIAL   = SC5.C5_FILIAL AND "
	cQuery += "		SE3.E3_PEDIDO   = SC5.C5_NUM    AND "
	cQuery += "		SC5.D_E_L_E_T_	= '' "
	cQuery += "INNER JOIN "+RetSqlName("SA3")+ " SA3 ON "
	cQuery += "		SE3.E3_VEND  = SA3.A3_COD AND "
	cQuery += "		SA3.D_E_L_E_T_	= '' "
	cQuery += "LEFT JOIN " +RetSqlName("SA2")+ " SA2 ON "
	cQuery += "		SA3.A3_FORNECE   = SA2.A2_COD    AND "
	cQuery += "		SA3.A3_LOJA     = SA2.A2_LOJA   AND "
	cQuery += "		SA2.D_E_L_E_T_	= '' "
	cQuery += "LEFT JOIN " +RetSqlName("SED")+ " SED ON "
	cQuery += "		SA2.A2_NATUREZ   = SED.ED_CODIGO    AND "
	cQuery += "		SED.ED_FILIAL = '01' AND SED.D_E_L_E_T_	= '' "
	//cQuery += "WHERE SE3.D_E_L_E_T_ = '' AND SUBSTRING(SE3.E3_EMISSAO,1,6) = '" + SUBSTR(_cDTCOMP,4,4) + SUBSTR(_cDTCOMP,1,2) + "' AND SE3.E3_VEND = '" + _cCODVEND + "' "
	cQuery += "WHERE SE3.D_E_L_E_T_ = '' AND (SE3.E3_EMISSAO >= '" + DTOS(_dDTDE) + "' AND SE3.E3_EMISSAO <= '" + DTOS(_dDTATE) + "') AND SE3.E3_VEND = '" + _cCODVEND + "' "
	cQuery += "AND  SE3.E3_DATA = '' "
	cQuery += "ORDER BY E3_FILIAL,E3_VEND,E3_EMISSAO,E3_PEDIDO,E3_NUM,E3_PARCELA"
//A2_SIMPNAC 1=SIM 2=NAO
//ED_CALCIRF = S OU N

	cQuery := ChangeQuery(cQuery)

	FwMsgRun(NIL, {|| dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAliasQry) }, "Processando", "Analisando informações de vendas x faturamento do vendedor "+_cCODVEND)	
	
	TcSetField(cAliasQry,"E3_EMISSAO","D",8,0)

	cNomVend	:= (ALLTRIM((cAliasQry)->E3_VEND) + " - " + ALLTRIM((cAliasQry)->A3_NOME))

	//Define Aliquota do IR
	IF (cAliasQry)->A2_SIMPNAC = "2" .AND. (cAliasQry)->ED_CALCIRF = "S"
		nPorcIRF	:= (cAliasQry)->ED_PERCIRF
	ENDIF

	//Define Aliquota do ISS
	IF !Empty((cAliasQry)->A3_SALARIO)
		nPorcISS	:= ((cAliasQry)->A3_SALARIO / 100)
	ENDIF

	//Define tipo de pagamento (na baixa ou na emissao dos titulos)
	IF ((cAliasQry)->A3_ALEMISS <> 0 .AND. (cAliasQry)->A3_ALBAIXA <> 0) .OR. ((cAliasQry)->A3_ALEMISS = 0 .AND. (cAliasQry)->A3_ALBAIXA = 0)
		cTipPag	:= "I"	//Definicao Invalida no cadastro de vendedores - Necessario ajustar o parametro para 100% (pagto integral na emissao ou na baixa)
	ELSEIF (cAliasQry)->A3_ALEMISS <> 0
		cTipPag	:= "E"
	ELSEIF (cAliasQry)->A3_ALBAIXA <> 0
		cTipPag	:= "B"
	ENDIF

	While (cAliasQry)->(!Eof())

		//Define o tipo de frete
		IF (cAliasQry)->C5_FRETEMB == "1"
			cTpFrete	:= "CIF-RED"
		ELSEIF (cAliasQry)->C5_FRETEMB == "2"
			cTpFrete	:= "CIF-CLIENTE"
		ELSEIF (cAliasQry)->C5_FRETEMB == "3"
			cTpFrete	:= "FOB-RED"
		ELSEIF (cAliasQry)->C5_FRETEMB == "3"
			cTpFrete	:= "FOB-RETIRADA"
		ELSE
			cTpFrete	:= ""
		ENDIF

		//Tratamento para Recibos e Adiantamentos (totalizadores)
		IF AllTrim((cAliasQry)->E3_NUM) == "ADTRECIBO"
			nReceb	:= nReceb + (cAliasQry)->E3_COMIS
		ELSEIF (cAliasQry)->E3_NUM == "ADIANTAME" //Adiantamento - subtrai
			nAdiant	:= nAdiant + (cAliasQry)->E3_COMIS
		ENDIF

		//Tratamento para Portal Guarani (totalizador)

		IF AllTrim((cAliasQry)->E3_NUM) == "ADGUARANI"
			nPortGua	:= nPortGua + (cAliasQry)->E3_COMIS
		ENDIF

		//Listagem de registros - Apenas Notas Fiscais (NF) e Devolucoes (NCC)
		IF (cAliasQry)->E3_TIPO == "NF " .OR. (cAliasQry)->E3_TIPO == "NCC" .OR. (cAliasQry)->E3_TIPO == "NDI"
			Aadd(aArray,{(cAliasQry)->E3_PEDIDO, (cAliasQry)->E3_NUM + "-" + ALLTRIM((cAliasQry)->E3_PARCELA), (cAliasQry)->E3_TIPO,;
				(cAliasQry)->E3_CODCLI + "/" + (cAliasQry)->E3_LOJA + " - " + (cAliasQry)->A1_NOME, cTpFrete,;
				(cAliasQry)->E3_ZZFRETE, (cAliasQry)->E3_ZICMRET, (cAliasQry)->E3_ZVALIPI, (cAliasQry)->E3_BASE, (cAliasQry)->E3_PORC,;
				(cAliasQry)->E3_COMIS, cTipPag, (cAliasQry)->E3_EMISSAO, (cAliasQry)->FILIALPV, (cAliasQry)->E3_ZVERBA } )

			//Totaliza o relatorio analitico de comissoes
			nTotCom	:= nTotCom + (cAliasQry)->E3_COMIS

		ENDIF

		(cAliasQry)->(dbSkip())

	EndDo

	(cAliasQry)->(dbCloseArea())

Return (aArray)
/*********************************************************************************************************************/

User Function GerArray(_cCODVEND,_dDTDE,_dDTATE)

    Local aArray    := {}
    Local cQuery    := ""
    Local cAliasQry := ""
    Local cTpFrete  := ""
    Local cTipPag   := ""

    cAliasQry := GetNextAlias()

    cQuery := "SELECT SE3.E3_FILIAL FILIALPV, SE3.E3_PEDIDO, SE3.E3_NUM, SE3.E3_PARCELA, SE3.E3_TIPO, SE3.E3_CODCLI, SE3.E3_LOJA, "
    cQuery += "SUBSTRING(SA1.A1_NOME,1,35) AS 'A1_NOME', "
    cQuery += "SC5.C5_FRETEMB, "
    cQuery += "SE3.E3_VEND, SA3.A3_NOME, SA3.A3_SALARIO, SA3.A3_ALEMISS, SA3.A3_ALBAIXA,SA3.A3_XGUARAN, "
    cQuery += "SA2.A2_SIMPNAC, SA2.A2_NATUREZ, SED.ED_CALCIRF, SED.ED_PERCIRF, "
    cQuery += "SE3.E3_ZZFRETE, SE3.E3_ZICMRET, SE3.E3_ZVALIPI, SE3.E3_BASE, SE3.E3_PORC, SE3.E3_COMIS, SE3.E3_EMISSAO, SE3.E3_ZVERBA  "
    cQuery += " FROM  "+RetSqlName("SE3")+ " SE3 "
    cQuery += "INNER JOIN " +RetSqlName("SA1")+ " SA1 ON "
    cQuery += "     SE3.E3_CODCLI   = SA1.A1_COD    AND "
    cQuery += "     SE3.E3_LOJA     = SA1.A1_LOJA   AND "
    cQuery += "     SA1.D_E_L_E_T_  = ' ' "
    cQuery += "LEFT JOIN "+RetSqlName("SC5")+ " SC5 ON "
    cQuery += "     SE3.E3_FILIAL   = SC5.C5_FILIAL AND "
    cQuery += "     SE3.E3_PEDIDO   = SC5.C5_NUM    AND "
    cQuery += "     SC5.D_E_L_E_T_  = ' ' "
    cQuery += "INNER JOIN "+RetSqlName("SA3")+ " SA3 ON "
    cQuery += "     SE3.E3_VEND  = SA3.A3_COD AND "
    cQuery += "     SA3.D_E_L_E_T_  = ' ' "
    cQuery += "LEFT JOIN " +RetSqlName("SA2")+ " SA2 ON "
    cQuery += "     SA3.A3_FORNECE   = SA2.A2_COD    AND "
    cQuery += "     SA3.A3_LOJA     = SA2.A2_LOJA   AND "
    cQuery += "     SA2.D_E_L_E_T_  = ' ' "
    cQuery += "LEFT JOIN " +RetSqlName("SED")+ " SED ON "
    cQuery += "     SA2.A2_NATUREZ   = SED.ED_CODIGO    AND "
    cQuery += "     SED.ED_FILIAL = '01' AND SED.D_E_L_E_T_ = ' ' "
    
    cQuery += "WHERE SE3.D_E_L_E_T_ = ' ' AND (SE3.E3_EMISSAO >= '" + DTOS(_dDTDE) + "' AND SE3.E3_EMISSAO <= '" + DTOS(_dDTATE) + "') AND SE3.E3_VEND = '" + _cCODVEND + "' "
    cQuery += "AND  SE3.E3_DATA = '        ' "
    
    // --- INÍCIO DA ALTERAÇÃO: Barrando a listagem da NCC para vendedores da Baixa ---
    cQuery += "AND NOT (SE3.E3_TIPO = 'NCC' AND SA3.A3_ALBAIXA > 0 AND SA3.A3_ALEMISS = 0) "
    // --- FIM DA ALTERAÇÃO ---

    cQuery += "ORDER BY E3_FILIAL,E3_VEND,E3_EMISSAO,E3_PEDIDO,E3_NUM,E3_PARCELA"

    cQuery := ChangeQuery(cQuery)

    FwMsgRun(NIL, {|| dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAliasQry) }, "Processando", "Analisando informações de vendas x faturamento do vendedor "+_cCODVEND)  
    
    TcSetField(cAliasQry,"E3_EMISSAO","D",8,0)

    cNomVend    := (ALLTRIM((cAliasQry)->E3_VEND) + " - " + ALLTRIM((cAliasQry)->A3_NOME))

    //Define Aliquota do IR
    IF (cAliasQry)->A2_SIMPNAC == "2" .AND. (cAliasQry)->ED_CALCIRF == "S"
        nPorcIRF    := (cAliasQry)->ED_PERCIRF
    ENDIF

    //Define Aliquota do ISS
    IF !Empty((cAliasQry)->A3_SALARIO)
        nPorcISS    := ((cAliasQry)->A3_SALARIO / 100)
    ENDIF

    //Define tipo de pagamento (na baixa ou na emissao dos titulos)
    IF ((cAliasQry)->A3_ALEMISS <> 0 .AND. (cAliasQry)->A3_ALBAIXA <> 0) .OR. ((cAliasQry)->A3_ALEMISS == 0 .AND. (cAliasQry)->A3_ALBAIXA == 0)
        cTipPag := "I"  
    ELSEIF (cAliasQry)->A3_ALEMISS <> 0
        cTipPag := "E"
    ELSEIF (cAliasQry)->A3_ALBAIXA <> 0
        cTipPag := "B"
    ENDIF

    While (cAliasQry)->(!Eof())

        //Define o tipo de frete
        IF (cAliasQry)->C5_FRETEMB == "1"
            cTpFrete    := "CIF-RED"
        ELSEIF (cAliasQry)->C5_FRETEMB == "2"
            cTpFrete    := "CIF-CLIENTE"
        ELSEIF (cAliasQry)->C5_FRETEMB == "3"
            cTpFrete    := "FOB-RED"
        ELSEIF (cAliasQry)->C5_FRETEMB == "4" // <-- Corrigido para "4" (estava duplicado o "3" no seu código original)
            cTpFrete    := "FOB-RETIRADA"
        ELSE
            cTpFrete    := ""
        ENDIF

        //Tratamento para Recibos e Adiantamentos (totalizadores)
        IF AllTrim((cAliasQry)->E3_NUM) == "ADTRECIBO"
            nReceb  := nReceb + (cAliasQry)->E3_COMIS
        ELSEIF (cAliasQry)->E3_NUM == "ADIANTAME" 
            nAdiant := nAdiant + (cAliasQry)->E3_COMIS
        ENDIF

        //Tratamento para Portal Guarani (totalizador)
        IF AllTrim((cAliasQry)->E3_NUM) == "ADGUARANI"
            nPortGua    := nPortGua + (cAliasQry)->E3_COMIS
        ENDIF

        //Listagem de registros - Apenas Notas Fiscais (NF) e Devolucoes (NCC)
        IF (cAliasQry)->E3_TIPO == "NF " .OR. (cAliasQry)->E3_TIPO == "NCC" .OR. (cAliasQry)->E3_TIPO == "NDI"
            Aadd(aArray,{(cAliasQry)->E3_PEDIDO, (cAliasQry)->E3_NUM + "-" + ALLTRIM((cAliasQry)->E3_PARCELA), (cAliasQry)->E3_TIPO,;
                (cAliasQry)->E3_CODCLI + "/" + (cAliasQry)->E3_LOJA + " - " + (cAliasQry)->A1_NOME, cTpFrete,;
                (cAliasQry)->E3_ZZFRETE, (cAliasQry)->E3_ZICMRET, (cAliasQry)->E3_ZVALIPI, (cAliasQry)->E3_BASE, (cAliasQry)->E3_PORC,;
                (cAliasQry)->E3_COMIS, cTipPag, (cAliasQry)->E3_EMISSAO, (cAliasQry)->FILIALPV, (cAliasQry)->E3_ZVERBA } )

            nTotCom := nTotCom + (cAliasQry)->E3_COMIS
        ENDIF

        (cAliasQry)->(dbSkip())

    EndDo

    (cAliasQry)->(dbCloseArea())

Return (aArray)
User Function HDResu()

	Local cLogoMBTot 	:= "logo_mb_tot.bmp"
	Local nTotNF		:= nTotCom + nPortGua  //Soma pois já vem Negativo da SE3
	Local nTotIR		:= IIF(Empty(nPorcIRF),0,nTotNF * (nPorcIRF / 100)) //AGUARDANDO VARIAVEL DE SUBTRACAO PORTAL GUARANI PARA MONTAGEM DA BC***
	Local nTotISS		:= IIF(Empty(nPorcISS),0,nTotNF * (nPorcISS / 100)) //AGUARDANDO VARIAVEL DE SUBTRACAO PORTAL GUARANI PARA MONTAGEM DA BC***
	Local nEst 			:= 0
	Local nNcc 			:= 0


	oPrn:StartPage() //--Inicio da Impressao
	oPrn:SetLandscape()

	oPrn:Box(090,0100,092,2665)

	oPrn:SayBitmap( 0100, 0400, cLogoMBTot, 2000, 230 )

	oPrn:Say(130,2550," Pag: "+Transform(nPag,"@E 99"),oFont1,100)

	oPrn:Box(0350,0100,0352,2665)

	oPrn:Say(0390,1050,"RESUMO DETALHADO DO EXTRATO DE COMISSOES",oFont4,100)

	nEst := GerEST(cVend,dDtDe,dDtAte)
	nNcc := GerNCC(cVend,dDtDe,dDtAte)

	oPrn:Say(0540,0200,"COMISSÃO SOBRE AS VENDAS S/ IPI S/ ST:",oFont3,100)
	oPrn:Say(0540,0950,"R$ " + Transform(nTotCom-nEst-nNcc,"@E 999,999,999.99"),oFont3,100)
	oPrn:Say(0690,0200,"Devolução de Mercadoria (Comissão já ",oFont3,100)
	oPrn:Say(0720,0200,"Recebido Anteriormente) (NCC):",oFont3,100)
	oPrn:Say(0690,0950,"R$ " + Transform(nNcc,"@E 999,999,999.99"),oFont3,100)
	oPrn:Say(0840,0200,"Estorno de Comissão recebida anteriormente ",oFont3,100)
	oPrn:Say(0870,0200,"por titulos nao pagos superior a 90 dias:",oFont3,100)
	oPrn:Say(0840,0950,"R$ " + Transform(nEst,"@E 999,999,999.99"),oFont3,100)

	oPrn:Box(0950,0200,0950,1200)
	oPrn:Say(0990,0200,"TOTAL COMISSÃO:",oFont3,100)
	oPrn:Say(0990,0950,"R$ " + Transform(nTotCom,"@E 999,999,999.99"),oFont3,100)

	oPrn:Say(1120,0200,"Acesso Guarani mensal:",oFont3,100)
	oPrn:Say(1120,0950,"R$ " + Transform(nPortGua,"@E 999,999,999.99"),oFont3,100) //AGUARDANDO VARIAVEL DE SUBTRACAO PORTAL GUARANI***

	oPrn:Box(1190,0200,1190,1200)

	oPrn:Say(1270,0200,"Valor para Emitir a Nota Fiscal::",oFont5Bold,100)
	oPrn:Say(1270,0950,"R$ " + Transform(nTotNF,"@E 999,999,999.99"),oFont5Bold,100) //AGUARDANDO VARIAVEL DE SUBTRACAO PORTAL GUARANI***
	oPrn:Say(1420,0200,"Recibo:",oFont3,100)
	oPrn:Say(1420,0950,"R$ " + Transform(nReceb,"@E 999,999,999.99"),oFont3,100) //Recibo - somatiza
	oPrn:Say(1570,0200,"Adiantamento:",oFont3,100)
	oPrn:Say(1570,0950,"R$ " + Transform(nAdiant,"@E 999,999,999.99"),oFont3,100) //Adiantamento - subtrai
	oPrn:Say(1720,0200,"IR:",oFont3,100)
	oPrn:Say(1720,0950,"R$ " + Transform(nTotIR,"@E 999,999,999.99"),oFont3,100) //AGUARDANDO VARIAVEL DE SUBTRACAO PORTAL GUARANI PARA MONTAGEM DA BC***
	oPrn:Say(1870,0200,"ISS:",oFont3,100)
	oPrn:Say(1870,0950,"R$ " + Transform(nTotISS,"@E 999,999,999.99"),oFont3,100) //AGUARDANDO VARIAVEL DE SUBTRACAO PORTAL GUARANI PARA MONTAGEM DA BC***

	oPrn:Box(1900,0200,1900,1200)

	oPrn:Say(2030,0200,"Liquido a receber:",oFont3,100)
	oPrn:Say(2030,0950,"R$ " + Transform(((nTotNF + nReceb + nAdiant) - (nTotIR + nTotISS)),"@E 999,999,999.99"),oFont3,100)
	oPrn:Say(0540,1500,"Cod:",oFont3,100)
	oPrn:Say(0540,1600,cNomVend,oFont3,100)

	oPrn:EndPage()

Return


User Function HDComiss()

	Local cLogoMB 	:= "logo_mb.bmp"

	oPrn:StartPage() //--Inicio da Impressao
	oPrn:SetLandscape()

	nPag	:= nPag + 1

	oPrn:SayBitmap( 050, 0100, cLogoMB, 140, 200 )

	oPrn:Say(120,2550," Pag: "+Transform(nPag,"@E 99"),oFont1,100)

	oPrn:Box(080,0100,082,2665)

	oPrn:Say(170,1100,"EXTRATO DE COMISSOES",oFont4,100)

	oPrn:Box(0220,0100,0222,2665)

Return


User Function HDGrid(cTipHeader)

	IF cTipHeader == "E1"

		oPrn:Box(0240,0100,0320,0200)//Pedido
		oPrn:Box(0240,0200,0320,0376)//Titulo + Parcela*
		oPrn:Box(0240,0375,0320,0420)//Tipo Titulo
		oPrn:Box(0240,0420,0320,1100)//Cliente
		oPrn:Box(0240,1100,0320,1320)//Tipo Frete
		oPrn:Box(0240,1320,0320,1495)//Vlr Frete
		oPrn:Box(0240,1495,0320,1671)//ICMS ST*
		oPrn:Box(0240,1670,0320,1845)//IPI

		oPrn:Box(0240,1845,0320,2021)//Verbas
		oPrn:Box(0240,2020,0320,2195)//Vlr Tit
		oPrn:Box(0240,2195,0320,2370)//Valor BC
		oPrn:Box(0240,2370,0320,2435)//%
		oPrn:Box(0240,2435,0320,2610)//Comissao
		oPrn:Box(0240,2608,0320,2675)//B/E
		oPrn:Box(0240,2675,0320,2850)//Data Emissao

		//oPrn:Box(0240,1845,0320,2021)//Vlr Titulo*
		//oPrn:Box(0240,2020,0320,2195)//Vlr BC
		//oPrn:Box(0240,2195,0320,2265)//% Comissao
		//oPrn:Box(0240,2265,0320,2441)//Vlr Comissao*
		//oPrn:Box(0240,2440,0320,2505)//B/E
		//oPrn:Box(0240,2505,0320,2665)//Data Emissao*/
		//encerrar no maximo em 2296 em paisagem


		oPrn:Say(0285,0110,"Pedido",oFont2,100)
		oPrn:Say(0285,0210,"N.Fiscal",oFont2,100)
		oPrn:Say(0285,0385,"Tp",oFont2,100)
		oPrn:Say(0285,0430,"Cliente",oFont2,100)
		oPrn:Say(0285,1110,"Tp Frt",oFont2,100)
		oPrn:Say(0285,1330,"Vlr. Frt",oFont2,100)
		oPrn:Say(0285,1505,"ICMS ST",oFont2,100)
		oPrn:Say(0285,1680,"IPI",oFont2,100)
		
		oPrn:Say(0285,1855,"Verbas",oFont2,100)
		
		oPrn:Say(0285,2030,"Vlr. Tit.",oFont2,100)
		oPrn:Say(0285,2205,"Vlr. BC",oFont2,100)
		oPrn:Say(0285,2380,"%",oFont2,100)//*
		oPrn:Say(0285,2445,"Comissao",oFont2,100)
		oPrn:Say(0285,2620,"B/E",oFont2,100)//*
		oPrn:Say(0285,2685,"Data",oFont2,100)

		/*oPrn:Say(0285,1855,"Vlr. Tit.",oFont2,100)
		oPrn:Say(0285,2030,"Vlr. BC",oFont2,100)
		oPrn:Say(0285,2210,"%",oFont2,100)
		oPrn:Say(0285,2275,"Comissao",oFont2,100)
		oPrn:Say(0285,2450,"B/E",oFont2,100)
		oPrn:Say(0285,2515,"Data",oFont2,100)*/

	/*
	//Montagem do Header por Quebra de Paginas
	ELSEIF cTipHeader	= "E2"

		//Montagem da grade da pagina anterior
		oPrn:Say(0285,0110,"Pedido",oFont2,100)
		oPrn:Say(0285,0210,"N.Fiscal",oFont2,100)
		oPrn:Say(0285,0385,"Tp",oFont2,100)
		oPrn:Say(0285,0430,"Cliente",oFont2,100)
		oPrn:Say(0285,1110,"Tp Frt",oFont2,100)
		oPrn:Say(0285,1330,"Vlr. Frt",oFont2,100)
		oPrn:Say(0285,1505,"ICMS ST",oFont2,100)
		oPrn:Say(0285,1680,"IPI",oFont2,100)
		oPrn:Say(0285,1855,"Vlr. Tit.",oFont2,100)
		oPrn:Say(0285,2030,"Vlr. BC",oFont2,100)
		oPrn:Say(0285,2210,"%",oFont2,100)
		oPrn:Say(0285,2275,"Comissao",oFont2,100)
		oPrn:Say(0285,2450,"B/E",oFont2,100)
		oPrn:Say(0285,2515,"Data",oFont2,100)
		
	//Montagem do Header Dinamico
	ELSEIF cTipHeader	= "D"

		//Ajuste de encerrameto da linha na grade da ultima pagina impressa
		oPrn:Box(0580,0100,nConV+(nCnt2)+50,0275)
		oPrn:Box(0580,0275,nConV+(nCnt2)+50,0435)
		oPrn:Box(0580,0435,nConV+(nCnt2)+50,1135)
		oPrn:Box(0580,1135,nConV+(nCnt2)+50,1310)
		oPrn:Box(0580,1310,nConV+(nCnt2)+50,1410)
		oPrn:Box(0580,1410,nConV+(nCnt2)+50,1585)
		oPrn:Box(0580,1585,nConV+(nCnt2)+50,1760)
		oPrn:Box(0580,1760,nConV+(nCnt2)+50,1935)
		oPrn:Box(0580,1935,nConV+(nCnt2)+50,2110)
		oPrn:Box(0580,2110,nConV+(nCnt2)+50,2285)
	*/

	ENDIF

	cTipHeader	:= ""

Return

Static Function GerEST(_cCODVEND,_dDTDE,_dDTATE)

	Local cQuery    := ""
	Local cAliasQry := ""
	Local nEst := 0

	cAliasQry := GetNextAlias()

	cQuery := "SELECT SE3.E3_COMIS   "
	cQuery += "	FROM  "+RetSqlName("SE3")+ " SE3 "
	cQuery += "WHERE SE3.D_E_L_E_T_ = '' AND (SE3.E3_EMISSAO >= '" + DTOS(_dDTDE) + "' AND SE3.E3_EMISSAO <= '" + DTOS(_dDTATE) + "') AND SE3.E3_VEND = '" + _cCODVEND + "' "
	cQuery += "AND  SE3.E3_DATA = '' AND SE3.E3_TIPO IN ('NF','NDI') AND SE3.E3_COMIS < 0 "


	cQuery := ChangeQuery(cQuery)

	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAliasQry)

	TcSetField(cAliasQry,"E3_EMISSAO","D",8,0)


	//Define Aliquota do IR


	While (cAliasQry)->(!Eof())
	
			nEst	+= (cAliasQry)->E3_COMIS

		(cAliasQry)->(dbSkip())

	EndDo

	(cAliasQry)->(dbCloseArea())

Return nEst

/************************************************************************************************
Static Function GerNCC(_cCODVEND,_dDTDE,_dDTATE)

	Local cQuery    := ""
	Local cAliasQry := ""
	Local nNcc := 0

	cAliasQry := GetNextAlias()

	cQuery := "SELECT SE3.E3_COMIS   "
	cQuery += "	FROM  "+RetSqlName("SE3")+ " SE3 "
	cQuery += "WHERE SE3.D_E_L_E_T_ = '' AND (SE3.E3_EMISSAO >= '" + DTOS(_dDTDE) + "' AND SE3.E3_EMISSAO <= '" + DTOS(_dDTATE) + "') AND SE3.E3_VEND = '" + _cCODVEND + "' "
	cQuery += "AND  SE3.E3_DATA = '' AND SE3.E3_TIPO = 'NCC' AND SE3.E3_COMIS < 0 "


	cQuery := ChangeQuery(cQuery)

	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAliasQry)

	TcSetField(cAliasQry,"E3_EMISSAO","D",8,0)


	While (cAliasQry)->(!Eof())
	
			nNcc	+= (cAliasQry)->E3_COMIS

		(cAliasQry)->(dbSkip())

	EndDo

	(cAliasQry)->(dbCloseArea())

Return nNcc
/*****************************************************************************************/
Static Function GerNCC(_cCODVEND,_dDTDE,_dDTATE)

    Local cQuery    := ""
    Local cAliasQry := ""
    Local nNcc := 0

    cAliasQry := GetNextAlias()

    cQuery := "SELECT SE3.E3_COMIS   "
    cQuery += " FROM  "+RetSqlName("SE3")+ " SE3 "
    
    // --- INÍCIO DA ALTERAÇÃO: Bloquear NCC no Totalizador Final ---
    // Fazemos o JOIN com a SA3 para checar as alíquotas de Emissão/Baixa
    cQuery += "INNER JOIN "+RetSqlName("SA3")+" SA3 ON SE3.E3_VEND = SA3.A3_COD AND SA3.D_E_L_E_T_ = ' ' "
    
    cQuery += "WHERE SE3.D_E_L_E_T_ = ' ' AND (SE3.E3_EMISSAO >= '" + DTOS(_dDTDE) + "' AND SE3.E3_EMISSAO <= '" + DTOS(_dDTATE) + "') AND SE3.E3_VEND = '" + _cCODVEND + "' "
    cQuery += "AND  SE3.E3_DATA = '        ' AND SE3.E3_TIPO = 'NCC' AND SE3.E3_COMIS < 0 "
    
    // Aplica a mesma trava baseada no cadastro
    cQuery += "AND NOT (SE3.E3_TIPO = 'NCC' AND SA3.A3_ALBAIXA > 0 AND SA3.A3_ALEMISS = 0) "
    // --- FIM DA ALTERAÇÃO ---

    cQuery := ChangeQuery(cQuery)

    dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAliasQry)

    TcSetField(cAliasQry,"E3_EMISSAO","D",8,0)

    While (cAliasQry)->(!Eof())
    
            nNcc    += (cAliasQry)->E3_COMIS

        (cAliasQry)->(dbSkip())

    EndDo

    (cAliasQry)->(dbCloseArea())

Return nNcc
