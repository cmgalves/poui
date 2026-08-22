#Include "protheus.ch"

User Function MbGrCarga()

Local oGroup1
Local oSButton1
//Local i           := 0
pRIVATE oDlg
Private oSay1
Private oSay2
Private oSay3
Private aRet      := {}
Private cCadastro := ""
Private oGetCub
Private cGetCub   := "0"
Private oGetPeds
Private cGetPeds  := "0"
Private oGetVol
Private cGetVol   := "0"
Private oUF
Private oSay1
Private _cUf      := ''
Private cGetPed   := '0'
Private cGetVol   := '0'
Private cGetCub   := '0'
Private cGetVal   := '0'
Private cGetBusca := Space(6)
Private oGetBusca 

Private oWBrowse1
Private aWBrowse1 := {}
Private aBrwFilt  := {}
Private aWOrig    := {}
Private oWbrPCP
Private aWbrPCP   := {}

//----------- Variaveis para filtros-------
Private cFrete := '1234'
Private aFrete := {'1-CIF Red','2-CIF Cliente','3-FOB Red','4-FOB Retira'}
Private cUf := ''
Private cUfPad := ''
Private aUf := {}
Private cRc := ''
Private cRcPad := ''
Private aRc := {}
Private cCond := ''
Private cCondPad := ''
Private aCond := {}
Private cTransp := ''
Private cTrasPad := ''
Private aTransp := {}
//-----------------------------------------

aSize := MsAdvSize(.F.)
aInfo    := { aSize[ 1 ], aSize[ 2 ], aSize[ 3 ], aSize[ 4 ], 3, 3 }

nLIni := 3
nCIni := 3

nCFim := aSize[3]-3
nLFim := Int(aSize[4]*0.10)
aPn1  := { nLIni, nCIni, nCFim, nLFim }

nlIni := nLFim+2
nlFim := nLIni + Int(aSize[4] * 0.50 )
aPn2  := { nLini, nCini, nCFim, nLFim }

nLini := nLFim+2
nlFim := nLIni + Int(aSize[4] * 0.4 )
aPn3  := { nLini, nCini, nCFim, nLFim }

aSize := MsAdvSize(.F.)
aInfo    := { aSize[ 1 ], aSize[ 2 ], aSize[ 3 ], aSize[ 4 ], 3, 3 }

nLIni := 3
nCIni := 3

nCFim := aSize[3]-3
nLFim := Int(aSize[4]*0.10)
aPn1  := { nLIni, nCIni, nCFim, nLFim }

nlIni := nLFim+2
nlFim := nLIni + Int(aSize[4] * 0.70 )
aPn2  := { nLini, nCini, nCFim, nLFim }

nLini := nLFim+2
nlFim := nLIni + Int(aSize[4] * 0.15 )
aPn3  := { nLini, nCini, nCFim, nLFim }

Processa( {|| CrgLibCarga() }, "Aguarde...", "Analisando Cargas Excluidas/Desmontadas...",.F.)

Processa( {|| Dados() }, "Aguarde...", "Analisando informacoes para montagem de cargas...",.F.)
//DEFINE MSDIALOG oDlg TITLE "Montagem de Carga MB V.1.2.0" FROM 000, 000  TO aSize[6], aSize[5] COLORS 0, 16777215 PIXEL
DEFINE MSDIALOG oDlg TITLE "Montagem de Carga MB V.1.3.0" FROM 000, 000  TO aSize[6], aSize[5] COLORS 0, 16777215 PIXEL

@ 000, 000 FOLDER oFolder1 SIZE aSize[3]-3, aSize[4]-3 OF oDlg ITEMS "Pre Carga","Demanda PCP" COLORS 0, 16777215 PIXEL
@ 000, 000       GROUP oGroup1 TO aPn1[4], aPn1[3]-5 PROMPT "Filtros" OF oFolder1:aDialogs[1] COLOR 0, 16777215 PIXEL
@ aPn1[4]+1,0 GROUP oGroup2 TO aPn2[4], aPn2[3]-5 PROMPT "Dados"   OF oFolder1:aDialogs[1] COLOR 0, 16777215 PIXEL
@ aPn2[4]+1,0 GROUP oGroup3 TO aPn3[4], aPn1[3]-5 PROMPT "Resumo"  OF oFolder1:aDialogs[1] COLOR 0, 16777215 PIXEL
@ 000, 000 GROUP oGroup1 TO aPn3[4]-20, aPn3[3]-05 PROMPT "Demanda PCP" OF oFolder1:aDialogs[2] COLOR 0, 16777215 PIXEL
@ 008, 0104 BUTTON oBtnFrt PROMPT "Frete" SIZE 037, 012 OF oFolder1:aDialogs[1] ACTION FilFrete() PIXEL
@ 008, 0154 BUTTON oBtnFrt PROMPT "UF" SIZE 037, 012 OF oFolder1:aDialogs[1] ACTION FilUf() PIXEL
@ 008, 0204 BUTTON oBtnFrt PROMPT "RC" SIZE 037, 012 OF oFolder1:aDialogs[1] ACTION FilRC() PIXEL
@ 008, 0254 BUTTON oBtnFrt PROMPT "Forma Pgto" SIZE 037, 012 OF oFolder1:aDialogs[1] ACTION FilCond() PIXEL
@ 008, 0304 BUTTON oBtnFrt PROMPT "Transportadora" SIZE 037, 012 OF oFolder1:aDialogs[1] ACTION FilTransp() PIXEL
@ 008, 0364 BUTTON oBtnFrt PROMPT "Limpa Filtro" SIZE 037, 012 OF oFolder1:aDialogs[1] ACTION ClearFilt() PIXEL

@ 005, 004 SAY oSay1 PROMPT "Busca Pedido" SIZE 035, 007 OF oFolder1:aDialogs[1] COLORS 0, 16777215 PIXEL
@ 012, 004 MSGET oGetBusca VAR cGetBusca SIZE 060, 010 OF oFolder1:aDialogs[1] COLORS 0, 16777215 PIXEL
@ 008, 424 BUTTON oBtnFrt PROMPT "Seleciona Todos" SIZE 047, 012 OF oFolder1:aDialogs[1] ACTION SelTudo(.T.) PIXEL
@ 008, 484 BUTTON oBtnFrt PROMPT "Desmarca Todos" SIZE 047, 012 OF oFolder1:aDialogs[1]  ACTION  Seltudo(.F.)PIXEL
@ 008, 544 BUTTON oBtnFrt PROMPT "Outros Pedidos" SIZE 047, 012 OF oFolder1:aDialogs[1]  ACTION  fOutrosPed() PIXEL

@ aPn2[4], 10 BUTTON oBtnFrt PROMPT "Gera Demanda PCP" SIZE 057, 012 OF oFolder1:aDialogs[2]  ACTION  GrPcp() PIXEL

