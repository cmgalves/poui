#Include "Protheus.ch"
#Include "Topconn.ch"
#INCLUDE "FWPrintSetup.ch"
#INCLUDE "RptDef.ch"

#define PAD_LEFT	0
#define PAD_RIGHT	1
#define PAD_CENTER	2




User Function MbAgrpPv()

	local aSize     	:= 	FWGetDialogSize( oMainWnd )
	local cCabecalho	:= 	"Agrupamento de Pedidos - "+SC5->C5_NUM
	local lOK       	:= 	.F.
	local xcNumDe   	:= 	Space(9)
	local xcNumTe   	:= 	Space(9)
	local lInvert   	:= 	.F.
	local aCampos 		:= {{"OK","",""},{"FILIAL","","Filial"},{"PEDIDO","","Pedido"},{"DTEMISSAO","","Emissão"},{"NUMAFV","","Num.Guarani"},{"CLIENTE","","Cliente"},{"LOJA","","Loja"},{"NOMCLI","","Nome"},{"RCA","","RCA"},{"VALOR","","Valor","@E 999,999,999.99"},{"STATUS","","Status"},{"TPOP","","Operacao"},{"LOG","","Log"}}
	private cArqOP
	Private xaAlias 	:= { {Alias()},{"SC5"}}
	Private xcQuery		:=	""
	Private xcR			:=	Char(13) + Char(10)
	Private aCores		:=	{}
	private cMarca    	:= 	""
	Private cGrupocli   := ""
	private oDlg, oObserv, oMarkF

	//Marck Browse Linha.
	aStrut := {}

	dbSelectArea('SA1')
	dbSetOrder(1)
	If SA1->(dbSeek(xFilial('SA1')+SC5->C5_CLIENT+SC5->C5_LOJACLI))
		If !Empty(SA1->A1_GRPVEN)
			cGrupoCli := SA1->A1_GRPVEN
			cCabecalho += "  "+SA1->A1_NOME
		EndIf
	EndIf

	Aadd( aStrut , { "OK"   	, "C" , 02 , 0 } )
	Aadd( aStrut , { "FILIAL"	, "C" , 02 , 0 } )
	Aadd( aStrut , { "PEDIDO"	, "C" , 06 , 0 } )
	Aadd( aStrut , { "DTEMISSAO", "D" , 08 , 0 } )
	Aadd( aStrut , { "NUMAFV"	, "C" , 15 , 0 } )
	Aadd( aStrut , { "CLIENTE"  , "C" , 06 , 0 } )
	Aadd( aStrut , { "LOJA"		, "C" , 02 , 0 } )
	Aadd( aStrut , { "NOMCLI"	, "C" , 60 , 0 } )
	Aadd( aStrut , { "RCA"      , "C" , 20 , 0 } )
	Aadd( aStrut , { "VALOR" 	, "N" , 12 , 2 } )
	Aadd( aStrut , { "STATUS"  	, "C" , 50 , 0 } )
	Aadd( aStrut , { "TPOP"  	, "C" , 30 , 0 } )
	Aadd( aStrut , { "LOG"  	, "C" , 100 , 0 } )
	Aadd( aStrut , { "LEG"    	, "N" , 12 , 0 } )
	Aadd( aStrut , { "RECNOC5"  , "N" , 20 , 0 } )

	cArqOP := CriaTrab(aStrut)

	If select("XTIT") > 0
		XTIT->(dbclosearea())
	Endif

	dbUseArea(.T.,,cArqOP,"XTIT",.F.,.F.)

// ******************** Monta query para selecao de dados no banco
	cMarca := XTIT->(GetMark())
	Processa( { || xfBuscaPv() })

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

	//@ (oDlg:nHeight/2)-88, 005 SAY oSay1 PROMPT "Titulo De"  SIZE 60, 15 OF oDlg COLORS 0, 16777215 FONT oFont20 PIXEL
	//@ (oDlg:nHeight/2)-80, 005 MSGET  oObserv VAR xcNumDe	 SIZE 60,015  OF oDlg FONT oFont20 PIXEL

	//@ (oDlg:nHeight/2)-88, 91 SAY oSay1 PROMPT "Titulo Ate"  SIZE 60, 15 OF oDlg COLORS 0, 16777215 FONT oFont20 PIXEL
	//@ (oDlg:nHeight/2)-80, 91 MSGET  oObserv VAR xcNumTe	 SIZE 60,015  OF oDlg FONT oFont20 PIXEL

	//@ (oDlg:nHeight/2)-80, 250 BUTTON "Filtrar" SIZE 060, 017 PIXEL OF oDlg ACTION (xfBuscar(xcNumDe, xcNumTe))

	Activate MsDialog oDlg ON INIT EnchoiceBar(oDlg,{|| Processa( {||GrvLink(cMarca),oDlg:End()})},{|| lOK := .F., oDlg:End()},,@aButtons) Centered
	// ACTIVATE MSDIALOG oDlg ON INIT EnchoiceBar(oDlg,{||lOK:=.T., Alert(                },{||           , oDlg:End()},,@aButtons)
