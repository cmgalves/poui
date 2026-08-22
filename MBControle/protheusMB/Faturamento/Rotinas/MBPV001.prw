#Include "PROTHEUS.CH"
#INCLUDE 'FWMVCDEF.CH'

User Function MBPV001()
	Local f
	Private lPeds := .T.
	Private aCliPed	 := {}
	Private oCbCanal
	Private nCbCanal := 1
	Private oCbFlag
	Private nCbFlag  := 1
	Private oCbOper
	Private nCbOper  := 1
	Private oCbUnidade
	Private nCbUnidade := 1
	Private oCbTpPv
	Private ncbTpPv := 1
	Private oGetCli
	Private cGetCli := Space(6)
	Private oGetVend
	Private cGetVend := Space(6)
	Private oCbFrete
	Private ncbFrete := 1

	Private oGetGrp
	Private cGetGrp := Space(6)
	Private oSayGrp
	Private oGroup1
	Private oGroup2

	Private oSayImpr
	Private oCbImpr
	Private ncbImpr

	Private oSay1
	Private oSay2
	Private oSay3
	Private oSay4
	Private oSay5
	Private oSay6
	Private oSay7
	Private oSaySub
	Private cSaySub
	Private oGetSub
	Private cGetSub := Space(6)
	Private oSButton1
	Private oCbLc
	Private nCbLc := 1
	Private oGetOrc
	Private cGetOrc := Space(6)
	Private oSayOrc
	Private Titulo := TFont():New("Arial",,025,,.T.,,,,,.F.,.F.)
	Private Legenda := TFont():New("Calibri",,020,,.F.,,,,,.F.,.F.)//TFont():New("Arial",,010,,.T.,,,,,.F.,.F.)
	Private Legend2 := TFont():New("Calibri",,022,,.F.,,,,,.F.,.F.)//TFont():New("Arial",,010,,.T.,,,,,.F.,.F.)
	Static oDlg
	Private nTotal := 0
	Private aOpera := {}
	Private _nPosOK
	Private _nPosStO
	Private _nPosPto
	Private _nPosObs
	Private _nPosSta
	Private _nPosFil
	Private _nPosPed
	Private _nPosCli
	Private _nPosLj
	Private _nPosNcli
	Private _nPosVlr
	Private _nPosFilPed
	Private _nPosOutro
	Private _nPosResp
	Private _nPosEms
	Private _nPosVld
	Private _nPosDia
	Private _nPosPre
	Private _nPosVnd
	Private _nPosMKP
	Private _nPosDsc
	Private _nPosEmb
	Private _nPosPrz
	Private _nPosOrg
	Private _nPosSOR
	Private _nPosRsc
	Private _nPosAfv
	Private _nPosVlc
	Private _nPosPlc
	Private _nPosFpg
	Private _nPosVip
	Private _nPosSer
	Private _nposNf
	Private _nPosSr
	Private _nPosDtFat
	Private _nPosSubSt
	Private _nPosScrd
	Private _nPosCsoci
	Private _nPOsDtSera
	Private _nPosLimSug
	Private _nPosRisco
	Private _nPosLimSug
	Private aVenda := {}
	Private aZC0 := {}
	Private lFiltBlq := .T.
	Private oGetOper
	Private cGetOper :=Space(6)

	Private cAcessos := ''
	Private cEnvios := ''
	Private lImpMapa := .F.
	Private lAtuHist := .F.

	Private oCbCart
	Private ncbCart
	Private aGrupos := {}
	Private lCadastro := .F.
	Private lAnlCred := .F.
	Private lInfoCli := .F.

//Verifica Acesso do usuแrio
	If !MBPvAcess()
		MsgInfo("Voc๊ nใo possui acesso ao Cockpit de Pedido. Solicitar acesso a แrea resposแvel.","Controle de Acesso MB")
		Return()
	EndIF

//Faz Analise de grupos para tratamento de acesso ao cadastro de cliente.
	aGrupos := UsrRetGrp()

	IF !Empty(aGrupos)
		lCadastro := aScan(aGrupos,{|x|, x=="000013"}) > 0
		lAnlCred  := aScan(aGrupos,{|x|, x=="000014"}) > 0
		lInfoCli  := aScan(aGrupos,{|x|, x=="000015"}) > 0
	EndIF

//Carrega Operadores.....
	aAdd(aOpera,'Todos')
	aAdd(aZC0,{'Todos',''})

	aFlags := {'[Selecione]'}
/*
dbSelectArea('SX5')
dbSetOrder(1)
dbSeek(xFilial('SX5')+'Z0')
While !SX5->(Eof()) .And. X5_TABELA == 'Z0'
	If AllTrim(X5_CHAVE) $ cAcessos
		aAdd(aFlags,AllTrim(X5_CHAVE)+'-'+AllTrim(X5_DESCRI))
	EndIf
	SX5->(dbSkip())
EndDo                                                                     
*/
	aZ0 := FWGetSX5('Z0')
	If Len(aZ0)>0
		For f := 1 To Len(aZ0)
			aAdd(aflags,Trim(aZ0[f][3])+'-'+Trim(aZ0[f][4]))
		Next f
	EndIf
	SetKey( VK_F2,	{ || FWMsgRun(, {|| PrtPed() }, "Processando", "Consultando Pedido" ) } )
	SetKey( VK_F4,	{ || FWMsgRun(, {|| PosCln()  }, "Processando", "Consultando Posi็ใo Cliente" ) } )
	//SetKey( VK_F5,	{ || FWMsgRun(, {|| fApvPed() }, "Processando", "Gravando Libera็ใo do Pedido" ) } )
	SetKey( VK_F5,	{ || FWMsgRun(, {|| fGrHist() }, "Processando", "Atualizando Hist๓rico..." ) } )
	SetKey( VK_F6,	{ || FWMsgRun(, {|| MbMail() }, "Processando", "Comunica็ใo por E-Mail..." ) } )
	SetKey( VK_F7,	{ || FWMsgRun(, {|| fAtuBrw() }, "Processando", "Atualizando Informa็๕es..." ) } )
	SetKey( VK_F8,	{ || FWMsgRun(, {|| MBSimula(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed]) }, "Processando Simula็ใo Searasa", "Avaliando Dados de Analise..." ) } )
	SetKey( VK_F9,   { || FWMsgRun(, {|| fVwSerasa(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCli]) }, "Consultando Serasa...", "Consultando Serasa...") })	//SetKey( VK_F9,	{ || FWMsgRun(, {|| FVwSerasa(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCli]) }, "Processando Simula็ใo Searasa", "Consultanso Serasa..." ) } )
	SetKey( VK_F10,	{ || FWMsgRun(, {|| fVldPol() }, "Processando ...", "Consultanso Polํtica Interna..." ) } )
	SetKey( VK_F11,	{ || FWMsgRun(, {|| MBREGAZIX() }, "Processando ...", "Consultanso Azix..." ) } )

	cShortK := "[F2]Imprime Pedido  [F4]Posi็ใo Cliente   [F5]Grava Hist๓rico  [F6]Comunica็ใo E-Mail   [F8] Simula Analise Serasa  [F9] Consulta API Serasa  [F10] Verifica Polํtica Interna  [F11] Consultar Azix "// [F6]Atualiza Hist๓rico [F7]Atualiza Tela"

//Carrega Vetor de Canais de Venda.

	aAdd(aVenda,'T-TODOS')
	aAdd(aVenda,'0-RCs')

	DEFINE MSDIALOG oDlg TITLE "Aprova็ใo de Pedidos MB" FROM 000, 000  TO 500, 750 COLORS 0, 16777215 PIXEL

	@ 000, 000 GROUP oGroup1 TO 053, 374 OF oDlg COLOR 0, 16777215 PIXEL
	@ 054, 001 GROUP oGroup2 TO 232, 372 PROMPT "Filtros" OF oDlg COLOR 0, 16777215 PIXEL

	@ 075, 010 MSCOMBOBOX oCbFlag VAR nCbFlag ITEMS aFlags SIZE 092, 010 OF oDlg COLORS 0, 16777215 PIXEL
	@ 067, 009 SAY oSay1 PROMPT "Status" SIZE 025, 007 OF oDlg COLORS 0, 16777215 PIXEL

	@ 067, 115 SAY oSay2 PROMPT "Operador" SIZE 025, 007 OF oDlg COLORS 0, 16777215 PIXEL
	//@ 075, 113 MSCOMBOBOX oCbOper VAR nCbOper ITEMS aOpera SIZE 092, 010 OF oDlg COLORS 0, 16777215 PIXEL
	@ 075, 113 MSGET oGetOper VAR cGetOper SIZE 060, 010 F3 "AI3GRP" OF oDlg COLORS 0, 16777215 PIXEL

	@ 067, 209 SAY oSay3 PROMPT "Canal" SIZE 025, 007 OF oDlg COLORS 0, 16777215 PIXEL
	@ 075, 208 MSCOMBOBOX oCbCanal VAR nCbCanal ITEMS aVenda SIZE 072, 010 OF oDlg COLORS 0, 16777215 PIXEL

	@ 067, 291 SAY oSay4 PROMPT "Filial" SIZE 070, 007 OF oDlg COLORS 0, 16777215 PIXEL
	@ 075, 290 MSCOMBOBOX oCbUnidade VAR nCbUnidade ITEMS {"Todos","Plasticos MB","MB Importados" } SIZE 072, 010 OF oDlg COLORS 0, 16777215 PIXEL

	@ 096, 010 SAY oSay5 PROMPT "Cliente" SIZE 025, 007 OF oDlg COLORS 0, 16777215 PIXEL
	@ 104, 010 MSGET oGetCli VAR cGetCli SIZE 060, 010 F3 "SA1" OF oDlg COLORS 0, 16777215 PIXEL

	@ 096, 093 SAY oSayGrp PROMPT "Grupo" SIZE 025, 007 OF oDlg COLORS 0, 16777215 PIXEL
	@ 104, 093 MSGET oGetGrp VAR cGetGrp SIZE 060, 010 F3 "ACY" OF oDlg COLORS 0, 16777215 PIXEL

	@ 096, 176 SAY oSay6 PROMPT "Vendedor" SIZE 025, 007 OF oDlg COLORS 0, 16777215 PIXEL
	@ 104, 176 MSGET oGetVend VAR cGetVend SIZE 060, 010 F3 "SA3" OF oDlg COLORS 0, 16777215 PIXEL

	@ 096, 266 SAY oSayOrc PROMPT "Pedido" SIZE 028, 007 OF oDlg COLORS 0, 16777215 PIXEL
	@ 104, 266 MSGET oGetOrc VAR cGetOrc SIZE 070, 010 F3 "SC5" OF oDlg COLORS 0, 16777215 PIXEL

	@ 125, 010 SAY oSayTpPv PROMPT "Tipo Pedido" SIZE 030, 007 OF oDlg COLORS 0, 16777215 PIXEL
	@ 134, 010 MSCOMBOBOX oCbTpPv VAR ncbTpPv ITEMS {"Todos"} SIZE 072, 010 OF oDlg COLORS 0, 16777215 PIXEL

	@ 125, 093 SAY oSayTpPv PROMPT "Frete Pedido" SIZE 030, 007 OF oDlg COLORS 0, 16777215 PIXEL
	@ 134, 093 MSCOMBOBOX oCbFrete VAR ncbFrete ITEMS {"Todos","1=CIF-RED","2=CIF-CLIENTE","3=FOB-RED","4=FOB-RETIRA"} SIZE 072, 010 OF oDlg COLORS 0, 16777215 PIXEL

	@ 125, 176 SAY oSayCart PROMPT "Carteira" SIZE 025, 007 OF oDlg COLORS 0, 16777215 PIXEL
	@ 134, 176 MSCOMBOBOX oCbCart VAR ncbCart ITEMS {"Todos RCs","Minha Carteira"} SIZE 072, 010 OF oDlg COLORS 0, 16777215 PIXEL

	@ 125, 266 SAY oSayImpr PROMPT "Impressos ?" SIZE 025, 007 OF oDlg COLORS 0, 16777215 PIXEL
	@ 134, 266 MSCOMBOBOX oCbImpr VAR ncbImpr ITEMS {"Todos","Apenas Impressos","Apenas Nใo Impressos"} SIZE 092, 010 OF oDlg COLORS 0, 16777215 PIXEL

	/*cQuery += "CASE "
	cQuery += "WHEN C5_FRETEMB = '1' THEN 'CIF-RED' "
	cQuery += "WHEN C5_FRETEMB = '2' THEN 'CIF-CLIENTE' "
	cQuery += "WHEN C5_FRETEMB = '3' THEN 'FOB-RED' "
	cQuery += "WHEN C5_FRETEMB = '4' THEN 'FOB-RETIRA' "
	cQuery += "END FRETE, "*/
    
    //@ 126, 010 SAY oSayLc PROMPT "Ver LC ?" SIZE 070, 007 OF oDlg COLORS 0, 16777215 PIXEL
    //@ 134, 010 MSCOMBOBOX oCbLc VAR ncbLc ITEMS {"Nใo","Sim"} SIZE 072, 010 OF oDlg COLORS 0, 16777215 PIXEL
    
    //@ 126, 100 SAY oSayLc PROMPT "Sub Classifica็ใo" SIZE 120, 007 OF oDlg COLORS 0, 16777215 PIXEL
    //@ 134, 100 MSGET oGetSub VAR cGetSub SIZE 070, 010 F3 "Z9" OF oDlg COLORS 0, 16777215 PIXEL

	@ 01, 01 BITMAP oBitmap1 SIZE 52, 52 OF oDlg FILENAME "logo_mb1.png" NOBORDER PIXEL
    
   
    @ 019, 140 SAY oSay7 PROMPT "Cockpit  Pedidos " SIZE 137, 027 OF oDlg FONT Titulo COLORS 8388736, 16777215 PIXEL
    DEFINE SBUTTON oSButton1 FROM 235, 344 TYPE 01 OF oDlg ENABLE ACTION IsBrwLib()
	
	If lImpMapa
		@ 235, 010 BUTTON oButton1 PROMPT "Mapa Pedidos" SIZE 037, 012 OF oDlg ACTION FWMsgRun(, {|| U_MBMapaPv() }, "Processando", "Consultando Pedido Totvs" ) PIXEL
	EndIf

  ACTIVATE MSDIALOG oDlg CENTERED

Return()                                                                 

Static Function IsBrwLib()

Local aSize    := MsAdvSize( .F. )  
Local aAdvSize := MsAdvSize(.F.)

Private oMsNewCrd := nil
Private aCols := {}
Private aHeadCrd := {}
Private aAlterFields := {}

If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) =='40'//Credito
	//MsgInfo('Analise de Credito')
	aAlterFields := {'OK','STATUS','ZB8_SUBSIT','SCORECRD', 'RISCOCRD','LIMSUGER','DTSERASA','CSOCIAL'}
Else
	aAlterFields := {'OK','STATUS','ZB8_SUBSIT'}
EndIf

/*dbSelectArea('ZC0')
dbSetOrder(1)
If !ZC0->(dbSeek(xFilial("ZC0")+RetCodUsr()))
	MsgInfo('Usuแrio nใo cadastrado como operador de Back-Office.')
	Return(.F.)
EndIf*/

If Len(oCbFlag:AITEMS) < 2
	MsgInfo('Voc๊ nใo possui status para visualiza็ใo')
	Return(.F.)
EndIf

If oCbFlag:nAt == 1
	MsgInfo('Selecione um Status para anแlise.')
	Return(.F.)
EndIf

aObjects := {} 
AAdd( aObjects, { 100, 35,  .t., .f., .t. } )
AAdd( aObjects, { 100, 100 , .t., .t. } )
AAdd( aObjects, { 100, 50 , .t., .f. } ) 

aInfo        := { aSize[ 1 ], aSize[ 2 ], aSize[ 3 ], aSize[ 4 ], 3, 3 } 
aInfoAdvSize := { aAdvSize[1] , aAdvSize[2] , aAdvSize[3] , aAdvSize[4] , 5 , 5 }
aObjCoords	 := {}

AAdd( aObjCoords, { 100, 035 , .T., .F., .T. } )
AAdd( aObjCoords, { 100, 100 , .T., .T. } )
AAdd( aObjCoords, { 100, 050 , .T., .F. } )

aPosObj1 := MsObjSize( aInfo, aObjects) 
aObjSize := MsObjSize( aInfoAdvSize , aObjCoords )

DEFINE MSDIALOG oDlg FROM	aSize[7],0 TO aSize[6],aSize[5] TITLE "Aprova็ใo de Credito" OF oMainWnd PIXEL

@ 000,010 Say "Status: "+ oCbFlag:AITEMS[oCbFlag:nAt] OF oDlg FONT Legenda PIXEL
/*If oCbOper:nAt == 1
	@ 010,010 Say "Operador: "+oCbOper:AITEMS[oCbOper:nAt] OF oDlg FONT Legenda PIXEL
Else
	@ 010,010 Say "Operador: "+oCbOper:AITEMS[oCbOper:nAt]+" Grupo: "+aZC0[oCboper:NAT][2] OF oDlg FONT Legenda PIXEL
EndIf*/
@ 010,010 Say "Operador: "+If(Empty(cGetOper),'Todos',cGetOper)OF oDlg FONT Legenda PIXEL
@ 020,010 Say "Canal: "+oCbCanal:AITEMS[oCbCanal:Nat] OF oDlg FONT Legenda PIXEL
@ 030,010 Say "Origem: "+oCbUnidade:AITEMS[oCbUnidade:Nat] OF oDlg FONT Legenda PIXEL

@ aPosObj1[3][1],010 BUTTON "Pos.Cliente"     Size 40,12 ACTION (PosClN())     OF oDlg Pixel
@ AposObj1[3][1],052 Button "Impr. Pedido"    Size 40,12 Action (FWMsgRun(, {|| PrtPed() }, "Processando", "Consultando Pedido" ))    Of oDlg Pixel
@ aPosObj1[3][1],094 Button "Hist๓rico"       Size 40,12 Action (u_mbpvHist())    Of Odlg Pixel
@ aPOsObj1[3][1],136 Button "Pedido Guarani"  Size 40,12 Action ( FWMsgRun(, {|| MBViewGrn(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosAFV]) }, "Processando", "Consultando Pedido Guarani" )) Of oDlg Pixel
@ aPOsObj1[3][1],178 Button "Pedido Totvs"    Size 40,12 Action ( FWMsgRun(, {|| MBViewPrt(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed]) }, "Processando", "Consultando Pedido Totvs" )) Of oDlg Pixel

If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) =='71'
	@ aPosObj1[3][1],220 Button "Danfe"    Size 40,12 Action ( FWMsgRun(, {|| MbDanfe() }, "Processando", "Gerando Danfe" )) Of oDlg Pixel
Else
	@ aPosObj1[3][1],220 Button "Cad.Cliente"     Size 40,12 Action ( FWMsgRun(, {|| MbCadCli(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCli]) }, "Processando", "Consultando Cadastro do Cliente" )) Of oDlg Pixel
	@ aPosObj1[3][1],264 Button "Doc. Cliente"    Size 40,12 Action ( FWMsgRun(, {|| MbDocCli(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCli]) }, "Processando", "Consultando Documentos do Cliente" )) Of oDlg Pixel
	
	If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) =='60'
		@ aPOsObj1[3][1],308 Button "Obs. Frete"  Size 40,12 Action ( FWMsgRun(, {|| VEROBSFRT(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCli]) }, "Processando", "Consultando Informa็๕es Cliente" )) Of oDlg Pixel
	Else
		@ aPOsObj1[3][1],308 Button "Anแlise Feirinha"  Size 40,12 Action ( FWMsgRun(, {|| MBViewZb9(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed]) }, "Processando", "Consultando Analise Feirinha" )) Of oDlg Pixel
	EndIf
	@ aPosObj1[3][1],388 Button "Grava Hist."     Size 40,12 Action ( fGrHist())   Of oDlg Pixel
	
EndIf
@ aPosObj1[3][1],488 Button "Avalia็ใo Pedido"  Size 50,12 Action ( FWMsgRun(, {|| U_MBRegZZ5(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed]) }, "Processando", "Consultando Avalia็ใo de Pedido" ))   Of oDlg Pixel
@ aPosObj1[3][1],614 Button "Fechar"          Size 40,12 Action (oDlg:End())   Of oDlg Pixel

//@ aPOsObj1[3][1]+35,352 Button "Simulador Anแlise"    Size 60,12 Action ( FWMsgRun(, {|| MBSimula(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed]) }, "Processando", "Simulando Anแlise Pedido" )) Of oDlg Pixel

//@ aPOsObj1[3][1]+35,352 Button BtnSml Prompt "Simulador Analise"    Size 60,12 Action  Alert('Teste') Of oDlg Pixel
//@ aPOsObj1[3][1]+35,420 Button BntCons Prompt "Consultas Serasa"    Size 56,12 Action ( FWMsgRun(, {|| FVwSerasa(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCli]) }, "Processando", "Consultando Hist๓rico Serasa" )) Of oDlg Pixel

