#Include "RwMake.ch"
#Include "Protheus.ch"
#Include "Topconn.ch"
/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºPrograma  ³M460MARK  ºAutor  ³Cassiano G. Ribeiro º Data ³  06/04/10   º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Ponto de Entrada para execução de validação dos pedidos    º±±
±±º          ³ a serem faturados. Utilizado para inclusao do tratamento deº±±
±±º          ³ restrição de volumes.                                      º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºUso       ³ P10-MB                                                     º±±
±±ÈÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
*/
User Function M460MARK()

	Local aArea		:=	GetArea()

	Local aAreaSB1	:=	SB1->(GetArea())
	Local aAreaSC5	:=	SC5->(GetArea())
	Local aAreaSC9	:=	SC9->(GetArea())
	Local aAreaSC6	:=	SC6->(GetArea())
	Local cAlias	:=	''
	Local _cPedAnt  :=	'' 
	Local xlRet		:=	.T.

	Local cQuery    := ''
	Local cAliasQry := ''
	Local cMensagem := ''
	Local cSolucao  := 'Solicite Alteração do Status do(s) Pedido(s) para o 60.'
	Local nReg      := 0

	Local nAtual := 0

	Private _nCalc		:= 0
	Private lRestricao	:= .F.
	Private nRestricao	:= 0

	Public __aQuebraIt	:= {}

	IF UPPER(ALLTRIM(FUNNAME()))$ "MATA460A|MATA460B"
		xlRet	:=	xsfNotas()
	EndIF


	/* Bloqueio de Geração da Nota Fiscal, Caso a Carga Tiver Algum Pedido SEM Estar no Status 60 (Liberado - Logística). 
		Dev : João Pedro Baldasso - 12/09/2025 - À Pedido de Maria Cristina e Lucilene Boneti. */
	cQuery := " SELECT DISTINCT C9_FILIAL AS 'FILIAL', C9_PEDIDO AS 'PEDIDO', C5_ZSTATUS AS 'STATUS', C5_ZMENSTA AS 'DESCRICAO', C9_NFISCAL AS 'NFISCAL', C9_CARGA AS 'COD_CARGA', " + CRLF
	cQuery += " 	C9_DATALIB AS 'DATA' FROM SC9010 SC9 WITH (NOLOCK)		  																									   " + CRLF
	cQuery += " 		INNER JOIN SC5010 SC5 WITH (NOLOCK) ON SC5.C5_FILIAL = SC9.C9_FILIAL AND SC5.C5_NUM = SC9.C9_PEDIDO                    									   " + CRLF
	cQuery += "					AND SC5.C5_ZCARGA = SC9.C9_CARGA 																												   " + CRLF                                                                                       

	cQuery += "	WHERE SC9.D_E_L_E_T_ = ''  AND SC9.C9_NFISCAL = '' AND SC5.D_E_L_E_T_ = ''     						                           									   " + CRLF
	cQuery += " AND   SC5.C5_ZSTATUS <> '60' AND SC5.C5_NOTA = ''                                                                              									   " + CRLF  
	cQuery += " AND   SC9.C9_CARGA = '" + SC9->C9_CARGA + "'                                                                                  									   " + CRLF

	cQuery += "		ORDER BY SC9.C9_DATALIB DESC, SC9.C9_CARGA, SC9.C9_PEDIDO                                                                  									   "  

	TCQuery cQuery New Alias 'QrySC9'

	Count To nReg 
    QrySC9->(DBGoTop())

	cMensagem := 'Existem Pedido(s) Nesta Carga que não estão no Status 60 (Liberado - Logística)' + CRLF + CRLF
	cMensagem += '<b>Pedido(s) : </b>' + SC9->C9_PEDIDO + ' / Status : ' + STATUS + ' - ' + AllTrim(DESCRICAO)

	IF nReg > 0
		Help(, , 'Pedido(s) com Status Diferente de 60 (Liberado - Logística)', , cMensagem, 1, 0, , , , , , {cSolucao})
		xlRet := .F.
	EndIF
      
    QrySC9->(DBCloseArea())

	/*FwMsgRun(NIL, {|| U_MBTcprod() }, 'Transferências de Produtos', 'Realizando Transferências de Estoque dos Produtos...') */

	RestArea(aAreaSC5)
	RestArea(aAreaSB1)
	RestArea(aArea)

Return(xlRet)


/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºPrograma  ³AJUSTSC9  ºAutor  ³Cassiano G. Ribeiro º Data ³  11/05/10   º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Ajusta SC9 caso haja restricao de volumes.                 º±±
±±º          ³ MATA460A                                                   º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºUso       ³ P10-PMB                                                    º±±
±±ÈÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
*/
Static Function AjustSC9()

Local aAreaSC9 	:= SC9->(GetArea())
Local aPedidos	:= {}//Pedidos Marcados
Private _nCalc	:= 0
Private nQtdAnte:= 0
Private nQuebra	:= 0
Private nQtdLib1:= 0
Private nQtdLib2:= 0
Private nAux	:= 0
Private cItemAlt:= ""
Private aQtNewIt:= {}
//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³Guarda os pedidos marcados³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
DbSelectArea("SC9")
SC9->(dbGoTop())
While SC9->(!EOF())
	If (ParamIXB[2] == .F. .And. SC9->C9_OK == ParamIXB[1]) .Or. (ParamIXB[2] == .T. .And. SC9->C9_OK <> ParamIXB[1])
		AADD(aPedidos,{SC9->C9_PEDIDO,SC9->C9_CLIENTE,SC9->C9_LOJA})
	EndIf
	SC9->(dbSkip())
EndDo
//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³Monta SC9 caso necessario³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
For nI := 1 to Len(aPedidos)
	U_MontSC9(aPedidos[nI,1],.T.)
Next nI
RestArea(aAreaSC9)
Return


Static Function xsfNotas()
Local xcNomUser	:=	''
Local xcQuery	:=	""
Local xcR		:=	Char(13) + Char(10)

xcQuery += xcR + 	"	SELECT  "
xcQuery += xcR + 	"		E1_CLIENTE, E1_LOJA, SUM(E1_SALDO) E1_SALDO  "
xcQuery += xcR + 	"	FROM  "
xcQuery += xcR + 	"		 SE1010 F  "
xcQuery += xcR + 	"	WHERE  "
xcQuery += xcR + 	"		F.D_E_L_E_T_ = '' AND  "
xcQuery += xcR + 	"		E1_TIPO NOT IN ('RA ', 'NCC') AND   "
xcQuery += xcR + 	"		E1_CLIENTE = '" + SC9->C9_CLIENTE + "' AND "
xcQuery += xcR + 	"		E1_LOJA = '" + SC9->C9_LOJA + "' AND "
xcQuery += xcR + 	"		E1_FILIAL = '01'  AND  "
xcQuery += xcR + 	"		CONVERT(DATETIME,E1_VENCREA,103) - GETDATE() < -1  "
xcQuery += xcR + 	"	GROUP BY  "
xcQuery += xcR + 	"		E1_CLIENTE, E1_LOJA  "

//Gera um arquivo com a query acima.
MemoWrite("M460MARK BLOQUEIA NOTA.SQL",xcQuery)

if select("XTT") > 0
	XTT->(dbclosearea())
endif

//Gera o Arquivo de Trabalho
TcQuery StrTran(xcQuery,xcR,"") New Alias XTT

XTT->(dbGoTop())

XTT->(dbCloseArea())

Return .T.