@ aPn2[4]+08, 008 SAY oSay1 PROMPT "Pedidos" SIZE 025, 007 OF oFolder1:aDialogs[1] COLORS 0, 16777215 PIXEL
@ aPn2[4]+15, 008 MSGET oGetPed VAR cGetPed SIZE 060, 010 OF oFolder1:aDialogs[1] COLORS 0, 16777215 READONLY PIXEL
@ aPn2[4]+08, 078 SAY oSay1 PROMPT "Cubagem" SIZE 025, 007 OF oFolder1:aDialogs[1] COLORS 0, 16777215 PIXEL
@ aPn2[4]+15, 078 MSGET oGetCub VAR cGetCub SIZE 060, 010 OF oFolder1:aDialogs[1] COLORS 0, 16777215 READONLY PIXEL
@ aPn2[4]+08, 148 SAY oSay1 PROMPT "Volumes" SIZE 025, 007 OF oFolder1:aDialogs[1] COLORS 0, 16777215 PIXEL
@ aPn2[4]+15, 148 MSGET oGetVol VAR cGetVol SIZE 060, 010 OF oFolder1:aDialogs[1] COLORS 0, 16777215 READONLY PIXEL
@ aPn2[4]+08, 218 SAY oSay1 PROMPT "Valor" SIZE 025, 007 OF oFolder1:aDialogs[1] COLORS 0, 16777215 PIXEL
@ aPn2[4]+15, 218 MSGET oGetVal VAR cGetVal SIZE 060, 010 OF oFolder1:aDialogs[1] COLORS 0, 16777215 READONLY PIXEL

oGetBusca:bValid := {|| BuscaBrw(cGetBusca)}

Processa( {|| fWBrowse1() }, "Aguarde...", "Analisando Pedidos Para montagem de cargas...",.F.)

fBrwPCP()
oFolder1:bChange := {|| CalcPCP()}

DEFINE SBUTTON oSButton1 FROM aPn3[4], aPn3[3]-35 TYPE 01 OF oDlg  ENABLE Action (FWMsgRun(, {|| GrvCarga() }, "Processando Carga", "Analisando geração de carga...") )
ACTIVATE MSDIALOG oDlg CENTERED

Return()

Static Function CalcPCP()
    If oFolder1:nOption == 2
        FWMsgRun(, {|| UpdBrwPCP() }, "Processando Itens dos pedidos", "Analisando dados para demanda PCP...")        
    EndIf
Return()

Static Function BuscaBrw(cPed)

nPos := aScan(oWBrowse1:aArray,{|x| x[2] == cPed})

If Empty(cPed)
    Return(.T.)
EndIf

If nPos > 0
    oWBrowse1:nAt := nPos
    oWBrowse1:SetFocus()
    oWBrowse1:Refresh()
Else
    MsgInfo('Pedido ' + cPed + ' não encontrado na busca')
EndIf

Return()

Static function ClearFilt()

    cFrete  := Replicate( '*' ,Len(cFrete))
    cUf     := Replicate( '*' ,Len(cUf))
    cRC     := Replicate( '*' ,Len(cRC))
    cCond   := Replicate( '*' ,Len(cCond))
    cTransp := Replicate( '*' ,Len(cTransp))
    FWMsgRun(, {|| Redraw() }, "Processando", "Removendo Filtros...")

Return()

Static Function Seltudo(lMarca)

Local l := 0
For l := 1 to Len(oWBrowse1:aArray)
        If oWBrowse1:aArray[l][1] != lMarca
            oWBrowse1:aArray[l][1] := lMarca
            oWBrowse1:DrawSelect()
            Recalc(oWBrowse1:aArray[l])
        EndIf
Next l

Return()

Static Function Dados()

ProcRegua(0)

dbSelectArea('SA4')
dbSetOrder(1)
While !SA4->(Eof())
    IncProc('Verificando Transportadora '+SA4->A4_NOME)
    If SA4->A4_MSBLQL !='1'
        cTrasPad += AllTrim(SA4->A4_COD)
        cTransp += AllTrim(SA4->A4_COD)
        aAdd(aTransp,AllTrim(SA4->A4_COD)+'-'+AllTrim(SA4->A4_NOME))
    EndIf
    SA4->(dbSkip())
EndDo

dbSelectArea('SE4')
dbSetOrder(1)
While !SE4->(Eof())
    IncProc('Verificando Condicao de Pagamento '+SE4->E4_DESCRI)
    If SE4->E4_MSBLQL !='1'
        cCond += AllTrim(SE4->E4_CODIGO)
        cCondPad += AllTrim(SE4->E4_CODIGO)
        aAdd(aCond,AllTrim(SE4->E4_CODIGO)+'-'+AllTrim(SE4->E4_DESCRI))
    EndIf
    SE4->(dbSkip())
EndDo

dbSelectAreA('SA3')
dbSetOrder(1)
While !SA3->(Eof())
    IncProc('Verificando RC '+SA3->A3_NOME)
    If SA3->A3_MSBLQL !='1' .And. A3_TIPO == 'E'
        cRc += AllTrim(SA3->A3_COD)
        cRcPad += AllTrim(SA3->A3_COD)
        aAdd(aRc,AllTrim(SA3->A3_COD)+'-'+AllTrim(SA3->A3_NOME))
    EndIf
    SA3->(dbSkip())
EndDo

dbSelectArea('SX5')
dbSetOrder(1)
dbSeek(xFilial('SX5')+'12')
While !SX5->(Eof()) .And. SX5->X5_TABELA == '12'
    IncProc('Verificando UF '+SX5->X5_DESCRI)
    aAdd(aUf,SubSTr(SX5->X5_CHAVE,1,2)+'-'+AllTrim(SX5->X5_DESCRI))
    cUf+= SubSTr(SX5->X5_CHAVE,1,2)
    cUfPad += SubSTr(SX5->X5_CHAVE,1,2)
    SX5->(DbSkip())
EndDo

Return()

Static Function FilFrete()

    If f_Opcoes( @cFrete ,; //Variavel de Retorno
                 "Fretes" ,; //Titulo da Coluna com as opcoes
                 @aFrete ,; //Opcoes de Escolha (Array de Opcoes)
                 '1234' ,; //String de Opcoes para Retorno
                 NIL ,; //Nao Utilizado
                 NIL ,; //Nao Utilizado
                 .F. ,; //Se a Selecao sera de apenas 1 Elemento por vez
                 1 ,; //Tamanho da Chave
                 Len(aFrete) ,; //No maximo de elementos na variavel de retorno
                 .T. ,; //Inclui Botoes para Selecao de Multiplos Itens
                 .F. ,; //Se as opcoes serao montadas a partir de ComboBox de Campo ( X3_CBOX )
                 NIL ,; //Qual o Campo para a Montagem do aOpcoes
                 .F. ,; //Nao Permite a Ordenacao
                 .F. ,; //Nao Permite a Pesquisa    
                 .F. ,; //Forca o Retorno Como Array
                 Nil ; //Consulta F3    
                )
        FWMsgRun(, {|| Redraw() }, "Processando", "Analisando dados...")
    EndIf
Return()

Static Function FilRC()

    If f_Opcoes( @cRc ,; //Variavel de Retorno
                 "RCs" ,; //Titulo da Coluna com as opcoes
                 @aRC ,; //Opcoes de Escolha (Array de Opcoes)
                 cRcPad ,; //String de Opcoes para Retorno
                 NIL ,; //Nao Utilizado
                 NIL ,; //Nao Utilizado
                 .F. ,; //Se a Selecao sera de apenas 1 Elemento por vez
                 3 ,; //Tamanho da Chave
                 Len(aRC) ,; //No maximo de elementos na variavel de retorno
                 .T. ,; //Inclui Botoes para Selecao de Multiplos Itens
                 .F. ,; //Se as opcoes serao montadas a partir de ComboBox de Campo ( X3_CBOX )
                 NIL ,; //Qual o Campo para a Montagem do aOpcoes
                 .T. ,; //Nao Permite a Ordenacao
                 .F. ,; //Nao Permite a Pesquisa    
                 .F. ,; //Forca o Retorno Como Array
                 Nil ; //Consulta F3    
                )
        FWMsgRun(, {|| Redraw() }, "Processando", "Analisando dados...")
    EndIf