//@ aPOsObj1[3][1]+15,280 Button "Pedidos Agrupados"    Size 56,12 Action ( FWMsgRun(, {|| U_BrwGrPv(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFilPed]+oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed]) }, "Processando", "Consultando Agrupamento de pedidos" )) Of oDlg Pixel
@ aPOsObj1[3][1]+15,280 Button  "Ped. Cliente/Grupo"    Size 56,12 Action ( FWMsgRun(, {|| fBrwGrPv(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFilPed]+oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed]) }, "Processando", "Consultando Agrupamento de pedidos" )) Of oDlg Pixel
@ aPOsObj1[3][1]+15,350 Button "Anota็๕es Perfil 360"    Size 56,12 Action ( FWMsgRun(, {|| fPerfil360( xFilial('SA1') + Replace(SubStr(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCli],1,9),'/','') ) }, "Processando", "Consultando Anota็๕es Perfil 360..." )) Of oDlg Pixel

//@ aPosObj1[3][1]+15,430 Button "Respons. RCA"   Size 40,12 Action ( RespRCA(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFil],oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed]))   Of oDlg Pixel

cLinOk  := "U_200VFlag()"
cTudoOk := "AllwaysTrue()"   
cChange := "AllwaysTrue()"
cAltLn  := "AllWaysTrue()"
cVldDel := "AllwaysFalse()"

//Processa({||MBPV01PED()})
Processa( {|| MBPV01PED() }, "Aguarde um instante...", "Analisando Pedidos para Aprova็ใo...",.F.)

oMsNewCrd := MsNewGetDados():New( aPosObj1[2,1],aPosObj1[2,2],aPosObj1[2,3],aPosObj1[2,4], GD_UPDATE, cLinOK, cTudoOk, "", aAlterFields,, 999, cChange, "", cVldDel, oDlg, aHeadCrd, aCols)

@ aPosObj1[3][1]+15,10 Say "Total: "+AllTrim( Str( Len(aCols) ) )+" Pedidos. R$ "+Transform(nTotal,"@E 99,999,999.99") Of Odlg Font Legend2 Pixel
@ aPosObj1[3][1]+35,10 Say cShortK Of Odlg Font Legenda Pixel

ACTIVATE MSDIALOG oDlg

Return()           

Static Function fAtuBrw()

	//FWMsgRun(, {|| CR200Ped() }, "Processando", "Consultando Pedidos para anแlise...")
	Processa({||CR200Ped()})
	oMsNewCrd:Acols := aCols
	FWMsgRun(, {|| oMsNewCrd:ForceRefresh() }, "Processando", "Atualizando Informa็๕es...")

Return()

Static function MBViewZb9(cPed)
cCadastro := 'Analise Feirinha Pedido '+cPed
dbSelectArea('ZB9')
dbSetOrder(1)
If dbSeek(xFilial('ZB9')+cPed)
	AxVisual('ZB9',ZB9->(Recno()),1)
else
	MsgInfo('Pedido sem dados para verifica็ใo de feirinha')
EndIf

Return()

Static Function fGrHist()
Local nPosOri := oMsNewCrd:NAT


If !lAtuHist
	MsgInfo('Voc๊ nใo possui acesso para atualiza็ใo de hist๓rico. Solicite acesso a แrea responsแvel','Controle de Acesso MB')
	oMsNewCrd:Goto(nPosOri)
	oMsNewCrd:OBROWSE:SetFocus()
	Return(.F.)
EndIf

If Empty(oMsNewCrd:aCols[oMsNewCrd:NAT][2] )
	MsgInfo('<b>Nใo ้ possivel transitar com pedido sem informa็ใo no hist๓rico.','Cockpit MB')
	Return(.f.)
EndIf

IF SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) =='40'// .And. oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosObs] == oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOrg]
	If MsgYesNo('Atualiza Info. de Credito ?')

		dbSelectArea('SC5')
		dbSetOrder(1)
		dbSeek(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFilPed]+oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed])
		MsUnlock('ZB8')
		RecLock('SC5',.F.)
		//_cQuery += " C5_XSCORE, C5_XRISCOC, C5_XLIMSUG, C5_XDTSERA, C5_XCPSOCI, "
		Replace SC5->C5_XSCORE With oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosScrd]
		Replace SC5->C5_XRISCOC With oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosRisco]
		Replace SC5->C5_XLIMSUG With oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosLimSug]
		Replace SC5->C5_XDTSERA With  oMsNewCrd:aCols[oMsNewCrd:NAT][_nPOsDtSera]
		Replace SC5->C5_XCPSOCI With oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCsoci]
		MsUnLock('SC5')
		MsgInfo('Dados Atualizados','Controle de Pedidos MB')

	EndIf
EndIf

If oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosObs] == oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOrg] .Or. empty(Replace(oMsNewCrd:aCols[oMsNewCrd:NAT][2],'.',''))
  	MsgInfo('Nใo ้ possํvel gerar hist๓rico para pedido sem altera็ใo de mensagem.')
  	oMsNewCrd:Goto(nPosOri)
	oMsNewCrd:OBROWSE:SetFocus()
	Return()
Else
	RecLock('ZB8',.T.)
	Replace ZB8->ZB8_FILIAL With oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFilPed]
	Replace ZB8->ZB8_NUM With oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed]
	Replace ZB8->ZB8_DATA With Date()
	Replace ZB8->ZB8_RESPON With Trim(UsrFullName())
	Replace ZB8->ZB8_HORA With Time()
	Replace ZB8->ZB8_MSG With oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosObs]
	Replace ZB8->ZB8_SUBSIT With oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosSubSt]
	MsUnlock('ZB8')

	If oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosoK] == '99'
		dbSelectArea('SC5')
		dbSetOrder(1)
		dbSeek(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFilPed]+oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed])
		RecLock('ZB8',.F.)
		Replace ZB8->ZB8_DEST With '99'
		Replace ZB8->ZB8_ORIGEM With SC5->C5_ZSTATUS
		MsUnlock('ZB8')
		RecLock('SC5',.F.)
		Replace SC5->C5_ZSTATUS With '99'
		MsUnlock('SC5')
		U_MBPV002()
		MBCanPed(SC5->C5_FILIAL,SC5->C5_NUM)
	ElseIf !Empty(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOk])
		
		dbSelectArea('SC5')
		dbSetOrder(1)
		dbSeek(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFilPed]+oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed])
		RecLock('ZB8',.F.)
		Replace ZB8->ZB8_DEST With oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOk]
		Replace ZB8->ZB8_ORIGEM With SC5->C5_ZSTATUS
		MsUnlock('ZB8')
		RecLock('SC5',.F.)
		If SC5->C5_ZSTATUS == "90" .and. oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOk] $ '10/20/30/40/60'
			Replace SC5->C5_BLQ With " "
			Replace SC5->C5_ZSTATUS With oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOk]
		Else
			Replace SC5->C5_ZSTATUS With oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOk]
		EndIf
		MsUnlock('SC5')

		If MsgYesNo('Reavalia Cr้dito/Aprova็ใo do pedido ?')
			If SC5->C5_ZZTPOPE == '04'
				FWMsgRun(, {|| U_GrvZZ5(SC5->C5_NUM) }, "Processando", "Gerando dados de anแlise cliente/grupo" )
			EndIf
		EndIF
	EndIf
EndIf
	
oMsNewCrd:aCols[oMsNewCrd:NAT][Len(oMsNewCrd:aHeader)+1] := .T.
oMsNewCrd:Goto(nPosOri)
oMsNewCrd:OBROWSE:SetFocus()

Return()


Static Function fApvPed()

If oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosSOR] == oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosObs]
	MsgInfo('Pedido sem altera็ใo de hist๓rico. Nใo serแ executada nenhuma opera็ใo.')
	Return()
EndIf

If Empty(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOK]) .And. Empty( oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosSta] )
	MsgInfo('ษ necessแrio Classificar todo pedido para registro de hist๓rico.')
	Return()
EndIf
	
dbSelectArea("SL1")
dbSetOrder(1)
dbSeek(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFil] + oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed])

If !Empty(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosSta])
	U_IsPedMail(Tabela("Z9",oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosSta],.f.))  
EndIf

If oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOK] == "A"
	U_IsPedMail("Pedido Antecipado")  
EndIf

If oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOK] == "E"
	U_IsPedMail("Pedido em Espera")  
EndIf

If oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOK] == "9"
	U_PedFlag9()
EndIf

F200Grv(.F.)//Atualiza apenas Linha
oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosSOR] := oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosObs]
oMsNewCrd:aCols[oMsNewCrd:NAT][Len(oMsNewCrd:aHeader)+1] := .T.

Return()                            


Static Function MBPV01PED()                

Local _n
Local n
Local _cArq
Local _cPicture		:= ""
Local vResult
Local _nSalClib
Local _nPedClib
Local _Metrb
Local nConLin   	:= 0
Local _nTmpSaldo	:= 0
Local aGet      	:= {"","","",""}
Local nlin      	:= 3

Private aParam    	:= {MV_PAR01,MV_PAR02,MV_PAR03,MV_PAR04,MV_PAR05,MV_PAR06,MV_PAR07}
Private aArea 	  	:= GetArea()
Private aAlias	 	:= {}
Private aFerase   	:= {}
Private aSavAhead 	:= If(Type("aHeadCrd") == "A",aHeadCrd,{})
Private aSavAcol  	:= If(Type("aCols") == "A"	,aCols	,{})
Private cCadastro 	:= "Analise da Situacao do Cliente"
Private cCgc	  	:= " "
Private cMoeda    	:= " " + GetNewPar("MV_SIMB" + GetNewPar("MV_MCUSTO"))
Private nSavN     	:= If(Type("aCols") == "A",n,{})
Private _nMCOMPRA 	:= 0
Private _nMSALDO  	:= 0
Private _GRUPO    	:= ""
Private _Cod      	:= ""
Private _Loja     	:= ""
Private _NOME     	:= ""
Private _CGC      	:= ""
Private _TEL      	:= ""
Private _VENCLC   	:= CtoD("  /  /  ")
Private _cCred    	:= 0
Private _PRICOM   	:= CTOD("")
Private _ULTCOM   	:= CTOD("")
Private _RISCO   	:= " "
Private _DTULCHQ 	:= CTOD("")
Private _DTULTIT 	:= CTOD("")
Private oDlg
Private _nRegSa1  	:= Recno()
Private _aLimCli  	:= {}
Private _aMsalCli 	:= {}
Private _aMsalAux	:= {}
Private _aMcomCli 	:= {}
Private _aPcomCli 	:= {}
Private _aUcomCli 	:= {}
Private _aSalCli  	:= {}
Private _aTitCli  	:= {}
Private _aDTitCli 	:= {}
Private _aChDevCli	:= {}
Private _aDtChCli 	:= {}
Private _aMatrCli 	:= {}
Private _aRisCli  	:= {}
Private _aMedAtCli	:= {}
Private _aSDupmCli	:= {}
Private _aItems 	:= {}
Private _nItems
Private _dData 		:= CTOD("")
Private _nMComCli 	:= 0
Private _nMSalCli 	:= 0
Private _nMSalCliAux:= 0
Private nCasas 		:= GetNewPar("MV_CENT",2)
Private _NUMPED 	:= 0
Private _VALNPED 	:= 0
Private _TOTVPED 	:= 0
Private _TOTVPED2 	:= 0
Private _bNUMPED 	:= 0
Private _bVALNPED 	:= 0
Private _bTOTVPED 	:= 0
Private _bTOTVPED2 	:= 0
Private _cNUMPED 	:= 0
Private _cVALNPED 	:= 0
Private _cTOTVPED 	:= 0
Private _cTOTVPED2 	:= 0
Private lFiltSer  	:= .F.
Private _cAlias     := GetNextAlias()                                         
Private oVip        := LoadBitmap( GetResources(), "FWSTD_MNU_CUT")
Private oStd        := LoadBitmap( GetResources(), "FWSTD_PNL_BDR")//FWSTD_PNL_BDR
Private oCrdVip     := LoadBitmap( GetResources(), "FWSTD_MNU_CUT" )

Private oAtivo      := LoadBitmap( GetResources(), "BR_VERDE" )
Private oSemi       := LoadBitmap( GetResources(), "BR_AMARELO" )
Private oLead       := LoadBitmap( GetResources(), "BR_BRANCO" )
Private oInAtivo    := LoadBitmap( GetResources(), "BR_VERMELHO" )
Private oBloq       := LoadBitmap( GetResources(), "BR_PRETO" )
Private oAlerta     := LoadBitmap( GetResources(), "NGBIOALERTA_01.PNG" )

//Private oPrintS     := LoadBitmap( GetResources(), "TOTVSPRINTER_SPOOL.PNG" )
Private oPrintS     := LoadBitmap( GetResources(), "CHECKOK.BMP" )
Private oPrintN     := LoadBitmap( GetResources(), "XCLOSE.PNG" )

//BUDGETY
//COMPTITL_MDI
//COMPTITL
Private nValor      := 0


MV_PAR01	:= dDatabase - 3600
MV_PAR02	:= dDatabase
MV_PAR03	:= dDatabase - 3600
mv_PAR04	:= dDatabase + 720
MV_PAR06	:= "   "
MV_PAR07	:= "ZZZ"
ntotal := 0