//

Return()

Static Function GrvLink(cMarca)

Local cLink := ""
Local aArea := GetArea()
Local nRecSC5 := SC5->(Recno())

XTIT->(dbGoTop())

While !(XTIT->(EOF()))

	If alltrim(XTIT->OK) != cMarca
		dbSelectArea('ZZL')
		dbSetOrder(2)
		If dbSeek(xFilial('ZZL')+XTIT->FILIAL+XTIT->PEDIDO)
			RecLock('ZZL',.F.)
			ZZL->(DBDelete())
			MsUnLock('ZZL')
			dbSelectArea('SC5')
			dbSetOrder(1)
			If dbSeek(XTIT->FILIAL+XTIT->PEDIDO)
				RecLock('SC5',.F.)
				Replace SC5->C5_ZLINK With Space(6)
				MsUnlock('SC5')
			EndIf
		EndIf
		SC5->(dbGoto(nRecSC5))
		XTIT->(dbSkip())
		Loop
	endIf

	dbSelectArea('ZZL')
	dbSetOrder(2)
	If dbSeek(xFilial('ZZL')+SC5->C5_FILIAL+SC5->C5_NUM)
		cLink := ZZL->ZZL_LINK
		dbSelectArea('ZZL')
		dbSetOrder(2)
		If !dbSeek(xFilial('ZZL')+XTIT->FILIAL+XTIT->PEDIDO)
			RecLock('ZZL',.T.)
			Replace ZZL->ZZL_LINK With cLink
			Replace ZZL->ZZL_KEYSC5 With XTIT->FILIAL+XTIT->PEDIDO
			Replace ZZL->ZZL_LOG With "Pedido Adicionado no link em "+Dtoc(Date())+" "+Time()+" Por "+cUserName+" no computador "+GetComputerName()
			MsUnlock('ZZL')
			dbSelectArea('SC5')
			dbSetOrder(1)
			If dbSeek(ZZL->ZZL_KEYSC5)
				RecLock('SC5',.F.)
				Replace SC5->C5_ZLINK With cLink
				MsUnlock('SC5')
			EndIf
		EndIf
	Else
		cLink := GetSXENum('ZZL','ZZL_LINK')
		ConfirmSx8()
		RecLock('ZZL',.T.)
		Replace ZZL->ZZL_LINK With cLink
		Replace ZZL->ZZL_KEYSC5 With SC5->C5_FILIAL+SC5->C5_NUM
		Replace ZZL->ZZL_LOG With "Pedido Master Adicionado em "+Dtoc(Date())+" "+Time()+" Por "+cUserName+" no computador "+GetComputerName()
		MsUnlock('ZZL')
		RecLock('SC5',.F.)
		Replace SC5->C5_ZLINK With cLink
		MsUnlock('SC5')
		
		RecLock('ZZL',.T.)
		Replace ZZL->ZZL_LINK With cLink
		Replace ZZL->ZZL_KEYSC5 With XTIT->FILIAL+XTIT->PEDIDO
		Replace ZZL->ZZL_LOG With "Pedido Adicionado no link em "+Dtoc(Date())+" "+Time()+" Por "+cUserName+" no computador "+GetComputerName()
		MsUnlock('ZZL')
		dbSelectArea('SC5')
		dbSetOrder(1)
		If dbSeek(ZZL->ZZL_KEYSC5)
			RecLock('SC5',.F.)
			Replace SC5->C5_ZLINK With cLink
			MsUnlock('SC5')
		EndIf

	EndIf

	XTIT->(dbSkip())
	SC5->( dbGoto(nRecSC5) )

EndDo

RestArea(aArea)
SC5->( dbGoto(nRecSC5) )

MsgInfo("Processo Finalizado")

Return()

Static function xfBuscaPv()
	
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
cQuery += "ORDER BY C5_EMISSAO DESC "

if select("XTT") > 0
	XTT->(dbclosearea())
endif

//Gera o Arquivo de Trabalho
TcQuery StrTran(cQuery,xcR,"") New Alias XTT

