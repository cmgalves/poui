#Include "Protheus.ch"
#include "FOLDER.ch"
#include "TopConn.ch"
#include "Colors.ch"   
#include "Font.ch"

#DEFINE CGETFILE_TYPE GETF_LOCALHARD
/*---------------------
TRANSFERENCIA MANUAL DE ARMAZEM
ROTINA PARA TRANSFERIR ITENS DO ARMAZEM 04 (SUCATA) PARA OUTRO
-----------------------*/

/*---------------------*/
User Function TRANSFSUC()
/*---------------------*/

MostraTela()

Return

/*-------------------------*/
Static Function MostraTela()
/*-------------------------*/
Local cLinhaOk		:= "AllwaysTrue"    // Funcao executada para validar o contexto da linha atual do aCols
Local cTudoOk		:= "AllwaysTrue"    // Funcao executada para validar o contexto geral da MsNewGetDados (todo aCols)
Local cIniCpos		:= ""               // Nome dos campos do tipo caracter que utilizarao incremento automatico.
Local nFreeze		:= 000              // Campos estaticos na GetDados.
Local nMax			:= 999              // Numero maximo de linhas permitidas. Valor padrao 99
Local cCampoOk		:= "AllwaysTrue"    // Funcao executada na validacao do campo
Local cSuperApagar	:= ""               // Funcao executada quando pressionada as teclas <Ctrl>+<Delete>
Local cApagaOk		:= "AllwaysTrue"    // Funcao executada para validar a exclusao de uma linha do aCols
Local nOpc			:= GD_UPDATE+GD_DELETE
Local aCols			:= {}
Local nX
Local X
// Private oGetD
Private _oDlgImp // Dialog Principal
Private nQuant		:= 0
Private aItens		:= {}//1		2			3		  4            5            6          7          8			9		10
PRIVATE lDel		:= .F.
Private VISUAL		:= .F.
Private INCLUI		:= .T.
Private ALTERA		:= .F.
Private DELETA		:= .F.
Private _cArmDe		:= ""
Private _cArmPara	:= ""
Private _cProdDe	:= ""
Private _cProdAte	:= ""
Private _cProdDes   := ""
Private _dValidade	
Private nPosITEM
Private nPosCOD 
Private nPosDESCRI 
Private nPosUM 
Private nPosLOCAL 
Private nPosLOCALIZ
Private nPosNUMSERI
Private nPosLOTECTL
Private nPosNUMLOTE
Private nPosDTVALID 
Private nPosPOTENCI
Private nPosQUANT
Private nPosQTSEGUM
Private nPosESTORNO 
Private nPosNUMSEQ
Private nPosITEMGRD
Private nPosCODLAN
Private nPosCODPara
Private nPosNserie
pRIVATE nPosQUANTD
Private aCpos		:= {"D3_COD","D3_DESCRI","D3_UM","D3_LOCAL","D3_LOCALIZ","D3_COD","D3_DESCRI","D3_UM","D3_LOCAL","D3_LOCALIZ","D3_NUMSERI","D3_LOTECTL","D3_NUMLOTE","D3_DTVALID","D3_QUANT","D3_QTSEGUM","D3_QUANT","B1_ZFORLIN","B1_MSBLQL"}
//Private aAlter		:= {"D3_COD","D3_DESCRI","D3_UM","D3_LOCAL","ENDEORI","D3_COD","D3_DESCRI","D3_UM","LOCALPARA","ENDEPARA","D3_LOTECTL","D3_NUMLOTE","D3_DTVALID","D3_QUANT","D3_QTSEGUM"}
Private aAlter		:= {""}
Private aColsPad    := {}

nPosCOD 	:= 1 
nPosDESCRI 	:= aScan(aCpos,"D3_DESCRI") 
nPosUM 		:= aScan(aCpos,"D3_UM") 
nPosLOCALDE	:= 4 
nPosENDEORI	:= 5
nPosCODPara := 6
nPosLOCALPAR:= 9
nPosENDEPARA:= 10
nPosLOTECTL	:= aScan(aCpos,"D3_LOTECTL")
nPosNUMLOTE	:= aScan(aCpos,"D3_NUMLOTE")
nPosDTVALID := aScan(aCpos,"D3_DTVALID")
nPosQUANT	:= aScan(aCpos,"D3_QUANT")
nPosQTSEGUM	:= aScan(aCpos,"D3_QTSEGUM")
nPosNserie	:= aScan(aCpos,"D3_NUMSERI") 
nPosQUANTD	:= 17