/*
If ZC0->ZC0_FSERAS == "S"
	If MsgYesNo('Analisa somente bloqueios do Serasa ?')
		lFiltSer := .T.
	EndIf
EndIf
*/
	_aCamp	:= {}
	aCols	:= {}

	ProcRegua(0)

	If Select("TRLP") > 0
		LjMsgRun('Apagando Arquivo Temporแrio..')
		TRLP->(dbCloseArea())
	EndIf

	aHeadCrd := {}
	cFiltro := ""

	If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) =='71'

		aParambox := {}
		aFiltro := {}
		aAdd(aParamBox,{1,"Cliente","","@!","","SA1","",40,.f.})
		aAdd(aParamBox,{1,"RC","","@!","","SA3","",40,.f.})
		aAdd(aParamBox,{1,"Faturamento De:",Date()-60,"@D","","","",40,.f.})
		aAdd(aParamBox,{1,"Faturamento Ate:",Date(),"@D","","","",40,.f.})
		cFiltro := ""

		If ParamBox(aParamBox ,"Consulta NF",@aFiltro,,,,,,,,.T.,.T.)

			If !Empty(aFiltro[1])
				cFiltro += "AND C5_CLIENTE = '"+aFiltro[1]+"' "
			EndIf
			If !Empty(aFiltro[2])
				cFiltro += "AND C5_VEND1 = '"+aFiltro[2]+"' "
			EndIf

			cFiltro += " AND C5_ZDATFAT BETWEEN '"+Dtos(aFiltro[3])+"' AND '"+Dtos(aFiltro[4])+"' "

		else
			MsgInfo('Nใo foi selecionado nenhum filtro. A pesquisa serแ finalizada')
			Return()
		EndIf

	EndIf

	If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) =='40'//Credito

		aadd(aHeadCrd, {"Sit"                , "OK"       , "@!"           , 2 , 0, "U_VldEnvPv()", , "C", "Z0"})
		aadd(aHeadCrd, {"Status"             , "STATUS"   , "@!"           , 40, 0, "u_VldStat()" , , "C", ""})
		aadd(aHeadCrd, {"Cliente"            , "Cliente"  , ""             , 30, 0, ".F."         , , "C", ""})
		aadd(aHeadCrd, {"Filial"             , "FILIAL"   , ""             , 2 , 0, ".F."         , , "C", ""})
		aadd(aHeadCrd, {"Pedido"             , "Pedido"   , ""             , 6 , 0, ".F."         , , "C", ""})
		aadd(aHeadCrd, {"Outros Ped."        , "OUTROPV"   , ""            ,10 , 0, ".F."         , , "N", ""})
		aadd(aHeadCrd, {"Cond.Pg"            , "CONDPG"   , ""             , 20, 0, ".F."         , , "C", ""})
		aadd(aHeadCrd, {"Politica"           , "POLI"   , "@BMP"             , 1, 0, ".F."         , , " ", ""})
		aadd(aHeadCrd, {"Impresso"           , "IMPR"   , "@BMP"             , 1, 0, ".F."         , , " ", ""})
		aadd(aHeadCrd, {"Valor Bruto"        , "VALOR"    , "@E 999,999.99", 10, 2, ".F."         , , "N", ""})
		aadd(aHeadCrd, {"Valor Liq."         , "VALORLIQ" , "@E 999,999.99", 10, 2, ".F."         , , "N", ""})
		aadd(aHeadCrd, {"Ult.Compra"         , "DTULT"    , ""             , 8 , 0, ".F."         , , "D", ""})
		aadd(aHeadCrd, {"Tit. Vencidos"      , "TITVENC"  , "@E 999,999.99", 10, 2, ".F."         , , "N", ""})
		aadd(aHeadCrd, {"Tit. a Vencer"      , "TITABERT" , "@E 999,999.99", 10, 2, ".F."         , , "N", ""})
	/*aadd(aHeadCrd, {"Tempo Cadastro"     , "TEMPCAD"  , ""             , 6 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"PerFil Cr้dito"     , "PERFILCRD", ""             , 6 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Score Cr้dito"      , "SCORE"    , ""             , 6 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Dt. Score"          , "DTSCORE"  , ""             , 8 , 0, ".F."         , , "D", ""})
	aadd(aHeadCrd, {"Ocor. Def. Risco"   , "DEFRISC"  , ""             , 8 , 0, ".F."         , , "C", ""})*/

	aadd(aHeadCrd, {"Score"          , "SCORECRD"   , "", 10, 2, ".T.", , "C", ""})
	aadd(aHeadCrd, {"Risco Cr้dito"  , "RISCOCRD", "", 12, 0, ".T.", , "C", ""})
	aadd(aHeadCrd, {"Limite Sugerido", "LIMSUGER", "", 12, 0, ".T.", , "C", ""})
	aadd(aHeadCrd, {"Dt. Serasa"     , "DTSERASA", "", 8 , 0, ".T.", , "D", ""})
	aadd(aHeadCrd, {"Capital Social" , "CSOCIAL" , "", 12, 0, ".T.", , "C", ""})

	aadd(aHeadCrd, {"Limite Credito"     , "A1LC"     , "@E 999,999.99", 10, 2, ".F."         , , "N", ""})
	aadd(aHeadCrd, {"Sld. Limite Credito", "SLDLC"    , "@E 999,999.99", 10, 2, ".F."         , , "N", ""})
	aadd(aHeadCrd, {"Classifica็ใo"      , "CLASSIF"  , ""             , 10, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Classif. Especial"  , "CLASESP"  , ""             , 15, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Ult. Form. Pgto"    , "ULTFPG"   , ""             , 30, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Maior Compra Cli"   , "MAIORCC"  , "@E 999,999.99", 12, 2, ".F."         , , "N", ""})
	aadd(aHeadCrd, {"Maior Compra Grupo" , "MAIORCG"  , "@E 999,999.99", 12, 2, ".F."         , , "N", ""})
	aadd(aHeadCrd, {"Grupo Cliente"      , "GRPCLI"   , ""             , 30, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Clube de Compra"    , "CLUBECLI" , ""             , 30, 0, ".F."         , , "C", ""})


EndIf

If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) =='20' .or. SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) =='10'//Lib Regras

	aadd(aHeadCrd, {"Sit"               , "OK"       , "@!"           , 2 , 0, "U_VldEnvPv()", , "C", "Z0"})
	aadd(aHeadCrd, {"Status"            , "STATUS"   , "@!"           , 40, 0, "u_VldStat()" , , "C", ""})
	aadd(aHeadCrd, {"Filial"             , "FILIAL"   , ""             , 2 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Pedido"            , "Pedido"   , ""             , 6 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Outros Ped."       , "OUTROPV"   , ""            ,10 , 0, ".F."         , , "N", ""})
	aadd(aHeadCrd, {"Cond.Pg"           , "CONDPG"   , ""             , 20, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Politica"           , "POLI"   , "@BMP"             , 1, 0, ".F."         , , " ", ""})
	aadd(aHeadCrd, {"Impresso"           , "IMPR"   , "@BMP"             , 1, 0, ".F."         , , " ", ""})
	aadd(aHeadCrd, {"Pontos"            , "PONTOS"   , "@E 999.99"    , 6 , 0, ".F."         , , "N", ""})
	aadd(aHeadCrd, {"Regra Desc."       , "REGRA"    , ""             , 20, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Ult.Compra"        , "DTULT"    , ""             , 8 , 0, ".F."         , , "D", ""})
	aadd(aHeadCrd, {"PerFil Cr้dito"    , "PERFILCRD", ""             , 6 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Tempo Cadastro"    , "TEMPCAD"  , ""             , 6 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Desconto Politica" , "DESCPOL"  , "@E 999.9%"    , 20, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Desconto Pedido"   , "DESCPED"  , "@E 999.9%"    , 20, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Desconto Excedido" , "DESCEXT"  , "@E 999.9%"    , 20, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Frete"             , "FRETE"    , ""             , 15, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"UF"                , "UF"       , ""             , 2 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Cidade"            , "CIDADE"   , ""             , 20, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Tabela"            , "TABS"     , ""             , 10, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Feirinha ?"        , "FEIRINHA" , ""             , 3 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"RC"                , "CODRC"    , ""             , 40, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Responsแvel"      , "RESPON" , ""             , 20 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Classif. Especial"  , "CLASESP"  , ""             , 15, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Prazo Cadastrado ?", "PRAZOCAD" , ""             , 30, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Valor Bruto"       , "VALOR"    , "@E 999,999.99", 10, 2, ".F."         , , "N", ""})
	aadd(aHeadCrd, {"Valor Liq."        , "VALORLIQ" , "@E 999,999.99", 10, 2, ".F."         , , "N", ""})
	aadd(aHeadCrd, {"Grupo Cliente"     , "GRPCLI"   , ""             , 30, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Clube de Compra"   , "CLUBECLI" , ""             , 30, 0, ".F."         , , "C", ""})

EndIf

If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) =='30' //Cadastro Fiscal

	aadd(aHeadCrd, {"Sit"               , "OK"       , "@!"           , 2 , 0, "U_VldEnvPv()", , "C", "Z0"})
	aadd(aHeadCrd, {"Status"            , "STATUS"   , "@!"           , 40, 0, "u_VldStat()" , , "C", ""})
	aadd(aHeadCrd, {"Filial"             , "FILIAL"   , ""             , 2 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Pedido"            , "Pedido"   , ""             , 6 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Outros Ped."       , "OUTROPV"   , ""            ,10 , 0, ".F."         , , "N", ""})
	aadd(aHeadCrd, {"Cond.Pg"           , "CONDPG"   , ""             , 20, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Politica"           , "POLI"   , "@BMP"             , 1, 0, ".F."         , , " ", ""})
	aadd(aHeadCrd, {"Impresso"           , "IMPR"   , "@BMP"             , 1, 0, ".F."         , , " ", ""})
	aadd(aHeadCrd, {"Ult.Compra"        , "DTULT"    , ""             , 8 , 0, ".F."         , , "D", ""})
	aadd(aHeadCrd, {"Perfil Cr้dito"    , "PERFILCRD", ""             , 6 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Tempo Cadastro"    , "TEMPCAD"  , ""             , 6 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Atual. Sintegra"   , "DTSINTEG" , ""             , 12, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Sintegra"          , "SINTEGRA" , ""             , 10, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Opt.Simples Nac."  , "SIMPNAC"  , ""             , 03, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Dt.Cons. Simples"  , "DTSIMPN" , ""              , 12, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Atual. Suframa"    , "DTSUFRAM" , ""             , 12, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Suframa"           , "SUFRAMA"  , ""             , 12, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"RC"                , "CODRC"    , ""             , 40, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Responsแvel"      , "RESPON" , ""             , 20 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"GRV"               , "CODGRV"   , ""             , 40, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"TES"               , "TES"      , ""             , 15, 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Score Pedido"      , "SCORE"    , ""             , 15, 0, ".F."         , , "C", ""})

	
EndIf

If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) =='71'
	
	aadd(aHeadCrd, {"Nota"          , "NOTA"    , ""             , 9  , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Serie"         , "SERIE"   , ""             , 3  , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Dt.Faturamento", "DTFATURA", ""             , 9  , 0, ".F.",      , "D", ""})
	aadd(aHeadCrd, {"Filial"             , "FILIAL"   , ""             , 2 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Pedido"        , "Pedido"  , ""             , 6  , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Outros Ped."       , "OUTROPV"   , ""            ,10 , 0, ".F."         , , "N", ""})
	aadd(aHeadCrd, {"Cliente"       , "Cliente" , ""             , 30 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Vip"           , "VIP"     , "@BMP"         , 1  ,  , 0    , ".F.",    , " ", ""})
	aadd(aHeadCrd, {"UF"            , "UF"      , ""             , 2  , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Cidade"        , "CIDADE"  , ""             , 20 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Cond.Pg"       , "CONDPG"  , ""             , 20 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Politica"           , "POLI"   , "@BMP"             , 1, 0, ".F."         , , " ", ""})
	aadd(aHeadCrd, {"Impresso"           , "IMPR"   , "@BMP"             , 1, 0, ".F."         , , " ", ""})
	aadd(aHeadCrd, {"Tabela"        , "TAB"     , ""             , 3  , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Frete"         , "FRETE"   , ""             , 15 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"RC"            , "CODRC"   , ""             , 40 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Responsแvel"      , "RESPON" , ""             , 20 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Dt.Entrada"    , "DTENTR"  , ""             , 8  , 0, ".F.",      , "D", ""})
	aadd(aHeadCrd, {"Valor Bruto"   , "VALOR"   , "@E 999,999.99", 10 , 2, ".F.",      , "N", ""})
	aadd(aHeadCrd, {"Valor Liq."    , "VALORLIQ" , "@E 999,999.99", 10, 2, ".F."      , , "N", ""})
	aadd(aHeadCrd, {"Obs.Pedido"    , "OBSPED"  , ""             , 150, 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Obs.Expedi็ใo" , "OBSEXP"  , ""             , 150, 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Obs.Regra"     , "OBSREG"  , ""             , 150, 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Pedido Guarani", "PEDAFV"  , ""             , 20 , 0, ".F.",      , "C", ""})
Else

	If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) == '60' //Logistica
		aadd(aHeadCrd, {"Obs Frete"    , "XOBSFRT"     , "@BMP"         , 1  ,  , 0    , ".F.",    , " ", ""})
	EndIf
	aadd(aHeadCrd, {"Sit"              , "OK"     , "@!"           , 2  , 0, "U_VldEnvPv()",     , "C", "Z0"})
	aadd(aHeadCrd, {"Status"           , "STATUS" , "@!"           , 40 , 0, "u_VldStat()",      , "C", ""})
	
	aadd(aHeadCrd, {"SubStatus"       , "ZB8_SUBSIT", ""          , 6  , 0, ".T.",    , "C", "Z2"})
	aadd(aHeadCrd, {"Filial"             , "FILIAL"   , ""             , 2 , 0, ".F."         , , "C", ""})
	aadd(aHeadCrd, {"Pedido"           , "Pedido" , "@!"             , 6  , 0, ".T.",      , "C", ""})
	aadd(aHeadCrd, {"Outros Ped."       , "OUTROPV"   , ""            ,10 , 0, ".F."         , , "N", ""})
	aadd(aHeadCrd, {"Pontos"           , "PONTOS" , "@E 999.99"    , 6  , 0, ".F.",      , "N", ""})

	If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) == '00' //Todos Status
		aadd(aHeadCrd, {"Status Atual"     , "STATATU", "@!"           , 50 , 0, ".F.",      , "C", ""})
	EndIf
	aadd(aHeadCrd, {"Status Portal"    , "STATPOR", ""             , 40 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {""           , "XSITCLI"     , "@BMP"         , 1  ,  , 0    , ".F.",    , " ", ""})
	aadd(aHeadCrd, {"Cliente"          , "Cliente", ""             , 30 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Vip"              , "VIP"    , "@BMP"         , 1  ,  , 0    , ".F.",    , " " , ""})
	aadd(aHeadCrd, {"UF"               , "UF"     , ""             , 2  , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Cidade"           , "CIDADE" , ""             , 20 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Cond.Pg"          , "CONDPG" , ""             , 20 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Politica"           , "POLI"   , "@BMP"             , 1, 0, ".F."         , , " ", ""})
	aadd(aHeadCrd, {"Impresso"           , "IMPR"   , "@BMP"             , 1, 0, ".F."         , , " ", ""})
	aadd(aHeadCrd, {"Tabela"           , "TAB"    , ""             , 3  , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Frete"            , "FRETE"  , ""             , 15 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"RC"               , "CODRC"  , ""             , 40 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Responsแvel"      , "RESPON" , ""             , 20 , 0, ".F.",      , "C", ""})
	
	aadd(aHeadCrd, {"Dt.Entrada"       , "DTENTR" , ""             , 8  , 0, ".F.",      , "D", ""})
	aadd(aHeadCrd, {"Dias"             , "DIASEMP" , ""             , 8  , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Dt.Status"        , "DTSTAT"  , ""             , 8  , 0, ".F.",      , "D", ""})
	aadd(aHeadCrd, {"Dias Status"      , "DIASSTA" , ""             , 8  , 0, ".F.",      , "C", ""})

	aadd(aHeadCrd, {"Valor Bruto"   , "VALOR"  , "@E 999,999.99", 10 , 2, ".F.",      , "N", ""})
	aadd(aHeadCrd, {"Valor Liq."    , "VALORLIQ" , "@E 999,999.99", 10, 2, ".F."      , , "N", ""})
	aadd(aHeadCrd, {"Obs.Pedido"       , "OBSPED" , ""             , 150, 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Obs.Expedi็ใo"    , "OBSEXP" , ""             , 150, 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Obs.Regra"        , "OBSREG" , ""             , 150, 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Pedido Guarani"   , "PEDAFV" , ""             , 20 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Desconto"         , "DESC"   , "@E 999.9%"    , 20 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Obs.Status"       , "OBSSTA" , ""             , 150, 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Situacao Politica", "SITPOL" , ""             , 50 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Situacao Credito" , "SITCRE" , ""             , 50 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Situacao Cliente" , "SITCLI" , ""             , 50 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Politica"         , "POLITC" , ""             , 20 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Desconto Politica", "DESCPOL", "@E 999.9%"    , 20 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Desconto Pedido"  , "DESCPED", "@E 999.9%"    , 20 , 0, ".F.",      , "C", ""})

	aadd(aHeadCrd, {"Desconto Excedido", "DESCEXT", "@E 999.9%"    , 20 , 0, ".F.",      , "C", ""})

	aadd(aHeadCrd, {"Origem"           , "ORIGEM" , ""             , 30 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Status Origem"    , "STATOR" , ""             , 40 , 0, ".F.",      , "C", ""})
	aadd(aHeadCrd, {"Status Portal"    , "STATPOR", ""             , 40 , 0, ".F.",      , "C", ""})
EndIf

_nPosImpr    := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "IMPR" })
_nPosPoli    := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "POLI" })
_nPosOutro   := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "OUTROPV" })
_nPosFilPed  := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "FILIAL" })
_nPosObsFrt  := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "XOBSFRT" })
_nPosSitCli  := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "SITCLI" })
_nPosXSitCli := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "XSITCLI" })
_nPosSitPol	 := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "SITPOL" })
_nPosSitCre	 := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "SITCRE" })
_nPosPolitc	 := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "PILITC" })
_nPosDPol    := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "DESCPOL" })
_nPosDExt    := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "DESCEXT" })
_nPosDPed    := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "DESCPED" })
_nPosOK 	 := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "OK" })
_nPosObs     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "STATUS" })  
_nPosPed     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "PEDIDO" })
_nPosCli     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "CLIENTE" })
_nPosVip     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "VIP" })
_nPosUf      := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "UF" })
_nPosCid     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "CIDADE" })
_nPosCond    := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "CONDPG" })
_nPosTab     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "TAB" })
_nPosFrete   := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "FRETE" })
_nPosRc      := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "CODRC" })
_nPosResp    := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "RESPON" })
_nPosDte     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "DTENTR" })
_nPosVlr     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "VALOR" })
_nPosVLiq    := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "VALORLIQ" })
_nPosObsP    := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "OBSPED" }) 
_nPosObsE    := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "OBSEXP" }) 
_nPosObsR    := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "OBSREG" }) 
_nPosObsS    := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "OBSSTA" }) 
_nPosAFV     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "PEDAFV" }) 
_nPosOri     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "ORIGEM" }) 
_nPosStO     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "STATOR" }) 
_nPosDsc     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "DESC" })
_nPosPrz     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "PRAZO" })
_nPosOrg     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "ORIGEM" })
_nPosSOR     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "STATUSORIG" })
_nPosRsc     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "RISCO" })
_nPosFpg     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "FORMAPG" })
_nPosBlq     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "BLOQUEIO" })
_nPosDtFat   := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "DTFATURA" })
_nPosNf      := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "NOTA" })
_nPosSr      := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "SERIE" })
_nPosPto     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "PONTOS" })
_nPosAtu     := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "STATATU" })
_nPosPort    := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "STATPOR" })
_nPosSubSt   := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "ZB8_SUBSIT" })

_nPosDEmp   := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "DIASEMP" })
_nPosDTStat := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "DTSTAT" })
_nPosDSta   := aScan(aHeadCrd	,{|y| Upper(Alltrim( y[2] )) == "DIASSTA" })


//Status Credito (40) ------------------------------

_nPosUltCom   := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "DTULT" })
_nPosTitVenc  := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "TITVENC" })
_nPosTitAber  := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "TITABERT" })
_nPosTmpCad   := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "TEMPCAD" })
_nPosPerfil   := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "PERFILCRD" })
_nPosScrd     := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "SCORECRD" })
_nPosDtScore  := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "DTSCORE" })
_nPosDefRisco := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "DEFRISCO" })
_nPosA1LC     := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "A1LC" })
_nPosSldLC    := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "SLDLC" })
_nPosClassif  := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "CLASSIF" })
_nPosClasESP  := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "CLASESP" })
_nPosUltFpg   := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "ULTFPG" })
_nPosMCC      := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "MAIORCC" })
_nPosMCG      := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "MAIORCG" })
_nPosGrpCli   := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "GRPCLI" })
_nPosClube    := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "CLUBECLI" })
_nPosUltCom   := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "DTULT" })

_nPosRisco    := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "RISCOCRD" })
_nPosLimSug   := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "LIMSUGER" })
_nPOsDtSera   := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "DTSERASA" })
_nPosCsoci    := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "CSOCIAL" })

//----------------------------------------------

//-------------------Status regras (20)---------------------------------------------
_nPosPrazo := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "PRAZOCAD" })
_nPostabs  := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "TABS" })
_nPosFeira  := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "FEIRINHA" })

//----------------------------------------------------------------------------------

//-------------------- Status Fiscal (30)----------------------------------------
	
_nPosDtSint  := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "DTSINTEG" })
_nPosSinteg  := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "SINTEGRA" })
_nPosOptSim  := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "SIMPNAC" })
_nPosDtSimp  := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "DTSIMPN" })
_nPosSufram  := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "SUFRAMA" })
_nPosDtSufr  := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "DTSUFRAM" })
_nPosGrv     := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "CODGRV" })
_nPosTes     := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "TES" })
_nPosScore   := aScan(aHeadCrd ,{|y| Upper(Alltrim( y[2] )) == "SCORE" })

//-------------------------------------------------------------------------------


_cQuery := "SELECT "
_cQuery += "C5_FILIAL FILIAL, C5_NUM PEDIDO, C5_CLIENTE+'/'+C5_LOJACLI+'-'+C5_ZZNOMFC CLIENTE, C5_XEST UF , C5_XCIDADE CIDADE, C5_CONDPAG+'-'+E4_DESCRI CONDPG, C5_TABELA TABELA, RTRIM(C5_VEND1)+'-'+A3_NREDUZ VEND, "
_cQuery += "A3_XRESPON RESPON, C5_XIMPRES IMPRES,"
_cQuery += "CASE "
_cQuery += "	WHEN C5_FRETEMB = '1' THEN 'CIF-RED' "
_cQuery += "	WHEN C5_FRETEMB = '2' THEN 'CIF-CLIENTE' "
_cQuery += "	WHEN C5_FRETEMB = '3' THEN 'FOB-RED' "
_cQuery += "	WHEN C5_FRETEMB = '4' THEN 'FOB-RETIRA' "
_cQuery += "END FRETE, "
_cQuery += "C5_ZZOBPED OBPED, C5_ZZOBEXP OBEXP,C5_ZZDTENT DTENT,C5_ZZOBSRG OBSRG,C5_ZMENSTA MENSTA,C5_ZZOBCAD OBCAD, C5_ZTOTPED+C5_XVALIPI+C5_XVALST VALOR,C5_ZTOTPED VALORLIQ, C5_XSTSOBS PORTAL, "

_cQuery += "CASE WHEN C5_NOTA !='      ' THEN "
_cQuery += "	DATEDIFF(day, CAST(C5_ZZDTENT AS date) ,CAST( C5_ZDATFAT AS date) ) "
_cQuery += "ELSE "
_cQuery += "	DATEDIFF(day, C5_ZZDTENT , GETDATE()) "
_cQuery += "END DIASEMP, "
_cQuery += "(SELECT MAX(ZB8_DATA) FROM ZB8010 WHERE ZB8_FILIAL = C5_FILIAL AND ZB8_NUM = C5_NUM AND ZB8_DEST = C5_ZSTATUS AND D_E_L_E_T_ = ' ' )DTSTAT, "
_cQuery += "ISNULL(CAST(CAST(A1_ZOBSFRT AS VARBINARY(8000)) AS VARCHAR(8000)),'') AS OBSFRT, "
_cQuery += "DATEDIFF(day,(SELECT MAX(ZB8_DATA) FROM ZB8010 WHERE ZB8_FILIAL = C5_FILIAL AND ZB8_NUM = C5_NUM AND ZB8_DEST = C5_ZSTATUS AND D_E_L_E_T_ = ' ' ), getdate()) DIASSTA, "

//Novos Campos Credito --- Agosto/2022
_cQuery += " C5_XSCORE, C5_XRISCOC, C5_XLIMSUG, C5_XDTSERA, C5_XCPSOCI,C5_XPDESC, "

_cQuery += "A1_DTCAD, A1_CLASVEN, A1_LC, A1_COD+A1_LOJA KEYSA1, A1_GRPVEN GRPVEN, "
_cQuery += "ISNULL((SELECT A1_ZZCLCOM+'-'+ZZE_NOME FROM ZZE010 ZZE WHERE ZZE_FILIAL = '  ' AND ZZE_COD = A1_ZZCLCOM ),' ') CLUBE, "
_cQuery += "ISNULL((SELECT A1_GRPVEN +'-'+ACY_DESCRI FROM ACY010 ACY WHERE ACY_FILIAL = '  ' AND ACY_GRPVEN = A1_GRPVEN ),' ') GRUPO, "
_cQuery += "CASE "
_cQuery += "	WHEN A1_XTIPCLI ='1' THEN 'PRIME' "
_cQuery += "	WHEN A1_XTIPCLI ='2' THEN 'SHINE' "
_cQuery += "	WHEN A1_XTIPCLI ='3' THEN 'PURE' "
_cQuery += "	WHEN A1_XTIPCLI IN ('4','') THEN 'STANDARD' "
_cQuery += "END CLASESP,"

_cQuery += "ISNULL(C5_ZSTATUS+'-'+(SELECT X5_DESCRI FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND X5_TABELA = 'Z0' AND D_E_L_E_T_ = ' ' AND X5_CHAVE = C5_ZSTATUS),' ') STATUS, C5_XVENCTO, "
_cQuery += "C5_XPEDEMP PEDEMP, C5_NOTA NOTA, C5_SERIE SERIE, C5_ZDATFAT DATAFAT, C5_XRESULT PONTOS, C5_XSITPOL, C5_XSITCRE, C5_XSITCLI, C5_XPOLITC, C5_XDSCEXT, C5_XDESCPO, C5_XDESC, A1_XSITCLI, A1_LC, A1_ULTCOM, "
_cQuery += "(SELECT A3.A3_NOME FROM SA3010 A3 WHERE A3.A3_FILIAL = '  ' AND A3.A3_COD = SA3.A3_GEREN AND A3.D_E_L_E_T_ = ' ' ) GRV, "
_cQuery += "A1_UDTSIMP, A1_SIMPNAC, A1_ZZDTCON, A1_SUFRAMA, A1_ZZDTSUF "
_cQuery += "FROM SC5010 SC5, SA3010 SA3, SE4010 SE4, SA1010 SA1 "
_cQuery += "WHERE C5_FILIAL in( '01','02') AND A3_FILIAL = '  ' AND A3_COD = C5_VEND1 "
_cQuery += "AND E4_FILIAL = '"+xFilial('SE4')+"' AND SC5.C5_CONDPAG = SE4.E4_CODIGO AND  A1_FILIAL ='  ' AND A1_COD = C5_CLIENT AND A1_LOJA = C5_LOJACLI "

If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) !='90'
	_cQuery += " AND C5_ZSTATUS NOT IN('90') "
EndIf

If oCbUnidade:nAt == 2
	_cQuery += "AND SC5.C5_FILIAL =   '01' "
Elseif oCbUnidade:nAt == 3
	_cQuery += "AND SC5.C5_FILIAL  =   '02' "
Else
	_cQuery += "AND SC5.C5_FILIAL  in('01','02') "
EndIf

If oCbFrete:nAT > 1
	_cQuery += " AND C5_FRETEMB = '"+SubStr(oCbFrete:AITEMS[oCbFrete:Nat],1,1)+"' " 
EndIf

If oCbImpr:nAT > 1
	_cQuery += " AND C5_XIMPRES = '"+If( oCbImpr:nAt ==2 ,"S", " " ) + "' " 
EndIf

_cQuery += " AND SUBSTRING(SC5.C5_XPEDEMP,1,1) NOT IN('.','*')  "
If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) !='99'
	_cQuery += "AND SC5.D_E_L_E_T_ = ' ' "