Return()

Static Function FilCond()
    
    If f_Opcoes( @cCond ,; //Variavel de Retorno
                 "Condicao de Pgto" ,; //Titulo da Coluna com as opcoes
                 @aCond ,; //Opcoes de Escolha (Array de Opcoes)
                 cCondPad ,; //String de Opcoes para Retorno
                 NIL ,; //Nao Utilizado
                 NIL ,; //Nao Utilizado
                 .F. ,; //Se a Selecao sera de apenas 1 Elemento por vez
                 3 ,; //Tamanho da Chave
                 Len(aCond) ,; //No maximo de elementos na variavel de retorno
                 .T. ,; //Inclui Botoes para Selecao de Multiplos Itens
                 .F. ,; //Se as opcoes serao montadas a partir de ComboBox de Campo ( X3_CBOX )
                 NIL ,; //Qual o Campo para a Montagem do aOpcoes
                 .T. ,; //Nao Permite a Ordenacao
                 .F. ,; //Nao Permite a Pesquisa    
                 .F. ,; //Forca o Retorno Como Array
                 Nil ; //Consulta F3    
                )
        FWMsgRun(, {|| Redraw() }, "Processando", "Analisando dados...")
    EndIf
Return()

Static Function FilUf()
    
    If f_Opcoes( @cUf ,; //Variavel de Retorno
                 "UFs" ,; //Titulo da Coluna com as opcoes
                 @aUf ,; //Opcoes de Escolha (Array de Opcoes)
                 cUfPad ,; //String de Opcoes para Retorno
                 NIL ,; //Nao Utilizado
                 NIL ,; //Nao Utilizado
                 .F. ,; //Se a Selecao sera de apenas 1 Elemento por vez
                 2 ,; //Tamanho da Chave
                 Len(aUf) ,; //No maximo de elementos na variavel de retorno
                 .T. ,; //Inclui Botoes para Selecao de Multiplos Itens
                 .F. ,; //Se as opcoes serao montadas a partir de ComboBox de Campo ( X3_CBOX )
                 NIL ,; //Qual o Campo para a Montagem do aOpcoes
                 .T. ,; //Nao Permite a Ordenacao
                 .T. ,; //Nao Permite a Pesquisa    
                 .F. ,; //Forca o Retorno Como Array
                 Nil ; //Consulta F3    
                )
        FWMsgRun(, {|| Redraw() }, "Processando", "Analisando dados...")
    EndIf
Return()

Static Function FilTransp()
    
    If f_Opcoes( @cTransp ,; //Variavel de Retorno
                 "Transportadoras" ,; //Titulo da Coluna com as opcoes
                 @aTransp ,; //Opcoes de Escolha (Array de Opcoes)
                 cTrasPad ,; //String de Opcoes para Retorno
                 NIL ,; //Nao Utilizado
                 NIL ,; //Nao Utilizado
                 .F. ,; //Se a Selecao sera de apenas 1 Elemento por vez
                 6 ,; //Tamanho da Chave
                 Len(aTransp) ,; //No maximo de elementos na variavel de retorno
                 .T. ,; //Inclui Botoes para Selecao de Multiplos Itens
                 .F. ,; //Se as opcoes serao montadas a partir de ComboBox de Campo ( X3_CBOX )
                 NIL ,; //Qual o Campo para a Montagem do aOpcoes
                 .T. ,; //Nao Permite a Ordenacao
                 .F. ,; //Nao Permite a Pesquisa    
                 .F. ,; //Forca o Retorno Como Array
                 Nil ; //Consulta F3    
                )
        FWMsgRun(, {|| Redraw() }, "Processando", "Analisando dados...")
    EndIf
Return()

Static Function Redraw()

Local oOk := LoadBitmap( GetResources(), "LBOK")
Local oNo := LoadBitmap( GetResources(), "LBNO")
Local x
aBrwFilt := {}

//Primeira etapa, adicionando itens selecionados...
For x := 1 To Len(oWBrowse1:aArray)
    If oWBrowse1:aArray[x][1]
        aAdd(aBrwFilt,oWBrowse1:aArray[x])
    EndIf
Next x

For x := 1 to len(aWOrig)
    nPos := aScan(aBrwFilt,{|y| y[2] == aWOrig[x][2]})
    If nPos == 0
        //Filtro por UF
        If aWOrig[x][12] $ cUf
            aAdd(aBrwFilt,aWOrig[x])
        EndIf

        //Filtro por RC
        If SubStr(aWOrig[x][4],1,3) $ cRc
            aAdd(aBrwFilt,aWOrig[x])
        EndIf

        //Filtro por Transportadora
       If SubStr(aWOrig[x][9],1,6) $ cTransp .Or. SubStr(aWOrig[x][8],1,6) $ cTransp
            aAdd(aBrwFilt,aWOrig[x])
        EndIf

        //Filtro Por frete
        If SubStr(aWOrig[x][7],1,1) $ cFrete
            aAdd(aBrwFilt,aWOrig[x])
        EndIf       

        //Filtro Cond. pgto
        If SubStr(aWOrig[x][15],1,3) $ cCond
            aAdd(aBrwFilt,aWOrig[x])
        EndIf       

    EndIf
Next x

oWBrowse1:SetArray(aBrwFilt)
oWBrowse1:bLine := {|| {;
      If(aBrwFilt[oWBrowse1:nAT,1],oOk,oNo),;
      aBrwFilt[oWBrowse1:nAt,2],;
      aBrwFilt[oWBrowse1:nAt,3],;
      aBrwFilt[oWBrowse1:nAt,4],;
      aBrwFilt[oWBrowse1:nAt,5],;
      aBrwFilt[oWBrowse1:nAt,6],;
      aBrwFilt[oWBrowse1:nAt,7],;
      aBrwFilt[oWBrowse1:nAt,8],;
      aBrwFilt[oWBrowse1:nAt,9],;
      aBrwFilt[oWBrowse1:nAt,10],;
      aBrwFilt[oWBrowse1:nAt,11],;
      aBrwFilt[oWBrowse1:nAt,12],;
      aBrwFilt[oWBrowse1:nAt,13],;
      aBrwFilt[oWBrowse1:nAt,14],;
      aBrwFilt[oWBrowse1:nAt,15];
}}
oWBrowse1:Refresh()
Return()

//------------------------------------------------
Static Function fWBrowse1()
//------------------------------------------------ 
Local oOk := LoadBitmap( GetResources(), "LBOK")
Local oNo := LoadBitmap( GetResources(), "LBNO")
Local cQuery := ""
Local cAlias := GetNextAlias()
Local oFont1 := TFont():New("Arial",,020,,.F.,,,,,.F.,.F.)
Local aParamBox := {}
Private cDataDe  := ""
Private cDataAte := ""

/* Caixa de parâmetros para selecionar período de emissão */
aAdd(aParamBox,{1,"Emissao De:", Date()-30, "@D", "", "", "", 40, .t.})
aAdd(aParamBox,{1,"Emissao Ate:", Date(), "@D", "", "", "", 40, .t.})

