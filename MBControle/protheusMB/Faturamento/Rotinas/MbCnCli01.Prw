#Include "Protheus.ch"

User Function MbCnCli01()

Local oFont1 := TFont():New("Arial",,018,,.F.,,,,,.F.,.F.)


If Empty(FunName())
    MsgRun("Preparando Ambiente","Dev" , { || RPCSetEnv( '01', '01', ,,,, {}) } ) 

    oSize := FWDefSize():New(.T.)
    oSize:AddObject("MASTER" ,100,100,.T.,.T.)
    oSize:AddObject("TOP" ,020,100,.T.,.T.)
    oSize:AddObject("BROWSER" ,070,100,.T.,.T.)
    oSize:AddObject("BOTTON" ,010,100,.T.,.T.)
    oSize:lLateral := .F.				
    oSize:lProp := .T.
    oSize:Process()

    aScreenRes := getScreenRes()
    oSize:aWindSize[4] := aScreenRes[1]-15
    oSize:aWindSize[3] := aScreenRes[2]

    dbSelectArea('SA1')
    dbSetOrder(1)
    dbSeek(xFilial('SA1')+'02704101')
Else

    oSize := FWDefSize():New(.T.)
    oSize:AddObject("MASTER" ,100,100,.T.,.T.)
    oSize:AddObject("TOP" ,020,100,.T.,.T.)
    oSize:AddObject("BROWSER" ,070,100,.T.,.T.)
    oSize:AddObject("BOTTON" ,010,100,.T.,.T.)
    oSize:lLateral := .F.				
    oSize:lProp := .T.
    oSize:Process()

EndIf

aRotina := MenuDef()
Private oBtn 
Private oGroup1
Private oGroup2
Private oGroup3
Private aTmpFil	:= {}
Private nCasas := GetMv("MV_CENT")

cSalFin	:=""

aAlias := {}
aParam := {}
aGet      := {"","","",""}
aSelFil := {}
aSelFil := AdmGetFil(.F.,.F.,"SA1")
aCols := {}
aHeader := {}

nMcusto   := Iif(SA1->A1_MOEDALC > 0, SA1->A1_MOEDALC, Val(GetMv("MV_MCUSTO")))         
lSigaGE   := GetMv("MV_ACATIVO")
cLcFin := ""
lPergunte := Pergunte("FIC010",FunName()=="FINC010")		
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

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Posição Cliente MB " + SA1->A1_COD+SA1->A1_LOJA+' '+SA1->A1_NOME) PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

@ 001, 001 GROUP oGroup1 TO 050, oSize:aWindSize[4]/2 OF oDlg COLOR 0, 16777215 PIXEL

@ 051, 001 GROUP oGroup2 TO (oSize:aWindSize[3]/2)*0.9, oSize:aWindSize[4]/2  PROMPT "Informações Financeiras"  OF oDlg COLOR 0, 16777215 PIXEL

@ ((oSize:aWindSize[3]/2)*0.9)+1, 001 GROUP oGroup3 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2  PROMPT "Consultas"  OF oDlg COLOR 0, 16777215 PIXEL

//@ ((oSize:aWindSize[3]/2)*0.9)+10, 05 BUTTON oBtn SIZE 60,12  FONT oDlg:oFont ACTION  Fc010Brow(1,@aAlias,aParam,.T.,aGet)  OF oGroup3 PIXEL //"Boleto Aberto" / "Tit Aberto"
@ @ ((oSize:aWindSize[3]/2)*0.9)+10, 010 BUTTON oBtn PROMPT "Titulos Abertos" SIZE 050, 012 OF oDlg ACTION FWMsgRun(, {|| Fc010Brow(1,@aAlias,aParam,.T.,aGet) }, "Processando", "Consultando Titulos Em aberto" ) PIXEL
@ @ ((oSize:aWindSize[3]/2)*0.9)+10, 060 BUTTON oBtn PROMPT "Titulos Recebidos" SIZE 050, 012 OF oDlg ACTION FWMsgRun(, {|| Fc010Brow(2,@aAlias,aParam,.T.,aGet) }, "Processando", "Consultando Titulos Em aberto" ) PIXEL
@ @ ((oSize:aWindSize[3]/2)*0.9)+10, 120 BUTTON oBtn PROMPT "Pedidos em Aberto" SIZE 040, 012 OF oDlg ACTION FWMsgRun(, {|| MsgInfo('Rotina Nao Implementada') }, "Processando", "Consultando Titulos Em aberto" ) PIXEL
@ @ ((oSize:aWindSize[3]/2)*0.9)+10, 190 BUTTON oBtn PROMPT "Pedidos em Finalizados" SIZE 040, 012 OF oDlg ACTION FWMsgRun(, {|| MsgInfo('Rotina Nao Implementada') }, "Processando", "Consultando Titulos Em aberto" ) PIXEL
@ @ ((oSize:aWindSize[3]/2)*0.9)+10, 250 BUTTON oBtn PROMPT "Devolucoes" SIZE 040, 012 OF oDlg ACTION FWMsgRun(, {|| MsgInfo('Rotina Nao Implementada') }, "Processando", "Consultando Titulos Em aberto" ) PIXEL