EndI
_cQuery += "AND SA3.D_E_L_E_T_ = ' ' AND SE4.D_E_L_E_T_ = ' '  AND SA1.D_E_L_E_T_ = ' ' "

If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) =='70'
	_cQuery += "AND C5_NOTA NOT IN('XXXXXXXXX','         ')  "
Else
	_cQuery += "AND SC5.C5_NOTA =  '      ' "
EndIf

If !( SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) $ '00/71' ) //.And. oCbUnidade:nAt == 1
	_cQuery += " AND C5_ZSTATUS ='"+ SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2)+"' "
EndIf

If !Empty(cGetVend)
	_cQuery += " AND SC5.C5_VEND1 = '" + cGetVend + "'"
EndIf                       

If !Empty(cGetCli)
	_cQuery += " AND SC5.C5_CLIENTE = '" + cGetCli + "'"
EndIf

If !Empty(cGetOrc)
	_cQuery += " AND SC5.C5_NUM = '" + cGetOrc + "'"
EndIf

If !Empty(cGetGrp)
	_cQuery += "AND A1_GRPVEN = '"+cGetGrp+"' "
EndIf


If !Empty(cGetOper)
	_cQuery += "AND A3_XGRPCOM ='"+cGetOper+"' "
EndIf

If oCbCart:nAT > 1
	_cQuery += " AND A3_XRESPON = '"+RetCodUsr()+"' " 
EndIf

If __cUserId == "000427"
    _cQuery += " AND C5_VEND2 = '980   ' " 
EndIf

_cQuery += cFiltro
//_cQuery += " ORDER BY "+ If(SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) =='71',"C5_ZDATFAT ","C5_ZZDTENT ")
_cQuery += " ORDER BY C5_NUM "		// Delatorre 07/02/2022
//_cQuery += " ORDER BY C5_XPEDEMP,C5_FILIAL "		// Delatorre 07/02/2022
dbUseArea(.T.,"TOPCONN",TcGenQry(,,_cQuery),(_cAlias),.T.,.T.)

ProcRegua(10)

_cOrcto := Space(6)
nvalor := 0
n 	:= 0

WHILE !(_cAlias)->(EOF())

	IncProc('Verificando pedido ' + (_cAlias)->PEDIDO+' '+AllTrim((_cAlias)->CLIENTE) )
	
	_Status := "." + Space(98) + "."
	_cOrig  := "."
	_cSubStat := Space(6)

	dbSelectArea("ZB8")
	dbSetOrder(1)
	IF dbSeek((_cAlias)->FILIAL+(_cAlias)->PEDIDO)
		WHILE !ZB8->(EOF()) .AND. (_cAlias)->FILIAL+(_cAlias)->(PEDIDO) == ZB8->ZB8_FILIAL+ZB8->ZB8_NUM
			If ZB8->ZB8_TPREG != "P"
				_Status := If(Empty(ZB8_MSG),"." + Space(199) + ".",ZB8_MSG)
				_cOrig  := _Status
				_cSubStat := ZB8->ZB8_SUBSIT
			EndIf
			ZB8->(dbSkip())

		EndDo
	EndIf

	//_cSubStat :=  If(Empty(_cSubStat),".     ",_cSubStat)

	AADD(aCols,Array(Len(aHeadCrd) + 1))

	nLin := Len(aCols)
	n    := Len(aCols)
		 
	aCols[nLin,Len(aHeadCrd)+1]	:= .F.

	aInfoFin := fConsFin((_cAlias)->KEYSA1, (_cAlias)->GRPVEN)

	IF _nPosPoli > 0
		aPolitica := U_MbPol25( (_cAlias)->FILIAL, (_cAlias)->PEDIDO )
    EndIF 
	aCols[nLin][_nPosFilPed] := (_cAlias)->FILIAL
	aCols[nLin][_nPosPed]   := (_cAlias)->PEDIDO
	aCols[nLin][_nPosCli]   := (_calias)->CLIENTE
	aCols[nLin][_nPosUf]    := (_cAlias)->UF
	aCols[nLin][_nPosCid]   := (_cAlias)->CIDADE
	aCols[nLin][_nPosCond]  := (_cAlias)->CONDPG
	aCols[nLin][_nPosImpr] := If((_cAlias)->IMPRES=="S",oPrintS,oPrintN)
	IF _nPosPoli > 0 
		aCols[nLin][_nPosPoli] := If(aPolitica[1],oPrintS,oPrintN)
	EndIF
	aCols[nLin][_nPosFrete] := (_cAlias)->FRETE
	aCols[nLin][_nPosTab]   := (_cAlias)->TABELA
	aCols[nLin][_nPosRc]    := SubStr((_cAlias)->VEND,1,40)
	aCols[Nlin][_nPosVlr]   := (_cAlias)->VALOR
	aCols[nLin][_nPosObsP]  := (_cAlias)->OBPED
	aCols[nLin][_nPosAFV]   := (_cAlias)->PEDEMP
	aCols[nLin][_nPosDte]   := Stod((_cAlias)->DTENT)
	acols[nLin][_nPosSubSt] := _cSubStat
	acols[nLin][_nPosVLiq] := (_cAlias)->VALORLIQ

	//Tratamento para visualizar outro pedido (nacional X Importado)
	//cOutro := U_MbLinkPv((_cAlias)->FILIAL+(_cAlias)->PEDIDO)//U_fOutroPv( (_cAlias)->FILIAL, (_cAlias)->PEDEMP )
	cStatus := ''
	/*dbSelectArea('SC5')
	dbSetOrder(1)
	If dbSeek( If( (_cAlias)->FILIAL == '01','02','01')+cOutro) .And. !Empty(cOutro)
		cStatus := SC5->C5_ZSTATUS
	EndIf*/

	If _nPosOutro > 0
		aGrpPed := xfBuscaPv((_cAlias)->FILIAL+(_cAlias)->PEDIDO)
		nOutro := Len(aGrpPed)
		aCols[nLin][_nPosOutro] := nOutro//+' '+cStatus
	EndIf

	If _nPosResp > 0
		aCols[nLin][_nPosResp] := UsrFullName((_cAlias)->RESPON)
	EndIf

	If _nPosObsFrt > 0 
		If !Empty((_cAlias)->OBSFRT)
			aCols[nLin][_nPosObsFrt] := oAlerta
		EndIf
	EndIf

	If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) == '71'
		aCols[nLin][_nposNf]   := (_cAlias)->NOTA
		aCols[nLin][_nPosSr]   := (_cAlias)->SERIE
		aCols[nLin][_nPosDtFat] := Stod((_cAlias)->DATAFAT)
	Else
		aCols[nLin,_nPosOK]     := "  "
		aCols[nLin,_nPosObs]    := _Status
		aCols[nLin,_nPosStO]    := _Status
		aCols[nLin][_nPosObsS]  := (_cAlias)->MENSTA

		aCols[nLin][_nPosDExt]:= (_cAlias)->C5_XDSCEXT
		aCols[nLin][_nPosDPol] := (_cAlias)->C5_XDESCPO
		aCols[nlin][_nPosSitCli] := (_cAlias)->C5_XSITCLI
		aCols[nLin][_nPosSitCre] := (_cAlias)->C5_XSITCRE
 		aCols[nLin][_nPosSitPol] := (_cAlias)->C5_XSITPOL
		aCols[nLin][_nPosDPed] := (_cAlias)->C5_XPDESC 
	EndIf
	//If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) == '32'
	aCols[nLin][_nPosPto] := (_cAlias)->PONTOS
	//EndIf

	If _nPosAtu > 0
		aCols[nLin][_nPosAtu] := (_cAlias)->STATUS
	EndIf

	If _nPosPort > 0
		aCols[nLin][_nPosPort] := (_cAlias)->PORTAL
	EndIf

	If _nPosXSitCli > 0

		Do Case	
			Case AllTrim((_cAlias)->A1_XSITCLI) == "LEAD"
				aCols[nLin][_nPosXSitCli] := oLead
			Case AllTrim((_cAlias)->A1_XSITCLI) == "SEMI-INATIVO"
				aCols[nLin][_nPosXSitCli] := oSemi
			Case AllTrim((_cAlias)->A1_XSITCLI) == "BLOQUEADO"
				aCols[nLin][_nPosXSitCli] := oBloq
			Case AllTrim((_cAlias)->A1_XSITCLI) == "ATIVO"
				aCols[nLin][_nPosXSitCli] := oAtivo
			Case AllTrim((_cAlias)->A1_XSITCLI) == "INATIVO"
				aCols[nLin][_nPosXSitCli] := oInAtivo
		EndCase
	EndIf
	
	If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) == '40'
		aCols[nLin][_nPosA1LC] := (_cAlias)->A1_LC
		aCols[nLin][_nPosGrpCli] := (_cAlias)->GRUPO
		aCols[nLin][_nPosClube] := (_cAlias)->CLUBE
		aCols[nLin][_nPosClasESP] := (_cAlias)->CLASESP
		aCols[nLin][_nPosTitAber] := aInfoFin[1]
		aCols[nLin][_nPosTitVenc] := aInfoFin[2]
		aCols[nLin][_nPosUltCom] := stod((_calias)->A1_ULTCOM)

		aCols[nLin][_nPosSldLC] := aCols[nlin][_nPosA1LC] -  aCols[nLin][_nPosTitAber] - aCols[nLin][_nPosTitVenc] - aCols[nLin][_nPosVlr]

		aCols[nLin][_nPosScrd]  := (_cAlias)->C5_XSCORE
		aCols[nLin][_nPosRisco]  := (_cAlias)->C5_XRISCOC
		aCols[nLin][_nPosLimSug] := (_cAlias)->C5_XLIMSUG
		aCols[nLin][_nPOsDtSera] := stod((_cAlias)->C5_XDTSERA)
		aCols[nLin][_nPosCsoci]  := (_cAlias)->C5_XCPSOCI

	EndIf	

	If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) == '20' .Or. SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) == '10'
		lPrazo := BuscaCond(AllTrim((_calias)->C5_XVENCTO))
		aCols[nLin,_nPosPrazo] := If(lPrazo,'Sim','Nใo :'+AllTrim((_cAlias)->C5_XVENCTO) )
		aCols[nLin][_nPosUltCom] := stod((_calias)->A1_ULTCOM)
		aCols[nLin][_nPosGrpCli] := (_cAlias)->GRUPO
		aCols[nLin][_nPosClube] := (_cAlias)->CLUBE
		aCols[nLin][_nPosClasESP] := (_cAlias)->CLASESP
		aCols[nLin][_nPosDPol] := Transform((_cAlias)->C5_XDESCPO,'@E 999.99%')//(_cAlias)->C5_XDESCPO
		aCols[nLin][_nPosDExt]:= (_cAlias)->C5_XDSCEXT
		aCols[nLin][_nPosDPed] := (_cAlias)->C5_XDESC 
		aCols[nLin][_nPostabs] := VerTabs((_cAlias)->PEDIDO)
		aCols[nLin][_nPosFeira] := VerFeiras((_cAlias)->PEDIDO)
	EndIf

	If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) == '30'
		aCols[nLin][_nPosUltCom] := stod((_calias)->A1_ULTCOM)
		aCols[nLin][_nPosDtSint] := stod((_calias)->A1_ZZDTCON)
		aCols[nLin][_nPosDtSimp] := stod((_calias)->A1_UDTSIMP)
		aCols[nLin][_nPosOptSim] := If((_calias)->A1_SIMPNAC== '1' , 'Sim' , 'Nใo' )
		aCols[nLin][_nPosSufram] := (_calias)->A1_SUFRAMA
		aCols[nLin][_nPosDtSufr] := stod((_calias)->A1_ZZDTSUF)
		aCols[nLin][_nPosTes]    := RetTes( (_cAlias)->PEDIDO )
		aCols[nLin][_nPosGrv]    := (_calias)->GRV
	EndIf

	aCols[nLin][_nPosDEmp] := (_cAlias)->DIASEMP
	aCols[nLin][_nPosDTStat] := stod((_cAlias)->DTSTAT)
	aCols[nLin][_nPosDSta] := (_cAlias)->DIASSTA

	nTotal	+= (_cAlias)->VALOR

	dbSelectArea(_cAlias)

    (_cAlias)->(dbSkip())

EndDo
(_cAlias)->(dbCloseArea())
                                                                              
Return()              

User Function MbPv01Stat()

	If !(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosObs] == oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOrg] .Or. empty(Replace(oMsNewCrd:aCols[oMsNewCrd:NAT][2],'.','')))
		If MsgYesNo('Atualiza Status do pedido '+ oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed] )
			FWMsgRun(, {|| fGrHist() }, "Processando", "Atualizando Hist๓rico..." )
		EndIf
	EndIf

Return()

User Function 200VldSt()

Local lRet := .T.

Local lAlt := .T.//oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFil]+oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosObs] != oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFil]+oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosSor]

If lAlt
	FWMsgRun(, {|| oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosSta] := Space(6) }, "Processando", "Atualizando Informa็๕es..." ) 
	oMsNewCrd:Refresh()
EndIf

Return(lRet)

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณ _VerLc   บAutor  ณ                    บ Data ณ  07/22/14   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ                                                            บฑฑ
ฑฑบ          ณ                                                            บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AP                                                         บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/

Static Function _VerLc(_cFilp,_cNumP)

	Local _nLc		:= 0
	Local _nCust 	:= 0
	Local _nCusto 	:= 0
	Local _nVend 	:= 0
	Local _nDescf	:= 0
	Local _aArea 	:= GetArea()

	dbSelectArea('SL1')
	dbSetOrder(1)
	dbSeek(_cFilP+_cNumP)

	dbSelectArea('SL2')
	dbSetOrder(1)
	dbSeek(_cFilP + _cNumP)
	While !SL2->(Eof()) .And. SL2->L2_FILIAL + SL2->L2_NUM == _cFilP + _cNumP



		If SL1->L1_UDTORIG < CTOD("18/05/20")

			_nCusto:=U_IsCstAnt(SL2->L2_PRODUTO,SL2->L2_FILIAL) * SL2->L2_QUANT
			If _nCusto==0
				_nCusto		:=  U_RetCusto(SL2->L2_PRODUTO,SL2->L2_FILIAL) * SL2->L2_QUANT
			EndIf
		Else
			_nCusto := U_RetCusto(SL2->L2_PRODUTO,SL2->L2_FILIAL) * SL2->L2_QUANT
		EndIf


		//_nCusto := U_RetCusto(SL2->L2_PRODUTO,SL2->L2_FILIAL) * SL2->L2_QUANT

		If Retfield('SB1',1,xFilial('SB1') + SL2->L2_PRODUTO,'B1_GRUPO') == "014 " .And. Retfield('SB1',1,xFilial('SB1') + SL2->L2_PRODUTO,'B1_PROC') == "018103" .And. Val(_cFilP) <= 10

			If SL1->L1_UDTORIG < CTOD("18/05/20")
				_nCusto:=U_IsCtAntZ(SL2->L2_PRODUTO)* SL2->L2_QUANT
				If _nCusto==0
					_nCusto := CustZ(SL2->L2_PRODUTO)*SL2->L2_QUANT
				EndIf
				//nCusto:= TrCustoZ(SL1->L1_NUM,TRO->L2_PRODUTO,SL1->L1_FILIAL,cFilCust,SL1->L1_NUMORIG)
			Else
				_nCusto := CustZ(SL2->L2_PRODUTO)*SL2->L2_QUANT
			EndIf

			//_nCusto := CustZ(SL2->L2_PRODUTO)

		EndIf

		_nCust := _nCust + _nCusto
		_nVend += SL2->L2_VLRITEM

		SL2->(DbSkip())

	EndDo

	_nLc := ((((_nVend-_nDescf) / _nCust)-1) * 100)

Return({_nCust,_nVend,_nDescf,_nLc})

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณFAPROVA   บAutor  ณMicrosiga           บ Data ณ  09/18/14   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ                                                            บฑฑ
ฑฑบ          ณ                                                            บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AP                                                        บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/

Static Function PosCln()

	Local nPosOri := oMsNewCrd:NAT
	Local aArea := GetArea()
	Local aParam := {}

	Private aRotina :=	{{'Pesquisa', "AxPesqui" , 0 , 1},; //"Pesquisar"
	{'Consulta', "FC010CON" , 0 , 2},;  //"Consultar"
	{'Visualiza', "AxVisual" , 0 , 2},;  //"Visualizar"
	{'Imprime', "FC010IMP" , 0 , 2}}   //"Impressao"

	Private nOpc := 2

	Private cFilCorr := cFilAnt
	dbSelectArea('SA1')
	dbSetOrder(1)
	If dbSeek(xFilial('SA1') + SubStr(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCli],1,6) + SubStr(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCli],8,2))
		Pergunte("FIC010",.T.)
		aadd(aParam,MV_PAR01)
		aadd(aParam,MV_PAR02)
		aadd(aParam,MV_PAR03)
		aadd(aParam,MV_PAR04)
		aadd(aParam,MV_PAR05)
		aadd(aParam,MV_PAR06)
		aadd(aParam,MV_PAR07)
		aadd(aParam,MV_PAR08)
		aadd(aParam,MV_PAR09)
		aadd(aParam,MV_PAR10)
		aadd(aParam,MV_PAR11)
		aadd(aParam,MV_PAR12)
		aadd(aParam,MV_PAR13)
		aadd(aParam,MV_PAR14)
		aadd(aParam,MV_PAR15)
		aadd(aParam,MV_PAR16)
		aadd(aParam,MV_PAR17)
		Fc010Con('SA1',SA1->(Recno()),2)
		//Fc010Cli(aParam)
	EndIf

	RestArea(aArea)

	oMsNewCrd:Goto(nPosOri)
	oMsNewCrd:OBROWSE:SetFocus()

Return()

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณFAPROVA   บAutor  ณMicrosiga           บ Data ณ  09/18/14   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ                                                            บฑฑ
ฑฑบ          ณ                                                            บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AP                                                        บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/

Static Function AtuCred(_cClient,_cLoja)

	Local aArea   := GetArea()
	Local lAlt    := .F.
	Local _nNewCr := 0
	Local _nLmt   := 0

	_nLmt	:= 0
	_nNewCr	:= 0
	lAlt 	:= .F.

	dbSelectArea('SA1')
	dbSetOrder(1)
	dbSeek(xFilial('SA1') + _cClient + _cLoja)
	_nPedCli  := _fPedCli()
	_nSalCred := U_RetSalCred(SA1->A1_COD,SA1->A1_LOJA)[2]
	_nLmt :=  SA1->A1_LC - ( _nSalCred + _nPedCli )

	If _nLmt < 0
		_nLmt 	:= _nLmt * -1
		_nNewCr := SA1->A1_LC + _nLmt
		lAlt 	:= .T.
	EndIf

	If lAlt .And. _nNewCr > 0
		f200UpdC(_nNewCr)
	EndIf

	RestArea(aArea)

Return()


User Function 200VFlag()

	Local lRet :=.T.

	If SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2) =='71'
		Return(lRet)
	EndIf

	If Upper(Alltrim(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosObs])) != Upper(AllTrim(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosStO])) .And. !empty(Replace(oMsNewCrd:aCols[oMsNewCrd:NAT][2],'.',''))
		If MsgYesNo('Atualiza Status do pedido '+oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed]+' ?')
			fGrHist()
		EndIf
	EndIf
Return(lRet)

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณ Custz     บAutor  ณ Microsiga         บ Data ณ  08/16/12   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ                                                            บฑฑ
ฑฑบ          ณ                                                            บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AP                                                         บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/

Static Function Custz(_cProd)

	Local _nCusto	:= 0
	Local aArea 	:= GetArea()
	Local _cQuery 	:= "SELECT B1_UPRC * 1.1 CUSTO FROM SB1020 WHERE B1_FILIAL = '  ' AND B1_COD = '" + _cProd + "' AND D_E_L_E_T_ =' ' "

	dbUseArea(.T.,"TOPCONN",TcGenQry(,,_cQuery),"CBZ",.T.,.T.)

	_nCusto := CBZ->CUSTO

	CBZ->(dbCloseArea())

	RestArea(aArea)

Return(_nCusto)

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณFAPROVA   บAutor  ณMicrosiga           บ Data ณ  09/18/14   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ                                                            บฑฑ
ฑฑบ          ณ                                                            บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AP                                                        บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/

Static Function prtPed()

	Local aArea := GetArea()
	Local nPosOri := oMsNewCrd:NAT
	Local cFilOri := cFilAnt

	If aCols[oMsNewCrd:NAT][_nPosFilPed] != cFilAnt
		cFilAnt := aCols[oMsNewCrd:NAT][_nPosFilPed]
	EndIf

	dbSelectArea('SC5')
	dbSetOrder(1)
	If dbSeeK(aCols[oMsNewCrd:NAT][_nPosFilPed]+aCols[oMsNewCrd:NAT][_nPosPed])
		U_MBRFAT01('COCKPIT'+oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed])
	EndIf

	cFilAnt := cFilOri
	RestArea(aArea)

	oMsNewCrd:Goto(nPosOri)
	oMsNewCrd:OBROWSE:SetFocus()