If ParamBox(aParamBox,"Informe o peri odo de Emissao",@aRet)
    /* Converte datas para formato Protheus (AAAAMMDD) */
	cDataDe	 := DTOS(aRet[1])
    cDataAte := DTOS(aRet[2])
Else
	Return ()
Endif  

ProcRegua(1)
lFiltra := MsgYesNo('Filtra Apenas Status 60 ?')
lOutros := MsgYesNo('Busca Pedidos de outros Status ?')

cQuery := "SELECT C5_NUM PEDIDO, C5_CLIENT+'/'+C5_LOJACLI+'-'+TRIM(C5_ZZNOMFC) CLIENTE, C5_EMISSAO EMISSAO, "
cQuery += "(SELECT TRIM(A3_COD)+'-'+TRIM(A3_NOME) FROM "+RetSqlName('SA3')+" SA3 WHERE A3_FILIAL = '  ' AND A3_COD = C5_VEND1 AND SA3.D_E_L_E_T_ =' ') VENDEDOR, C5_XVLRBRU VALOR, "
cQuery += "CASE  "
cQuery += "	WHEN C5_FRETEMB = '1' THEN '1 CIF-RED' "
cQuery += "	WHEN C5_FRETEMB = '2' THEN '2 CIF-CLIENTE' "
cQuery += "	WHEN C5_FRETEMB = '3' THEN '3 FOB-RED' "
cQuery += "	WHEN C5_FRETEMB = '4' THEN '4 FOB-RETIRA' "
cQuery += "END FRETE, "
cQuery += "ISNULL((SELECT A4_COD+'-'+TRIM(A4_NOME) FROM "+RetSqlName('SA4')+" SA4 WHERE A4_FILIAL = '  ' AND A4_COD = C5_TRANSP AND SA4.D_E_L_E_T_ = ' '),' ') TRANSPORTADORA, "
cQuery += "ISNULL((SELECT A4_COD+'-'+TRIM(A4_NOME) FROM "+RetSqlName('SA4')+" SA4 WHERE A4_FILIAL = '  ' AND A4_COD = C5_REDESP AND SA4.D_E_L_E_T_ = ' '),' ') REDESPACHO, "
cQuery += "C5_VOLUME1 VOLUMES, C5_ZZCUBA CUBAGEM, C5_XEST UF, C5_XCIDADE MUNICIPIO, TRIM(C5_XSTSOBS) STATUS, "
cQuery += "TRIM(C5_CONDPAG)+'-'+TRIM(E4_DESCRI) CONDICAO, TRIM(C5_ZZOBPED) OBSPED "
//ALTERADO POR TIAGO STOCCO - 08-04-22
//cQuery += "FROM SC5010 SC5, SE4010 SE4 "
cQuery += "FROM "+RetSqlName("SC5")+" SC5, "
cQuery += RetSqlName("SE4")+" SE4 "
cQuery += "WHERE C5_FILIAL = '"+xFilial("SC5")+"' AND C5_CONDPAG = E4_CODIGO "
//cQuery += "AND C5_EMISSAO >='20201101' AND C5_VOLUME1 > 0 "
//cQuery += "AND C5_XSTSOBS LIKE 'Recebido em Montagem%' "
//cQuery += "AND C5_XSTSOBS !='   ' "
//ALTERADO POR TIAGO STOCCO - 21-08-25 adicionado o filtro de DATA para diminuir a quantidade em tela
cQuery += "AND C5_EMISSAO BETWEEN '"+cDataDe+"' AND '"+cDataAte+"' "
cQuery += "AND C5_ZCARGA = '' "
cQuery += "AND C5_NOTA = '' "

If lFiltra
    cQuery += " AND C5_ZSTATUS = '60' "
EndIf

//cQuery += "AND C5_ZZTPOPE ='01' "
cQuery += "AND SC5.D_E_L_E_T_ = '' AND SE4.D_E_L_E_T_= '' "
//cQuery += "ORDER BY C5_XEST, C5_XCIDADE, C5_CLIENT"
cQuery += "ORDER BY C5_NUM"
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
If !(cAlias)->(Eof())
    While !(cAlias)->(Eof())
        IncProc('Analisando Pedido '+(cAlias)->PEDIDO+' '+(cAlias)->CLIENTE)
   
        If lOutros
            aOutros := xfBuscaPv(cFilAnt+(cAlias)->PEDIDO)
            nOutros := Len(aOutros)
        Else
            nOutros := 0
        EndIf

        Aadd(aWBrowse1,{.F.,(cAlias)->PEDIDO,;
                            (cAlias)->CLIENTE,;
                            nOutros,;
                            (cAlias)->VENDEDOR,;
                            AllTrim(Transform((cAlias)->VALOR,'@E 999,999.99')),;
                            dtoc(stod((cAlias)->EMISSAO)),;
                            (calias)->FRETE,;
                            (cAlias)->TRANSPORTADORA,;
                            (cAlias)->REDESPACHO,;
                            AllTrim(Transform((cAlias)->VOLUMES,'@E 99,999')),;
                            AllTrim(Transform((calias)->CUBAGEM,'@E 99,999.9')),;
                            (cAlias)->UF,;
                            Trim((cAlias)->MUNICIPIO),;
                            Trim((cAlias)->STATUS),;
                            (cAlias)->CONDICAO,;
                            Trim((cAlias)->OBSPED);
                            })
        (calias)->(dbSkip())
    EndDo
Else
    Aadd(aWBrowse1,{.F.," "," "," "," "," "," "," "," "," "," "," "," "," "," "," "})
EndIf
aWOrig := aWBrowse1

@ aPn2[1]+5, 003 LISTBOX oWBrowse1 Fields HEADER "","Pedido","Cliente","Outros Pedidos","Vendedor","Valor","Emissao","Frete","Transportadora","Redespacho","Volumes","Cubagem","UF","Municipio","Status","Cond. Pgto","Obs Pedido" SIZE aPn2[3]-10, aPn2[4]-(aPn2[1]+7) OF oFolder1:aDialogs[1] PIXEL

oWBrowse1:SetArray(aWBrowse1)
oWBrowse1:lAdjustColSize := .T.

oWBrowse1:bLine := {|| {;
      If(aWBrowse1[oWBrowse1:nAT,1],oOk,oNo),;
      aWBrowse1[oWBrowse1:nAt,2],;
      aWBrowse1[oWBrowse1:nAt,3],;
      aWBrowse1[oWBrowse1:nAt,4],;
      aWBrowse1[oWBrowse1:nAt,5],;
      aWBrowse1[oWBrowse1:nAt,6],;
      aWBrowse1[oWBrowse1:nAt,7],;
      aWBrowse1[oWBrowse1:nAt,8],;
      aWBrowse1[oWBrowse1:nAt,9],;
      aWBrowse1[oWBrowse1:nAt,10],;
      aWBrowse1[oWBrowse1:nAt,11],;
      aWBrowse1[oWBrowse1:nAt,12],;
      aWBrowse1[oWBrowse1:nAt,13],;
      aWBrowse1[oWBrowse1:nAt,14],;
      aWBrowse1[oWBrowse1:nAt,15],;
      aWBrowse1[oWBrowse1:nAt,16],;
      aWBrowse1[oWBrowse1:nAt,17];
}}
    // DoubleClick event
    oWBrowse1:bLDblClick := {|| oWBrowse1:aArray[oWBrowse1:nAt,1] := !oWBrowse1:aArray[oWBrowse1:nAt,1], oWBrowse1:DrawSelect(), Recalc(oWBrowse1:aArray[oWBrowse1:nAt])}