_cAlias := Alias()
_nRecno := Recno()
_nIndex := IndexOrd()
nUsado	:= 0
aHeader	:= {}
//Aadd(aHeader , {" ","cMostra", "@BMP", 2, 0, ".F." ,""    , "C", "", "V" ,"" , "" ,""} )
DbSelectArea("SX3")
SX3->(DbSetOrder(2)) // Campo
For X := 1 to Len(aCpos)	
	If SX3->(DbSeek(aCpos[X]))
		nUsado++
		Aadd(aHeader,{AllTrim(X3Titulo()),;
		SX3->X3_CAMPO		,;
		SX3->X3_PICTURE		,;
		SX3->X3_TAMANHO		,;
		SX3->X3_DECIMAL		,;
		''					,;
		''					,;
		SX3->X3_TIPO		,;
		SX3->X3_F3			,;
		SX3->X3_CONTEXT		,;
		SX3->X3_CBOX		,;
		SX3->X3_RELACAO		,;
		''					,;
		"A"					,;
		SX3->X3_VLDUSER		,;
		SX3->X3_PICTVAR		,;
		''					})
	Endif
Next X

aCols:=Array(1,nUsado+1)
DbSelectArea("SX3")
SX3->(DbSetOrder(2)) // Campo
nUsado:=0
For nX := 1 to Len(aCpos)
	If aCpos[nX] == "LOCALDE" .or. aCpos[nX] == "LOCALPARA"
		nUsado				:= nUsado+1
		aCOLS[1][nUsado]	:= SPACE(3)
	ElseIf aCpos[nX] == "ENDEORI" .or. aCpos[nX] == "ENDEPARA"
		nUsado				:= nUsado+1
		aCOLS[1][nUsado]	:= SPACE(15)
	ElseIf SX3->(DbSeek(aCpos[nX]))
		nUsado:=nUsado+1
		If X3_TIPO == "C"
			aCOLS[1][nUsado]	:= SPACE(x3_tamanho)
		Elseif X3_TIPO == "N"
			aCOLS[1][nUsado]	:= 0
		Elseif X3_TIPO == "D"
			aCOLS[1][nUsado]	:= CtoD("")
		Elseif X3_TIPO == "M"
			aCOLS[1][nUsado]	:= ""
		Else
			aCOLS[1][nUsado] := .F.
		EndIf
	EndIf
Next nX

aCOLS[1][nUsado+1]	:= .F.
aColsPad := aCols

cTitulo			:= "Transferencias Para Sucata"

cproposalid		:= Space(20)
cproposalnumber	:= Space(20)
csubmitdate		:= Space(TamSX3("D3_EMISSAO")[1])
aItens			:= {}

lRefresh		:= .T.
aButtons		:= {}

oFont1	:= TFont():New("Arial",,-14,.T.,.T.)
oFont2	:= TFont():New("Arial",,-20,.T.,.T.)
oOk		:= LoaDbitmap( GetResources(), "LBTIK")	//Marca
oNo		:= LoaDbitmap( GetResources(), "LBNO")		//Desmarca
oOk1	:= LoaDbitmap( GetResources(), "BR_VERDE")	//Verde
oNo1	:= LoaDbitmap( GetResources(), "BR_VERMELHO")//Vermelho