Return()

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณFAPROVA   บAutor  ณMicrosiga           บ Data ณ  09/18/14   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ                                                            บฑฑ
ฑฑบ          ณ                                                            บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AP                                                        บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/

Static Function BrwHist()

	Private aHist := {}

	_QUERY := " SELECT ZL_DATA,ZL_HORA,ZL_RESPONS,ZL_STATUS,ZL_OBS "
	_QUERY += " FROM " + RetSqlName("SZL") + " "
	_QUERY += " WHERE ZL_FILIAL = '" + oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFil] + "' "
	_QUERY += " AND ZL_NUM ='" + oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed] + "' "

	_QUERY += " AND D_E_L_E_T_<>'*' "
	_QUERY += " ORDER BY ZL_DATA,ZL_HORA "

	dbUseArea(.T.,"TOPCONN",TcGenQry(,,_Query),"TRH",.T.,.T.)

	While !Eof()
		aAdd(aHist,{dToc( Stod(TRH->ZL_DATA) ),TRH->ZL_HORA, TRH->ZL_RESPONS,TRH->ZL_STATUS,TRH->ZL_OBS})
		TRH->(dbSkip())
	EndDo

	dbCloseArea("TRH")

	If Len(aHist) < 1
		MsgInfo("NรO EXISTE HISTำRICO PARA O ORวAMENTO.")
		Return .F.
	EndIf

	//@ 200,001 TO 465,700 DIALOG oDlg8 TITLE OemToAnsi("Hist๓rico do Or็amento " + aCols[N,4]) of Odlg Pixel
	DEFINE MSDIALOG oDlg8 TITLE "Hist๓rico do Or็amento" FROM 200, 000  TO 500, 750 COLORS 0, 16777215 PIXEL

	@ 002,002 ListBox oListBox Var cVar Fields Header "Data","Hora","Responsแvel","Status","Obs." Size 370, 120 Pixel

	oListBox:SetArray (aHist)
	oListBox:bLine := {||{ aHist [oListBox:nAt, 1],aHist [oListBox:nAt, 2],aHist [oListBox:nAt, 3],aHist [oListBox:nAt, 4],aHist [oListBox:nAt, 5] } }

	//@ 123,312 BmpButton Type 1 Action(oDlg8))
	DEFINE SBUTTON oSButton1 FROM 123, 312 TYPE 01 OF oDlg8 ENABLE ACTION (Odlg8:End())

	Activate Dialog oDlg8 Center

//dbSelectArea("TRLP")

Return()

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณFAPROVA   บAutor  ณMicrosiga           บ Data ณ  09/18/14   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ                                                            บฑฑ
ฑฑบ          ณ                                                            บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AP                                                        บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/

Static Function AltCli()

	Local  aBotoes := {}
	Private aArea	:= GetArea()
	Private cTitOri	:= "Atualiza Cliente"
//Private aMemos	:= {{"A1_CODMARC","A1_VM_MARC"},{"A1_OBS","A1_VM_OBS"}}


	dbSelectArea('SA1')
	dbSetOrder(1)
	SA1->(dbSeek(xFilial('SA1') + oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCli] + oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosLj]))

	cCadastro	:= "Altera็ใo do Cliente: " + SA1->A1_COD + '/' + SA1->A1_LOJA + " - " + SA1->A1_NOME
	Privat Altera  := .T.
	Private Inclui := .F.

	AADD(aBotoes, {"HISTORIC", MsDocument(), 'Conhecimento','Conhecimento'})
	nAxAlt := AxAltera("SA1",SA1->(RECNO()),4,,,,,,,,aBotoes)

	If nAxAlt == 1
		MsgInfo('Cliente Alterado...')
	EndIf


	RestArea(aArea)
Return

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณFAPROVA   บAutor  ณMicrosiga           บ Data ณ  09/18/14   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ                                                            บฑฑ
ฑฑบ          ณ                                                            บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AP                                                        บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/

Static Function AltLmtCli()

	Private aArea := GetArea()

	dbSelectArea('SA1')
	dbSetOrder(1)
	dbSeek(xFilial('SA1') + oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCli] + oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosLj])

	U_IsAltLc()

	RestArea(aArea)

Return()

Static Function ZlViewDoc()

	Local nPOsOri := oMsNewCrd:NAT
	Local aArea := GetArea()
	dbSelectArea('SL1')
	dbSetOrder(1)
	dbSeek(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFil]+oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed])

	U_ISMSDOC()

	RestArea(aArea)
	oMsNewCrd:Goto(nPosOri)
	oMsNewCrd:OBROWSE:SetFocus()

Return()
/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณ _GravaNW บAutor  ณ Microsiga          บ Data ณ  09/16/14   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ                                                            บฑฑ
ฑฑบ          ณ                                                            บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AP                                                         บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/

Static Function F200Grv(lTodos)

	Local _nFilial	:= ""
	Local _numOrc	:= ""
	Local _aAr		:= {}
	Local cFlag     := SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2)
	Local lAtuLin   := .F.
	Local cFlagLib  := ZC0->ZC0_FLAGEN
	Local cLib      := ''
	Local _n
	Default lTodos  := .T.

	vQtds	:= 0
	vEntrou	:= "N"
	vAchou	:= "N"
	vPesqF5	:= ""

	If ltodos
		nIni := 1
		nFim := Len(oMsNewCrd:aCols)
	Else
		nIni := oMsNewCrd:NAT
		nFim := oMsNewCrd:NAT
	EndIf

	For _n := nIni To nFim

		_lMail  := .F.
		lAtuLin := oMsNewCrd:aCols[_n][_nPosObs] != oMsNewCrd:aCols[_n][_nPosSor]
		cLib    := oMsNewCrd:aCols[_n][_nPosOk]
		lDel    := oMsNewCrd:aCols[_n][Len(oMsNewCrd:aHeader)+1]

		If !(cLib $ ZC0->ZC0_FLAGEN)
			MsgInfo('Voc๊ nใo possui permissใo para enviar pedidos ao Flag '+cLib)
			Return()
		EndIf

		If lDel .Or. !lAtuLin
			If !lTodos
				MsgInfo('Pedido '+SL1->L1_NUM+' Sem altera็ใo ou jแ atualizado. Nใo haverแ movimenta็ใo','Aprova็ใo de Pedidos')
			EndIf
			Loop
		EndIf

		_nFilial := oMsNewCrd:aCols[_n][_nPosFil]
		_numOrc	 := oMsNewCrd:aCols[_n][_nPosPed]

		dbSelectArea("SL1")
		dbSetOrder(1)
		dbSeek(_nFilial + _numOrc)

		If SL1->L1_USINTEG != "1" .And. GetNewPar('MV_VLDSINT',.F.) .And. cFlag == "1" .And. !Empty(cLib)
			MsgInfo('Pedido ' + SL1->L1_NUM + '/' + SL1->L1_FILIAL + ' Nใo pode ser movimentado enquanto nใo for liberado por informa็๕es do Sintegra','Valida็ใo do Pedido')
			Loop
		EndIf

		If cFlag == '1'
			MsgInfo('Flag Nใo Implementado')
			Return()

		ElseIf cFlag $ 'A/2/5/N/6/7/8'

			Do Case
			Case Empty(cLib) //Apenas Altera็ใo de Status (Nใo Modifica Flag)
				LogZl()
				If !lTodos
					MsgInfo('Atualizado Hist๓rico do pedido '+SL1->L1_NUM+' sem movimenta็ใo de Flag.','Aprova็ใo de Pedidos')
				EndIf
			Case cLib $ 'A/E/N/L'
				RecLock('SL1',.F.)
				Replace SL1->L1_FLAG With cLib
				MsUnLock('SL1')
				LogZl()
				If !lTodos
					MsgInfo('Pedido '+SL1->L1_NUM+' Enviado para o Flag '+cLib,'Aprova็ใo de Pedidos')
				EndIf
			Case cLib == '6'

				RecLock('SL1',.F.)
				Replace SL1->L1_FLAG With cLib
				MsUnLock('SL1')
				LogZl()
				AtuPeds()
				AtuCred(SL1->L1_CLIENTE,SL1->L1_LOJA)
				If !lTodos
					MsgInfo('Pedido '+SL1->L1_NUM+' Enviado para o Flag 6','Aprova็ใo de Pedidos')
				EndIf

			Case cLib == '1'
				RecLock('SL1',.F.)
				Replace SL1->L1_FLAG With cLib
				MsUnLock('SL1')
				LogZl()
				If !lTodos
					MsgInfo('Pedido '+SL1->L1_NUM+' Enviado para o Flag '+cLib,'Aprova็ใo de Pedidos')
				EndIf
				//'A/2/5/N/6/7/8'
			Case cLib $ 'E/L/7/6/8'

				RecLock('SL1',.F.)
				Replace SL1->L1_FLAG With cLib
				MsUnLock('SL1')
				LogZl()
				If !lTodos
					MsgInfo('Pedido '+SL1->L1_NUM+' Enviado para o Flag '+cLib,'Aprova็ใo de Pedidos')
				EndIf

			Case cLib == '9'

				If !( '9' $ cFlagLib )
					MsgInfo("Usuario nao permitido para utilizar Flag 9 no orcamento ","ATENCAO")
					Loop
				Else
					If MsgYesNo('Confirma Cancelamento do Pedido ' + SL1->L1_FILIAL + '/' + SL1->L1_NUM + ' ?')
						U_PedFlag9()
					EndIf
					Loop
				EndIf
			End Case

		ElseIf cFlag == '3'

			Do Case
			Case cLib == '6'
				If Filtro() //Se passou pelo filtro, vai para o 6

					RecLock('SL1',.F.)
					Replace SL1->L1_FLAG With cLib
					MsUnLock('SL1')
					LogZl()
					RecLock('SZL',.T.)
					Replace ZL_FILIAL 	With oMsNewCrd:aCols[_n][_nPosFil]
					Replace ZL_NUM 		With oMsNewCrd:aCols[_n][_nPosPed]
					Replace ZL_CLIENTE 	With oMsNewCrd:aCols[_n][_nPosCli]
					Replace ZL_LOJA 	With oMsNewCrd:aCols[_n][_nPosLj]
					Replace ZL_VEND 	With oMsNewCrd:aCols[_n][_nPosVnd]
					Replace ZL_SUBSTAT  With oMsNewCrd:aCols[_n][_nPosSta]
					Replace SZL->ZL_DATA 	With Date()
					Replace SZL->ZL_HORA 	With Time()
					Replace SZL->ZL_RESPONS With "AUTOMATICO"
					Replace SZL->ZL_STATUS 	With "A"
					Replace SZL->ZL_STATAPV With "6"
					Replace SZL->ZL_OBS 	With "PEDIDO APROVADO PELO FILTRO AUTOMATICO"
					Replace SZL->ZL_SEQUENC With "000000"
					MsUnLock('SZL')

					If !lTodos
						MsgInfo('Pedido '+SL1->L1_NUM+' Enviado para o Flag 6','Aprova็ใo de Pedidos')
					EndIf

				Else

					cFlagCrd := If(SubStr(SL1->L1_NUM,1,1)== 'N','N','2')
					RecLock('SL1',.F.)
					Replace SL1->L1_FLAG With cFlagCrd
					MsUnLock('SL1')
					LogZl()
					//AtuCred(SL1->L1_CLIENTE,SL1->L1_LOJA)
					If !lTodos
						MsgInfo('Pedido '+SL1->L1_NUM+' Enviado para o Flag '+cFlagCRD,'Aprova็ใo de Pedidos')
					EndIf

				Endif

			Case cLib == '9'

				If !( '9' $ cFlagLib )
					MsgInfo("Usuario nao permitido para utilizar Flag 9 no orcamento ","ATENCAO")
					Loop
				Else
					If MsgYesNo('Confirma Cancelamento do Pedido ' + SL1->L1_FILIAL + '/' + SL1->L1_NUM + ' ?')
						U_PedFlag9()
					EndIf
					Loop
				EndIf

			Case cLib == '1'
				RecLock('SL1',.F.)
				Replace SL1->L1_FLAG With cLib
				MsUnLock('SL1')
				LogZl()
				If !lTodos
					MsgInfo('Pedido '+SL1->L1_NUM+' Enviado para o Flag '+cLib,'Aprova็ใo de Pedidos')
				EndIf

			Case cLib $ 'A/E/N/L/7/6'
				RecLock('SL1',.F.)
				Replace SL1->L1_FLAG With cLib
				MsUnLock('SL1')
				LogZl()
				If !lTodos
					MsgInfo('Pedido '+SL1->L1_NUM+' Enviado para o Flag '+cLib,'Aprova็ใo de Pedidos')
				EndIf

			Case Empty(cLib) //Apenas Altera็ใo de Status (Nใo Modifica Flag)
				LogZl()
				If !lTodos
					MsgInfo('Atualizado Hist๓rico do pedido '+SL1->L1_NUM+' sem movimenta็ใo de Flag.','Aprova็ใo de Pedidos')
				EndIf

			EndCase

		EndIf


	Next _n

RETURN()

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณFAPROVA   บAutor  ณMicrosiga           บ Data ณ  09/18/14   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ                                                            บฑฑ
ฑฑบ          ณ                                                            บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AP                                                         บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/

Static Function LogZl()

	Local cId		:= ""
	Local _cQuery
	Local _cAlias   := GetNextAlias()
	Local cStatAnt 	:= ""
	Local dDataAnt 	:= Date()
	Local cHoraAnt 	:= "     "
	Local cUsrAnt  	:= ""
	Local cStatus 	:= SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2)
	Local dDataAnt	:= Date()
	Local cHoraAnt 	:= Left(Time(),5)
	Local cUsrAnt 	:= Trim(UsrFullName())

	_cQuery := "SELECT MAX(ZL_SEQUENC) IDZL FROM " + RetSqlName('SZL') + " SZL  "
	_cQuery += "WHERE ZL_FILIAL = '" + oMsNewCrd:aCols[_n][_nPosFil] + "' AND ZL_NUM = '" + oMsNewCrd:aCols[_n][_nPosPed] + "' "
	_cQuery += "AND SZL.D_E_L_E_T_ = ' '"

	dbUseArea(.T.,"TOPCONN",TcGenQry(,,_cQuery),"TRZ",.T.,.T.)

	cSeq	:= TRZ->IDZL
	cId		:= SOMA1( cSeq , 6 )


	TRZ->(dbCloseArea())

	dbSelectArea('SZL')
	dbSetOrder(5) //Filial+Pedido+Sequencia

	If dbSeek(oMsNewCrd:aCols[_n][_nPosFil] + oMsNewCrd:aCols[_n][_nPosPed] + cSeq) //Posiciona o ultimo registro do pedido

		cStatus		:= SubStr(oCbFlag:AITEMS[oCbFlag:NAT],1,2)
		dDataAnt	:= SZL->ZL_DATA
		cHoraAnt	:= SZL->ZL_HORA
		cUsrAnt  	:= SZL->ZL_RESPONS

	EndIf

	RecLock("SZL",.T.)
	Replace ZL_FILIAL 	With oMsNewCrd:aCols[_n][_nPosFil]
	Replace ZL_NUM 		With oMsNewCrd:aCols[_n][_nPosPed]
	Replace ZL_CLIENTE 	With oMsNewCrd:aCols[_n][_nPosCli]
	Replace ZL_LOJA 	With oMsNewCrd:aCols[_n][_nPosLj]
	Replace ZL_VEND 	With oMsNewCrd:aCols[_n][_nPosVnd]
	Replace ZL_SUBSTAT  With oMsNewCrd:aCols[_n][_nPosSta]
	Replace ZL_DATA 	With Date()
	Replace ZL_HORA 	With Left(Time(),5)
	Replace ZL_RESPONS 	With ZC0->ZC0_NOME
	Replace ZL_STATUS 	With cStatus
	Replace ZL_OBS 		With oMsNewCrd:aCols[_n][_nPosObs]
	Replace ZL_DATAANT 	With dDataAnt
	Replace ZL_HORAANT	With cHoraAnt
	Replace ZL_USRANT  	With cUsrAnt
	Replace ZL_STATAPV 	With SL1->L1_FLAG
	Replace ZL_SEQUENC 	With cId
	MsUnLock('SZL')

Return()

Static Function GravaLogZL(cFlag,cLog)

	aArea := GetArea()

	dbSelectArea("SZL")

	RECLOCK("SZL",.T.)
	Replace ZL_FILIAL 	With oMsNewCrd:aCols[_n][_nPosFil]
	Replace ZL_NUM 		With oMsNewCrd:aCols[_n][_nPosPed]
	Replace ZL_CLIENTE 	With oMsNewCrd:aCols[_n][_nPosCli]
	Replace ZL_LOJA 	With oMsNewCrd:aCols[_n][_nPosLj]
	Replace ZL_VEND 	With oMsNewCrd:aCols[_n][_nPosVnd]
	Replace ZL_DATA 	With dDataBase
	Replace ZL_HORA		With Left(Time(),5)
	Replace ZL_RESPONS	With ZC0->ZC0_NOME
	Replace ZL_STATUS   With SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2)
	Replace ZL_OBS 		With oMsNewCrd:aCols[_n][_nPosObs]
	MSUNLOCK("SZL")

	RESTAREA(aArea)

Return()

Static Function RetBlq(_cFil,_cPed)

	Local cQuery := ""
	Local _cAlias := GetNextAlias()
	Local aArea := GetArea()
	Local cRet := ""
	cQuery := "SELECT TRIM(SUBSTR(ZL_OBS,12)) BLOQUEIO "
	cQuery += "FROM "+RetSqlName('SZL')+" SZL "
	cQuery += " WHERE ZL_FILIAL = '"+_cFil+"' "
	cQuery += " AND ZL_NUM = '"+_cPed+"' "
	cQuery += " AND SZL.D_E_L_E_T_ = ' ' "
	cQuery += "AND ZL_STATUS ='A' AND ZL_RESPONS = 'AUTOMATICO' "
	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),_cAlias,.T.,.T.)

	If !(_cAlias)->(Eof())
		cRet := (_cAlias)->BLOQUEIO
	EndIf
	(_cAlias)->(dbCloseArea())
Return(cRet)


/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณFAPROVA   บAutor  ณMicrosiga           บ Data ณ  09/18/14   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ                                                            บฑฑ
ฑฑบ          ณ                                                            บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AP                                                        บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/

Static Function AtuPeds()

	If lPeds .And. GetNewPar('MV_ATUAPV',.F.)

		_nIdx := aScan( aCliPed, {|x| Trim(x[1]) + Trim(x[2]) == Trim(oMsNewCrd:aCols[_n][_nPosCli] + oMsNewCrd:aCols[_n][_nPosLj] ) } )

		If _nIdx > 0
			aCliped[_nIdx][3] += oMsNewCrd:aCols[_n][_nPosVlr]
			aCliPed[_nIdx][4] += ' - '+ oMsNewCrd:aCols[_n][_nPosFil] + '/' + oMsNewCrd:aCols[_n][_nPosPed]
		Else
			aAdd(aCliPed,{oMsNewCrd:aCols[_n][_nPosCli],oMsNewCrd:aCols[_n][_nPosLj],oMsNewCrd:aCols[_n][_nPosVlr],oMsNewCrd:aCols[_n][_nPosFil] + '/' + oMsNewCrd:aCols[_n][_nPosPed]})
		EndIf

		lPeds := .F.

	EndIf

Return()

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณFAPROVA   บAutor  ณMicrosiga           บ Data ณ  09/18/14   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ                                                            บฑฑ
ฑฑบ          ณ                                                            บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AP                                                        บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/

Static Function _fVerIt(_cFilk,_cPedk)

	Local _lRet	:= .F.
	Local _aArea 	:= GetArea()
	Local _cQuery 	:= ""
	Local _cAlias   := GetNextAlias()

	_cQuery += "SELECT COUNT(*) ITENS "
	_cQuery += "FROM " + RetSqlName('SL2') + " SL2 ,SB1010 SB1 "
	_cQuery += "Where L2_filial = '" + _cFilk + "' "
	_cQuery += "And B1_filial = '  ' " "
	_cQuery += "And L2_num = '" + _cPedk + "' "
	_cQuery += "And L2_produto = b1_cod "
	_cQuery += "AND SB1.B1_PROC != '018103' "
	_cQuery += "And Sl2.d_e_l_e_t_ = ' ' "
	_cQuery += "And Sb1.d_e_l_e_t_ = ' ' "

	dbUseArea(.T.,"TOPCONN",TcGenQry(,,_cQuery),_cAlias,.T.,.T.)

	dbSelectArea('TRX')

	(_cAlias)->(dbGoTop())

	_lRet := (_cAlias)->(ITENS) == 0

	(_cAlias)->(dbCloseArea())

	RestArea(_aArea)

Return(_lRet)

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
ฑฑษออออออออออัออออออออออหอออออออัออออออออออออออออออออหออออออัอออออออออออออปฑฑ
ฑฑบPrograma  ณ FAPROVA  บ Autor ณ Microsiga          บ Data ณ  09/18/14   บฑฑ
ฑฑฬออออออออออุออออออออออสอออออออฯออออออออออออออออออออสออออออฯอออออออออออออนฑฑ
ฑฑบDesc.     ณ                                                            บฑฑ
ฑฑบ          ณ                                                            บฑฑ
ฑฑฬออออออออออุออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออนฑฑ
ฑฑบUso       ณ AP                                                         บฑฑ
ฑฑศออออออออออฯออออออออออออออออออออออออออออออออออออออออออออออออออออออออออออผฑฑ
ฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑฑ
฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿฿
*/