Return

//------------------------------------------------
Static Function fBrwPCP()
//------------------------------------------------ 
Local oOk := LoadBitmap( GetResources(), "BR_VERDE")
Local oNo := LoadBitmap( GetResources(), "BR_VERMELHO")
Local cQuery := ""
Local cAlias := GetNextAlias()
Local oFont1 := TFont():New("Arial",,020,,.F.,,,,,.F.,.F.)
Local cPedidos := ''
Local lPcp := .F.

Aadd(aWbrPCP,{oOk," "," "," "," "," "," "," "," "})

@ 008, 003 LISTBOX oWbrPCP Fields HEADER "","SKU","Descrição","Estoque Físico","Em Pedidos","Reserva","Saldo","Armazem","Pedidos" SIZE aPn2[3]-10, aPn2[4]-50 OF oFolder1:aDialogs[2] PIXEL ColSizes 50,50
oWbrPCP:SetArray(aWbrPCP)
oWbrPCP:bLine := {|| {;
      aWbrPCP[oWbrPCP:nAT,1],;
      aWbrPCP[oWbrPCP:nAt,2],;
      aWbrPCP[oWbrPCP:nAt,3],;
      aWbrPCP[oWbrPCP:nAt,4],;
      aWbrPCP[oWbrPCP:nAt,5],;
      aWbrPCP[oWbrPCP:nAt,6],;
      aWbrPCP[oWbrPCP:nAt,7],;
      aWbrPCP[oWbrPCP:nAt,8],;
      aWbrPCP[oWbrPCP:nAt,9];
}}

Return

//------------------------------------------------
Static Function UpdBrwPCP()
//------------------------------------------------ 
Local oOk := LoadBitmap( GetResources(), "BR_VERDE")
Local oNo := LoadBitmap( GetResources(), "BR_VERMELHO")
Local cQuery    := ""
Local cQuery2   := ""
Local nReserva  := 0
Local cAlias := GetNextAlias()
Local oFont1 := TFont():New("Arial",,020,,.F.,,,,,.F.,.F.)
Local cPedidos := ''
Local lPcp := .F.
Local p

For p := 1 to len(oWBrowse1:aArray)
    If oWBrowse1:aArray[p][1]
        cPedidos += oWBrowse1:aArray[p][2]+'/'
        lPcp := .T.
    EndIf
Next p
If subStr(cPedidos,Len(cPedidos),1) == '/'
    cPedidos := SubStr(cPedidos,1,Len(cPedidos)-1)
EndIf

aWbrPCP := {}

If lPcp
    //cQuery := "SELECT PRODUTO, DESCRICAO, ESTOQUE, QTDPED, RESERVA, (ESTOQUE - QTDPED) SALDO FROM ("
    // Alterado por Tiago para tratar o saldo - RESERVA ja existente, e menos que esta em pedido tentando reservar!!
    cQuery := "SELECT PRODUTO, DESCRICAO, ESTOQUE, QTDPED, RESERVA, (ESTOQUE - (RESERVA + QTDPED)) SALDO, ARM FROM ("
    cQuery += "SELECT C6_PRODUTO PRODUTO, C6_DESCRI DESCRICAO, C6_LOCAL ARM, 
    cQuery += "ISNULL((SELECT B2_QATU FROM "+RetSqlName('SB2')+" (NOLOCK) SB2 WHERE B2_FILIAL = '"+xFilial("SC5")+"' AND B2_LOCAL = C6_LOCAL AND B2_COD = C6_PRODUTO AND SB2.D_E_L_E_T_ = ' '),0) ESTOQUE, "
    cQuery += "SUM(C6_QTDVEN) QTDPED, "
    //Tratamento da Reserva será feito abaixo item a item
    /*
    cQuery += "(		SELECT 	ISNULL(SUM(C9_QTDLIB),0)  "
    cQuery += "		FROM SC9010 (NOLOCK) A  "
    cQuery += "		WHERE 	A.D_E_L_E_T_ = ' ' AND 	C9_FILIAL = C6_FILIAL AND "
    cQuery += "		C9_NFISCAL = '' AND C9_BLEST = '' AND	C9_LOCAL = C6_LOCAL AND	C9_PRODUTO = C6_PRODUTO AND C6_ZZTPOPE <> '13'  "
    cQuery += ")RESERVA , "
    */
    cQuery += " 0 RESERVA, "
    cQuery += " 0 SALDO "
    cQuery += " FROM "+RetSqlName('SC6')+" (NOLOCK) SC6 "
    cQuery += "    INNER JOIN SF4010 F4 ON "
    cQuery += "    C6_TES = F4_CODIGO "
    cQuery += "    AND F4_ESTOQUE = 'S' "
    cQuery += "    AND F4.D_E_L_E_T_ = ' ' AND F4_FILIAL = '"+xFilial('SF4')+"' "
    cQuery += "WHERE C6_FILIAL = '"+xFilial("SC5")+"'"
    cQuery += "AND SC6.D_E_L_E_T_ = ' ' "
    cQuery += "AND C6_NUM IN "+FormatIn(cPedidos,'/')
    //cQuery += "AND C6_ZZTPOPE <> '13' "
    //cQuery += " GROUP BY C6_PRODUTO, C6_DESCRI "
    cQuery += " GROUP BY C6_FILIAL, C6_PRODUTO, C6_DESCRI, C6_LOCAL "
    cQuery += ") AS RESULT ORDER BY SALDO"

    dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
    If !(cAlias)->(Eof())
        While !(cAlias)->(Eof())

            cQuery2   := " SELECT ISNULL(SUM(C9_QTDLIB),0) AS RESERVA FROM "+RetSqlName('SC9')+" C9 "
            cQuery2   += " INNER JOIN SC6010 C6 ON "
            cQuery2   += " C9_PEDIDO = C6_NUM "
            cQuery2   += " AND C9_FILIAL = C6_FILIAL "
            cQuery2   += " AND C9_PRODUTO = C6_PRODUTO "
            cQuery2   += " AND C9_LOCAL = C6_LOCAL "
            cQuery2   += " AND C9_ITEM = C6_ITEM "
            //cQuery2   += " AND C6_ZZTPOPE <> '13' "
            cQuery2   += " AND C6.D_E_L_E_T_ = '' "
            cQuery2   += " INNER JOIN SF4010 F4 ON     
            cQuery2   += " C6_TES = F4_CODIGO "     
            cQuery2   += " AND F4_ESTOQUE = 'S' AND F4_FILIAL = C6_FILIAL " 
            cQuery2   += " AND F4.D_E_L_E_T_ = '' "
            cQuery2   += " WHERE "
            cQuery2   += " C9_PRODUTO = '"+(cAlias)->PRODUTO+"' "
            cQuery2   += " and C9_LOCAL = '"+(cAlias)->ARM+"' "
            cQuery2   += " and C9_FILIAL = '"+xFilial("SC5")+"'"
            cQuery2   += " AND C9_NFISCAL = '' AND C9_BLEST = '' "
            cQuery2   += " AND C9_BLCRED = '' "
            cQuery2   += " AND C9.D_E_L_E_T_ = '' "
            dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery2),"TMPRES",.T.,.T.)
            If TMPRES->(!Eof())
                nReserva := TMPRES->RESERVA
            Endif
            TMPRES->(DBCLOSEAREA())
            Aadd(aWbrPCP,{Iif((cAlias)->ESTOQUE>0 .and. (calias)->SALDO - nReserva >= 0, oOk, ono ),(cAlias)->PRODUTO,;
                                (cAlias)->DESCRICAO,;
                                AllTrim(Transform((cAlias)->ESTOQUE,'@E 9,999,999.99')),;
                                AllTrim(Transform((cAlias)->QTDPED,'@E 9,999,999.99')),;
                                AllTrim(Transform(nReserva,'@E 9,999,999.99')),;  //AllTrim(Transform((cAlias)->RESERVA,'@E 9,999,999.99')),;
                                AllTrim(Transform((calias)->SALDO - nReserva,'@E 9,999,999.99')),;
                                (cAlias)->ARM,;
                                AvalItPv((calias)->PRODUTO,cPedidos)})
            nReserva := 0
            (calias)->(dbSkip())
        EndDo
    Else
        Aadd(aWbrPCP,{oOk," "," "," "," "," "," "," "," "})
    EndIf
