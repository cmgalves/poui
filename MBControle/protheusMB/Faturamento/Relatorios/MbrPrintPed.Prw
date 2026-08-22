#Include "Protheus.Ch"
#INCLUDE "FWPrintSetup.ch"
#INCLUDE "RPTDEF.CH"
#INCLUDE "totvs.ch"
#DEFINE	 TAM_A4 9			//A4     	210mm x 297mm  620 x 876

User Function MbrPrintPed(cFilPed, cNumPed)

Default cFilPed := '01'
Default cNumPed :='191691'


If FunName() $ 'LOJA701/FATA701'
  cFilPed := SL1->L1_FILIAL
  cNumPed := SL1->L1_NUM
EndIf

lAdjustToLegacy := .F. 
lDisableSetup   := .F.
aInfo           := {}
aItens          := {}
aTabs           := {}
aPrint          := {}
caliasorc := ''
cDirPDF         :=  GetTempPath()
aOrcs := {}

//FWMsgRun(, {|| cAliasOrc   := MpSysOpenQuery("SELECT L1_NUM ORCAMENTO FROM SL1010 WHERE L1_FILIAL = '05' AND L1_MARCA = '"+SL1->L1_MARCA+"' AND D_E_L_E_T_ = ' ' AND L1_NUM !='"+SL1->L1_NUM+"' AND substr(L1_NUM,1,1)='E' ") }, "Processando", "Consultando Pedidos Conjuntos")

/*
cPeds := ''
aEval(aOrcs,{|x| cPeds += x+'/' })*/

//FWMsgRun(, {|| aInfo := fDados() }, "Processando", "Consultando dados do Pedido...")

//FWMsgRun(, {|| aInfo := U_ISORCINF(cFilPed,cNumPed,.F.) }, "Processando", "Consultando dados do Pedido...")

lPaisagem := .T.

//aItens  := aInfo[1]
//aGrupos := aInfo[2]


dbSelectArea("SC5")
dbSetOrder(1)
dbSeek(cFilPed+cNumPed)

/*
If Len(aItens) > 58
	nPags := Len(aItens) / 58
	If Int(nPags) != nPags
		nPags := Int(nPags)+1
	EndIf
Else
	nPags := 1
EndIf
*/
cTime := Replace(Time(),':','')

Private fLucida08 := TFont():New("Lucida Console"	,, 6  ,,.F.)
Private fTimNew07 := TFont():New("Times New Roman",07,07,,.T.,,,,.T.,.F.)
//Private fTahoma09 := TFont():New('Tahoma'		  ,09,09,,.F.,,,,.T.,.F.)
//Private fTahomaB :=  TFont():New('Tahoma'		  ,09,09,,.T.,,,,.T.,.F.)
Private fTahoma09 := TFont():New('Arial'		  ,08,08,,.F.,,,,.T.,.F.)
Private fTahomaB :=  TFont():New('Arial'		  ,08,08,,.T.,,,,.T.,.F.)
Private fTahoma6b :=  TFont():New('Arial'		  ,06,06,,.T.,,,,.T.,.F.)

Private fCalibri1 := TFont():New("Calibri",,019,,.F.,,,,,.F.,.F.)

Private oPrint  

//aConf := fSetup()

aConf := {}

//lDisableSetup := .T.

oPrint := FWMSPrinter():New('PEDIDOMB_'+SC5->C5_FILIAL+SC5->C5_NUM + cTime + ".rel", IMP_SPOOL, lAdjustToLegacy, cDirPdf , lDisableSetup)

oPrint:SetResolution(72)
//oPrint:SetPorTrait()
oPrint:SetLandscape()
oPrint:SetPaperSize(DMPAPER_A4)
oPrint:SetMargin(10,10,10,10) // nEsquerda, nSuperior, nDireita, nInferior 
oPrint:cPathPDF := GetTempPath()

/*If !Empty(aConf)
	oPrint:nQtdCopies := Val(aConf[3][2])
EndIf*/

/*If cUserName =="FEIRA" 
	oPrint:nQtdCopies := 2
EndIf*/

//MsgInfo(oPrint:cPrinter)

cFilePrint := cDirPDF+C5_FILIAL+C5_NUM + cTime + '.PD_'
cArqPdf    := C5_FILIAL+C5_NUM + cTime + '.PDF'
cFilePdf   := cDirPDF+C5_FILIAL+C5_NUM + cTime + '.PDF'

oPrint:SetViewPDF(.F.)
oPrint:lServer  := .F.
//oPrint:LVIEWPDF := .F.

//oPrint:Setup()
If lPaisagem
	nLinIni := 20
	nColIni := 10
	nLinFim := 600
	nColFim := 825
Else
	nLinIni := 10
	nColIni := 10
	nLinFim := 825
	nColFim := 580
EndIf

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Inicia nova pagina. 												³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
oPrint:StartPage()
nPgAtu := 1


dbSelectArea("SC5")
dbSetOrder(1)
dbSeek(cFilPed+cNumPed)