Static Function BlqSerasa(_cFil,_cPed)

	Local aArea	:= GetArea()
	Local lRet 	:= .F.

	dbSelectArea('SZL')
	dbSetOrder(5)//Filial+Numero+Sequencia

	If dbSeek(_cFil + _cPed + '000000')
		If SZL->ZL_STATUS == "A" .And. AllTrim(SZL->ZL_OBS) == "BLOQUEIOS: *VALIDADE SERASA"
			lRet := .T.
		EndIf
	EndIf

	RestArea(aArea)

Return(lRet)

Static Function _fPedCli()

	Local _nVlrPed	:= 0
	Local cQuery	:= "SELECT "
	Local aArea 	:= GetArea()
	Local _cAlias   := GetNextAlias()

	cQuery += "SUM(CASE WHEN L1_FILIAL IN('02','30') THEN L1_VLRLIQ*2 ELSE 0 END) PEDLOJA, "
	cQuery += "SUM(CASE WHEN L1_FILIAL IN('03','93','94','31') AND L1_FLAG IN('2','3','5','6','7','8') AND L1_TIPO !='V' AND L1_DOC = '      ' AND L1_SERIE = '   '  THEN L1_VLRLIQ * 2 ELSE 0 END)PEDEXT " //alterado Marcio Silva FL 07
	cQuery += "FROM " + RetSqlName('SL1') + " SL1 "
	cQuery += "WHERE L1_FILIAL IN('02','93','03','94','30','31') "
	cQuery += "AND L1_CLIENTE = '" + SA1->A1_COD + "' AND L1_LOJA = '" + SA1->A1_LOJA + "' "
	cQuery += "AND L1_TIPO != 'V' AND L1_DOC = '      ' AND L1_SERIE = '   ' "
	cQuery += "AND L1_NROPCLI NOT LIKE '*%' "
	cQuery += "AND SL1.D_E_L_E_T_ = ' ' "
	dbUseArea( .T., "TOPCONN", TCGenQry(,,cQuery), _cAlias, .F., .T.)

	If !(_cAlias)->(Eof())
		_nVlrPed := (_cAlias)->PEDLOJA + (_cAlias)->PEDEXT
	EndIf

	(_cAlias)->(dbCloseArea())
	RestArea(aArea)

Return(_nVlrPed)

Static Function f200UpdC(nLimitN)

	Local oFont1 := TFont():New("MS Sans Serif",,020,,.T.,,,,,.F.,.F.)
	Local oGetcli
	Local cGetcli := SA1->A1_NOME
	Local oGetLmAtu
	Local cGetLmAtu := SA1->A1_LC
	Local oGetLmSug
	Local cGetLmSug := nLimitN
	Local oGroup1
	Local oSayCli
	Local oSayLAtu
	Local oSayLmSug
	Local oSayPerg
	Local oSButton1
	Local oSButton2
	Static oDlgLmt

	DEFINE MSDIALOG oDlgLmt TITLE "Aprova็ใo de Cr้dito" FROM 000, 000  TO 255, 550 COLORS 0, 16777215 PIXEL

	@ 021, 002 GROUP oGroup1 TO 108, 273 PROMPT "Informa็๕es do Cliente" OF oDlgLmt COLOR 0, 16777215 PIXEL
	@ 006, 066 SAY oSayPerg PROMPT "Atualiza็ใo de Limite de Cr้dito" SIZE 134, 009 OF oDlgLmt FONT oFont1 COLORS 8388736, 16777215 PIXEL
	@ 037, 004 SAY oSayCli PROMPT "Cliente:" SIZE 025, 007 OF oDlgLmt COLORS 0, 16777215 PIXEL
	@ 037, 045 MSGET oGetcli VAR cGetcli SIZE 214, 010 OF oDlgLmt COLORS 0, 16777215 READONLY PIXEL
	@ 056, 004 SAY oSayLAtu PROMPT "Limite Atual:" SIZE 032, 007 OF oDlgLmt COLORS 0, 16777215 PIXEL
	@ 053, 045 MSGET oGetLmAtu VAR cGetLmAtu SIZE 060, 010 OF oDlgLmt  PICTURE "@E 99,999,999.99" COLORS 0, 16777215 READONLY PIXEL
	@ 071, 004 SAY oSayLmSug PROMPT "Limite Sugerido:" SIZE 040, 007 OF oDlgLmt COLORS 0, 16777215 PIXEL
	@ 068, 045 MSGET oGetLmSug VAR cGetLmSug SIZE 060, 010 OF oDlgLmt  PICTURE "@E 99,999,999.99" COLORS 0, 16777215 PIXEL
	DEFINE SBUTTON oSButton1 FROM 111, 244 TYPE 01 OF oDlgLmt ENABLE ACTION (f200GrvL(cGetLmSug),oDlgLmt:End())
	DEFINE SBUTTON oSButton2 FROM 111, 216 TYPE 02 OF oDlgLmt ENABLE Action oDlgLmt:End()

	ACTIVATE MSDIALOG oDlgLmt CENTERED

Return()

Static Function f200GrvL(nNewCr)

	cMotivo := "alterado limite (Automแtico) por aprova็ใo de pedido."

	U_CREDALT(SA1->A1_COD,SA1->A1_LOJA,nNewCr,cMotivo)

Return()

Static Function fVlrPre(cNumPre)

	Local aArea := GetArea()
	Local cSql := ""
	Local _cAlias := GetNextAlias()

	cSql := "SELECT SUM((L2_PRCTAB*L2_QUANT)*2) VLRPRE "
	cSql += "FROM "+RetSqlName('SL2')+' SL2 '
	cSql += "WHERE L2_FILIAL = '05' AND L2_NUM ='"+cNumPre+"' "
	cSql += "AND SL2.D_E_L_E_T_ = ' '"
	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cSql),(_cAlias),.T.,.T.)
	dbSelectArea(_cAlias)
	nVlrPre := If(!(_cAlias)->(Eof()),(_cAlias)->(VLRPRE),0)
	(_cAlias)->(dbCloseArea())
	RestArea(aArea)

Return(nVlrPre)

Static Function Filtro()

	Local lAprov	:= .T.
	Local cLog 		:= ""
	Local aCred 	:= U_RetSalCred(SL1->L1_CLIENTE,SL1->L1_LOJA)
	Local aTit		:= U_TitCli(SL1->L1_CLIENTE,SL1->L1_LOJA)

//Valida o Sintegra
	If SL1->L1_USINTEG != "1"
		lAprov := .F.
		cLog += "*SINTEGRA PEDIDO "
	EndIf

//Valida Data do Serasa
	If SA1->A1_UDTSERA < Date()
		lAprov	:= .F.
		cLog 	+= "*VALIDADE SERASA "
	EndIf

//Valida Saldo do Limite de Cr้dito
	If ( aCred[1] - ( aCred[2] + aCred[3] ) ) < 0
		lAprov 	:= .F.
		cLog	+= "*LIMITE DE CREDITO "
	EndIf

//Valida Tํtulos em Aberto
	If aTit[2]
		lAprov	:= .F.
		cLog 	+= "*TITULOS EM ABERTO "
	EndIf

//Valida Compra nos ultimos 06 Meses
	If SA1->A1_ULTCOM < ( Date() - 180 )
		lAprov	:= .F.
		cLog	+= "*CLIENTE INATIVO "
	EndIf

	If !lAprov
		RecLock('SZL',.T.)
		Replace SZL->ZL_FILIAL 	With aCols[_n,3]
		Replace SZL->ZL_NUM 	With aCols[_n,4]
		Replace SZL->ZL_CLIENTE With SL1->L1_CLIENTE
		Replace SZL->ZL_LOJA 	With SL1->L1_LOJA
		Replace SZL->ZL_VEND 	With SL1->L1_VEND
		Replace SZL->ZL_DATA 	With Date()
		Replace SZL->ZL_HORA 	With PadR(Time(),5)
		Replace SZL->ZL_RESPONS With "AUTOMATICO"
		Replace SZL->ZL_STATUS 	With "A"
		Replace SZL->ZL_OBS 	With "BLOQUEIOS: " + cLog
		Replace SZL->ZL_SEQUENC With "000000"
		MsUnLock('SZL')
	EndIf

Return(lAprov)

User Function MbpvHist()

	Local nPosOri := 0
	Local aArea := GetArea()
	Private oButton1
	Private oFolder1

	Static oDlgHistor

	If FunName() !='MATA410'
		nPosOri := oMsNewCrd:NAT
	EndIf

	nOpcTela :=  GetNewPar('MV_MODZB8',2) //Aviso("Sele็ใo de Interface", "Selecione a Visใo", { "Modelo Atual", "Modelo Novo" }, 3)

	If nOpcTela == 2
		U_MbPedStatus()
		Return()
	EndIf

	If FunName() =="MBPV001"
		DEFINE MSDIALOG oDlgHistor TITLE "Hist๓rico Pedido " + oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed] FROM 000, 000  TO 500, 1000 COLORS 0, 16777215 PIXEL
	Else
		DEFINE MSDIALOG oDlgHistor TITLE "Hist๓rico Pedido " + SC5->C5_NUM FROM 000, 000  TO 500, 1000 COLORS 0, 16777215 PIXEL
	EndIf
	//@ 003, 001 FOLDER oFolder1 SIZE 494, 230 OF oDlgHistor ITEMS "Hist๓rico","Bloqueios" COLORS 0, 16777215 PIXEL
	@ 003, 001 FOLDER oFolder1 SIZE 494, 230 OF oDlgHistor ITEMS "Hist๓rico" COLORS 0, 16777215 PIXEL
	fWHistor()
	@ 235, 456 BUTTON oButton1 PROMPT "Fechar" SIZE 037, 012 OF oDlgHistor ACTION oDlgHistor:End() PIXEL
	//fWBloq()

	ACTIVATE MSDIALOG oDlgHistor CENTERED

	If FunName() =='MBPV001'
		oMsNewCrd:Goto(nPosOri)
		oMsNewCrd:OBROWSE:SetFocus()
	EndIf

	RestArea(aArea)

Return


//------------------------------------------------ 
Static Function fWHistor()
//------------------------------------------------ 
	Local oWHistor
	Local aWHistor := {}
	Local aHist := {}
	Local cQuery := ""
	Local _cAlias := GetNextAlias()

	cQuery :="SELECT ZB8_DATA DATALOG, ZB8_HORA HORA, ZB8_RESPON RESPON,ZB8_DEST DEST,ZB8_ORIGEM ORIGEM, ZB8_MSG MENSAGEM "
	cQuery += "FROM ZB8010 "
	cQuery += "WHERE ZB8_FILIAL = '01' "

	cQuery += " AND ZB8_NUM ='" + If(FunName()=="MBPV001",oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed],SC5->C5_NUM) + "' "

	cQuery += " AND D_E_L_E_T_ = ' ' ORDER BY R_E_C_N_O_ "
	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),(_cAlias),.T.,.T.)

	While !(_cAlias)->(Eof())
		aAdd(aWHistor,{dToc( Stod((_cAlias)->DATALOG) ),(_cAlias)->HORA, (_cAlias)->RESPON,(_cAlias)->ORIGEM,(_cAlias)->DEST,(_cAlias)->MENSAGEM})
		(_cAlias)->(dbSkip())
	EndDo

	(_cAlias)->(dbCloseArea())

	If Len(awHistor) < 1
		MsgInfo("NรO EXISTE HISTำRICO PARA O ORวAMENTO.")
		Return .F.
	EndIf

	@ 003, 001 LISTBOX oWHistor Fields HEADER "Data","Hora","Responsavel","Origem","Destino","Observa็ใo" SIZE 485, 208 OF oFolder1:aDialogs[1] PIXEL ColSizes 50,50
	oWHistor:SetArray(aWHistor)
	oWHistor:bLine := {|| {;
		aWHistor[oWHistor:nAt,1],;
		aWHistor[oWHistor:nAt,2],;
		aWHistor[oWHistor:nAt,3],;
		aWHistor[oWHistor:nAt,4],;
		aWHistor[oWHistor:nAt,5],;
		aWHistor[oWHistor:nAt,6];
		}}
Return

//------------------------------------------------
Static Function fWBloq()
//------------------------------------------------ 
	Local oWBloq
	Local aWBloq := {}

	Local aHist := {}
	Local cQuery := ""
	Local _cAlias := GetNextAlias()
	cQuery := " SELECT ZL_DATA,ZL_HORA,ZL_RESPONS,ZL_STATUS,ZL_STATAPV,ZL_OBS "
	cQuery += " FROM " + RetSqlName("SZL") + " "
	cQuery += " WHERE ZL_FILIAL = '" + oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFil] + "' "
	cQuery += " AND ZL_NUM ='" + oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed] + "' "
	cQuery += " AND D_E_L_E_T_<>'*' "
	cQuery += " ORDER BY ZL_DATA,ZL_HORA "
	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),(_cAlias),.T.,.T.)

	While !(_cAlias)->(Eof())
		If (_cAlias)->ZL_STATUS == '3' .And. (_cAlias)->ZL_STATAPV == ' '
			aAdd(aWBloq,{dToc( Stod((_cAlias)->ZL_DATA) ),(_cAlias)->ZL_HORA, (_cAlias)->ZL_OBS})
		EndIf
		(_cAlias)->(dbSkip())
	EndDo

	(_cAlias)->(dbCloseArea())

	If Len(aWBloq) < 1
		aAdd(aWBloq,{'','', ''})
		//MsgInfo("NรO EXISTE HISTำRICO PARA O ORวAMENTO.")
		//Return .F.
	EndIf

	@ 003, 001 LISTBOX oWBloq Fields HEADER "Data","Hora","Observa็ใo" SIZE 485, 208 OF oFolder1:aDialogs[2] PIXEL ColSizes 50,50
	oWBloq:SetArray(aWBloq)
	oWBloq:bLine := {|| {;
		aWBloq[oWBloq:nAt,1],;
		aWBloq[oWBloq:nAt,2],;
		aWBloq[oWBloq:nAt,3];
		}}
	// DoubleClick event
	//oWBloq:bLDblClick := {|| aWBloq[oWBloq:nAt,1] := !aWBloq[oWBloq:nAt,1],;
		//oWBloq:DrawSelect()}

Return()

Static Function RespRCA(_cFilPv, _cNumPv)

	Local nPosOri := oMsNewCrd:NAT

	dbSelectArea('SL1')
	dbSetOrder(1)
	dbSeek(_cFilPv+_cNumPv)

	dbSelectArea('SA3')
	dbSetOrder(1)
	dbSeek(xFilial('SA3')+SL1->L1_VEND)

	dbSelectArea('SA1')
	dbSetOrder(1)
	dbSeek(xFilial('SA1')+SL1->L1_CLIENTE+SL1->L1_LOJA)

	If Empty(SL1->L1_NUMFAB)
		If MsgYesNo('Confirma incluir como responsabilidade ?'+Chr(13)+Chr(10)+;
				'Pedido/Cliente: '+SL1->L1_FILIAL+'/'+SL1->L1_NUM+'-'+SubStr(SA1->A1_NOME,1,30)+chr(13)+Chr(10)+;
				'Vendedor: '+SA3->A3_COD+' - '+SubStr(SA3->A3_NOME,1,30))
			RecLock('SL1',.F.)
			Replace SL1->L1_NUMFAB With cUserName+'-'+dtoc(Date())+'-'+Time()
			MsUnLock('SL1')
		EndIf
	Else
		If MsgYesNo('Confirma excluir como responsabilidade ?'+Chr(13)+Chr(10)+;
				'Pedido/Cliente: '+SL1->L1_FILIAL+'/'+SL1->L1_NUM+'-'+SubStr(SA1->A1_NOME,1,30)+chr(13)+Chr(10)+;
				'Vendedor: '+SA3->A3_COD+' - '+SubStr(SA3->A3_NOME,1,30))
			RecLock('SL1',.F.)
			Replace SL1->L1_NUMFAB With ' '
			MsUnLock('SL1')
		EndIf
	EndIf

	Alert('Retorna o foco')
	oMsNewCrd:Goto(nPosOri)
	oMsNewCrd:OBROWSE:SetFocus()

Return()

Static Function VerCx(_cFilPv, _cNumPv)

	Local lRet := .T.
	Local cQuery := ""
	Local cAlias := GetNextAlias()
	Local aArea := GetArea()

	cQuery := "    SELECT COUNT(L2_PRODUTO) ITENS "
	cQuery += "    FROM SL2010 SL2, "+RetSqlName('SB1')+" SB1 "
	cQuery += "    WHERE L2_FILIAL = '"+_cFilPv+"' "
	cQuery += "    AND B1_FILIAL = '  ' "
	cQuery += "    AND L2_PRODUTO = B1_COD "
	cQuery += "    AND L2_NUM = '"+_cNumPv+"' "
	cQuery += "		 AND SL2.D_E_L_E_T_ = ' ' AND SB1.D_E_L_E_T_ = ' ' "
	cQuery += "    AND MOD(L2_QUANT,B1_EMBCX) != 0"
	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),(cAlias),.T.,.T.)

	If !(cAlias)->(Eof())
		lRet := If( (cAlias)->ITENS > 0, .T., .F. )
	EndIF
	(cAlias)->(dbCloseArea())
	RestArea(aArea)

Return(lRet)

Static Function MBViewGrn(cPvGrn)

	nPosOri := oMsNewCrd:NAT
	If !Empty(cPvGrn)
		cCadastro := 'Pedigo Guarani - '+cPvGrn
		aRotina := { { "Pesquisar"           ,  "AxPesqui"           , 0 , 1   },;
			{ "Visualizar Ped. Guarani"  ,  "U_VerPvGrn()"  , 0 , 2   },;
			{ "Visualizar Ped. Protheus" ,  "U_VerPvPrt()"  , 0 , 3   },;
			{ "Documentos"               ,  "MsDocument"    , 0 , 4,  }}


		DbSelectArea('ZB5')
		dbSetOrder(1)
		dbSeek(xFilial('ZB5')+cPvGrn)
		U_VerPvGrn()

		oMsNewCrd:Goto(nPosOri)
		oMsNewCrd:OBROWSE:SetFocus()
	else
		MsgAlert('Pedido Sem Refer๊ncia Guarani.','Pedido Sem visualiza็ใo')
	EndIf

Return()

Static function MbViewPrt(cPedC5)

	private aRotina := {}
	cCadastro := 'Pedigo Totvs '
	aRotina := { { "Pesquisar"           ,  "AxPesqui"           , 0 , 1   },;
		{ "Visualizar Ped. Guarani"  ,  "U_VerPvGrn()"  , 0 , 2   },;
		{ "Visualizar Ped. Protheus" ,  "U_VerPvPrt()"  , 0 , 3   },;
		{ "Documentos"               ,  "MsDocument"    , 0 , 4,  }}

	dbSelectArea('SC5')
	dbSetOrder(1)
	If dbSeek(xFilial('SC5')+cPedC5)
		dbSelectArea('SC6')
		dbSetOrder(1)
		dbSeek(xFilial('SC6')+SC5->C5_NUM)
		U_VerPvPRT()
	EndIf
	nPosOri := oMsNewCrd:NAT
	oMsNewCrd:Goto(nPosOri)
	oMsNewCrd:OBROWSE:SetFocus()

Return()

Static Function MbCadCli(cCodCli)


	Local aCpVw := { 'A1_COD','A1_LOJA','A1_NOME','A1_NREDUZ','A1_INSCRI','A1_CGC','A1_PESSOA','A1_TIPO','A1_EST','A1_INSCR','A1_REGIAO','A1_EMAIL','A1_DDD','A1_TELEX','A1_TEL','A1_ZZEMAIL','A1_FAX','A1_ZZSKYPE','A1_ZZIDNEX','A1_ZZDDD2','A1_ZZTEL2','A1_HPAGE','A1_ZZMAIL2' }
	Local aCpos := { 'A1_EMAIL','A1_DDD','A1_TEL','A1_TELEX','A1_ZZEMAIL','A1_FAX','A1_ZZSKYPE','A1_ZZIDNEX','A1_ZZDDD2','A1_ZZTEL2','A1_HPAGE','A1_ZZMAIL2','A1_ZZHIST','A1_LC' }

	Private cCadastro := "Alteracao Cliente "+SA1->A1_NOME
	Private Altera  := .F.
	Private Inclui := .F.

	nPosOri := oMsNewCrd:NAT
	dbSelectArea('SA1')
	dbSetOrder(1)
	dbSeek(xFilial('SA1')+SubStr(cCodCli,1,6)+SubStr(cCodCli,8,2))

	cUsrAlt := GetNewPar('MB_UALTCLI','000011/000046/000206/000220/000338')
	cCadastro	:= "Altera็ใo do Cliente: " + SA1->A1_COD + '/' + SA1->A1_LOJA + " - " + SA1->A1_NOME