Else
    Aadd(aWbrPCP,{oOk," "," "," "," "," "," "," "," "})
EndIf
ASort(aWbrPCP, , ,  { | x,y | x[7] < y[7] }) //Ordena o Array para deixar os negativos de saldo primeiro
oWbrPCP:SetArray(aWbrPCP)
oWbrPCP:bLine := {|| {;
      aWbrPCP[oWbrPCP:nAT,1],;
      aWbrPCP[oWbrPCP:nAt,2],;
      aWbrPCP[oWbrPCP:nAt,3],;
      aWbrPCP[oWbrPCP:nAt,4],;
      aWbrPCP[oWbrPCP:nAt,5],;
      aWbrPCP[oWbrPCP:nAt,6],;
      aWbrPCP[oWbrPCP:nAt,7],;
      aWbrPCP[oWbrPCP:nAt,8],;
      aWbrPCP[oWbrPCP:nAt,9];
}}

oWbrPCP:Refresh()

Return()

Static Function AvalItPv(cSku,cPvs)

Local cPeds := ''
Local cQuery := ""
Local cAlias := GetNextAlias()
cQuery := "SELECT C6_NUM PEDIDO FROM "+RetSqlName('SC6')+" SC6 WHERE C6_FILIAL ='"+xFilial('SC6')+"' AND C6_NUM IN"+FormatIn(cPvs,'/')+" AND C6_PRODUTO ='"+cSku+"' AND SC6.D_E_L_E_T_ = ' ' "
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
While !(cAlias)->(Eof())
    cPeds += (cAlias)->PEDIDO+' | '
    (cAlias)->(dbSkip())
Enddo
(cAlias)->(dbCloseArea())

Return(cPeds)


Static Function Recalc(aSel)
    
    aPedido := aSel

    nPosVal := aScan(oWBrowse1:Aheaders,  'Valor')
    nPosVol := aScan(oWBrowse1:Aheaders,  'Volumes')
    nPosCub := aScan(oWBrowse1:Aheaders,  'Cubagem')
    
    nValor := val(replace(replace(asel[nPosVal], '.' , '' ), ',' , '.' ))
    nVolum := val(replace(replace(asel[nPosVol], '.' , '' ), ',' , '.' ))
    ncub   := val(replace(replace(asel[nPosCub], '.' , '' ), ',' , '.' ))
    
    nTotPed  := val(replace(replace(cGetPed, '.' , '' ), ',' , '.' ))
    nTotVol  := val(replace(replace(cGetVol, '.' , '' ), ',' , '.' ))
    nTotCub  := val(replace(replace(cGetCub, '.' , '' ), ',' , '.' ))
    nTotVal  := val(replace(replace(cGetVal, '.' , '' ), ',' , '.' ))

    If aSel[1]
        nTotPed++
        cGetPed  := AllTrim(Transform(nTotPed,'@E 9,999,999.99'))
        cGetVol  := AllTrim(Transform(nTotVol+nVolum,'@E 9,999,999.99'))
        cGetCub  := AllTrim(Transform(nTotCub+ncub,'@E 9,999,999.99'))
        cGetVal  := AllTrim(Transform(nTotVal+nValor,'@E 9,999,999.99'))
    Else
        nTotPed--
        cGetPed  := AllTrim(Transform(nTotPed,'@E 9,999,999.99'))
        cGetVol  := AllTrim(Transform(nTotVol-nVolum,'@E 9,999,999.99'))
        cGetCub  := AllTrim(Transform(nTotCub-ncub,'@E 9,999,999.99'))
        cGetVal  := AllTrim(Transform(nTotVal-nValor,'@E 9,999,999.99'))
    EndIf
    oGetCub:Refresh()
    oGetPed:Refresh()
    oGetVol:Refresh()
    oGetVal:Refresh()
    //FWMsgRun(, {|| fBrwPCP() }, "Processando", "Analisando dados para PCP")
Return()

Static Function GrvCarga()

Local lPegaNum := .F.
Local nPosVol := aScan(oWBrowse1:Aheaders,  'Volumes')
Local nPosCub := aScan(oWBrowse1:Aheaders,  'Cubagem')
Local nPosPed := aScan(oWBrowse1:Aheaders,  'Pedido')
Local nPosTra := aScan(oWBrowse1:Aheaders,  'Transportadora')
Local nPosRed := aScan(oWBrowse1:Aheaders,  'Redespacho')
Local cNumZBQ := ''
Local cMsgGrv := ''
Local cSeqDAI := '000000'
Local nPesDAK := 0
Local nVolDak := 0
Local nValDAK := 0
Local lGeraDAK := .F.
Local lvldGrv  := .T.
Local d
Local c
Local cTipo     := ''

FWMsgRun(, {|| UpdBrwPCP() }, "Processando Itens dos pedidos", "Analisando dados para demanda PCP...")        
lNumPCP  := .F.

For d := 1 To Len(oWbrPCP:aArray)

    nQtd := Val(Replace(Replace(oWbrPCP:aArray[d][7],'.',''),',','.'))
    cTipo   := Posicione( "SB1", 1, xFilial('SB1') + oWbrPCP:aArray[d][2], "B1_TIPO")

    If nQtd < 0 .and. cTipo <> 'MC'
        lvldGrv := .F.
    EndIf

Next d

If !lvldGrv
    MsgAlert('Não é possível gerar a carga devido a análise de demanda. Verifique o Painel PCP para maiores informações.','Validação de Estoque MB')
    Return(.F.)
EndIf

Begin Transaction

