#Include "Protheus.ch"
#Include "Topconn.ch"

User Function FA750BRW()
Local aRet := {}

aAdd( aRet,	{ "Libera Pgto em Lote MB","U_MbLibSE2()", 0 , 4}) 

Return(aRet)

User Function MbLibSE2()

local aSize     	:= 	FWGetDialogSize( oMainWnd )
local cCabecalho	:= 	"Liberação de pagamentos MB"
local lOK       	:= 	.F.
local xcNumDe   	:= 	Space(9)
local xcNumTe   	:= 	Space(9)
local lInvert   	:= 	.F.
local aCampos 		:= {{"OK","",""},{"PREFIXO","","Prefixo"},{"NUMERO","","Número"},{"PARCELA","","Parcela"},{"VALOR","","Valor","@E 999,999,999.99"},{"TIPO","","Tipo"},{"NATUREZ","","Natureza"},{"FORNECE","","Fornecedor"},{"EMISSAO","","Emissão"},{"VENCTO","","Vencimento"} }
private cArqOP
Private xaAlias 	:= { {Alias()},{"SE2"}}
Private xcQuery		:=	""
Private xcR			:=	Char(13) + Char(10)
Private aCores		:=	{}
private cMarca    	:= 	""
Private cGrupocli   := ""
private oDlg, oObserv, oMarkF
//prefixo, numero, parcela, valor, tipo, natureza, fornecedor, emissao, vencto

//Marck Browse Linha.
aStrut := {}
Private dDataAte := Date()
Private dDataDe := Date()

If !InfParam()
    MsgInfo('Ação cancelada.')
    Return(.F.)
EndIf

aadd(aStrut, {"OK"      , "C", 02, 0})
aadd(aStrut, {"PREFIXO" , "C", 03, 0})
aadd(aStrut, {"NUMERO"  , "C", 09, 0})
aadd(aStrut, {"PARCELA" , "C", 05, 0})
aadd(aStrut, {"VALOR"   , "N", 12, 2})
aadd(aStrut, {"TIPO"    , "C", 06, 0})
aadd(aStrut, {"NATUREZ", "C", 10, 0})
aadd(aStrut, {"FORNECE" , "C", 60, 0})
aadd(aStrut, {"EMISSAO" , "D", 08, 0})
aadd(aStrut, {"VENCTO"  , "D", 08, 0})
aadd(aStrut, {"LEG"     , "N", 15, 0})
aadd(aStrut, {"RECNOE2" , "N", 20, 0})

cArqOP := CriaTrab(aStrut)

If select("XTIT") > 0
	XTIT->(dbclosearea())
Endif

dbUseArea(.T.,,cArqOP,"XTIT",.F.,.F.)

// ******************** Monta query para selecao de dados no banco
cMarca := XTIT->(GetMark())
Processa( { || xfBuscaE2() })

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

Activate MsDialog oDlg ON INIT EnchoiceBar(oDlg,{|| Processa( {||GrvTitSE2(cMarca),oDlg:End()})},{|| lOK := .F., oDlg:End()},,@aButtons) Centered

Return()

Static function xfBuscaE2()
	
cQuery := "SELECT E2_PREFIXO PREFIXO, E2_NUM NUMERO, E2_PARCELA PARCELA, E2_VALOR VALOR, E2_TIPO TIPO, E2_NATUREZ NATUREZ, E2_FORNECE+ E2_LOJA+' '+ E2_NOMFOR FORNECE,"
cQuery += "E2_EMISSAO EMISSAO, E2_VENCREA VENCTO, SE2.R_E_C_N_O_ REC "
cQuery += "FROM SE2010 SE2 "
cQuery += "WHERE E2_FILIAL = '"+xFilial('SE2')+"' "
cQuery += "AND E2_DATALIB = '        ' "
cQuery += "AND SE2.D_E_L_E_T_= ' ' "
cQuery += "AND E2_VENCREA >='"+Dtos(dDataDe)+"' AND E2_VENCREA <='"+Dtos(dDataAte)+"' "
cQuery += "ORDER BY E2_VENCREA, E2_FORNECE "

if select("XTT") > 0
	XTT->(dbclosearea())
endif

//Gera o Arquivo de Trabalho
TcQuery StrTran(cQuery,xcR,"") New Alias XTT

XTT->(dbGoTop())
While !(XTT->(EOF()))

	dbSelectArea("XTIT")
	RecLock("XTIT",.T.)
	XTIT->OK :=	 ''
    XTIT->PREFIXO := XTT->PREFIXO
    XTIT->NUMERO := XTT->NUMERO
    XTIT->PARCELA := XTT->PARCELA
    XTIT->VALOR := XTT->VALOR
    XTIT->TIPO := XTT->TIPO
    XTIT->NATUREZ := XTT->NATUREZ
    XTIT->FORNECE := XTT->FORNECE
    XTIT->EMISSAO := stod(XTT->EMISSAO)
    XTIT->VENCTO := stod(XTT->VENCTO)
    XTIT->RECNOE2 := XTT->REC
	XTIT->LEG := 0

	dbSelectArea("XTT")
	XTT->(dbSkip())
Enddo

XTT->(dbCloseArea())
XTIT->(dbGoTop())

Return()

Static Function InfParam()
/*----------------------*/
Local aParamBox := {}
Local aRet    	:= {}
aAdd(aParamBox,{1,"Vencimento De"  ,Ctod(Space(8)),"","","","",50,.T.}) // Tipo data
aAdd(aParamBox,{1,"Vencimento Ate"  ,Ctod(Space(8)),"","","","",50,.T.}) // Tipo data

If ParamBox(aParamBox,"",@aRet)
	dDataDe := aRet[1]
	dDataAte := aRet[2]
Else
    Return (.F.)
Endif   

Return(.T.)

Static Function GrvTitSE2(cMarca)

Local cLink := ""
Local aArea := GetArea()

ProcRegua(0)

XTIT->(dbGoTop())

While !(XTIT->(EOF()))


	If alltrim(XTIT->OK) != cMarca
		XTIT->(dbSkip())
		Loop
	EndIf

    dbSelectArea('SE2')
    SE2->( dbGoto( XTIT->RECNOE2) )
    
    IncProc('Verificando Titulo '+SE2->E2_NUM+' '+SE2->E2_NOMFOR)

    RecLock('SE2',.F.)
    Replace SE2->E2_DATALIB With Date()
    Replace SE2->E2_STATLIB With "03"
    Replace SE2->E2_USUALIB With FwGetUserName(RetCodUsr())
    MsUnlock('SE2')

	XTIT->(dbSkip())

EndDo

RestArea(aArea)

MsgInfo("Processo Finalizado")

Return()