/*If __cUserID $ cUsrAlt
	cCadastro	:= "Altera็ใo do Cliente: " + SA1->A1_COD + '/' + SA1->A1_LOJA + " - " + SA1->A1_NOME
	Altera := .T.
Else
	cCadastro	:= "Visualiza็ใo do Cliente: " + SA1->A1_COD + '/' + SA1->A1_LOJA + " - " + SA1->A1_NOME
EndIF*/

aButtons := {}
aAdd(aButtons, {'CONTAINER'   ,{|| Msdocument('SA1',SA1->(Recno()),1) },'Conhecimento','Conhecimento'} )
/*
If __cUserID $ cUsrAlt
	AxAltera('SA1',SA1->(Recno()),4,,,,SA1->A1_NOME,,,,aButtons)
Else
	AxVisual('SA1',SA1->(Recno()),2,,,,,aButtons)
EndIf*/
nAcao :=  Aviso("Sele็ใo de Cadastro", "Selecione a Altera็ใo Desejada", { "Cadastro", "Ref. Comerciais" }, 1)

If nAcao == 2
	cCadastro	:= "Ref. Comercial: " + SA1->A1_COD + '/' + SA1->A1_LOJA + " - " + SA1->A1_NOME
	Mata030Ref('SA1',SA1->(RecNo()), 4)
Else
	//AxAltera('SA1',SA1->(Recno()),4,,     ,,SA1->A1_NOME,,,,aButtons)
	  If lCadastro .Or. lAnlCred
	  		AxAltera('SA1',SA1->(Recno()),4,,,,SA1->A1_NOME,,,,aButtons)
	  Else
			//AxAltera('SA1',SA1->(Recno()),4,,aCpos,,SA1->A1_NOME,,,,aButtons)
			AxAltera('SA1',SA1->(Recno()),4,,,,SA1->A1_NOME,,,,aButtons)
	  EndIf
EndIf

oMsNewCrd:Goto(nPosOri)
oMsNewCrd:OBROWSE:SetFocus()

Return()

Static Function MbDocCli(cCodCli)

nPosOri := oMsNewCrd:NAT
dbSelectArea('SA1')
dbSetOrder(1)
dbSeek(xFilial('SA1')+SubStr(cCodCli,1,6)+SubStr(cCodCli,8,2))

MsDocument( Alias(), RecNo(), 1, ) 
oMsNewCrd:Goto(nPosOri)
oMsNewCrd:OBROWSE:SetFocus()

Return()

Static Function MBCanPed(cFilPed,cNumPed)

dbSelectArea('SC9')
dbSetOrder(1)
If dbSeek(cFilPed+cNumPed)
	While !SC9->(Eof()) .And. SC9->C9_FILIAL+SC9->C9_PEDIDO == cFilPed+cNumPed
		RecLock('SC9',.F.)
		SC9->(dbDelete())
		MsUnlock('SC9')
		SC9->(DbSkip())
	EndDo
EndIf

dbSelectArea('SC6')
dbSetOrder(1)
If dbSeek(cFilPed+cNumPed)
	While !SC6->(Eof()) .And. SC6->C6_FILIAL+SC6->C6_NUM == cFilPed+cNumPed
		RecLock('SC6',.F.)
		SC6->(dbDelete())
		MsUnlock('SC6')
		SC6->(DbSkip())
	EndDo
EndIf

dbSelectArea('SC5')
dbSetOrder(1)
If dbSeek(cFilPed+cNumPed)
	RecLock('SC5',.F.)
	Replace SC5->C5_ZMENSTA With 'Pedido Exluํdo por '+Trim(UsrFullName())
	SC5->(dbDelete())
	MsUnlock('SC5')
EndIf

Return()

Static Function MbDanfe()

aFilBrw		:=	{'SF2'," "}
Pergunte("NFSIGW",.F.)
MV_PAR01 := oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosNf]
MV_PAR02 := MV_PAR01
MV_PAR03 := oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosSr]
MV_PAR04 := MV_PAR03

SpedDanfe()

Return()

Static Function MbMail()

dbSelectArea('SC5')
dbSetOrder(1)
dbSeek(xFilial('SC5')+oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed])
U_MBPV002(.T.)

return()

Static Function MBPvAcess()
Local x
/*Private aAcessos := {}
Private aEnvios := {}
Private lImpMapa := .F.
Private lAtuHist := .F.*/

lRet := .F.
dbSelectArea('ZBG')
dbSetOrder(1)
If dbSeek(xFilial("ZBG")+__cUserID)
	
	lRet := .T.
	lImpMapa := ZBG->ZBG_RELATO == "S"
	lAtuHist := ZBG->ZBG_ATUHIS == "S"
	
	cAceZBG := AllTrim(ZBG->ZBG_ACESSO)
	cEnvZBG  := AllTrim(ZBG->ZBG_ENVIO)

	For x := 1 To Len(cAceZBG) Step 2
		If SubStr(cAceZBG,x,2) !='**'
			cAcessos += SubStr(cAceZBG,x,2)+'/'
		EndIf
	Next x

	For x := 1 To Len(cEnvZBG) Step 2
		If SubStr(cEnvZBG,x,2) !='**'
			cEnvios += SubStr(cEnvZBG,x,2)+'/'
		EndIf
	Next x

Else
	MsgInfo('Perfil nao encontrado.',__cUserID)

EndIF


Return(lRet)

User Function SelStatus()

	Local f
	Local aFlags := {}
	cVar := ReadVar()
	cRet := &cVar
	cKey := ''
	public __cRetorn

	/*dbSelectArea('SX5')
	dbSetOrder(1)
	dbSeek(xFilial('SX5')+'Z0')
	While !SX5->(Eof()) .And. X5_TABELA == 'Z0'
		aAdd(aFlags,AllTrim(X5_CHAVE)+'-'+AllTrim(X5_DESCRI))
		cKey += AllTrim(X5_CHAVE)
		SX5->(dbSkip())
	EndDo*/
	aZ0 := FWGetSX5('Z0')
	If Len(aZ0)>0
		For f := 1 To Len(aZ0)
			aAdd(aflags,Trim(aZ0[f][3])+'-'+Trim(aZ0[f][4]))
			cKey += AllTrim(aZ0[f][3])
		Next f
	EndIf

    If f_Opcoes( @cRet ,; //Variavel de Retorno
                 "Acessos Cockpit Pedido" ,; //Titulo da Coluna com as opcoes
                 @aFlags ,; //Opcoes de Escolha (Array de Opcoes)
                 cKey ,; //String de Opcoes para Retorno
                 NIL ,; //Nao Utilizado
                 NIL ,; //Nao Utilizado
                 .F. ,; //Se a Selecao sera de apenas 1 Elemento por vez
                 2 ,; //Tamanho da Chave
                 Len(aFlags) ,; //No maximo de elementos na variavel de retorno
                 .T. ,; //Inclui Botoes para Selecao de Multiplos Itens
                 .F. ,; //Se as opcoes serao montadas a partir de ComboBox de Campo ( X3_CBOX )
                 NIL ,; //Qual o Campo para a Montagem do aOpcoes
                 .F. ,; //Nao Permite a Ordenacao
                 .F. ,; //Nao Permite a Pesquisa    
                 .F. ,; //Forca o Retorno Como Array
                 Nil ; //Consulta F3    
                )
        //FWMsgRun(, {|| Redraw() }, "Processando", "Analisando dados...")
    	__cRetorn := cRet
	EndIf

__cRetorn := cRet
Return(.T.)

User Function VldStat()

Local lRet := lAtuHist

If !lRet
	MsgInfo('Voc๊ nใo possui acesso para atualiza็ใo de hist๓rico. Solicite acesso a แrea responsแvel','Controle de Acesso MB')
EndIf

Return(lRet)

User Function VldEnvPv()

Local lRet := .T.

If !( GdFieldGet("OK",oMsNewCrd:NAT,.T.) $ cEnvios )
//If !(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed] $ cEnvios)
	MsgInfo('Voc๊ nao possuํ acesso para envio ao Status '+GdFieldGet("OK",oMsNewCrd:NAT,.T.)+' Solicite acesso a แrea responsแvel', 'Controle de Acesso MB')
	lRet := .F.
else
	oMsNewCrd:aCols[oMsNewCrd:NAT][2] := '.'+Space(98)
EndIf

Return(lRet)

User Function VldSubSit()
Local lRet := .T.

Return(lRet)

Static Function SelSubSit()

	Local f
	Local aFlags := {}
	cVar := ReadVar()
	cRet := &cVar
	cKey := ''
	public __cRetorn

	/*dbSelectArea('SX5')
	dbSetOrder(1)
	dbSeek(xFilial('SX5')+'Z2')
	While !SX5->(Eof()) .And. X5_TABELA == 'Z2' .And. SubStr(X5_TABELA,1,2) == SubStr(oCbFlag:AITEMS[oCbFlag:Nat],1,2)
		aAdd(aFlags,AllTrim(X5_CHAVE)+'-'+AllTrim(X5_DESCRI))
		cKey += AllTrim(X5_CHAVE)
		SX5->(dbSkip())
	EndDo*/
	aZ2 := FWGetSX5('Z2')
	If Len(aZ2)>0
		For f := 1 To Len(aFlags)
			aAdd(aflags,Trim(aZ2[f][3])+'-'+Trim(aZ2[f][4]))
		Next f
	EndIf

    If f_Opcoes( @cRet ,; //Variavel de Retorno
                 "Acessos Cockpit Pedido" ,; //Titulo da Coluna com as opcoes
                 @aFlags ,; //Opcoes de Escolha (Array de Opcoes)
                 cKey ,; //String de Opcoes para Retorno
                 NIL ,; //Nao Utilizado
                 NIL ,; //Nao Utilizado
                 .F. ,; //Se a Selecao sera de apenas 1 Elemento por vez
                 2 ,; //Tamanho da Chave
                 Len(aFlags) ,; //No maximo de elementos na variavel de retorno
                 .T. ,; //Inclui Botoes para Selecao de Multiplos Itens
                 .F. ,; //Se as opcoes serao montadas a partir de ComboBox de Campo ( X3_CBOX )
                 NIL ,; //Qual o Campo para a Montagem do aOpcoes
                 .F. ,; //Nao Permite a Ordenacao
                 .F. ,; //Nao Permite a Pesquisa    
                 .F. ,; //Forca o Retorno Como Array
                 Nil ; //Consulta F3    
                )
        //FWMsgRun(, {|| Redraw() }, "Processando", "Analisando dados...")
    	__cRetorn := cRet
	EndIf


Return(.T.)

User Function MBPVINI()

Local aArea := GetArea()

If MsgYesNo('Inicia acompanhamento do pedido '+SC5->C5_NUM+' ?')
	dbSelectArea('ZB8')
	dbSetOrder(1)
	If !dbSeek(SC5->C5_FILIAL+SC5->C5_NUM)
		RecLock('ZB8',.T.)
		Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
		Replace ZB8->ZB8_NUM With SC5->C5_NUM
		Replace ZB8->ZB8_DATA With Date()
		Replace ZB8->ZB8_RESPON With Trim(UsrFullName())
		Replace ZB8->ZB8_HORA With Time()
		Replace ZB8->ZB8_MSG With 'Pedido digitado iniciando acompanhamento...'
		Replace ZB8->ZB8_DEST With '20'
		MsUnlock('ZB8')
		RecLock('SC5',.F.)
		Replace SC5->C5_ZSTATUS With '20'
		MsUnlock('SC5')
	Else
		MsgInfo('Pedido jแ estแ em acompanhamento.')
	Endif
EndIf
RestArea(aArea)

Return()

Static Function VerObsFrt(cCodCli)

Private Altera  := .F.
Private Inclui := .F.

nPosOri := oMsNewCrd:NAT
dbSelectArea('SA1')
dbSetOrder(1)
dbSeek(xFilial('SA1')+SubStr(cCodCli,1,6)+SubStr(cCodCli,8,2))

cCadastro	:= "Visualiza็ใo do Cliente: " + SA1->A1_COD + '/' + SA1->A1_LOJA + " - " + SA1->A1_NOME

AxVisual('SA1',SA1->(Recno()),4,{"A1_COD","A1_LOJA","A1_NOME","A1_END", "A1_EST", "A1_ZOBSFRT"} )
oMsNewCrd:Goto(nPosOri)
oMsNewCrd:OBROWSE:SetFocus()

Return()

Static Function fConsFin(cKeySa1, cGrupoCli)

Local cQuery := ""
Local cAlias := GetNextAlias()
Local aRet := {0,0}
        //cQuery := "SELECT E1_LOJA, E1_FILORIG,E1_PREFIXO,E1_NUM,E1_PARCELA,E1_TIPO, A1_COD+'/'+A1_LOJA+'-'+A1_NOME E1_NFELETR,E1_CLIENTE,E1_EMISSAO,E1_VENCTO,E1_BAIXA,E1_VENCREA,E1_VALOR,E1_VLCRUZ,E1_SDACRES,"
        //cQuery += "E1_SDDECRE,E1_VALJUR,E1_SALDO,E1_NATUREZ,E1_PORTADO,E1_NUMBCO,E1_NUMLIQ,E1_HIST,E1_CHQDEV,E1_SITUACA,E1_PORCJUR,E1_MOEDA,E1_VALOR,E1_TXMOEDA,SE1.R_E_C_N_O_ SE1RECNO, "
        cQuery += "SELECT "
		cQuery += " SUM(CASE WHEN E1_VENCREA <= '"+Dtos(Date()-4)+"' THEN E1_SALDO+E1_SDACRES ELSE 0 END) ATRASOS, "
		cQuery += "SUM(CASE WHEN E1_VENCREA > '"+Dtos(Date()-4)+"' THEN E1_SALDO+E1_SDACRES ELSE 0 END) ABERTOS "
        cQuery += "FROM SE1010 SE1 WITH (NOLOCK) ,FRV010 FRV WITH (NOLOCK), SA1010 SA1 WITH (NOLOCK) WHERE SE1.E1_FILIAL  = '01' "
        cQuery += "AND A1_FILIAL = '  ' AND A1_COD+A1_LOJA ='"+cKeySa1+"'  "
        cQuery += "AND SE1.E1_CLIENTE= A1_COD "
        cQuery += "AND SE1.E1_LOJA= A1_LOJA AND "
        cQuery += "SE1.E1_EMISSAO<='"+Dtos(Date())+"' "
        cQuery += "AND SE1.E1_PREFIXO>='   ' "
        cQuery += "AND SE1.E1_PREFIXO<='ZZZ' "
        cQuery += "AND SE1.E1_SALDO+E1_SDACRES > 0 "
        cQuery += "AND SE1.D_E_L_E_T_<> '*' "
        cQuery += "AND SA1.D_E_L_E_T_ <> '*' "
		cQuery += "AND FRV.D_E_L_E_T_ <> '*' "
        cQuery += "AND FRV.FRV_FILIAL = '  ' "
        cQuery += "AND FRV.FRV_CODIGO = SE1.E1_SITUACA  "
        cQuery += "AND FRV.FRV_CODIGO = SE1.E1_SITUACA  "
        cQuery += "AND FRV.D_E_L_E_T_<>'*' AND SE1.E1_TIPO NOT IN ('AB-','CF-','CS-','FU-','I2-','IM-','IN-','IR-','IS-','PI-','FC-','FE-','NCC')  "
        
		dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),(cAlias),.T.,.T.)
		If !(cAlias)->(Eof())
			aRet[1] := (cAlias)->ABERTOS
			aRet[2] := (cAlias)->ATRASOS
		EndIf
		(cAlias)->(dbCloseArea())

Return(aRet)

Static Function BuscaCond(cCond)

Local cquery     := ""
Local cAlias     := GetNextAlias()
Local cCondPesq  := Replace(SubStr(cCond,1,Len(cCond)-1),"/",",")
Local cRet       := ''
Local lRet       := .F.
Local aArea      := GetArea()

If Empty(cCond)
	Return(.T.)
EndIf

cQuery := "SELECT * FROM SE4010 WHERE E4_FILIAL = '"+xFilial('SE4')+"' AND E4_COND ='"+cCondPesq+"' AND D_E_L_E_T_ = ' ' AND E4_XTPCOND <> 'F' "
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
If !(calias)->(Eof())
	lRet := .T.
EndIf
(cAlias)->(dbCloseArea())
RestArea(aArea)

Return(lRet)

Static Function VerTabs(cNumPv)

Local cTabs := ""
Local cQuery := ""
Local cAlias := GetNextAlias()
Local lFirst := .F.

cQuery := "SELECT "
cQuery += "	C6_ZTABELA TABELA "
cQuery += "	FROM SC5010 SC5, SC6010 SC6, DA0010 DA0 "
cQuery += " WHERE C5_FILIAL = '01' "
cQuery += "	AND C5_FILIAL = C6_FILIAL "
cQuery += "	AND C5_NUM = C6_NUM "
cQuery += "	AND DA0_CODTAB = C6_ZTABELA AND DA0_FILIAL = '  ' "
cQuery += "	AND C5_NUM = '"+cNumPV+"' "
cQuery += "	AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_ = ' ' AND DA0.D_E_L_E_T_ = ' ' "
cQuery += "	GROUP BY C6_ZTABELA "

dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
While !(cAlias)->(Eof())
	cTabs += If(lFirst,'/','') + AllTrim((cAlias)->TABELA)
	(cAlias)->(dbSkip())
	lFirst := .T.
EndDo
(cAlias)->(dbCloseArea())
	
Return(cTabs)

Static Function VerFeiras(cNumPv)

Local cTabs := ""
Local cQuery := ""
Local cAlias := GetNextAlias()
Local nFeiras := 0
Local cRet := ""

cQuery := "SELECT "
cQuery += " count(DA0_CODTAB) FEIRINHAS "
cQuery += "	FROM SC5010 SC5, SC6010 SC6, DA0010 DA0 "
cQuery += " WHERE C5_FILIAL = '01' "
cQuery += "	AND C5_FILIAL = C6_FILIAL "
cQuery += "	AND C5_NUM = C6_NUM "
cQuery += "	AND DA0_CODTAB = C6_ZTABELA AND DA0_FILIAL = '  ' "
cQuery += "	AND C5_NUM = '"+cNumPV+"' "
cQuery += "	AND DA0_XFEIRA = 'S' "
cQuery += "	AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_ = ' ' AND DA0.D_E_L_E_T_ = ' ' "
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
If !(cAlias)->(Eof())
	nFeiras += (cAlias)->FEIRINHAS
EndIf
(cAlias)->(dbCloseArea())
cRet := If(nFeiras > 0, 'Sim','Nao')	

Return(cRet)


Static Function RetTes(cPedido)

Local cTes := ""
Local cQuery := ""
Local cAlias := GetNextAlias()

cQuery := "SELECT STRING_AGG(TES,'/') TES FROM ( "
cQuery += "	SELECT DISTINCT C6_TES TES FROM SC6010 WHERE C6_FILIAL = '01' AND C6_NUM = '"+cPedido+"' AND D_E_L_E_T_ = ' ' "
cQuery += ") AS RESULT "
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
If !(cAlias)->(Eof())
	cTes := (cAlias)->TES
EndIf
(cAlias)->(dbCloseArea())

Return(cTes)

User Function MbLibLb()


If SC5->C5_ZZTPOPE =="04"

	dbSelectArea('ZBG')
	dbSetOrder(1)
	If dbSeek(xFilial("ZBG")+__cUserID)
		If SC5->C5_ZTOTPED > ZBG->ZBG_BONIFI
			MsgInfo('Valor do pedido com valor superior a al็ada liberada.')
			Return(.F.)
		EndIf
	Else
		MsgInfo('Operador sem libera็ใo cadastrada')
		Return(.F.)
	EndIf


EndIf

cLog := Space(100)
nApv := Aviso("Liberaca de Pedido", "Selecione a a็ใo desejada", { "Libera", "Reprova" }, 1)

If nApv == 1
	cApv := FWInputBox('Motivo de Liberacao do Pedido '+SC5->C5_NUM, cLog)
Else
	cRpv := FWInputBox('Motivo de Reprovacao do Pedido '+SC5->C5_NUM, cLog)
EndIf

If nApv == 1 .And. !Empty(cApv)
	RecLock('ZB8',.T.)
	Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
	Replace ZB8->ZB8_NUM With SC5->C5_NUM
	Replace ZB8->ZB8_DATA With Date()
	Replace ZB8->ZB8_RESPON With Trim(UsrFullName())
	Replace ZB8->ZB8_HORA With Time()
	Replace ZB8->ZB8_MSG With cApv
	Replace ZB8->ZB8_DEST With '10'
	MsUnlock('ZB8')
	RecLock('SC5',.F.)
	Replace SC5->C5_ZSTATUS With '10'
	Replace SC5->C5_BLQ With " "
	MsUnlock('SC5')	
	MsgInfo('Pedido '+SC5->C5_NUM+' Aprovado!')