For c := 1 To Len(oWBrowse1:aArray)
    
    If oWBrowse1:aArray[c][1]
        //Posicionamento no Pedido de Venda
        dbSelectArea('SC5')
        dbSetOrder(1)
        dbSeek(xFilial('SC5')+oWBrowse1:aArray[c][2])
        
        //Primeira Etapa: Gera Dados DAI
        If !lPegaNum
            cNumDAI := GetSXENum('DAK','DAK_COD')
            ConfirmSx8()
            lPegaNum := .T.
            lGeraDAK := .T.
        EndIf
        
        //Verifica registros indevidos na SC9
        FWMsgRun(, {|| VldSC9(SC5->C5_NUM) }, "Processando Itens dos pedidos", "Validando Reservas...")        
        
        cSeqDAI := Soma1(cSeqDAI)
        RecLock('DAI',.T.)
        Replace DAI->DAI_FILIAL With xFilial('DAI')
        Replace DAI->DAI_COD With cNumDAI
        Replace DAI->DAI_SEQCAR With '01'
        Replace DAI->DAI_SEQUEN With cSeqDAI
        Replace DAI->DAI_PEDIDO With SC5->C5_NUM
        Replace DAI->DAI_CLIENT With SC5->C5_CLIENT
        Replace DAI->DAI_LOJA With SC5->C5_LOJACLI
        Replace DAI->DAI_PESO With SC5->C5_PESOL
        Replace DAI->DAI_CAPVOL With SC5->C5_ZZCUBA
        Replace DAI->DAI_PERCUR With "999999"
        Replace DAI->DAI_ROTA With "999999"
        Replace DAI->DAI_ROTEIR With "999999"
        Replace DAI->DAI_DATA With Date()
        Replace DAI->DAI_HORA With Time()
        Replace DAI->DAI_CARORI With "CARGA"
        MsUnlock('DAI')
        nPesDAK += DAI->DAI_PESO
        nVolDak += DAI->DAI_CAPVOL
        nValDAK += SC5->C5_ZTOTPED

         //Proxima Etapa: Gero a Reserva de estoque e adequo com a carga
        dbSelectArea('SC6')
        dbSetOrder(1)
        dbSeek(xFilial('SC6')+SC5->C5_NUM)
        While !SC6->(Eof()) .And. SC6->C6_FILIAL+SC6->C6_NUM == SC5->C5_FILIAL+SC5->C5_NUM
            dbSelectArea('SC9')
            dbSetOrder(1)
            If !dbSeek(SC6->C6_FILIAL+SC6->C6_NUM+SC6->C6_ITEM+'01'+SC6->C6_PRODUTO)
                dbSelectArea('SB1')
                dbSetOrder(1)
                dbSeek(xFilial('SB1')+SC6->C6_PRODUTO)
                Reclock('SC9',.T.)
                Replace SC9->C9_FILIAL With xFilial( 'SC9' )
                Replace SC9->C9_PEDIDO With SC6->C6_NUM
                Replace SC9->C9_ITEM With SC6->C6_ITEM
                Replace SC9->C9_CLIENTE With SC6->C6_CLI
                Replace SC9->C9_LOJA With SC6->C6_LOJA
                Replace SC9->C9_PRODUTO With SC6->C6_PRODUTO
                Replace SC9->C9_QTDLIB With SC6->C6_QTDVEN
                Replace SC9->C9_XQTLIBC With SC6->C6_QTDVEN
                Replace SC9->C9_DATALIB With Date()
                Replace SC9->C9_SEQUEN With "01"
                Replace SC9->C9_GRUPO With SB1->B1_GRUPO
                Replace SC9->C9_PRCVEN With SC6->C6_PRCVEN
                Replace SC9->C9_LOCAL With SC6->C6_LOCAL
               // Replace SC9->C9_TPCARGA With '1'
                Replace SC9->C9_RETOPER With '2'
                Replace SC9->C9_DATENT With Date()
                Replace SC9->C9_SOLFLG With 0
                //Replace SC9->C9_XESTCAR With 
                MsUnLock('SC9')
            
                //ALTERADO POR TIAGO STOCCO - OBIFY TRATAMENTO DA B2 RESERVA - 08-04-22
                dbSelectArea('SB2')
                SB2->(dbSetOrder(1))
                If SB2->(dbSeek(xFilial("SB2")+SC6->C6_PRODUTO+SC6->C6_LOCAL))
                    SB2->(RecLock("SB2",.F.))
                        SB2->B2_RESERVA := SB2->B2_RESERVA+SC6->C6_QTDVEN  
                        SB2->B2_RESERV2 := SB2->B2_RESERV2+ConvUm(SC6->C6_PRODUTO,SC6->C6_QTDVEN,0,2)
                        SB2->B2_QPEDVEN := SB2->B2_QPEDVEN-SC6->C6_QTDVEN  
                        SB2->B2_QPEDVE2 := SB2->B2_QPEDVE2-ConvUm(SC6->C6_PRODUTO,SC6->C6_QTDVEN,0,2)
                    SB2->(MsUnlock())
                EndIf            
            EndIf
            SC6->(dbSkip())
        EndDo
        
        dbSelectArea('SC9')
        dbSetOrder(1)
        If dbSeek(xFilial('SC9')+oWBrowse1:aArray[c][2])
            While !SC9->(Eof()) .And. SC9->C9_FILIAL+SC9->C9_PEDIDO == xFilial('SC9')+oWBrowse1:aArray[c][2]
                RecLock('SC9',.F.)
                If !Empty(SC9->C9_BLEST)
                    Replace SC9->C9_BLEST With ' '
                    Replace SC9->C9_DATALIB With Date()
                    // LINHA CUSTOMIZADA PARA TESTES
                    Replace SC9->C9_BLCRED With ' '
                EndIf
                Replace SC9->C9_CARGA With cNumDAI
                Replace SC9->C9_SEQCAR With '01'
                Replace SC9->C9_SEQENT With cSeqDAI
                Replace SC9->C9_BLCRED With ' '
                MsUnlock('SC9')
                SC9->(dbSkip())
            Enddo
        EndIf
        //Adequo o pedido 
        RecLock('SC5',.F.)
        Replace SC5->C5_ZCARGA With cNumDAI
        Replace SC5->C5_XSTSOBS With 'Recebido em Apto a Faturar'
        Msunlock('SC5')
    Endif
Next c

If lGeraDAK
    RecLock('DAK',.T.)
    Replace DAK->DAK_FILIAL With xFilial('DAK')
    Replace DAK->DAK_COD With cNumDAI
    Replace DAK->DAK_SEQCAR With '01'
    Replace DAK->DAK_ROTEIR With '999999'
    Replace DAK->DAK_PESO With nPesDAK
    Replace DAK->DAK_CAPVOL With nVolDak
    Replace DAK->DAK_PTOENT With 1
    Replace DAK->DAK_VALOR With nValDAK
    Replace DAK->DAK_DATA With Date()
    Replace DAK->DAK_HORA With Time()
    Replace DAK->DAK_JUNTOU With "MANUAL"
    Replace DAK->DAK_ACECAR With "2"
    Replace DAK->DAK_ACEVAS With "2"
    Replace DAK->DAK_ACEFIN With "2"
    Replace DAK->DAK_FLGUNI With "2"
    Replace DAK->DAK_CDTPOP With "1"
    MsUnlock('DAK')
    cMsgGrv := 'Gerada Carga: '+cNumDAI+Chr(13)+Chr(10)
EndIf

End Transaction

If !Empty(cMsgGrv)
    MsgInfo(cMsgGrv,'Conclusao de processo')
    If MsgYesNo('Deseja Imprimir Ordem de separaçaõ ?')
        U_MBRFAT04()
    EndIf
    oDlg:End()
EndIf

Return()