//@ 002, 005 SAY oSay1 PROMPT "Cliente: "+SA1->A1_NOME SIZE 150, 013 OF oGroup1 FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 012, 005 SAY oSay1 PROMPT "Grupo: "+SA1->A1_GRPVEN SIZE 250, 013 OF oGroup1 FONT oFont1 COLORS 0, 16777215 PIXEL
cLojas := Transform(nLojas(),'@E 999')
cGrupo := ""
dPricom := Date()
dUltCom := Date()

If !Empty(SA1->A1_GRPVEN)  
    dbSelectArea('ACY')
    dbSetOrder(1)
    If dbSeek(xFilial('ACY')+SA1->A1_GRPVEN)
        cGrupo := SA1->A1_GRPVEN+'-'+ACY->ACY_DESCRI
    EndIf
EndIf

@ 004,005 SAY "Código" SIZE 025,07          OF oGroup1 PIXEL //"Codigo"
@ 012,004 MSGET SA1->A1_COD   SIZE 070,09 WHEN .F. OF oGroup1 PIXEL

@ 004,077 SAY "Loja" SIZE 020,07          OF oDlg PIXEL //"Loja"
@ 012,077 MSGET SA1->A1_LOJA     SIZE 021,09 WHEN .F. OF oGroup1 PIXEL

@ 004,100 SAY "Nome" 						SIZE 025,07 OF oGroup1 PIXEL //"Nome"
@ 012,100 MSGET oNomCli VAR SA1->A1_NOME SIZE 150,09 OF oGroup1 PIXEL When .F. 

@ 004,252 SAY "Grupo" 						SIZE 025,07 OF oGroup1 PIXEL //"Nome"
@ 012,252 MSGET Grupo VAR cGrupo SIZE 150,09 OF oGroup1 PIXEL When .F. 

@ 004,404 SAY "Lojas" 						SIZE 025,07 OF oGroup1 PIXEL //"Nome"
@ 012,404 MSGET Grupo VAR cLojas SIZE 21,09 OF oGroup1 PIXEL When .F. 

@ 004,427 SAY "Primeira Compra" 	SIZE 055,07 OF oGroup1 PIXEL //"Nome"
@ 012,427 MSGET Grupo VAR dPricom SIZE 55,09 OF oGroup1 PIXEL When .F. 

@ 004,484 SAY "Ultima Compra" 	SIZE 050,07 OF oGroup1 PIXEL //"Nome"
@ 012,484 MSGET Grupo VAR dUltCom SIZE 50,09 OF oGroup1 PIXEL When .F. 



If aParam[13] == 1
	nLC      := SA1->A1_LC
	dPRICOM  := SA1->A1_PRICOM
	nSALDUP  := SA1->A1_SALDUP
	nSALDUPM := SA1->A1_SALDUPM
	dULTCOM  := SA1->A1_ULTCOM       
	nLCFIN   := SA1->A1_LCFIN       
	nMATR    := SA1->A1_MATR                 
	nSALFIN  := SA1->A1_SALFIN  
	nSALFINM := SA1->A1_SALFINM              
	nMETR    := SA1->A1_METR 
	nMCOMPRA := SA1->A1_MCOMPRA        
	cRISCO   := SA1->A1_RISCO
	nMSALDO  := SA1->A1_MSALDO
	nCHQDEVO := SA1->A1_CHQDEVO
	dDTULCHQ := SA1->A1_DTULCHQ
	nTITPROT := SA1->A1_TITPROT
	dDTULTIT := SA1->A1_DTULTIT
Else
	Fc010Loja(@nLC,@dPRICOM,@nSALDUP,@nSALDUPM,@dULTCOM,@nLCFIN,@nMATR,@nSALFIN,@nSALFINM,@nMETR,@nMCOMPRA,@cRISCO,@nMSALDO,@nCHQDEVO,@dDTULCHQ,@nTITPROT,@dDTULTIT)