ElseIf nApv == 2 .And. !Empty(cRpv)
	RecLock('ZB8',.T.)
	Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
	Replace ZB8->ZB8_NUM With SC5->C5_NUM
	Replace ZB8->ZB8_DATA With Date()
	Replace ZB8->ZB8_RESPON With Trim(UsrFullName())
	Replace ZB8->ZB8_HORA With Time()
	Replace ZB8->ZB8_MSG With cRpv
	Replace ZB8->ZB8_DEST With '91'
	MsUnlock('ZB8')
	RecLock('SC5',.F.)
	Replace SC5->C5_ZSTATUS With '91'
	MsUnlock('SC5')	
	MsgInfo('Pedido '+SC5->C5_NUM+' Reprovado!')
EndIf


Return()


Static Function MBSimula(cPedido)

	Local nPosOri := oMsNewCrd:NAT

	dbSelectArea('SC5')
	dbSetOrder(1)
	dbSeek(xFilial('SC5')+cPedido)
	U_SmlApv()

	oMsNewCrd:Goto(nPosOri)
	oMsNewCrd:OBROWSE:SetFocus()

Return()

/*Static Function fVwSerasa(cCli)

	Local oButton1
	Local oGroup1
	Local ni
	Static oDlg

 	DEFINE MSDIALOG oDlg TITLE "Consultas Serasa Cliente" FROM 000, 000  TO 350, 750 COLORS 0, 16777215 PIXEL

    @ 001, 000 GROUP oGroup1 TO 156, 373 PROMPT "Consultas Serasa" OF oDlg COLOR 0, 16777215 PIXEL
    @ 159, 334 BUTTON oButton1 PROMPT "Visualizar" SIZE 037, 012 OF oDlg ACTION fView((cAliasSZQ)->REC) PIXEL

	//CRIANDO browser
	cAliasSZQ := GetNextAlias()
	cSql := "SELECT substring(ZQ_DATA,7,2)+'/'+substring(ZQ_DATA,5,2)+'/'+substring(ZQ_DATA,1,4) DATAX,ZQ_HORA HORA ,'' AS	 PEDIDO,ZQ_USUARIO USUARIO, R_E_C_N_O_ REC "
	cSql += "FROM SZQ010 SZQ "
	cSql += "WHERE ZQ_FILIAL = '01'
	cSql += "AND ZQ_CLIENTE = '"+SubStr(cCli,1,6)+"' AND ZQ_LOJA = '"+SubStr(cCli,8,2)+"' AND D_E_L_E_T_ = ' '"

	oBrwSZQ := FWFormBrowse():New()
    oBrwSZQ:SetAlias(cAliasSZQ)
    oBrwSZQ:SetDataQuery()  
    oBrwSZQ:SetQuery(cSql)
    oBrwSZQ:SetOwner(oGroup1)
    oBrwSZQ:DisableDetails()
    oBrwSZQ:DisableReport()
	
    aCampos := {}

    aadd(aCampos, {'DATAX'   , 'Data'    , 'C', 12 , 0, '@!'})
    aadd(aCampos, {'HORA'   , 'Hora'    , 'C', 08, 0, '@!'})
    aadd(aCampos, {'PEDIDO' , 'Pedido'  , 'C', 10, 0, '@!'})
    aadd(aCampos, {'USUARIO', 'Usuแrio' , 'N', 12, 2, '@E 9,999,999.99'})
    aadd(aCampos, {'REC'    , 'Registro', 'N', 12, 0, '@E 9,999,999'})
    
    For nI := 1 To Len( aCampos )
        ADD COLUMN oColumn DATA &( '{ |oBrwSZQ| ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  PICTURE aCampos[nI][6] Of oBrwSZQ
    Next nI

    oBrwSZQ:Activate()

  ACTIVATE MSDIALOG oDlg CENTERED

Return()*/
Static Function fVwSerasa(cCli)

    Local oButton1  := Nil
    Local oGroup1   := Nil
    Local oColumn   := Nil
    Local oBrwZBW   := Nil
    Local cAlias    := GetNextAlias()
    Local cSql      := ""
    Local cCodCli   := ""
    Local cLojaCli  := ""
    Static oDlg

    If "/" $ cCli
        cCodCli  := PadR(AllTrim(SubStr(cCli, 1, At("/", cCli) - 1)), 6)
        cLojaCli := PadR(AllTrim(SubStr(cCli, At("/", cCli) + 1, 2)), 2)
    Else
        MsgAlert("Nao foi possivel identificar o cliente." + CRLF + ;
                 "Valor recebido: [" + cCli + "]", "Serasa")
        Return
    EndIf

    cSql  := " SELECT ZBW_CLIENT, ZBW_LOJA, "
    cSql += "   SUBSTRING(ZBW_DATA, 7, 2) + '/' + "
    cSql += "   SUBSTRING(ZBW_DATA, 5, 2) + '/' + "
    cSql += "   SUBSTRING(ZBW_DATA, 1, 4) AS DATAX, "
    cSql += "   ZBW_HORA, "
    cSql += "   LEN(ZBW_JSON) AS TAMANHO, "
    cSql += "   R_E_C_N_O_ AS REC "
    cSql += " FROM " + RetSqlName("ZBW") + " ZBW "
    cSql += " WHERE ZBW.D_E_L_E_T_ = ' ' "
    cSql += " AND ZBW.ZBW_FILIAL = '" + xFilial("ZBW") + "' "
    cSql += " AND ZBW.ZBW_CLIENT = '" + cCodCli + "' "
    cSql += " AND ZBW.ZBW_LOJA   = '" + cLojaCli + "' "
    cSql += " ORDER BY ZBW_DATA DESC, ZBW_HORA DESC "

    cSql := ChangeQuery(cSql)

    DEFINE MSDIALOG oDlg ;
        TITLE "Consultas Serasa - " + AllTrim(cCodCli) + "/" + AllTrim(cLojaCli) ;
        FROM 000, 000 TO 350, 750 ;
        COLORS 0, 16777215 PIXEL

    @ 001, 000 GROUP oGroup1 TO 156, 373 ;
        PROMPT "Consultas Serasa" OF oDlg COLOR 0, 16777215 PIXEL

    @ 159, 334 BUTTON oButton1 PROMPT "Visualizar" SIZE 037, 012 OF oDlg ;
        ACTION fAbreHtmlSerasa(cAlias) PIXEL

    oBrwZBW := FWFormBrowse():New()
    oBrwZBW:SetAlias(cAlias)
    oBrwZBW:SetDataQuery()
    oBrwZBW:SetQuery(cSql)
    oBrwZBW:SetOwner(oGroup1)
    oBrwZBW:DisableDetails()
    oBrwZBW:DisableReport()

    ADD COLUMN oColumn DATA { |x| (cAlias)->DATAX    } TITLE 'Data'      PICTURE '@!'           OF oBrwZBW
    ADD COLUMN oColumn DATA { |x| (cAlias)->ZBW_HORA } TITLE 'Hora'      PICTURE '@!'           OF oBrwZBW
    ADD COLUMN oColumn DATA { |x| (cAlias)->TAMANHO  } TITLE 'Tam. JSON' PICTURE '@E 9,999,999' OF oBrwZBW
    ADD COLUMN oColumn DATA { |x| (cAlias)->REC      } TITLE 'Registro'  PICTURE '@E 9,999,999' OF oBrwZBW

    oBrwZBW:Activate()

    ACTIVATE MSDIALOG oDlg CENTERED

    If Select(cAlias) > 0
        (cAlias)->(DbCloseArea())
    EndIf

Return

Static Function fAbreHtmlSerasa(cAlias)

    Local cJson   := ""
    Local cHtml   := ""
    Local nRecno  := 0
    Local cArq    := ""
    Local oSerasa := Nil
    Local aArea   := GetArea()

    If Select(cAlias) == 0
        MsgAlert("Browse nao disponivel.", "Serasa")
        Return
    EndIf

    nRecno := (cAlias)->REC

    If Empty(nRecno) .Or. nRecno <= 0
        MsgAlert("Selecione um registro antes de visualizar.", "Serasa")
        Return
    EndIf

    DbSelectArea("ZBW")
    ZBW->(DbGoTo(nRecno))

    If ZBW->(Eof()) .Or. ZBW->(Deleted())
        MsgAlert("Registro nao encontrado.", "Serasa")
        RestArea(aArea)
        Return
    EndIf

    cJson := ZBW->ZBW_JSON
    RestArea(aArea)

    If Empty(cJson) .Or. Len(cJson) < 50
        MsgAlert("JSON vazio ou invalido.", "Serasa")
        Return
    EndIf

    If Left(AllTrim(cJson), 1) == "[" .Or. "[ERROR]" $ cJson .Or. ;
       '"code":"5' $ cJson .Or. '"code":"4' $ cJson
        MsgAlert("Resposta de erro da API:" + CRLF + SubStr(cJson, 1, 200), "Serasa")
        Return
    EndIf

    oSerasa := DevSerasa():New()
    cHtml   := oSerasa:showHTMLPME(cJson)
    FreeObj(oSerasa)

    If Empty(cHtml) .Or. Len(cHtml) < 200
        MsgAlert("Falha ao gerar HTML.", "Serasa")
        Return
    EndIf

    cArq := GetTempPath() + "serasa_rec" + cValToChar(nRecno) + ".html"
    MemoWrite(cArq, cHtml)

    If File(cArq)
        ShellExecute("open", cArq, "", "", 1)
    Else
        MsgAlert("Erro ao salvar:" + CRLF + cArq, "Serasa")
    EndIf

Return

Static function xfBuscaPv(cKeySC5)

Local cGrupoCli := ""
Local aRet := {}
Local cAlias := ""
Local aArea := GetArea()

dbSelectArea('SC5')
dbSetOrder(1)
If dbSeek(cKeySC5)

	dbSelectArea('SA1')
	dbSetOrder(1)
	If SA1->(dbSeek(xFilial('SA1')+SC5->C5_CLIENT+SC5->C5_LOJACLI))
		If !Empty(SA1->A1_GRPVEN)
			cGrupoCli := SA1->A1_GRPVEN
		EndIf
	EndIf
		
	cQuery := "SELECT C5_FILIAL, C5_NUM, C5_XPEDEMP, C5_CLIENT,C5_LOJACLI,A1_NOME,"
	cQuery += "C5_VEND1+(SELECT A3_NOME FROM SA3010 WHERE A3_FILIAL = '  ' AND A3_COD = C5_VEND1 AND D_E_L_E_T_ =' ') VENDEDOR, "
	cQuery += "C5_ZTOTPED,C5_ZSTATUS+' '+ISNULL(C5_ZSTATUS+'-'+(SELECT X5_DESCRI FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND X5_TABELA = 'Z0' AND D_E_L_E_T_ = ' ' AND X5_CHAVE = C5_ZSTATUS),' ') STATUS,"
	cQuery += "C5_ZZTPOPE+'-'+(SELECT rtrim(X5_DESCRI) FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND X5_TABELA = 'DJ' AND X5_CHAVE = C5_ZZTPOPE AND SX5.D_E_L_E_T_= ' ') OPERACAO, "
	cQuery += "A1_GRPVEN, C5_EMISSAO, SC5.R_E_C_N_O_ RECSC5 "
	cQuery += "FROM SC5010  SC5, SA1010 SA1 "
	cQuery += "WHERE C5_FILIAL IN('01','02') "
	cQuery += "AND A1_FILIAL = '  ' AND C5_CLIENT = A1_COD "
	cQuery += "AND C5_LOJACLI = A1_LOJA " 
	If !Empty(cGrupoCli)
		cQuery += "AND A1_GRPVEN = '"+cGrupoCli+"' "
	Else
		cQuery += "AND A1_COD ='"+SC5->C5_CLIENT+"' "
	EndIf
	//cQuery += "AND C5_ZSTATUS !='90' "
	cQuery += "AND C5_NUM !='"+SC5->C5_NUM+"' "
	cQuery += "AND SA1.D_E_L_E_T_ =' ' AND SC5.D_E_L_E_T_= ' ' AND C5_NOTA = '       ' "
	cQuery += "AND C5_EMISSAO >= REPLACE(CONVERT(char(10), GETDATE()-60, 102), '.', '') " //Busca Pedidos em um range de 60 dias.
	cQuery += "ORDER BY C5_EMISSAO DESC "
	
	cAlias := MpSysOpenQuery(cQuery)

	While !(calias)->(Eof())
		aAdd(aRet,{(cAlias)->C5_FILIAL, (calias)->C5_NUM, (calias)->C5_XPEDEMP, (cAlias)->C5_CLIENT,(cAlias)->C5_LOJACLI, (cAlias)->A1_NOME, (cAlias)->VENDEDOR,(cAlias)->C5_ZTOTPED, (cAlias)->STATUS, (cAlias)->OPERACAO, (cAlias)->A1_GRPVEN, (cAlias)->C5_EMISSAO})
		(cAlias)->(dbSkip())
	EndDo

EndIf
RestArea(aArea)

Return(aRet)


Static Function fBrwGrPv(cKeySC5)

default cKeySC5 := " "
Local cquery    := ""
Local cGrupoCli := ""
Local aRet      := {}
Local cAlias    := ""
Local aArea     := GetArea()
Private aCols   := {}
Private aRotina := {}

Private aHeader  :={"Filial", "Pedido", "Total", "Emissใo", "Status", "Opera็ใo"}

If oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOutro] < 1
	MsgInfo('Nใo existem outros pedidos do cliente/grupo na empresa.')
	Return()
EndIf

dbSelectArea('SC5')
dbSetOrder(1)
If dbSeek(cKeySC5)

	dbSelectArea('SA1')
	dbSetOrder(1)
	If SA1->(dbSeek(xFilial('SA1')+SC5->C5_CLIENT+SC5->C5_LOJACLI))
		If !Empty(SA1->A1_GRPVEN)
			cGrupoCli := SA1->A1_GRPVEN
		EndIf
	EndIf
		
	cQuery := "SELECT C5_FILIAL, C5_NUM, C5_XPEDEMP, C5_CLIENT,C5_LOJACLI,A1_NOME,"
	cQuery += "C5_VEND1+(SELECT A3_NOME FROM SA3010 WHERE A3_FILIAL = '  ' AND A3_COD = C5_VEND1 AND D_E_L_E_T_ =' ') VENDEDOR, "
	cQuery += "C5_ZTOTPED,ISNULL(C5_ZSTATUS+'-'+(SELECT X5_DESCRI FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND X5_TABELA = 'Z0' AND D_E_L_E_T_ = ' ' AND X5_CHAVE = C5_ZSTATUS),' ') STATUS,"
	cQuery += "C5_ZZTPOPE+'-'+(SELECT rtrim(X5_DESCRI) FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND X5_TABELA = 'DJ' AND X5_CHAVE = C5_ZZTPOPE AND SX5.D_E_L_E_T_= ' ') OPERACAO, "
	cQuery += "A1_GRPVEN, C5_EMISSAO, SC5.R_E_C_N_O_ RECSC5 "
	cQuery += "FROM SC5010  SC5, SA1010 SA1 "
	cQuery += "WHERE C5_FILIAL IN('01','02') "
	cQuery += "AND A1_FILIAL = '  ' AND C5_CLIENT = A1_COD "
	cQuery += "AND C5_LOJACLI = A1_LOJA " 
	If !Empty(cGrupoCli)
		cQuery += "AND A1_GRPVEN = '"+cGrupoCli+"' "
	Else
		cQuery += "AND A1_COD ='"+SC5->C5_CLIENT+"' "
	EndIf
	//cQuery += "AND C5_ZSTATUS !='90' "
	cQuery += "AND C5_NUM !='"+SC5->C5_NUM+"' "
	cQuery += "AND SA1.D_E_L_E_T_ =' ' AND SC5.D_E_L_E_T_= ' ' AND C5_NOTA = '       ' "
	cQuery += "ORDER BY C5_EMISSAO DESC "
	
	cAlias := MpSysOpenQuery(cQuery)

	While !(calias)->(Eof())
		aAdd(aCols,{ (cAlias)->C5_FILIAL, (calias)->C5_NUM, Transform((calias)->C5_ZTOTPED,'@E 99,999.99'), dtoc(stod((calias)->C5_EMISSAO)), (cAlias)->STATUS, (cAlias)->OPERACAO })
		(cAlias)->(dbSkip())
	EndDo

EndIf
(cAlias)->(dbCloseArea())

	DEFINE MSDIALOG oDlg TITLE OemToAnsi("Pedidos Cliente/Grupo") FROM 0,0 TO 18,85 OF oMainWnd //"Cambio Moedas Contabeis"
	oLbx := RDListBox(0.2, 0.2, 334, 110, aCols, aHeader,{10,10,10,10,10,10})
	
	ACTIVATE DIALOG oDlg CENTERED	

Return()

Static Function fPerfil360(cKeySA1)

default cKeySC5 := " "
Local cquery    := ""
Local cGrupoCli := ""
Local aRet      := {}
Local cAlias    := ""
Local aArea     := GetArea()
Private aCols   := {}
Private aRotina := {}

dbSelectArea('SA1')
dbSetOrder(1)
If dbSeek(cKeySA1)
	CRMA090(,'SA1')
EndIf

RestArea(aArea)

Return()

Static Function fVldPol()

U_MbPol25(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosFilPed], oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed], .T.)

Return()

Static function fView(nRec)
cCadastro := 'Consulta Serasa'
dbSelectArea('SZQ')
dbGOTO(nRec)

AxVisual('SZQ',SZQ->(Recno()),1)

Return()

Static Function MBREGAZIX()
    Local dHoje        := ddatabase
    Local dUltAzix     := Ctod("")
    Local dUltSimples  := Ctod("")
    Local aEstadosSuf  := {"AM","RR","AP","AC","RO","TO"}
	Local nPosOri := oMsNewCrd:NAT
	Local aArea := GetArea()
    // Flags de controle
    Local lRecReceita  := .F.
    Local lRecSintegra := .F.
    Local lRecSimples  := .F.
    Local lRecSuframa  := .F.

    Local cMsgRet      := ""

	dbSelectArea('SA1')
	dbSetOrder(1)
	If dbSeek(xFilial('SA1') + SubStr(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCli],1,6) + SubStr(oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosCli],8,2))
		// ==================================================
		// REGRA 1 - Receita Federal e Sintegra (3 meses)
		// Campo: A1_ZZDTCON
		// ==================================================
		If !Empty(SA1->A1_ZZDTCON)
			dUltAzix := SA1->A1_ZZDTCON
		EndIf

		If Empty(SA1->A1_ZZDTCON) .Or. (dHoje - dUltAzix) > 90

			ProcRegua(2)
			IncProc("Consultando Receita Federal (Azix)...")
			U_MBCONSULT("1", SA1->A1_CGC, SA1->A1_EST)
			lRecReceita := .T.

			IncProc("Consultando Sintegra (Azix)...")
			U_MBCONSULT("3", SA1->A1_CGC, SA1->A1_EST)
			lRecSintegra := .T.
			ProcRegua(0)

		EndIf

		// ==================================================
		// REGRA 2 - Simples Nacional (1 ano)
		// Campo: A1_UDTSIMP
		// ==================================================

		If !Empty(SA1->A1_UDTSIMP)
			dUltSimples := SA1->A1_UDTSIMP
		EndIf

		If Empty(SA1->A1_UDTSIMP) .Or. (dHoje - dUltSimples) > 365 .or. year(SA1->A1_UDTSIMP) < Year(ddatabase)

			ProcRegua(1)
			IncProc("Consultando Simples Nacional (Azix)...")
			U_MBCONSULT("2", SA1->A1_CGC, SA1->A1_EST)
			lRecSimples := .T.
			ProcRegua(0)

		EndIf

		// ==================================================
		// REGRA 3 - Estados com Suframa
		// Campo: A1_EST
		// ==================================================

		If AScan(aEstadosSuf, AllTrim(SA1->A1_EST)) > 0

			ProcRegua(1)
			IncProc("Consultando Suframa...")
			U_MBCONSULT("4", SA1->A1_CGC, SA1->A1_EST)
			lRecSuframa := .T.
			ProcRegua(0)

		EndIf

		// ==================================================
		// MENSAGEM FINAL AO USUมRIO
		// ==================================================

		If lRecReceita
			cMsgRet += "- Receita Federal" + Chr(13)
		EndIf

		If lRecSintegra
			cMsgRet += "- Sintegra" + Chr(13)
		EndIf

		If lRecSimples
			cMsgRet += "- Simples Nacional" + Chr(13)
		EndIf

		If lRecSuframa
			cMsgRet += "- Suframa" + Chr(13)
		EndIf

		If Empty(cMsgRet)
			MsgInfo("Nenhuma consulta foi necessแria para este cliente.", "Valida็ใo de Consultas")
		Else
			MsgInfo("As seguintes consultas foram realizadas:" + Chr(13) + Chr(13) + cMsgRet, ;
					"Valida็ใo de Consultas")
		EndIf

	Endif

	If  dHoje - SA1->A1_UDTSIMP <= 365 .and. year(SA1->A1_UDTSIMP) >= Year(ddatabase);
	.and. (dHoje - SA1->A1_ZZDTCON) <= 90
	
		//If retcodusr() == "000060"
		oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosOK] := "40"
		oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosObs] := "OK"  
		//EndIf

	EndIf

	RestArea(aArea)

	oMsNewCrd:Goto(nPosOri)
	oMsNewCrd:OBROWSE:SetFocus()

Return