dbSelectArea('SA1')
dbSetOrder(1)
dbSeek(xFilial('SA1')+SC5->C5_CLIENT+SC5->C5_LOJACLI)

dbSelectArea('SA3')
dbSetOrder(1)
dbSeek(xFilial('SA3')+SC5->C5_VEND1)

dbSelectArea('SA4')
dbSetOrder(1)
dbSeek(xFilial('SA4')+SC5->C5_TRANSP)

//Chamada Cabeçalho...
PrintCab()
//PrintRes()
/*
nlin  := 140
nItPg := 0
lPromo := .F.
cTabAnt := ''
cNumPre := ''

For nItem := 1 to Len(aItens)


	If (SubStr(aItens[nItem][18],1,11)=='PROMOCIONAL') .And. !lPromo
		oPrint:Say(nLin,12,'Itens Promocionais', fTahoma6b)
		lPromo := .T.
		nItPg++
		nItFila++
		nLin+=10
	EndIf

	If ( SubStr(aItens[nItem][18],1,11) != 'PROMOCIONAL')
		lPromo := .F.
	EndIf

	If cNumPre != aItens[nItem][2]
		oPrint:Say(nLin,28,aItens[nItem][2], fTahomaB)
		nItPg++
		nItFila++
		nLin+=10
	EndIf
	
	cNumPre := aItens[nItem][2]

 	oPrint:Say(nLin	,12 , StrZero(nItem,3) , If(lPromo,fTahomaB,fTahoma09) )
	oPrint:Say(nLin	,28 , aItens[nItem][03], If(lPromo,fTahomaB,fTahoma09) )
	oPrint:Say(nLin	,86 , aItens[nItem][05], If(lPromo,fTahomaB,fTahoma09) )
	oPrint:Say(nLin	,281, aItens[nItem][06], If(lPromo,fTahomaB,fTahoma09) )
	oPrint:Say(nLin	,301, AllTrim(Transform(aItens[nItem][07],'@E 99,999')), If(lPromo,fTahomaB,fTahoma09) )
	oPrint:Say(nLin	,331, AllTrim(Transform(aItens[nItem][11],'@E 99.9')), If(lPromo,fTahomaB,fTahoma09) )
	oPrint:Say(nLin	,361, AllTrim(Transform(aItens[nItem][09],'@E 999,999')), If(lPromo,fTahomaB,fTahoma09) )
	oPrint:Say(nLin	,391, AllTrim(Transform(aItens[nItem][10],'@E 999')), If(lPromo,fTahomaB,fTahoma09) )
	oPrint:Say(nLin	,421, 'T'+aItens[nItem][08], If(lPromo,fTahomaB,fTahoma09) )
	oPrint:Say(nLin	,451, Transform(aItens[nItem][13],'@E 99,999.99'), If(lPromo,fTahomaB,fTahoma09) )
	oPrint:Say(nLin	,481, Transform(aItens[nItem][16],'@E 9,999,999.99'), If(lPromo,fTahomaB,fTahoma09) )
	If !Empty(aItens[nItem][18])
		oPrint:Say(nLin	,526, aItens[nItem][18], fTahoma6b )
	EndIf
	
	nItPg++
	nItFila--
	nLin+= 12
	cTabAnt := aItens[nItem][08]
	If nItPg >= 57
		nPgAtu++
		oPrint:Say(832, 470 , 'Continua na próxima página...', fTahoma09)
		oPrint:EndPage()
		oPrint:StartPage()
		PrintCab()
		PrintRes()
		nItPg := 0
		nLin := 140
	EndIf
	
Next nItem
//oPrint:Line(nLin	,10,nLin,nColFim)

//PrintRes()
*/

oPrint:LVIEWPDF	:= .T.	
oPrint:EndPage()

FWMsgRun(, {|| oPrint:Print() }, "Processando", "Imprimindo Pedido "+SC5->C5_NUM)

/*FWMsgRun(, {|| CpyT2S( cFilePdf, '\reportpdf\') }, "Processando", "Copiando Arquivo para envio...")

aAdd(aPrint,'\reportpdf\'+cArqPdf)*/

Return()

Static Function PrintCab()