XTT->(dbGoTop())
While !(XTT->(EOF()))

	dbSelectArea("XTIT")
	RecLock("XTIT",.T.)
	
	dbSelectArea('ZZL')
	dbSetOrder(2)
	If dbSeek(xFilial('ZZL')+XTT->C5_FILIAL+XTT->C5_NUM)
		XTIT->OK :=	 cMarca
		XTIT->LOG := ZZL->ZZL_LOG
	Else
		XTIT->OK :=	 ''
	EndIF

	//XTIT->OK   			:=	''//iif(empty(XTT->E1_NUMBCO), cMarca, '')
	XTIT->FILIAL   		:=	XTT->C5_FILIAL
	XTIT->PEDIDO    	:=	XTT->C5_NUM
	XTIT->DTEMISSAO 	:=	stod(XTT->C5_EMISSAO)
	XTIT->NUMAFV    	:=	XTT->C5_XPEDEMP
	XTIT->CLIENTE 		:=	XTT->C5_CLIENT
	XTIT->LOJA 			:=	XTT->C5_LOJACLI
	XTIT->NOMCLI 		:=	XTT->A1_NOME
	XTIT->RCA       	:=	XTT->VENDEDOR
	XTIT->VALOR 		:=	XTT->C5_ZTOTPED
	XTIT->STATUS 		:=	XTT->STATUS
	XTIT->TPOP          := XTT->OPERACAO
	XTIT->RECNOC5 		:=	XTT->RECSC5
	XTIT->LEG := 0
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

User Function MbLinkPv(cKeySC5)

Local clink   := ""
Local cNumPed := ""
Local cAlias  := ""
Local cQuery  := ""
Local aArea   := GetArea()

dbSelectArea('SC5')
dbSetOrder(1)
If dbSeek(cKeySC5)
	cLink := SC5->C5_ZLINK
	cNumPed := SC5->C5_NUM
EndIF

cQuery := "SELECT STRING_AGG( SUBSTRING(ZZL_KEYSC5,1,2)+'-'+SUBSTRING(ZZL_KEYSC5,3,6) ,'/') LINKS FROM ZZL010 "
cQuery += "WHERE ZZL_FILIAL = '  ' AND D_E_L_E_T_ =' ' "
cQuery += " AND ZZL_LINK = '"+cLink+"' AND ZZL_KEYSC5 !='"+cKeySC5+"' "
cAlias := MpSysOpenQuery(cQuery)
If!(cAlias)->(Eof())
	cLink := (cAlias)->LINKS
EndIf
(cAlias)->(dbCloseArea())
RestArea(aArea)

//MsgInfo(cLink,'Pedidos Relacionados')
Return(cLink)


User Function BrwGrPv(cKeySC5)

Local cquery     := ""
default cKeySC5 := " "
Private aCols    := {}
Private aRotina  := {}
Private aHeader  :={"Filial", "Pedido", "Total", "Emissão", "Status", "Operação"}

dbSelectArea('SC5')
dbSetOrder(1)
If dbSeek(cKeySC5)
	If Empty(SC5->C5_ZLINK)
		MsgInfo('Pedido não agrupado a nenhum outro.')
		Return()
	Else
		cNumLink := SC5->C5_ZLINK
	EndIf
Else
	MsgInfo('Pedido não encontrado',cKeySC5)
	Return()
EndIf

cQuery := "SELECT C5_FILIAL FILIAL, C5_NUM PEDIDO, C5_ZTOTPED TOTAL, C5_EMISSAO EMISSAO, "
cQuery += "C5_ZSTATUS+'-'+(SELECT rtrim(X5_DESCRI) FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND  X5_TABELA = 'Z0' AND X5_CHAVE = C5_ZSTATUS AND SX5.D_E_L_E_T_  =' ') STATUS, " 
cQuery += "C5_ZZTPOPE+'-'+(SELECT rtrim(X5_DESCRI) FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND X5_TABELA = 'DJ' AND X5_CHAVE = C5_ZZTPOPE AND SX5.D_E_L_E_T_= ' ')OPERACAO "
cQuery += "FROM SC5010 WHERE C5_FILIAL IN('01','02') AND D_E_L_E_T_ = ' ' "
cQuery += "AND C5_FILIAL+C5_NUM IN( "
cQuery += "SELECT ZZL_KEYSC5  "
cQuery += "	FROM ZZL010 "
cQuery += "	WHERE ZZL_FILIAL = '  ' "
cQuery += "	AND ZZL_LINK = '"+cNumLink+"'  "
cQuery += "	AND D_E_L_E_T_ = ' ' "
cQuery += ")"
cAlias := MpSysOpenQuery(cQuery)

While !(calias)->(Eof())
	aAdd(aCols,{(cAlias)->FILIAL, (cAlias)->PEDIDO, Transform((calias)->TOTAL,'@E 99,999.99'), dtoc(stod((calias)->EMISSAO)), (cAlias)->STATUS, (calias)->OPERACAO})
	(cAlias)->(dbSkip())
EndDo
(cAlias)->(dbCloseArea())

	DEFINE MSDIALOG oDlg TITLE OemToAnsi("Pedidos Relacionados") FROM 0,0 TO 18,85 OF oMainWnd //"Cambio Moedas Contabeis"
	oLbx := RDListBox(0.2, 0.2, 334, 110, aCols, aHeader,{10,10,10,10,10,10})
	
	ACTIVATE DIALOG oDlg CENTERED	

Return()



UsrRetGrp(Nil,cCodUser)