Static Function GrPcp()
Local d
FWMsgRun(, {|| UpdBrwPCP() }, "Processando Itens dos pedidos", "Analisando dados para demanda PCP...")        
lNumPCP  := .F.

For d := 1 To Len(oWbrPCP:aArray)
    nQtd := Val(Replace(Replace(oWbrPCP:aArray[d][7],'.',''),',','.'))
    If nQtd < 0
        If !lNumPCP
            cNumZBP := GetSXENum('ZBP','ZBP_NUM')
            ConfirmSX8()
            lNumPCP := .T.
        EndIf
        RecLock('ZBP',.T.)
        Replace ZBP->ZBP_NUM With cNumZBP
        Replace ZBP->ZBP_COD With oWbrPCP:aArray[d][2]
        Replace ZBP->ZBP_DESCRI With oWbrPCP:aArray[d][3]
        Replace ZBP->ZBP_USRSOL With cUserName
        Replace ZBP->ZBP_QTDSOL With nQtd*-1
        Replace ZBP->ZBP_DATA With Date()
        //Replace ZBP->ZBP_EMBARQ With cNumZBQ
        Replace ZBP->ZBP_PEDS With oWbrPCP:aArray[d][9]
        MsUnLock('ZBP')
    EndIf
Next d

If lNumPCP
    MsgAlert('Gerada Demanda PCP ' + cNumZBP )
EndIf

Return()


Static Function VldSC9(cNumPv)

Local aArea := GetArea()
Local cAlias := GetNextAlias()
Local cQuery := ""
Local cUPDSC9 := ""

 //APAGAR SC9 do pedido que esteja com carga vazia, antes de gerar novamente para evitar duplicidade da SC9 ou de qtde
cUPDSC9 := " UPDATE "+RetSqlName("SC9")+" "
cUPDSC9 += " SET D_E_L_E_T_ = '*', C9_NUMSERI = 'MBGRCARGA', "
cUPDSC9 += " R_E_C_D_E_L_ = R_E_C_N_O_ "
cUPDSC9 += " WHERE "
cUPDSC9 += " C9_FILIAL = '"+xFilial("SC9")+"' "
cUPDSC9 += " AND C9_PEDIDO = '" + cNumPv + "' "
cUPDSC9 += " AND C9_NFISCAL = '' "
cUPDSC9 += " AND C9_CARGA = '' "
cUPDSC9 += " AND D_E_L_E_T_ = '' "

If (TcSqlExec(cUPDSC9) < 0)
    MsgAlert := "Falha no UPD SC9 - TCSQLError(): " + TCSQLError()
EndIf

/*
cQuery += "SELECT R_E_C_N_O_ RECNO FROM "+RetSqlName('SC9')+" WHERE C9_FILIAL = '"+xFilial("SC5")+"'"
cQuery += "AND C9_PEDIDO ='"+cNumPv+"' "
cQuery += " AND D_E_L_E_T_ = ' ' "
cQuery += "AND NOT EXISTS("
cQuery += "	SELECT * FROM "+RetSqlName('SC6')
cQuery += "	WHERE C6_FILIAL = C9_FILIAL AND C6_NUM = C9_PEDIDO AND C6_PRODUTO = C9_PRODUTO "
cQuery += "	AND D_E_L_E_T_ =' ' "
cQuery += ")"
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
While !(cAlias)->(Eof())
    dbSelectArea('SC9')
    SC9->(dbGoto((cAlias)->RECNO))
    RecLock('SC9',.F.)
    Replace SC9->C9_NUMSERI With "MBGRCARGA"
    SC9->(dbDelete())
    MsUnLock('SC9')
    (cAlias)->(dbSkip())
EndDo
(cAlias)->(dbCloseArea())
*/
RestArea(aArea)

Return()

Static Function CrgLibCarga()

Local cAlias := GetNextAlias()
Local cQuery := ""
cQuery := "SELECT C5_NUM PEDIDO FROM "+RetSqlName('SC5')+"  SC5 "
cQuery += "WHERE C5_FILIAL = '"+xFilial("SC5")+"'"
cQuery += "AND C5_ZCARGA !='      ' "
cQuery += "AND SC5.D_E_L_E_T_ = ' ' "
cQuery += "AND NOT EXISTS( "
cQuery += "	SELECT * "
cQuery += "	FROM "+RetSqlName('DAI')+" DAI "
cQuery += "	WHERE DAI_PEDIDO = C5_NUM "
cQuery += "	AND C5_FILIAL = DAI_FILIAL "
cQuery += "	AND DAI.D_E_L_E_T_= ' ' "
cQuery += ")"
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)

While !(cAlias)->(Eof())
    dbSelectArea('SC5')
    dbSetOrder(1)
    If dbSeek(xFilial('SC5')+(cAlias)->PEDIDO)
        RecLock('SC5',.F.)
        Replace SC5->C5_ZCARGA With '      '
        MsUnlock('SC5')
    EndIf
    (cAlias)->(dbSkip())
EndDo
(cAlias)->(dbCloseArea())

Return()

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
	cQuery += "AND C5_ZSTATUS !='60' "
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

Static Function fOutrosPed()

default cKeySC5 := " "
Local cquery    := ""
Local cGrupoCli := ""
Local aRet      := {}
Local cAlias    := ""
Local aArea     := GetArea()
Private aCols   := {}
Private aRotina := {}
Private aHeader  :={"Filial", "Pedido", "Total", "Emissão", "Status", "Operação"}

nPosCli := aScan(oWBrowse1:Aheaders,  'Cliente')
nPosPed := aScan(oWBrowse1:Aheaders,  'Pedido')
nPosOutro := aScan(oWBrowse1:Aheaders,  'Outros Pedidos')
cCli := Replace(SubStr(aWBrowse1[oWBrowse1:nAt,nPosCli],1,9),'/','')

If aWBrowse1[oWBrowse1:nAt,nPosOutro] < 1
	MsgInfo('Não existem outros pedidos do cliente/grupo na empresa.')
	Return()
EndIf

dbSelectArea('SC5')
dbSetOrder(1)
If dbSeek(cFilAnt+aWBrowse1[oWBrowse1:nAt,nPosPed])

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
	cQuery += "AND C5_ZSTATUS !='60' "
	cQuery += "AND C5_NUM !='"+SC5->C5_NUM+"' "
	cQuery += "AND SA1.D_E_L_E_T_ =' ' AND SC5.D_E_L_E_T_= ' ' AND C5_NOTA = '       ' "
	cQuery += "ORDER BY C5_EMISSAO DESC "
	
	cAlias := MpSysOpenQuery(cQuery)

	While !(calias)->(Eof())
		aAdd(aCols,{ (cAlias)->C5_FILIAL, (calias)->C5_NUM, Transform((calias)->C5_ZTOTPED,'@E 99,999.99'), dtoc(stod((calias)->C5_EMISSAO)), (cAlias)->STATUS, (cAlias)->OPERACAO })
		(cAlias)->(dbSkip())
	EndDo
    (cAlias)->(dbCloseArea())

    DEFINE MSDIALOG oDlg TITLE OemToAnsi("Pedidos Cliente/Grupo") FROM 0,0 TO 18,85 OF oMainWnd //"Cambio Moedas Contabeis"
    oLbx := RDListBox(0.2, 0.2, 334, 110, aCols, aHeader,{10,10,10,10,10,10})
    ACTIVATE DIALOG oDlg CENTERED	

EndIf

Return()