aSize		:= MsAdvSize( .F. )
aObjects	:= {}
AAdd(aObjects,{200,060,.T.,.T.})
AAdd(aObjects,{200,200,.T.,.T.})
AAdd(aObjects,{200,120,.T.,.T.})
AAdd(aObjects,{200,030,.T.,.T.,.`T.})

aInfo	:= {aSize[1],aSize[2],aSize[3],aSize[4],3,3}
aPosObj	:= MsObjSize( aInfo, aObjects,.T., .F. )

aObjects := {}
aAdd(aObjects,{050,100,.T.,.T.,.T.})
aAdd(aObjects,{050,100,.T.,.T.,.T.})
aPosObj2 := MsObjSize(aInfo,aObjects,.T.,.T.)

DEFINE MSDIALOG _oDlgImp FROM  aSize[7],0 TO aSize[6],aSize[5]  TITLE "Importação" PIXEL

_oDlgImp:lMaximized := .T.

oPanel2		:= tPanel():New(00,01,"",_oDlgImp,,,,,CLR_WHITE,aPosObj[2,4],1000)
oPanel3		:= tPanel():New(aPosObj[4,1],aPosObj[4,2],"",_oDlgImp,,,,,CLR_HGRAY,aPosObj[4,3],aPosObj[4,4])

@ aPosObj[1,1],aPosObj[1,2] TO aPosObj[1,3],aPosObj[1,4] LABEL ""  OF oPanel2 PIXEL

oFont		:= TFont():New('Arial',,-14,,.T.,,,,,)
oFont1		:= TFont():New('Arial',,-10,,.T.,,,,,)
oFont2		:= TFont():New('Arial',,-12,,.T.,,,,,)

cLogo		:= FisxLogo("1") 
//cLogo		:= "\logo\totvs-protheus2.bmp"
oTBitmap1	:= TBitmap():New(aPosObj[1,1],aPosObj[1,2],50,33,,cLogo,.T.,oPanel2,,,.T.,.T.,,,.F.,,.T.,,.F.)

oSayProi	:= tSay():New(09,65,{|| cTitulo},oPanel2,,oFont2,,,,.T.,,,200,08)
//oPropId		:= tGet():New(17,65,{|u| if(PCount()>0,cproposalid:=u,cproposalid)},oPanel2,70,008,"@!",{|| },,,,,,.T.,,,{|| .F.},,,,,,,"cproposalid",,,,.T.,.F.)
/*
	nLin:=5
	@ nLin, 300 BITMAP oBmp RESNAME "BR_VERDE" SIZE 16,16 NOBORDER OF oPanel3 PIXEL
	nLin+=10
	@ nLin, 300 BITMAP oBmp1 RESNAME "DISABLE" SIZE 16,16 NOBORDER OF oPanel3 PIXEL
	nLin:=5
	@ nLin, 310 SAY STR0050 SIZE 100,16 OF oPanel3 PIXEL //"Movimento de Baixa"
	nLin+=10
	@ nLin, 310 SAY STR0051 SIZE 100,16 OF oPanel3 PIXEL //"Movimento Cancelado ou de Estorno"
*/

//oSayPron	:= tSay():New(09,145,{|| "Nº Proposta" },oPanel2,,oFont2,,,,.T.,,,50,08)
//oPropNr	:= tGet():New(17,145,{|u| if(PCount()>0,cproposalnumber:=u,cproposalnumber)},oPanel2,50,008,"@!",{|| },,,,,,.T.,,,{|| .F.},,,,,,,"cproposalnumber",,,,.T.,.F.)

oGetD		:= MsNewGetDados():New(aPosObj[2,1],aPosObj[2,2],aPosObj[3,3],aPosObj[3,4],nOpc,cLinhaOk,cTudoOk,cIniCpos,aAlter,nFreeze,nMax,cCampoOk,cSuperApagar,cApagaOk,oPanel2,aHeader,aCols,)

// Cria botões

//oTBtnBmp3   := TBtnBmp2():New( 05, 250, 110, 30, 'PARAMETROS',,,,{|| InfParam()},oPanel3,'Parametros',,.F.,.F. )

oTBtnBmp3   := TBtnBmp2():New( 05, 10, 110, 30, 'PARAMETROS',,,,{|| InfParam()},oPanel3,'Parametros',,.F.,.F. )
oTBtnBmp3:cCaption  := 'Parametros'

oTBtnBmp1	:= TBtnBmp2():New( 05, 130, 110, 30, 'S4WB007N',,,,{|| SelecCSV()}, oPanel3, 'Carregar Produtos',,.F.,.F.)
oTBtnBmp1:cCaption := 'Carregar Produtos'

oTBtnBmp2	:= TBtnBmp2():New( 05, 250, 110, 30, 'DESTINOS',,,,{|| Importar()},oPanel3,'Transferir Produtos',,.F.,.F. )
oTBtnBmp2:cCaption := 'Transferir Produtos'

oTBtnBmp4   := TBtnBmp2():New( 05, 370, 110, 30, 'REFRESH',,,,{|| LimpaTela()},oPanel3,'Limpar tudo',,.F.,.F. )
oTBtnBmp4:cCaption  := 'Limpar Tudo'

oTBtnBmp5	:= TBtnBmp2():New( 05, 490, 110, 30, 'FINAL',,,,{|| _oDlgImp:End()},oPanel3,'Sair',,.F.,.F. )
oTBtnBmp5:cCaption	:= 'Sair'

ACTIVATE MSDIALOG _oDlgImp

If Select("TRB") > 0
	DbSelectArea("TRB")
	TRB->(DbCloseArea())
	lOK := If(File(cArq + GetDBExtension()),FErase(cArq + GetDBExtension()),.F.)
	lOK := If(File(cArq + OrdBagExt()),FErase(cArq + OrdBagExt()),.F.)
EndIf

dbSelectArea(_cAlias)
dbSetOrder(_nIndex)
dbGoTo(_nRecno)

Return

/*-------------------------*/
Static Function SelecCSV()
/*-------------------------*/
//Conforme Alinhado com Denilson os parametros serão travados
If __cUserId $ "000012|000060" //Denilson
	InfParam2()
Else
	InfParam()
	_cArmDe 	:= "04"
	_cArmPara	:= "04"
EndIf

_cProdDes	:= 'SUC010001      '
_lOK:= .F.
MsAguarde( {|| _lOk := ProcCSV() },"Aguarde...","Selecionando Itens ...")
Return

/*-------------------------*/
Static Function ProcCSV()
/*-------------------------*/
Local aD3SMS		:= {}
Local cQry          := ""
Local nSaldo1       := 0
Local nSaldo2       := 0
Local aSaldos       := {}
Private lImp    	:= .F.
Private nDados		:= 0

//Selecionando Produtos
cQry := " SELECT B2_COD,B2_LOCAL,B2_QATU,B2_QTSEGUM,B1_ZFORLIN,B1_MSBLQL"
cQry += " FROM "+RetSqlName("SB2")+" B2 "
cQry += " INNER JOIN "+RetSqlName("SB1")+" B1 ON "
cQry += " B1_COD = B2_COD "
cQry += " AND B1.D_E_L_E_T_ = '' "
cQry += " WHERE "
cQry += " B2_FILIAL = '"+xFilial("SB2")+"' "
cQry += " AND B2_LOCAL = '"+_cArmDe+"' "
cQry += " AND B2_COD BETWEEN '"+_cProdDe+"' AND '"+_cProdAte+"' "
cQry += " AND B2_QATU > 0 "
cQry += " AND B2_COD <> 'SUC010001      ' "
cQry += " AND B2.D_E_L_E_T_ = '' "
cQry += " ORDER BY B2_COD "
If Select("TRB1") > 0
   	DbSelectArea("TRB1")
   	TRB1->(DbCloseArea())
EndIf
cQry:=changequery(cQry) 
TcQuery cQry New Alias "TRB1"
DBSELECTAREA("TRB1")
If !TRB1->(Eof())
	While TRB1->(!Eof())
        DbSelectArea("SB1")
        DbSetOrder(1)
        DbSeek(xfilial("SB1")+TRB1->B2_COD)
        aSaldos := CalcEst(TRB1->B2_COD, TRB1->B2_LOCAL, ddatabase+1)
		IF aSaldos <> Nil .AND. Len(aSaldos) > 0
            nSaldo1  	:= aSaldos[1]
            nSaldo2 	:= nSaldo1 * SB1->B1_PESO
        Else 
            nSaldo1  := 0         
        Endif
		Aadd( aD3SMS,{	Padr(Alltrim(TRB1->B2_COD),TamSX3("D3_COD")[1]),;	
						Posicione("SB1",1,xFilial("SB1") + Alltrim(TRB1->B2_COD),"B1_DESC")	,;
						Posicione("SB1",1,xFilial("SB1") + Alltrim(TRB1->B2_COD),"B1_UM")	,;
						_cArmDe	    ,;
						""     		,;
						Padr(Alltrim(_cProdDes),TamSX3("D3_COD")[1]),;
						Posicione("SB1",1,xFilial("SB1") + Alltrim(_cProdDes),"B1_DESC")	,;
						Posicione("SB1",1,xFilial("SB1") + Alltrim(_cProdDes),"B1_UM")		,;
						Iif(Empty(_cArmPara),"01",_cArmPara)   								,;
						""  		,;
						""  		,;
						"" ,;
						"" ,;
						"" ,;
						nSaldo1,;
						TRB1->B2_QTSEGUM,;
						nSaldo2,;
						TRB1->B1_ZFORLIN,;
						TRB1->B1_MSBLQL,;
						.F.	   })
	TRB1->(DbSkip())
	End
EndIf
TRB1->(DbCloseArea())

oGetD:SetArray(aD3SMS,.T.)
oGetD:Refresh(.T.)

Return()

/*-------------------------*/
Static Function Importar()
/*-------------------------*/
/*
If Empty(Mv_Par01) .and. Empty(Mv_Par02)
	MsgAlert("Informe os parâmetros.")
	Return
EndIf
*/
If Len(oGetD:aCols) <=0
	MsgAlert("Não há registros a importar.")
	Return
EndIf

oProcess:= MsNewProcess():New( { | lEnd | lOk := GeraTran() }, "Transferencia", "Aguarde, transferindo ...", .F. )
oProcess:Activate()

Return

/*-------------------------*/
Static Function GeraTran()
/*-------------------------*/

Local  _u		:= 0
lOCAL _cLog
Local _lErro	:= .F.
Local aCusto	:= {}
Local aCM		:= {}
Local cNumseq	
Private lMsErroAuto := .F.
Private nTotTit	   := Len(oGetD:aCols)
Private cCusMed    := GetMV('MV_CUSMED')
Private aRegSD3    := {}
Private aMemos	   := {}
Private l240:=.F.,l241 := .F.,l242:=.F.,l250:= .F.,l261:= .T.,l185:=.F.
PRIVATE cCodOrig,cCodDest,cUmOrig,cUmDest,cLocOrig,cLocDest,cCAT83O,cCAT83D,nQuant260,;
		nQuant260D,cDocto,dEmis260,cLoteDigi,dDtValid,cLoclzOrig,cLoclzDest,;
		cNumLote,cNumSerie,nPotencia,nPerImp,CSERVICO,cLoteDigiD,dDtVldDest

oProcess:SetRegua1(Len(oGetD:aCols))
_cLog		:= "ERRO PRODUTO"+" | "+CRLF
dDtBaseAnt 	:= dDataBase
If FVldGrid()

	For _u:=1 to Len(oGetD:aCols)
	
		oProcess:IncRegua1("Atualizando.."+Strzero(_u,5)+" de..: "+Strzero(nTotTit,5))
		oProcess:SetRegua2(1) 
		If !oGetD:aCols[_u,Len(oGetD:aCols[_u])]
			BEGIN TRANSACTION
				cNumseq 	:= 	ProxNum()
				cCodOrig 	:= 	oGetD:aCols[_u,nPosCOD]  
				cLocOrig	:= 	oGetD:aCols[_u,nPosLocalDe]         
				nQuant260	:= 	oGetD:aCols[_u,nPosQUANT]   
				cDocto		:= 	NextNumero("SD3",2,"D3_DOC",.T.)
				dEmis260	:= 	ddatabase 
				nQuant260D	:=	oGetD:aCols[_u,nPosQTSEGUM]
				cNumLote	:=  ""
				cLoteDigi	:= 	oGetD:aCols[_u,nPosLOTECTL]      
				dDtValid	:=	oGetD:aCols[_u,nPosDTVALID]
				cNumSerie	:=  oGetD:aCols[_u,nPosNserie]
				cLoclzOrig	:=	oGetD:aCols[_u,nPosENDEORI]
				cCodDest	:= 	oGetD:aCols[_u,nPosCODPara]
				cLocDest	:= 	oGetD:aCols[_u,nPosLOCALPAR]                	
				cLocLzDest	:=	oGetD:aCols[_u,nPosENDEPARA]
				cLoteDigiD	:=	oGetD:aCols[_u,nPosLOTECTL] 
				dDtVldDest	:= 	oGetD:aCols[_u,nPosDTVALID]
				
				oProcess:IncRegua2("Transferindo Produto..: "+oGetD:aCols[_u,nPosCOD])
				
				//TRECHO DA ROTINA GRAVASBC DE PERDA SIGACUSA.PRW
				
				//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
				//³ Faz a movimentacao de origem.              ³
				//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
				dbSelectArea("SB1")
				dbSeek(xFilial("SB1")+oGetD:aCols[_u,nPosCOD])
				dbSelectArea("SD3")
				RecLock("SD3",.T.)
				Replace	D3_FILIAL With xFilial("SD3"),;
					D3_COD		With oGetD:aCols[_u,nPosCOD],;
					D3_QUANT	With oGetD:aCols[_u,nPosQUANT] ,;
					D3_QTSEGUM	With oGetD:aCols[_u,nPosQTSEGUM],;
					D3_NUMLOTE  With "",;
					D3_LOTECTL  With oGetD:aCols[_u,nPosLOTECTL],;
					D3_DTVALID  With CtoD(""),;
					D3_LOCAL 	With oGetD:aCols[_u,nPosLocalDe],;
					D3_GRUPO 	With SB1->B1_GRUPO,;
					D3_TIPO  	With SB1->B1_TIPO,;
					D3_UM    	With SB1->B1_UM,;
					D3_SEGUM   	With SB1->B1_SEGUM,;
					D3_CHAVE	With "E0",;
					D3_CF 		With "RE4",;
					D3_TM		With "999",;
					D3_NUMSEQ	With cNumSeq,;
					D3_USUARIO	With CUSERNAME,;
					D3_EMISSAO	With ddatabase,;
					D3_OP       With "",;
					D3_LOCALIZ  With oGetD:aCols[_u,nPosENDEORI],;
					D3_NUMSERI  With oGetD:aCols[_u,nPosNserie],;
					D3_DOC      With cDocto,;
					D3_CONTA	With SB1->B1_CONTA,;
					D3_OBSERVA  With "TRANSF SUCATA ",;
					D3_USROPER  With FwGetUserName(RetCodUsr())+'|'+Dtoc(date())+" "+Time()+" "+FunName()
				MsUnlock()
				//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
				//³ Grava o custo da movimentacao              ³
				//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
				aCM    := PegaCmAtu(SD3->D3_COD,SD3->D3_LOCAL)
				aCusto := GravaCusD3(aCM)
				nRecnoSD3 := Recno()
				//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
				//³ Atualiza o saldo atual (VATU) com os dados do SD3     ³
				//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
				B2AtuComD3(aCusto)
				SB2->(MsUnlock())
					
				//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
				//³ Faz a movimentacao de destino.             ³
				//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
		
					dbSelectArea("SB1")
					dbSeek(xFilial("SB1")+oGetD:aCols[_u,nPosCODPara])
					RecLock("SD3",.T.)
					Replace	D3_FILIAL With xFilial("SD3"),;
						D3_COD		With oGetD:aCols[_u,nPosCODPara],;
						D3_QUANT	With oGetD:aCols[_u,nPosQUANTD],;
						D3_QTSEGUM	With 0,;
						D3_NUMLOTE  With "",;
						D3_LOTECTL  With oGetD:aCols[_u,nPosLOTECTL],;
						D3_DTVALID  With CtoD(""),;
						D3_LOCAL 	With oGetD:aCols[_u,nPosLOCALPAR],;
						D3_GRUPO 	With SB1->B1_GRUPO,;
						D3_TIPO  	With SB1->B1_TIPO,;
						D3_UM    	With SB1->B1_UM,;
						D3_SEGUM   	With SB1->B1_SEGUM,;
						D3_CHAVE	With "E0",;
						D3_CF 		With "DE4",;
						D3_TM		With "499",;
						D3_NUMSEQ	With cNumSeq,;
						D3_USUARIO	With CUSERNAME,;
						D3_EMISSAO	With ddatabase,;
						D3_OP       With "",;
						D3_LOCALIZ  With oGetD:aCols[_u,nPosENDEORI],;
						D3_NUMSERI  With oGetD:aCols[_u,nPosNserie],;
						D3_DOC      With cDocto,;
						D3_CONTA	With SB1->B1_CONTA,;
						D3_OBSERVA  With "TRANSF SUCATA ",;
						D3_USROPER  With FwGetUserName(RetCodUsr())+'|'+Dtoc(date())+" "+Time()+" "+FunName()
					MsUnlock()
					//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
					//³ Grava o custo da movimentacao              ³
					//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
					// Grava o mesmo custo total do movimento RE4, independente das qtdes Origem/Destino.
					aCusto := GravaCusD3(aCusto,.T.)

					//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
					//³ Atualiza o saldo atual (VATU) com os dados do SD3     ³
					//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
					B2AtuComD3(aCusto)
					SB2->(MsUnlock())
				//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
				//³ Encerra a Transacao                        ³
				//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
			End Transaction
			/*
			If a260Processa(cCodOrig,cLocOrig,nQuant260,cDocto,dEmis260,nQuant260D,cNumLote,cLoteDigi,dDtValid,cNumSerie,cLoclzOrig,cCodDest,cLocDest,cLocLzDest,.F.,Nil,Nil,"MATA260",Nil,cServico,Nil,Nil,Nil,Nil,Nil,Nil,Nil,Nil,Nil,Nil,Nil,Nil,Nil,nPotencia,cLoteDigiD,dDtVldDest,cCAT83O,cCAT83D)
				If __lSX8
					ConfirmSX8()
				EndIf
			Else
				If __lSX8
					RollBackSX8()
				EndIf
				//Gera Arquivo de Log
				_cLog += cCodOrig+" | "+CRLF
				_lErro := .T.
			EndIf
			*/
		EndIf
	Next _u
	LimpaTela()
	If _lErro
   		cArqDest:=GetTempPath()+"TRANSFPRD.txt"
   		MemoWrite(cArqDest,_cLog)
  		Alert("Houve problema na Atualizacao, favor verificar o arquivo de Erro.")
   		WinExec("c:\windows\notepad.exe "+cArqDest)
   	EndIf	
EndIf
Return

/*-------------------------*/
Static Function LimpaTela()
/*-------------------------*/
oGetD:SetArray(aColsPad,.T.)
oGetD:Refresh(.T.)
Return

/*----------------------*/
Static Function InfParam()
/*----------------------*/
Local aParamBox := {}
Local aRet    	:= {}
//aAdd(aParamBox,{1,"Armazem Origem",Space(02),"","","","",0,.T.}) 
//aAdd(aParamBox,{1,"Armazem Destino",Space(02),"","","","",0,.T.})  
aAdd(aParamBox,{1,"Produto de?",Space(TamSX3('B1_COD')[01]),"","","SB1","",0,.F.})  
aAdd(aParamBox,{1,"Produto Ate?",Space(TamSX3('B1_COD')[01]),"","","SB1","",0,.F.})
//aAdd(aParamBox,{1,"Produto Destino?",Space(TamSX3('B1_COD')[01]),"","","SB1","",0,.F.})

 
If ParamBox(aParamBox,"",@aRet)
	_cProdDe	:= aRet[1]	
	_cProdAte	:= aRet[2]
Else
	Return (.T.)
Endif   

Return



/*----------------------*/
Static Function InfParam2()
/*----------------------*/
Local aParamBox := {}
Local aRet    	:= {}  
aAdd(aParamBox,{1,"Produto de?",Space(TamSX3('B1_COD')[01]),"","","SB1","",0,.F.})  
aAdd(aParamBox,{1,"Produto Ate?",Space(TamSX3('B1_COD')[01]),"","","SB1","",0,.F.})
aAdd(aParamBox,{1,"Armazem Origem",Space(02),"","","","",0,.T.}) 
aAdd(aParamBox,{1,"Armazem Destino",Space(02),"","","","",0,.T.})
//aAdd(aParamBox,{1,"Produto Destino?",Space(TamSX3('B1_COD')[01]),"","","SB1","",0,.F.})
If ParamBox(aParamBox,"",@aRet)
	_cProdDe	:= aRet[1]	
	_cProdAte	:= aRet[2]
	_cArmDe 	:= aRet[3]
	_cArmPara	:= aRet[4]
Else
	Return (.T.)
Endif   

Return



/*-------------------------*/
Static Function FVldGrid()
/*-------------------------*/
Local lRet := .T.
Local q := 0

For q:=2 to len(oGetD:aCols)
	If lRet .and. !oGetD:aCols[ q, Len(oGetD:aCols[q])] .and. ;
		Empty(oGetD:aCols[q,nPosCOD])
        MsgAlert("Não posso importar. Faltam informações.")
		lRet := .F.
		Exit
	EndIf

	If lRet .and. !oGetD:aCols[ q, Len(oGetD:aCols[q])] .and. ;
		oGetD:aCols[q,nPosQUANTD] == 0
        MsgAlert("Não posso importar, Produto: "+ oGetD:aCols[q,nPosCOD] + " esta com quantidade DESTINO Zero! ")
		lRet := .F.
        Exit
	EndIf
Next q

Return(lRet)