oPrint:Box(nLinIni, 10, 80, nColFim)
/*
If Len(aOrcs) > 1
	oPrint:Say(17	,12, "ORÇAMENTOS:", fTahomaB )
	oPrint:Say(17   ,95, cPeds,  fTahoma09)
	oPrint:Say(17   ,160, 'EMISSÃO :'+Dtoc(SL1->L1_EMISSAO)+' - '+SL1->L1_NROPCLI,  fTahoma09)
Else
	oPrint:Say(17	,12, "ORÇAMENTO:", fTahomaB )
	oPrint:Say(17   ,90, SL1->L1_NUM,  fTahoma09)
	oPrint:Say(17   ,120, 'EMISSÃO :'+Dtoc(SL1->L1_EMISSAO)+' - '+SL1->L1_NROPCLI,  fTahoma09)
EndIf
oPrint:Say(27	,12, "CLIENTE:", fTahomab )
oPrint:Say(27   ,90, SL1->L1_CLIENTE+'/'+SL1->L1_LOJA +' - '+SA1->A1_NOME,  fTahoma09)

oPrint:Say(37	,12, "ENDEREÇO:", fTahomab )
oPrint:Say(37   ,90, AllTrim(SA1->A1_END) + ' ' + AllTrim(SA1->A1_MUN) + ' ' + SA1->A1_EST,  fTahoma09)

oPrint:Say(47	,12, "VENDEDOR:", fTahomaB )
oPrint:Say(47   ,90, AllTrim(SA3->A3_COD) + ' - ' + AllTrim(SA3->A3_NOME),  fTahoma09)

oPrint:Say(57	,12, "DISPOSITIVO:", fTahomaB )
oPrint:Say(57   ,90, "Tablet " + SL1->L1_COMPUT,  fTahoma09)

If !Empty(SL1->L1_UEVENTO)
	oPrint:Say(67	,12, "EVENTO:", fTahomaB )
	oPrint:Say(67   ,90, AllTrim(Tabela("Z8",SL1->L1_UEVENTO,.F.)),  fTahoma09)
EndIf*/

oPrint:Say(77,12,"Impressão de Pedido Plásticos MB. Pedido: "+SC5->C5_NUM, fTahomaB)

//oPrint:Say(77, 525 , 'Página: '+Alltrim(Str(nPgAtu))+' de '+AllTrim(Str(nPags)), fTahoma09)

cLogo := "LGMID01.png"

//oPrint:SayBitMap(11,478, cLogoz,50,50)
oPrint:SayBitMap(22,12, cLogo,50,50)
oPrint:Code128C(50,760,SC5->C5_FILIAL+SC5->C5_NUM, 28 )


For l := 10 To 800 Step 10
    oPrint:Say(l ,30, AllTrim(Transform(l,'999')),  fTahoma09)
Next l

For c := 10 To 900 Step 15
    oPrint:Say(90 ,c, AllTrim(Transform(c,'999')),  fTahoma09)
Next c

//oPrint:Box(142,10,160,nColFim)
nLimite := 600

/*
oPrint:Say(159	,12, "It", fTahomaB )

oPrint:Line(142	,027,nLimite,027)
oPrint:Say(159	,29, "Código", fTahomaB )

oPrint:Line(142	,103,nLimite,103)
oPrint:Say(159	,105, "Descrição do Produto", fTahomaB )

oPrint:Line(142	,316,nLimite,316)
oPrint:Say(159	,318, "UM", fTahomaB )

oPrint:Line(142	,343,nLimite,343)
oPrint:Say(153	,343, "Emb", fTahomaB,26,,,2 )
oPrint:Say(159	,343, "Padrão", fTahomaB,26,,,2 )

oPrint:Line(142	,369,nLimite,369)
oPrint:Say(159	,371, "Tabela", fTahomaB )

oPrint:Line(142	,396,nLimite,396)
oPrint:Say(159	,398, "% IPI", fTahomaB )

oPrint:Line(142	,423,nLimite,423)
oPrint:Say(159	,425, "Quant.", fTahomaB )

oPrint:Line(142	,459,nLimite,459)
//oPrint:Say(159	,461, "Custo", fTimNew07 )

oPrint:Line(142	,495,nLimite,495)
oPrint:Say(146	,497, "Preço", fTahomaB )
oPrint:Say(153	,497, "Unitário", fTahomaB )
oPrint:Say(159	,497, "Tabela", fTahomaB )

oPrint:Line(142	,531,nLimite,531)
oPrint:Say(146	,533, "Preço", fTahomaB )
oPrint:Say(153	,533, "Unitário", fTahomaB )
oPrint:Say(159	,533, "Negociado", fTahomaB )

oPrint:Line(142	,567,nLimite,567)
oPrint:Say(159	,569, "% Desc", fTahomaB )

oPrint:Line(142	,603,nLimite,603)
oPrint:Say(159	,605, "% LC", fTahomaB )

oPrint:Line(142	,639,nLimite,639)
oPrint:Say(159	,641, "Observações", fTahomaB )
*/
nLin := 100
dbSelectArea('SC6')
dbSetOrder(1)
If dbSeek(SC5->C5_FILIAL+SC5->C5_NUM)
    While !SC6->(Eof()) .And. SC5->C5_FILIAL+SC5->C5_NUM == SC6->C6_FILIAL+SC6->C6_NUM
        oPrint:Say(nLin	,12 , SC6->C6_ITEM , fTahoma09 )
        oPrint:Say(nLin	,32 , SC6->C6_PRODUTO , fTahoma09 )
        oPrint:Say(nLin	,90 , SC6->C6_DESCRI , fTahoma09 )
        oPrint:Say(nLin	,290 , Transform(SC6->C6_PRUNIT,'@E 9,999.99') , fTahoma09 )
        nLin +=12
        SC6->(dbSkip())
    EndDo
EndIf


Return()

User Function TstPrtMb()

MsgRun("Preparando Ambiente","Pedido MB" , { || RPCSetEnv( '01', '01', ,,,, {}) } )

    U_MbrPrintPed()

Return()