Endif

aHeader	:= {"Descricao","Valor","Valor R$"," ","Descricao","Consulta"}  
//LIMITE DE CREDITO # PRIMEIRA COMPRA
Aadd(aCols,{"Limite de Crédido",TRansform(Round(Noround(xMoeda(nLC, nMcusto, 1,dDataBase,MsDecimais(1)+1),2),MsDecimais(1)),PesqPict("SA1","A1_LC",14,1)),;
TRansform(nLC,PesqPict("SA1","A1_LC",14,nMCusto)),;
" ",if(lSigaGE,"Primeira Compra","Primeira Compra"),SPACE(07)+DtoC(dPRICOM)}) // LIMITE DE CREDITO # Primeira Parcela / Primeira Compra 
//SALDO # ULTIMA COMPRA
Aadd(aCols,{"Saldo Historico",TRansform(nSALDUP,PesqPict("SA1","A1_SALDUP",14,1) ),;
TRansform(nSALDUPM,PesqPict("SA1","A1_SALDUPM",14,nMcusto)),;
" ","Ultima Compra",SPACE(07)+DtoC(dULTCOM)}) // Valor Parcelas / Saldo  / Ultima Parcela / Ultima Compra
//Limite de credito secundario # MAIOR ATRASO
Aadd(aCols,{cLcFin,TRansform(Round(Noround(xMoeda(nLCFIN,nMcusto,1,dDatabase,MsDecimais(1)+1),2),MsDecimais(1)),PesqPict("SA1","A1_LCFIN",14,1)),;     
TRansform(nLCFIN,PesqPict("SA1","A1_LCFIN",14,nMcusto)),;
" ","Maior Atraso",Transform(nMATR,PesqPict("SA1","A1_MATR",14))}) // Limite sec / Maior Atraso    
//SAldo do limite de credito secundario $ media de Atraso
Aadd(aCols,{cSalFin,TRansform(nSALFIN,PesqPict("SA1","A1_SALFIN",14,1)),;
TRansform(nSALFINM,PesqPict("SA1","A1_SALFINM",14,nMcusto)),;
" ","Media Atraso",PADC(STR(nMETR,7,2),22)}) // Saldo em Cheque / Media de Atraso
//Maior Compra # Grau de risco
Aadd(aCols,{"Grau de Risco",;
TRansform(Round(Noround(xMoeda(nMCOMPRA, nMcusto ,1, dDataBase,MsDecimais(1)+1),2),MsDecimais(1)),PesqPict("SA1","A1_MCOMPRA",14,1) ) ,;
TRansform(nMCOMPRA,PesqPict("SA1","A1_MCOMPRA",14,nMcusto)),;
" ","GRau de Risco",SPACE(25)+cRISCO}) // Maior Compra / Grau de Risco
//MAior Saldo
Aadd(aCols,{"Maior Saldo",;
TRansform(Round(Noround(xMoeda(nMSALDO, nMcusto ,1, dDataBase,MsDecimais(1)+1 ),2),MsDecimais(1)),PesqPict("SA1","A1_MSALDO",14,1)),;
TRansform(nMSALDO,PesqPict("SA1","A1_MSALDO",14,nMcusto)),;
" "," ",""}) //Maior saldo

oLbx := RDListBox(5, .42, 464, 150, aCols, aHeader,{38,51,51,11,50,63}) 

ACTIVATE MSDIALOG oDlg CENTERED

Return()


Static Function MenuDef()

	Private aRotina :=	{{'Pesquisar', "AxPesqui" , 0 , 1},; //"Pesquisar"
						{'Consultar', "FC010CON" , 0 , 2},;  //"Consultar"
						{'Visualizar', "AxVisual" , 0 , 2},;  //"Visualizar"
						{'Impressao', "FC010IMP" , 0 , 2},;  //"Impressao"
						{'Documentos',"MsDocument", 0 , 4}}   //"Conhecimento"
Return(aRotina)

Static Function nLojas()

Local nRet := 0
Local aArea := GetArea()

cAlias := ""
cQuery := "SELECT COUNT(*) LOJAS FROM SA1010 WHERE A1_GRPVEN = '"+SA1->A1_GRPVEN+"' AND D_E_L_E_T_ = ' '"
cAlias := MpSysOpenQuery(cQuery)
If !(calias)->(Eof())
    nRet := (cAlias)->LOJAS
EndIf
(cAlias)->(dbCloseArea())
RestArea(aArea)

Return(nRet)
