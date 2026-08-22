#Include "Totvs.ch"
#INCLUDE 'FWMVCDEF.CH'

User Function MbPvLbMc()

//Local oFont1 := TFont():New("MS Sans Serif",,016,,.T.,,,,,.F.,.F.)
Local oFont1 := TFont():New("Arial",,018,,.F.,,,,,.F.,.F.)

oSize := FWDefSize():New(.T.)
oSize:AddObject("MASTER" ,100,100,.T.,.T.)
oSize:AddObject("TOP" ,020,100,.T.,.T.)
oSize:AddObject("BROWSER" ,070,100,.T.,.T.)
oSize:AddObject("BOTTON" ,010,100,.T.,.T.)
oSize:lLateral := .F.				
oSize:lProp := .T.
oSize:Process()

Private nComboBo1 := 0
Private nComboBo2 := 0
Private aItens := {}
Private aTabs := {}
Private nPMcMin := 0
Private lSuperv := .f.
Private lGeren := .f.
Private lDiretor := .F.
Private nAliqPIs := GetNewPar('MV_TXPIS',0)
Private nAliqCof := GetNewPar('MV_TXCOFIN',0)

Private aEstadosIcm	:=	{'AC', 0.07, 'AL', 0.07, 'AM', 0.07, 'AP', 0.07, 'BA', 0.07, 'CE', 0.07, 'DF', 0.07, 'ES', 0.07, 'EX', 0.07, 'GO', 0.07, 'MA', 0.07, 'MG', 0.12, 'MS', 0.07, 'MT', 0.07, 'PA', 0.07, 'PB', 0.07, 'PE', 0.07, 'PI', 0.07, 'PR', 0.12, 'RJ', 0.12, 'RN', 0.07, 'RO', 0.07, 'RR', 0.07, 'RS', 0.12, 'SC', 0.12, 'SE', 0.07, 'SP', 0.18, 'TO', 0.07}

If Empty(funName())

    MsgRun("Preparando Ambiente","Dev" , { || RPCSetEnv( '01', '01', ,,,, {}) } ) 
    dbSelectArea('SC5')
    dbSetOrder(1)
    dbSeek(xFilial('SC5')+'186945')
EndIf

oGetEmb := nil
oGetOp := nil
oGetSai := nil
oGetRes := Nil
oGetComis := Nil
oGetContra := Nil

nGetEmb := 0
nGetOp  := GetNewPar( 'MV_PERCOP' , 22)
nGetSai := GetNewPar( 'MV_PERCSAI' , 9)
nGetRes := GetNewPar( 'MV_PERCRES' , 5)
nGetComis := 0
nGetContra := 0
cGetVerbas := ''

nEmb := 0
cTipoAc := ""
/*If __cUserId $ GetNewPar('MV_ORCGDIR','002128/000409') 
    nModelo := Aviso("Tipo de Consulta", "Selecione a Opção", { "Modelo Usuário", "Modelo Diretor"}, 1)
    lDiretor := nModelo == 2
    If nModelo==2
        cTipoAc := " [Acesso Diretor] "
    EndIf
Else
    lDiretor := .F.
EndIf

If __cUserId $ GetNewPar('MV_ORCGSUP','002128/000409')
    lSuperv := .T.
    cTipoAc := " [Supervisor] "
Endif

If __cUserId $ GetNewPar('MV_ORCGGER','002128/000409')
    lGeren := .T.
    cTipoAc := " [Gerente] "
Endif
*/
nModelo := 2//Aviso("Tipo de Consulta", "Selecione a Opção", { "Modelo Usuário", "Modelo Diretor"}, 1)
lDiretor := nModelo == 2

dbSelectArea('SA1')
dbSetOrder(1)
If dbSeek(xFilial('SA1')+SC5->C5_CLIENT+SC5->C5_LOJACLI)
    //Valida Verbas cadastradas na AOB
    dbSelectArea('AOB')
    dbSetOrder(2)
    If dbSeek(xFilial('AOB')+'SA1'+SA1->A1_FILIAL+SA1->A1_COD+SA1->A1_LOJA)
        While !AOB->(Eof()) .And. AllTrim(AOB->AOB_ENTIDA+AOB->AOB_CHAVE) =="SA1"+SA1->A1_FILIAL+SA1->A1_COD+SA1->A1_LOJA
            If AOB->AOB_XVIGEN >= Date()
                nGetcontra += AOB->AOB_XPERCE
            EndIf
            AOB->(dbSkip())
        EndDo
    EndIf
EndIf

nIcm := If(SA1->A1_EST == 'SC',12,4)

nPosIcm:= aScan(aEstadosICM,{|x| Transform(x,'@E') == SA1->A1_EST})

nIcm := aEstadosIcm[nPosIcm + 1]*100
aliqPis := 0.0165
aliqCof := 0.076

//aAdd(aFuncoes, { "Posicao Produto"	, "Posicao Produto"	, "BTN_BITMAP_INFO2"			,{|| ExecBlock("ISS011" , .F. , .F. ,{.T.,alltrim(aCols[n,1])})},.T.,.T.,4,{7,"Ctrl+G"}})	

/*SetKey( VK_F4,	{ || FWMsgRun(, {|| fPosProd()  }, "Processando", "Consultando Posição Produto" ) } )
SetKey( VK_F5,	{ || FWMsgRun(, {|| fVerHist() }, "Processando", "Consultando Histórico do Cliente X Produto" ) } )
SetKey( VK_F6,	{ || FWMsgRun(, {|| fReport() }, "Processando", "Gerando Dados para Relatório" ) } )*/
SetKey( K_CTRL_P,	{ ||  fPesqPRD()  } )
//SetKey( VK_F4,	{|| ExecBlock("ISS015" , .F. , .F. ,{.T.,alltrim(aItens[oBrowse:nAt,nPosCod])})} )

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Orçamento Gerencial"+cTipoAC+SC5->C5_NUM+ " | "+SA1->A1_COD+"/"+SA1->A1_LOJA+"-"+AllTrim(SA1->A1_NOME)) PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

//cQuery := GrQuery()
//cAlias := GetNextAlias()

@ 001, 001 GROUP oGroup1 TO 050, oSize:aWindSize[4]/2 OF oDlg COLOR 0, 16777215 PIXEL

@ 002, 005 SAY oSay1 PROMPT "Cliente: "+SA1->A1_COD+SA1->A1_LOJA+' '+SA1->A1_NOME SIZE 250, 050 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 025, 005 SAY oSay1 PROMPT "Valor Embalagem" SIZE 080, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL

//@ 012, 005 MSCOMBOBOX oComboBo1 VAR nComboBo1 ITEMS {"100","50","35","20"} SIZE 034, 012 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 035, 005 MSGET oGetEmb VAR nGetEmb SIZE 050, 010 OF oDlg Font oFont1 PicTure "@E 999,999.99" When .F. COLORS 0, 16777215 PIXEL

//@ 002, (oSize:aWindSize[4]/2)-250 SAY oSay1 PROMPT "Cliente" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
@ 025, 005 SAY oSay1 PROMPT "Contrato" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 002, (oSize:aWindSize[4]/2)-150 SAY oSay1 PROMPT "Operação" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 002, (oSize:aWindSize[4]/2)-100 SAY oSay1 PROMPT "Saídas" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 002, (oSize:aWindSize[4]/2)-50 SAY oSay1 PROMPT "Contingência" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL

/*@ 002, (oSize:aWindSize[4]/2)-100 SAY oSay1 PROMPT "MC Mínimio" SIZE 080, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
@ 025, (oSize:aWindSize[4]/2)-100 MSCOMBOBOX oComboBo2 VAR nComboBo2 ITEMS {"36","38","40"} SIZE 034, 012 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL*/

//@ 002, 125 SAY oSay1 PROMPT "MC Mínimio" SIZE 080, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL

//@ 012, (oSize:aWindSize[4]/2)-250 MSGET oGetComis  VAR nGetComis  SIZE 040, 010 OF oDlg Font oFont1 PicTure "@E 99.99%" When .F. COLORS 0, 16777215 PIXEL
@ 035, 005 MSGET oGetContra  VAR nGetContra  SIZE 040, 010 OF oDlg Font oFont1 PicTure "@E 99.99%" When .F. COLORS 0, 16777215 PIXEL
/*@ 012, (oSize:aWindSize[4]/2)-150 MSGET oGetop  VAR nGetOp  SIZE 040, 010 OF oDlg Font oFont1 PicTure "@E 99.99%" When .F. COLORS 0, 16777215 PIXEL
@ 012, (oSize:aWindSize[4]/2)-100 MSGET oGetSai VAR nGetSai SIZE 040, 010 OF oDlg Font oFont1 PicTure "@E 99.99%" When .F. COLORS 0, 16777215 PIXEL
@ 012, (oSize:aWindSize[4]/2)-50 MSGET oGetRes VAR nGetRes SIZE 040, 010 OF oDlg Font oFont1 PicTure "@E 99.99%" When .F. COLORS 0, 16777215 PIXEL
*/
@ 051, 001 GROUP oGroup2 TO (oSize:aWindSize[3]/2)-70, oSize:aWindSize[4]/2  PROMPT "Itens Pedido"  OF oDlg COLOR 0, 16777215 PIXEL
@ (oSize:aWindSize[3]/2)-69, 001 GROUP oGroup3 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2  PROMPT "Resumo Tabelas"  OF oDlg COLOR 0, 16777215 PIXEL
@ 032, (oSize:aWindSize[4]/2)-300 SAY oSay2 PROMPT "*CTRL+P Para Buscar Produto" SIZE 240, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
@ 040, (oSize:aWindSize[4]/2)-300 SAY oSay2 PROMPT "*Duplo Clique / Enter na linha para ações especiais no Item." SIZE 240, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL

//@ 037,(oSize:aWindSize[4]/2)-62 Button "Exportar Relatório" Size 60,12 Action (fExpData(aItens))  Of oDlg Font oFont1 Pixel


//Tratamento Combo Embalagem---
/*Do CASE
    Case SL1->L1_ISSEMB == 2
        oComboBo1:nAt := 1
        cEmb := "(Original Pedido: 100)"
    Case SL1->L1_ISSEMB == 1
        oComboBo1:nAt := 2
        cEmb := "(Original Pedido: 50)"
    Case SL1->L1_ISSEMB == 0.7
        oComboBo1:nAt := 3
        cEmb := "(Original Pedido: 35)"
    Case SL1->L1_ISSEMB == 0.4
        oComboBo1:nAt := 4
        cEmb := "(Original Pedido: 20)"
    OTHERWISE
        oComboBo1:nAt := 1
        cEmb := "(Original Pedido: 100*)"
End Do
nEmb := Val(oComboBo1:aItems[oComboBo1:nAt])/100*/
nEmb := 1

//@ 012, 40 SAY oSay2 PROMPT cEmb SIZE 240, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL


//-----------------------------
//oComboBo1:bChange := {|| MsgInfo(oComboBo1:aItems[oComboBo1:nAt])}

//oComboBo2:nAt := 1

nPMcMin := 20//Val(oCombobo2:aItems[oComboBo2:nAt])

//oComboBo1:bChange := {|| Recalc() }
//oComboBo2:bChange := {|| Recalc() }

aItens := fItens()

oBrowse := FWFormBrowse():New()
//oBrowse:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrowse:SetDataArray()
oBrowse:SetArray( aItens )
oBrowse:SetOwner(oGroup2)
oBrowse:DisableDetails()
oBrowse:DisableReport()
//oBrowse:AddButton("Filt   ro Operadores",{|| FilOper() },,,,.F.,1)  
oBrowse:AddButton("Imprimir Orçamento",{|| U_IsRped70() },,,,.F.,1)  
oBrowse:AddButton("Gravar Alterações",{|| GrvPed() },,,,.F.,1)  
oBrowse:lOptionReport := .T.
oBrowse:SetEditCell( .T.,{||.T.} ) 
//oBrowse:SetPreEditCell( {||.T.}  )
oBrowse:AddStatusColumns( { || BrwStatus() }, { || BrwLegend() } )
oBrowse:SetInsert(.F.)

aCampos := {}   

aadd(aCampos, {'aItens[oBrowse:nat,nPosItem]'  , 'Item'                                                                                                          , 'C', 03, 2, '@!'             , 'ITEM'   , .F.})
aadd(aCampos, {'aItens[oBrowse:nat,nPosCod]'   , 'Ref.'                                                                                                          , 'C', 10, 1, '@!'             , 'CODIGO' , .T.})
aadd(aCampos, {'aItens[oBrowse:nat,nPosTab]'   , 'Tabela'                                                                                                        , 'C', 02, 1, '@E'             , 'TABELA' , .T.})
aadd(aCampos, {'aItens[oBrowse:nat,nPosDescri]', 'Descrição'                                                                                                     , 'C', 10, 3, '@E'             , 'DESCRIC', .T.})
aadd(aCampos, {'aItens[oBrowse:nat,nPosQtd]'   , 'Qtd.'                                                                                                          , 'N', 12, 1, '@E 999,999'     , 'QTD'    , .T.})
aadd(aCampos, {'aItens[oBrowse:nat,nPosPrcTab]', 'Prc Tabela'                                                                                                    , 'N', 12, 1, '@E 999,999.9999', 'VNDTAB' , .T.})
aadd(aCampos, {'aItens[oBrowse:nat,nPosVLiq]'  , 'Venda Final'                                                                                                   , 'N', 12, 1, '@E 999,999.9999', 'VNDLIQ' , .T.})
aadd(aCampos, {'aItens[oBrowse:nat,nPosPDesc]' , 'Desconto'                                                                                                      , 'N', 12, 1, '@E 999.99'      , 'PDESC'  , .T.})
aadd(aCampos, {'aItens[oBrowse:nat,nPosPMC]'   , '% MC'                                                                                                          , 'N', 12, 1, '@E 999.99'      , 'PMC'    , .T.})
aadd(aCampos, {'aItens[oBrowse:nat,nPosPLB]'   , 'LB'                                                                                                            , 'N', 12, 1, '@E 999.99'      , 'PLB'    , .T.})
aadd(aCampos, {'aItens[oBrowse:nat,nPosCusto]' , 'Custo'                                                                                                         , 'N', 12, 1, '@E 999,999.9999', 'CUSTO'  , lDiretor})
aadd(aCampos, {'aItens[oBrowse:nat,nPosVPIS]'  , 'PIS [' +AllTrim(Transform(nAliqPIs, '@E 99.99%' ))+ ']'                                                        , 'N', 12, 1, '@E 9,999.9999'  , 'VPIS'   , lDiretor})
aadd(aCampos, {'aItens[oBrowse:nat,nPosVCof]'  , 'Cofins [' +AllTrim(Transform(nAliqCof, '@E 99.99%' ))+ ']'                                                     , 'N', 12, 1, '@E 9,999.9999'  , 'VCOF'   , lDiretor})
aadd(aCampos, {'aItens[oBrowse:nat,nPosVIRPJ]' , 'IRPJ/CSLL [3%]'                                                                                                , 'N', 12, 1, '@E 9,999.9999'  , 'VIRPJ'  , lDiretor})
aadd(aCampos, {'aItens[oBrowse:nat,nPosVICMS]' , 'ICMS [' +AllTrim(Transform(nIcm, '@E 99.99%' ))+ ']'                                                           , 'N', 12, 1, '@E 9,999.9999'  , 'VICMS'  , lDiretor})
aadd(aCampos, {'aItens[oBrowse:nat,nPosPComis]', '% Comissão'                                                                                                    , 'N', 12, 1, '@E 999.99'      , 'PCOMIS' , .F.})
aadd(aCampos, {'aItens[oBrowse:nat,nPosVComis]', 'Comissão'                                                                                                      , 'N', 12, 1, '@E 9,999.9999'  , 'VCOMIS' , .F.})
aadd(aCampos, {'aItens[oBrowse:nat,nPosContra]', 'Contrato [' +AllTrim(Transform(nGetContra, '@E 99.99%' ))+']'                                                  , 'N' , 12, 1, '@E 9,999.9999' , 'CONTRATO' , lDiretor})
aadd(aCampos, {'aItens[oBrowse:nat,nPosVMC]'   , 'Valor MC'                                                                                                      , 'N', 12, 1, '@E 9,999.9999'  , 'VMC'    , lDiretor})

nPosItem   := aScan(aCampos,{|x| x[7]=="ITEM"})
nPosCod    := aScan(aCampos,{|x| x[7]=="CODIGO"})
nPosTab    := aScan(aCampos,{|x| x[7]=="TABELA"})
nPosDescri := aScan(aCampos,{|x| x[7]=="DESCRIC"})
nPosQtd    := aScan(aCampos,{|x| x[7]=="QTD"})
nPosPrcTab := aScan(aCampos,{|x| x[7]=="VNDTAB"})
nPosLcTab  := aScan(aCampos,{|x| x[7]=="LCTAB"})
nPosPDesc  := aScan(aCampos,{|x| x[7]=="PDESC"})
nPosVLiq   := aScan(aCampos,{|x| x[7]=="VNDLIQ"})
nPosCusto  := aScan(aCampos,{|x| x[7]=="CUSTO"})
nPosLcLiq  := aScan(aCampos,{|x| x[7]=="LCLIQ"})
nPosVlEmb  := aScan(aCampos,{|x| x[7]=="VLREMB"})
nPosVPIS   := aScan(aCampos,{|x| x[7]=="VPIS"})
nPosVCof   := aScan(aCampos,{|x| x[7]=="VCOF"})
nPosVIRPJ  := aScan(aCampos,{|x| x[7]=="VIRPJ"})
nPosVICMS  := aScan(aCampos,{|x| x[7]=="VICMS"})
nPosPComis := aScan(aCampos,{|x| x[7]=="PCOMIS"})
nPosVComis := aScan(aCampos,{|x| x[7]=="VCOMIS"})
nPosContra := aScan(aCampos,{|x| x[7]=="CONTRATO"})
nPosVMC    := aScan(aCampos,{|x| x[7]=="VMC"})
nPosPMC    := aScan(aCampos,{|x| x[7]=="PMC"})
nPosPLB    := aScan(aCampos,{|x| x[7]=="PLB"})
nPosMinMc  := aScan(aCampos,{|x| x[7]=="MINMC"})
nPosFinal  := aScan(aCampos,{|x| x[7]=="FINAL"})
nPosVSug   := aScan(aCampos,{|x| x[7]=="VNDSUG"})

For nI := 1 To Len( aCampos )
    If aCampos[ni][8]
        ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrowse
    EndIf
Next nI

For c := 1 To Len(oBrowse:aColumns)
    If Upper(oBrowse:aColumns[c]:cTitle) == "VENDA LIQUIDA"
        oBrowse:aColumns[c]:lEdit    := .T.
        oBrowse:aColumns[c]:cReadVar := 'aItens[oBrowse:nat,nPosVLiq]'
        oBrowse:aColumns[c]:bValid   := {|| fVldPrc()}
    EndIf

    If Upper(oBrowse:aColumns[c]:cTitle) == "QTD."
        oBrowse:aColumns[c]:lEdit    := .T.
        oBrowse:aColumns[c]:cReadVar := 'aItens[oBrowse:nat,nPosQtd]'
        //oBrowse:aColumns[c]:bValid   := {|| fVldPrc()}
        oBrowse:aColumns[c]:bValid   := {|| fVldMul()}
    EndIf
Next c

//FWMsgRun(, {|| CalcSug() }, "Analise de Valores..." , "Calculando Sugestão de vendas...")

//oBrowse:bldblclick := {|| ExecBlock("ISS015" , .F. , .F. ,{.T.,alltrim(aItens[oBrowse:nAt,nPosCod])})} 
//oBrowse:bldblclick := {|| fOptLinha()}

oBrowse:Activate()


FWMsgRun(, {|| CalcTabs() }, "Analise de Valores Pedido "+SC5->C5_NUM , "Calculando Margem de Tabelas...")

oBrwTabs := FWFormBrowse():New()
oBrwTabs:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrwTabs:SetDataArray()
oBrwTabs:SetArray( aTabs )
oBrwTabs:SetOwner(oGroup3)
oBrwTabs:DisableDetails()
oBrwTabs:DisableReport()
oBrwTabs:AddStatusColumns( { || BrwStTab() }, { || BrwLegend() } )
//oBrowse:AddButton("Filtro Operadores",{|| FilOper() },,,,.F.,1)  
//oBrowse:AddButton("Exportar Planilha",{|| fReport() },,,,.F.,1)  
		
aCampTab := {}

aadd(aCampTab, {'aTabs[oBrw:At(),01]', 'Tabela'             , 'C', 03, 2, '@E'})
aadd(aCampTab, {'aTabs[oBrw:At(),02]', 'Total Tabela'       , 'N', 15, 2, '@E 999,999.99'})
aadd(aCampTab, {'aTabs[oBrw:At(),03]', 'Total Venda Liquida', 'N', 12, 2, '@E 999,999.99'})
aadd(aCampTab, {'aTabs[oBrw:At(),04]', 'Desconto'           , 'N', 6 , 2, '@E 999.99'})
aadd(aCampTab, {'aTabs[oBrw:At(),05]', '% Participação'     , 'N', 12, 2, '@E 999,999.99'})
aadd(aCampTab, {'aTabs[oBrw:At(),06]', '% MC'               , 'N', 12, 2, '@E 999.99'})
aadd(aCampTab, {'aTabs[oBrw:At(),07]', 'LB'                 , 'N', 12, 2, '@E 999.99'})
aadd(aCampTab, {'aTabs[oBrw:At(),08]', 'Custo'              , 'N', 12, 2, '@E 999,999.99'})

 
For nI := 1 To Len( aCampTab )
    ADD COLUMN oColumn DATA &( '{ |oBrw| ' + aCampTab[nI][1] + ' }' ) Title aCampTab[nI][2]  PICTURE aCampTab[nI][6] Of oBrwTabs
Next nI

oBrwTabs:Activate()

ACTIVATE MSDIALOG oDlg CENTERED

Return()


Static Function BrwStatus()
//Return Iif(aItens[oBrowse:nAt][nPosFinal]>=0,"BR_VERDE","BR_VERMELHO")
Return("BR_VERDE")

Static Function BrwStTab()
//Return Iif(aTabs[oBrwTabs:nAt][10]>=0,"BR_VERDE","BR_VERMELHO")
Return ("BR_VERDE")

//----------------------------------------------------------
Static Function BrwLegend()
Local oLegend := FWLegend():New()

oLegend:Add("","BR_VERDE" , "VERDE" ) 
 oLegend:Add("","BR_VERMELHO", "VERMELHO" ) 
 oLegend:Activate()
 oLegend:View()
 oLegend:DeActivate()

Return


Static Function fItens()

Local aItens := {}

Local cQuery := ""
Local cAlias := GetNextAlias()

cQuery := "SELECT C6_ITEM ITEM, rtrim(C6_PRODUTO) PRODUTO, C6_ZTABELA TABELA, C6_DESCRI DESCRICAO, B1_CONV CONV, C6_QTDVEN QUANT, C6_PRCVEN VENDA, C6_ZPRTAB PRCTAB, B1_ZZVLIND CUSTO, "
cQuery += "ROUND((1-(C6_PRCVEN/C6_XPRCTAB))*100,2) DESCONTO, "
cQuery += "C6_XCUSTOS,C6_XDESPFX/C6_QTDVEN DESPESA ,C6_XIRCSLL/C6_QTDVEN IRPJ, C6_XMANGA/C6_QTDVEN , "
cQuery += "C6_XMGERRO/C6_QTDVEN MGERRO,C6_XMARKET/C6_QTDVEN MKT, C6_XVLPIS / C6_QTDVEN PIS ,C6_XVLCOFI/C6_QTDVEN COFINS, "
cQuery += "C6_XVLICMS / C6_QTDVEN ICMS ,C6_ZVCOMIS / C6_QTDVEN , C6_COMIS1 COMISSAO "
cQuery += "FROM SC6010 SC6, SB1010 SB1 "
cQuery += "WHERE C6_FILIAL ='"+SC5->C5_FILIAL+"' AND C6_NUM = '"+SC5->C5_NUM+"'  "
cQuery += "AND B1_FILIAL = '01' AND B1_COD = C6_PRODUTO "
cQuery += "AND SC6.D_E_L_E_T_ = ' ' AND SB1.D_E_L_E_T_ = ' '  "
cQuery += "ORDER BY C6_ZTABELA, C6_PRODUTO"

FWMsgRun(, {|| dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.) }, "Análise Gerencial MB", "Buscando Informações do Pedido "+SC5->C5_NUM)

While !(cAlias)->(Eof())

    //aComis := U_CalComis((cAlias)->PRCTAB, (cAlias)->VENDA, (cAlias)->TABELA)
    cDescri := (cAlias)->DESCRICAO
    nPComis    := (calias)->COMISSAO
    nPFrete    := 0
    nVenda    := (cAlias)->VENDA
    nVFrete    := (cAlias)->VENDA*(nPFrete/100)
    nValPis    := (nVenda * (1-(nIcm/100)) )*(nAliqPIs/100)
    nValCof    := (nVenda * (1-(nIcm/100)) )*(nAliqCof/100)
    nValIRPJ   := (nVenda * (1-(nIcm/100)) )*0.0308
    nValIcms   := nVenda*(nIcm/100)
    nValComis  := (cAlias)->VENDA*(nPComis/100)
    nValDespes := (calias)->DESPESA
    nValMgErro := (calias)->MGERRO
    nValMkt    := (cAlias)->MKT
    nValComG   := 0
    nValComD   := 0
    nValContra := (cAlias)->VENDA*(nGetContra/100)
    
    nValMc     := (cAlias)->VENDA - (cAlias)->CUSTO - nValPis - nValCof - nValIRPJ - nValIcms - nValComis - nValContra - nvFrete
    nPmc       := Round((nValMC/(cAlias)->VENDA)*100,2)
    
    nValLb     :=  ( nVenda - (nVFrete + nValComis + nValComG + nValComD + (cAlias)->CUSTO + nValIcms + nValPis + nValCof + nValDespes + nValIRPJ + nValContra + nValMgErro + nValMkt ))
    nPLb       :=  Round((nValLb/nVenda)*100,2)

    aAdd(aItens,{(cAlias)->ITEM,;
                (cAlias)->PRODUTO,;
                (cAlias)->TABELA,;
                cDescri,;
                (cAlias)->QUANT,;
                (cAlias)->PRCTAB,;
                (cAlias)->VENDA,;
                (cAlias)->DESCONTO,;
                nPmc,;
                nPLb,;
                (cAlias)->CUSTO,;
                nValPis,;
                nValCof,;
                nValIRPJ,;
                nValIcms,;
                nPComis,;
                nValComis,;
                nValContra,;
                nValMc})
    (cAlias)->(dbSkip())
    //nGetEmb += ( (cAlias)->VENDA * (cAlias)->QUANT) * nEmb

ENDDO
(cAlias)->(dbCloseArea())

Return(aItens)

Static Function Recalc()

    nEmb    := 1 //Val(oComboBo1:aItems[oComboBo1:nAt])/100
    nPMcMin := 20 //Val(oComboBo2:aItems[oComboBo2:nAt])
    nGetEmb := 0

    For x := 1 To Len(aItens)
        
        aItens[x][nPosVlEmb] := aItens[x][nPosVLiq]*nEmb
        nValEmb    := aItens[x][nPosVlEmb]      
        
        aItens[x][nPosVPIS]   := (nValEmb* (1-(nIcm/100)) )*0.0065
        aItens[x][nPosVCof]   := (nValEmb* (1-(nIcm/100)) )*0.03
        aItens[x][nPosVIRPJ]  := (nValEmb* (1-(nIcm/100)) )*0.0308
        aItens[x][nPosVICMS]  := nValEmb*(nIcm/100)
        aItens[x][nPosVComis] := 0//aItens[x][nPosVLiq] * ( aItens[x][nPosVComis]/100)
        aItens[x][nPosMinMc]  := nPMcMin
        aItens[x][nPosContra] := aItens[x][nPosVLiq]*(nGetContra/100)
        aItens[x][nPosVMC]    := aItens[x][nPosVLiq] - aItens[x][nPosCusto] - aItens[x][nPosVPIS] - aItens[x][nPosVCof] - aItens[x][nPosVIRPJ] - aItens[x][nPosVICMS] - aItens[x][nPosVComis] - aItens[x][nPosContra]
        aItens[x][nPosPMC]    := (aItens[x][nPosVMC]/aItens[x][nPosVLiq])*100
        aItens[x][nPosFinal]  := aItens[x][nPosPMC] - nPMcMin

        nGetEmb += aItens[x][nPosVlEmb]*aItens[x][nPosQtd]
    Next x

    //oDlg:Refresh()
    FWMsgRun(, {|| CalcSug() }, "Analise de Valores..." , "Calculando Sugestão de vendas...")
    FWMsgRun(, {|| CalcTabs() }, "Analise de Valores Pedido "+SL1->L1_NUM , "Calculando Margem de Tabelas...")
    oBrowse:Refresh()
    oBrwTabs:Refresh()

Return()

Static Function fPosProd()

cProduto := aItens[oBrowse:nAt][2]
U_ISS015()

Return()


Static Function fVerHist()

Local oFont1 := TFont():New("Arial",,018,,.F.,,,,,.F.,.F.)
Local nQuant := 0
Local nCompras := 0
Local aCompras := {}
Local cQuery := ""
Local cAlias := GetNextAlias()
Local aCampos := {}

Local oGetComp := nil
Local oGetQtd := nil
Local oGetPri := nil
Local oGetUlt := nil

Local nCompras := 0
Local nQuant := 0
Local dPrimeira := ""
Local dUltima := ""

cQuery := "SELECT trim(D2_SERIE)||'/'|| D2_DOC DOCUMENTO, D2_EMISSAO EMISSAO, D2_QUANT QUANTIDADE, D2_ISCUSTO*2 CUSTO, D2_PRCVEN*2 VENDA , ROUND((D2_PRCVEN/D2_ISCUSTO-1)*100,2) MKP,"
cQuery += "(SELECT L1_NUM FROM SL1010 SL1 WHERE L1_FILIAL = D2_FILIAL AND L1_DOC = D2_DOC AND L1_SERIE = D2_SERIE AND SL1.D_E_L_E_T_ = ' ') ORCAMENTO,
cQuery += " NVL((SELECT X5_DESCRI FROM SL1010 SL1, SX5010 WHERE X5_FILIAL = ' ' AND X5_TABELA = 'Z8' AND X5_CHAVE = L1_UEVENTO AND L1_FILIAL = D2_FILIAL AND L1_DOC = D2_DOC AND L1_SERIE = D2_SERIE AND SL1.D_E_L_E_T_ = ' '),' ') EVENTO "
cQuery += " FROM SD2020 SD2 "
cQuery += "WHERE D2_FILIAL = '94' "
cQuery += "AND D2_CLIENTE = '"+SA1->A1_COD+"' AND D2_LOJA = '"+SA1->A1_LOJA+"' " 
cQuery += "AND D2_COD = '"+aItens[oBrowse:nAt][nPosCod]+"' "
cQuery += "AND SD2.D_E_L_E_T_ = ' ' AND D2_EMISSAO >= TO_CHAR(SYSDATE-1460,'YYYYMMDD') "
cQuery += "ORDER BY D2_EMISSAO DESC"
FWMsgRun(, {|| dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.) }, "Orçamento Gerencial", "Buscando Histórico de Compras "+SA1->A1_NREDUZ)

If(cAlias)->(Eof())
    MsgInfo('Produto sem histórico de compras para o cliente.')
    (calias)->(dbCloseArea())
    Return()
Else
    dUltima := stod((cAlias)->EMISSAO)
    While !(cAlias)->(Eof())
        aAdd(aCompras, {(cAlias)->DOCUMENTO, Stod((cAlias)->EMISSAO), (cAlias)->QUANTIDADE, (cAlias)->CUSTO, (cAlias)->VENDA, MKP, ORCAMENTO, EVENTO})
        nQuant += (cAlias)->QUANTIDADE
        dPrimeira := sTod((cAlias)->EMISSAO)
        (cAlias)->(dbSkip())
    EndDo
    nCompras := Len(aCompras)
    (cAlias)->(dbCloseArea())
EndIf

DEFINE MSDIALOG oDlgHist TITLE OemTOAnsi("Histórico de Compras Produto ") PIXEL FROM 0,0 To oSize:aWindSize[3]/2 ,oSize:aWindSize[4]/2 OF oDlg

@ 001, 001 GROUP oGroup1 TO 050, oSize:aWindSize[4]/4 OF oDlgHist COLOR 0, 16777215 PIXEL

@ 002, 005 SAY oSay1 PROMPT "Compras" SIZE 050, 013 OF oDlgHist FONT oFont1 COLORS 0, 16777215 PIXEL
@ 002, 065 SAY oSay1 PROMPT "Quantidade" SIZE 080, 013 OF oDlgHist FONT oFont1 COLORS 0, 16777215 PIXEL
@ 002, 125 SAY oSay1 PROMPT "Primeira Compra" SIZE 080, 013 OF oDlgHist FONT oFont1 COLORS 0, 16777215 PIXEL
@ 002, 185 SAY oSay1 PROMPT "Ultima Compra" SIZE 080, 013 OF oDlgHist FONT oFont1 COLORS 0, 16777215 PIXEL

@ 012, 005 MSGET oGetComp VAR nCompras SIZE 050, 010 OF oDlgHist Font oFont1 PicTure "@E 9,999" When .F. COLORS 0, 16777215 PIXEL
@ 012, 065 MSGET oGetQtd VAR nQuant SIZE 050, 010 OF oDlgHist Font oFont1 PicTure "@E 999,999" When .F. COLORS 0, 16777215 PIXEL
@ 012, 125 MSGET oGetPri VAR dPrimeira SIZE 050, 010 OF oDlgHist Font oFont1 When .F. COLORS 0, 16777215 PIXEL
@ 012, 185 MSGET oGetUlt VAR dUltima SIZE 050, 010 OF oDlgHist Font oFont1 When .F. COLORS 0, 16777215 PIXEL

@ 051, 001 GROUP oGroup2 TO (oSize:aWindSize[3]/4), oSize:aWindSize[4]/4  PROMPT "Compras"  OF oDlgHist COLOR 0, 16777215 PIXEL

/*@ 002, (oSize:aWindSize[4]/2)-250 SAY oSay1 PROMPT "Comissão" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
@ 002, (oSize:aWindSize[4]/2)-200 SAY oSay1 PROMPT "Contrato" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
@ 002, (oSize:aWindSize[4]/2)-150 SAY oSay1 PROMPT "Operação" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
@ 002, (oSize:aWindSize[4]/2)-100 SAY oSay1 PROMPT "Saídas" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
@ 002, (oSize:aWindSize[4]/2)-50 SAY oSay1 PROMPT "Reserva" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
@ 012, (oSize:aWindSize[4]/2)-250 MSGET oGetComis  VAR nGetComis  SIZE 040, 010 OF oDlg Font oFont1 PicTure "@E 99.99%" When .F. COLORS 0, 16777215 PIXEL
@ 012, (oSize:aWindSize[4]/2)-200 MSGET oGetContra  VAR nGetOp  SIZE 040, 010 OF oDlg Font oFont1 PicTure "@E 99.99%" When .F. COLORS 0, 16777215 PIXEL
@ 012, (oSize:aWindSize[4]/2)-150 MSGET oGetop  VAR nGetOp  SIZE 040, 010 OF oDlg Font oFont1 PicTure "@E 99.99%" When .F. COLORS 0, 16777215 PIXEL
@ 012, (oSize:aWindSize[4]/2)-100 MSGET oGetSai VAR nGetSai SIZE 040, 010 OF oDlg Font oFont1 PicTure "@E 99.99%" When .F. COLORS 0, 16777215 PIXEL
@ 012, (oSize:aWindSize[4]/2)-50 MSGET oGetRes VAR nGetRes SIZE 040, 010 OF oDlg Font oFont1 PicTure "@E 99.99%" When .F. COLORS 0, 16777215 PIXEL
@ (oSize:aWindSize[3]/2)-69, 001 GROUP oGroup3 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2  PROMPT "Resumo Tabelas"  OF oDlg COLOR 0, 16777215 PIXEL
@ 040, (oSize:aWindSize[4]/2)-240 SAY oSay2 PROMPT "[F4] Posição Produto  [F5] Histórico de Compras  [F6] Exportar Planilha" SIZE 240, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL*/

oBrwHist := FWFormBrowse():New()
oBrwHist:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrwHist:SetDataArray()
oBrwHist:SetArray( aCompras )
oBrwHist:SetOwner(oGroup2)
oBrwHist:DisableDetails()
oBrwHist:DisableReport()
//oBrowse:AddButton("Filtro Operadores",{|| FilOper() },,,,.F.,1)  
//oBrowse:AddButton("Exportar Planilha",{|| fReport() },,,,.F.,1)  
	

aadd(aCampos, {'aCompras[oBrw:At(),2]', 'Emissao'     , 'C', 12, 0, '@E'})
aadd(aCampos, {'aCompras[oBrw:At(),3]', 'Quantidade'  , 'N', 6 , 0, '@E 999,999'})
If lDiretor
    aadd(aCampos, {'aCompras[oBrw:At(),4]', 'Custo'       , 'N', 12, 4, '@E 999.9999'})
EndIf
aadd(aCampos, {'aCompras[oBrw:At(),5]', 'Venda'       , 'N', 12, 2, '@E 999.9999'})
If lDiretor
    aadd(aCampos, {'aCompras[oBrw:At(),6]', 'Mkp'         , 'N', 12, 2, '@E 999.99'})
EndIf
aadd(aCampos, {'aCompras[oBrw:At(),7]', 'Orçamento'   , 'C', 06, 0, '@E'})
aadd(aCampos, {'aCompras[oBrw:At(),1]', 'Documento'   , 'C', 12, 0, '@E'})
aadd(aCampos, {'aCompras[oBrw:At(),8]', 'Evento'      , 'C', 30, 0, '@E'})

For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ |oBrw| ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  PICTURE aCampos[nI][6] Of oBrwHist
Next nI

oBrwHist:Activate()

ACTIVATE MSDIALOG oDlgHist CENTERED

Return()

Static Function fActionBrw()

ntipo := Aviso("Tipo de Consulta", "Selecione a Opção", { "Posição Produto", "Histórico Cliente X Produto", "Cancelar"}, 2)

If nTipo == 3
    Return()
EndIf

If ntipo == 1
    FWMsgRun(, {|| fPosProd()  }, "Processando", "Consultando Posição Produto" )
else
    fVerHist()
EndIf

Return()


Static Function fVldPrc()

Local lRet := .T.

/*
nValPis    := ( nValEmb * ( 1-( nIcm/100 ) ) ) * 0.0065
nValCof    := ( nValEmb * ( 1-( nIcm/100 ) ) ) * 0.03
nValIRPJ   := ( nValEmb * ( 1-( nIcm/100 ) ) ) * 0.0308
nValIcms   := nValEmb*(nIcm/100)*/

aItens[oBrowse:nAt,nPosPDesc]  := ((aItens[oBrowse:nat,nPosVLiq]/aItens[oBrowse:nat,nPosPrcTab]-1)*100)*-1
aItens[oBrowse:nAt,nPosLcLiq]   := (aItens[oBrowse:nat,nPosVLiq]/aItens[oBrowse:nat,nPosCusto]-1)*100
aItens[oBrowse:nAt,nPosVlEmb]   := aItens[oBrowse:nAt,nPosVLiq]*nEmb
aItens[oBrowse:nAt,nPosVPIS]    := ( aItens[oBrowse:nAt,nPosVlEmb] * ( 1-( nIcm/100 ) ) ) * 0.0065 //Pis
aItens[oBrowse:nAt,nPosVCof]    := ( aItens[oBrowse:nAt,nPosVlEmb] * ( 1-( nIcm/100 ) ) ) * 0.03 //Cofins
aItens[oBrowse:nAt,nPosVIRPJ]   := ( aItens[oBrowse:nAt,nPosVlEmb] * ( 1-( nIcm/100 ) ) ) * 0.0308 //IRPJ
aItens[oBrowse:nAt,nPosVICMS]   := ( aItens[oBrowse:nAt,nPosVlEmb] * ( nIcm/100 ) ) //ICMS
aItens[oBrowse:nAt,nPosVComis]  := aItens[oBrowse:nAt,nPosVLiq] * ( aItens[oBrowse:nat,nPosPComis]/100 ) //Comissao
aItens[oBrowse:nAt,nPosContra]  := aItens[oBrowse:nAt,nPosVLiq] * (nGetContra/100) //Valor Contrato

aItens[oBrowse:nAt,nPosVMC] := aItens[oBrowse:nAt,nPosVLiq];
                            -aItens[oBrowse:nAt,nPosCusto];
                            -aItens[oBrowse:nAt,nPosVPIS];
                            -aItens[oBrowse:nAt,nPosVCof];
                            -aItens[oBrowse:nAt,nPosVIRPJ];
                            -aItens[oBrowse:nAt,nPosVICMS];
                            -aItens[oBrowse:nAt,nPosVComis];
                            -aItens[oBrowse:nAt,nPosContra]

aItens[oBrowse:nAt,nPosPMC] := (aItens[oBrowse:nAt,nPosVMC]/aItens[oBrowse:nAt,nPosVLiq])*100
aItens[oBrowse:nAt,nPosFinal] := aItens[oBrowse:nAt,nPosPMC]-aItens[oBrowse:nAt,nPosMinMc]

If aItens[oBrowse:nAt,nPosFinal]<0
    lRet := MsgYesNo('Valor do item abaixo do mínimo permitido. Prossegue com alteração ?')
EndIf

If lRet
    FWMsgRun(, {|| CalcTabs() }, "Analise de Valores Pedido "+SL1->L1_NUM , "Calculando Margem de Tabelas...")
    oBrwTabs:Refresh()
    oBrowse:Refresh()
EndIf

Return(lRet)

Static Function CalcTabs()

Local nTotLiq  := 0
Local nTotBrt  := 0
Local nTotCus  := 0
Local nTotMc   := 0
Local nTotPvLiq := 0


aTabs := {}

For i := 1 To Len(aItens)

    nxTab := aScan(aTabs	,{|y| Upper(Alltrim( y[1] )) == aItens[i][nPosTab] }) 
    
    If nxTab > 0
        aTabs[nxTab][2] += aItens[i][nPosPrcTab]*aItens[i][nPosQtd]
        aTabs[nxTab][3] += aItens[i][nPosVLiq]*aItens[i][nPosQtd]
        aTabs[nxTab][8] += aItens[i][nPosCusto]*aItens[i][nPosQtd]
        //aTabs[nxTab][7] += aItens[i][nPosVMC]*aItens[i][nPosQtd]
    Else
        aadd(aTabs, {aItens[i][nPosTab], aItens[i][nPosPrcTab]*aItens[i][nPosQtd], aItens[i][nPosVLiq]*aItens[i][nPosQtd], 0 , 0, 0, 0, aItens[i][nPosCusto] })
    EndIf
    
    //Totaliza o valor Liquido do pedido
    nTotPvLiq += aItens[i][nPosVLiq]*aItens[i][nPosQtd]
    nTotMc    += aItens[i][nPosVMC]*aItens[i][nPosQtd]
    
Next i

aEval(aTabs,{|x| nTotBrt += x[2]})
aEval(aTabs,{|x| nTotLiq += x[3]})
aEval(aTabs,{|x| nTotCus += x[8]})
aEval(aTabs,{|x| nTotMc += x[7]})

For t := 1 To Len(aTabs)
    //aTabs[t][3]  := ( aTabs[t][4]/aTabs[t][2]-1 ) * 100
    //aTabs[t][6]  := ( aTabs[t][4]/aTabs[t][5]-1 ) * 100
    //aTabs[t][8]  := ( aTabs[t][7]/aTabs[t][4] ) * 100
    //aTabs[t][10] := ( aTabs[t][8]-aTabs[t][9] )

    //aTabs[t][11] := (aTabs[t][4]/nTotPvLiq)*100 //Participação da tabela no pedido
Next t

Return()


Static Function CalcSug()


Local it := 0
Local l := 0

For l := 1 To Len(aItens)

    nValFin := aItens[l][nPosPMC]
    nVliqX  := aItens[l][nPosVLiq]

    If nValfin < nPMcMin+0.05

        While nValFin < nPMcMin+0.05
            nVliqX  += 0.01

            nXEmb   := nVliqX*nEmb
            nXPis   := (nXEmb* (1-(nIcm/100)) )*0.0065
            nXCof   := (nXEmb* (1-(nIcm/100)) )*0.03
            nXIRPJ  := (nXEmb* (1-(nIcm/100)) )*0.0308
            nXICMS  := nXEmb * (nIcm/100)
            nXVCom  := nVliqX * ( aItens[l][nPosPComis]/100)
            nXContra := nVliqX * (nGetContra/100)

            nVMcFin := nVliqX - aItens[l][nPosCusto] - nXPis - nXCof - nXIRPJ - nXICMS - nXVCom - nXContra
            nValFin := (nVMcFin/nVliqX)*100
        EndDo

    Else
        
        If lDiretor
            While nValFin > nPMcMin+0.05
                nVliqX -= 0.01
                
                nXEmb   := nVliqX*nEmb
                nXPis   := (nXEmb* (1-(nIcm/100)) )*0.0065
                nXCof   := (nXEmb* (1-(nIcm/100)) )*0.03
                nXIRPJ  := (nXEmb* (1-(nIcm/100)) )*0.0308
                nXICMS  := nXEmb * (nIcm/100)
                nXVCom  := nVliqX * ( aItens[l][nPosPComis]/100)
                nXContra := nVliqX * (nGetContra/100)

                nVMcFin := nVliqX - aItens[l][nPosCusto] - nXPis - nXCof - nXIRPJ - nXICMS - nXVCom - nXContra
                nValFin := (nVMcFin/nVliqX)*100
            EndDo
        EndIf

    EndIf
    //aItens[x][nPosVMC]   := aItens[x][nPosVLiq] - aItens[x][nPosCusto] - aItens[x][nPosVPIS] - aItens[x][nPosVCof] - aItens[x][nPosVIRPJ] - aItens[x][nPosVICMS] - aItens[x][nPosVComis] - aItens[x][nPosContra]
    //aItens[x][nPosPMC]   := (aItens[x][nPosVMC]/aItens[x][nPosVLiq])*100
    aItens[l,nPosVSug] := nVliqX

Next i

Return()

Static Function CalcSgIt()

Local it := 0
Local l := 0

For l := 1 To Len(aItens)

    nValFin := aItens[l][nPosPMC]
    nVliqX  := aItens[l][nPosVLiq]

    If nValfin < nPMcMin+0.05

        While nValFin < nPMcMin+0.05
            nVliqX  += 0.01

            nXEmb   := nVliqX*nEmb
            nXPis   := (nXEmb* (1-(nIcm/100)) )*0.0065
            nXCof   := (nXEmb* (1-(nIcm/100)) )*0.03
            nXIRPJ  := (nXEmb* (1-(nIcm/100)) )*0.0308
            nXICMS  := nXEmb * (nIcm/100)
            nXVCom  := nVliqX * ( aItens[l][nPosPComis]/100)
            nXContra := nVliqX * (nGetContra/100)

            nVMcFin := nVliqX - aItens[l][nPosCusto] - nXPis - nXCof - nXIRPJ - nXICMS - nXVCom - nXContra
            nValFin := (nVMcFin/nVliqX)*100
        EndDo

    Else
        
        If lDiretor
            While nValFin > nPMcMin+0.05
                nVliqX -= 0.01
                
                nXEmb   := nVliqX*nEmb
                nXPis   := (nXEmb* (1-(nIcm/100)) )*0.0065
                nXCof   := (nXEmb* (1-(nIcm/100)) )*0.03
                nXIRPJ  := (nXEmb* (1-(nIcm/100)) )*0.0308
                nXICMS  := nXEmb * (nIcm/100)
                nXVCom  := nVliqX * ( aItens[l][nPosPComis]/100)
                nXContra := nVliqX * (nGetContra/100)

                nVMcFin := nVliqX - aItens[l][nPosCusto] - nXPis - nXCof - nXIRPJ - nXICMS - nXVCom - nXContra
                nValFin := (nVMcFin/nVliqX)*100
            EndDo
        EndIf

    EndIf
    //aItens[x][nPosVMC]   := aItens[x][nPosVLiq] - aItens[x][nPosCusto] - aItens[x][nPosVPIS] - aItens[x][nPosVCof] - aItens[x][nPosVIRPJ] - aItens[x][nPosVICMS] - aItens[x][nPosVComis] - aItens[x][nPosContra]
    //aItens[x][nPosPMC]   := (aItens[x][nPosVMC]/aItens[x][nPosVLiq])*100
    aItens[l,nPosVSug] := nVliqX

Next i

Return()

Static Function fPesqPRD()


Local cProd := Space(15)

Local oGet1
Local cGet1 := Space(13)
Local oSay1
Local oSButton1
Local oDlg

  DEFINE MSDIALOG oDlg TITLE "Busca Produto" FROM 000, 000  TO 060, 350 COLORS 0, 16777215 PIXEL

    @ 001, 002 SAY oSay1 PROMPT "Produto" SIZE 025, 007 OF oDlg COLORS 0, 16777215 PIXEL
    @ 009, 001 MSGET oGet1 VAR cGet1 SIZE 074, 010 OF oDlg COLORS 0, 16777215 PIXEL
    DEFINE SBUTTON oSButton1 FROM 008, 077 TYPE 01 OF oDlg ENABLE ACTION {|| oDlg:End(),fPesqIt(cGet1) }

  ACTIVATE MSDIALOG oDlg CENTERED

Return()

Static Function fPesqIt(cProd)
Local nPosPesq := 0

nPosPesq := aScan(aItens,{|x| allTrim(x[nPosCod])==AllTrim(cProd)})

If nPospesq > 0
    oBrowse:nAt := nPosPesq
    oBrowse:Refresh()
Else
    MsgInfo('Produto não encontrado.')
EndIf

Return()

Static Function fOptLinha()

//nRotina := Aviso("Tipo de Consulta", "Selecione a Opção", { "Posição Ger. Produto", "Histórido de Compra","Cancelar"}, 1)
nRotina := Aviso("Tipo de Consulta", "Selecione a Opção", { "Histórido de Compra Produto","Posição Produto","Cancelar"}, 1)
If nRotina == 1
    fVerHist()
    //MsgInfo('Rotina Incompatível....')
    //ExecBlock("ISS015" , .F. , .F. ,{.T.,alltrim(aItens[oBrowse:nAt,nPosCod])})
ElseIf nRotina == 2
    ExecBlock("ISS015" , .F. , .F. ,{.T.,alltrim(aItens[oBrowse:nAt,nPosCod])})
EndIF

Return()

Static Function GrvPed()

Local _aCab      := {} //Array do Cabeçalho do Orçamento
Local _aItem     := {} //Array dos Itens do Orçamento
Local _aParcelas := {} //Array das Parcelas do Orçamento
Local _cEmpresa  := cEmpAnt //Codigo da Empresa que deseja incluir o orcamento
Local _cFilial   := cFilAnt //Codigo da Filial que deseja incluir o orcamento
Local cMsgErro   := ""
Local _cVendedor := "" //Codigo do Vendedor
Local _cCodCli   := "" //Codigo do Cliente
Local _cCodLoja  := "" //Codigo da Loja do Cliente
Local nTamProd   := 0
Local nTamUM     := 0
Local nTamTabela := 0
Local nValTotPed := 0

Private lMsHelpAuto := .T. //Variavel de controle interno do ExecAuto
Private lMsErroAuto := .F. //Variavel que informa a ocorrência de erros no ExecAuto
Private INCLUI      := .T. //Variavel necessária para o ExecAuto identificar que se trata de uma inclusão
Private ALTERA      := .F. //Variavel necessária para o ExecAuto identificar que se trata de uma inclusão

Private nTotPed := 0

For t := 1 to Len(aTabs)

    If aTabs[t][1] != 'T8' .And. lSuperv
        If aTabs[t][10] < 0
            MsgInfo('Pedido fora dos padrões de política, verificar itens antes da efetivação.')
            Return(.f.)
        EndIf
    EndIf

Next t

If !MsgYesNo("Confirma Gravar Alterações no orçamento: "+SL1->L1_NUM+" ?") 
    Return(.F.)
EndIf

//Indica inclusão
lMsHelpAuto := .T.
lMsErroAuto := .F.

//_cVendedor := MV_PAR01 //Codigo do Vendedor
_cVendedor := SL1->L1_VEND
_cCodCli := SL1->L1_CLIENTE
_cCodLoja := SL1->L1_LOJA

//Retorna o tamanho dos campos
nTamProd := TamSX3("LR_PRODUTO")[1]
nTamUM := TamSX3("LR_UM")[1]
nTamTabela := TamSX3("LR_TABELA")[1]

//Acerta o tamanho do codigo o Vendedor
_cVendedor := PadR(_cVendedor,TamSX3("A3_COD")[1])

SA1->(DbSetOrder(1)) //A1_FILIAL+A1_COD+A1_LOJA
SA1->(MsSeek(xFilial("SA1")+_cCodCli+_cCodLoja))

//***********************************
// Monta cabeçalho do orçamento (SLQ)
//***********************************
aadd(_aCab, {"LQ_VEND"   , SL1->L1_VEND   , NIL})
aadd(_aCab, {"LQ_COMIS"  , SL1->L1_COMIS  , NIL})
aadd(_aCab, {"LQ_CLIENTE", SA1->A1_COD    , NIL})
aadd(_aCab, {"LQ_LOJA"   , SA1->A1_LOJA   , NIL})
aadd(_aCab, {"LQ_TIPOCLI", SA1->A1_TIPO   , NIL})
aadd(_aCab, {"LQ_DESCONT", SL1->L1_DESCONT, NIL})
aadd(_aCab, {"LQ_DTLIM"  , SL1->L1_DTLIM  , NIL})
aadd(_aCab, {"LQ_EMISSAO", SL1->L1_EMISSAO, NIL})
aadd(_aCab, {"LQ_UDTORIG", SL1->L1_UDTORIG, NIL})
aadd(_aCab, {"LQ_CONDPG" , SL1->L1_CONDPG , NIL})
aadd(_aCab, {"LQ_NUMMOV" , SL1->L1_NUMMOV , NIL})



//***********************************
// Monta Itens do orçamento (SLR)
//***********************************
//----------
// Item 01
//----------
dbSelectArea('SL2')
dbSetOrder(1)
For i := 1 To Len(aItens)

    If dbSeek(xFilial("SL2")+SL1->L1_NUM+aItens[i,1]+aItens[i,nPosCod])

/*
        aadd(_aItem             , {})
        aadd(_aItem[Len(_aItem)], {"LR_PRODUTO", SL2->L2_PRODUTO                      , NIL})
        aadd(_aItem[Len(_aItem)], {"LR_QUANT" , aItens[i,nPosQtd]                     , NIL})
        //aadd(_aItem[Len(_aItem)], {"LR_QUANT"  , SL2->L2_QUANT                        , NIL})
        
        aadd(_aItem[Len(_aItem)], {"LR_UM"     , SL2->L2_UM                           , NIL})
        If aItens[i,nPosVLiq]/2 != SL2->L2_VRUNIT
            aadd(_aItem[Len(_aItem)], {"LR_VLRNEG" , aItens[i,nPosVLiq]/2                 , NIL})
            //aadd(_aItem[Len(_aItem)], {"LR_DESC"   , nPosPDesc                            , NIL})
            //aadd(_aItem[Len(_aItem)], {"LR_VALDESC", SL2->L2_PRCTAB-(aItens[i,nPosVLiq]/2), NIL})
        Else
            aadd(_aItem[Len(_aItem)], {"LR_VRUNIT" , aItens[i,nPosVLiq]/2                 , NIL})
        EndIf
        //aadd(_aItem[Len(_aItem)], {"LR_DESC"   , 0                   , NIL})
        //aadd(_aItem[Len(_aItem)], {"LR_VALDESC", 0                   , NIL})
        //aadd(_aItem[Len(_aItem)], {"LR_TABELA" , PadR(cTabL2,nTamTabela), NIL})
        //aadd(_aItem[Len(_aItem)], {"LR_DESCPRO", 0                   , NIL})
        //aadd(_aItem[Len(_aItem)], {"LR_VEND"   , _cVendedor          , NIL})
        //aAdd( _aItem[Len(_aItem)], {"LR_ENTREGA", "3" , NIL} ) //3=Entrega (Qdo. informado o LR_ENTREGA = 3, deve ser informado também o campo "AUTRESERVA" no array de Cabecalho)
        //ntotPed += SB0->B0_PRV1*aProd[x][2]*/

        If SL2->L2_VRUNIT != aItens[i,nPosVLiq]/2
            Reclock('SL2',.F.)
            
            Replace SL2->L2_VRUNIT With aItens[i,nPosVLiq]/2
            Replace SL2->L2_VLRNEG With aItens[i,nPosVLiq]/2
            Replace SL2->L2_VLRITEM With (aItens[i,nPosVLiq]/2)*SL2->L2_QUANT
            Replace SL2->L2_DESC With (1-SL2->L2_VRUNIT/SL2->L2_PRCTAB)*100
            Replace SL2->L2_VALDESC With (SL2->L2_PRCTAB-SL2->L2_VRUNIT)*SL2->L2_QUANT
            nValTotPed += SL2->L2_VLRITEM

            MsUnlock('SL2')

        EndIf


    EndIf
Next i

RecLock('SL1',.F.)
Replace SL1->L1_VLRLIQ with nValTotPed
MsUnlock('SL1')

RecLock('SZL',.T.)
Replace SZL->ZL_FILIAL With SL1->L1_FILIAL
Replace SZL->ZL_NUM With SL1->L1_NUM
Replace SZL->ZL_CLIENTE With SL1->L1_CLIENTE
Replace SZL->ZL_LOJA With SL1->L1_LOJA
Replace SZL->Zl_VEND With SL1->L1_VEND
Replace SZL->ZL_OBS With "Valores Negociados via orçamento gerencial por "+FwGetUserName(RetCodUsr())
Replace SZL->ZL_RESPONS With FwGetUserName(RetCodUsr())
Replace SZL->ZL_DATA With Date()
Replace SZL->ZL_HORA With Time()
Replace SZL->ZL_STATUS With SL1->L1_FLAG
MsUnlock('SZL')
MsgAlert("Orçamento "+SL1->L1_NUM+" Alterado.")
oDlg:End()

/*
//************************************************
// Monta o Pagamento do orçamento (aPagtos) (SL4)
//************************************************
dbSelectArea('SL4')
dbSetOrdeR(1)
dbSeek(xFilial('SL4')+SL1->L1_NUM)
While !SL4->(Eof()) .And. SL4->L4_FILIAL+SL4->L4_NUM == SL1->L1_FILIAL+SL1->L1_NUM
    aadd(_aParcelas                 , {})
    aadd(_aParcelas[Len(_aParcelas)], {"L4_DATA"   , SL4->L4_DATA   , NIL})
    aadd(_aParcelas[Len(_aParcelas)], {"L4_VALOR"  , SL4->L4_VALOR  , NIL})
    aadd(_aParcelas[Len(_aParcelas)], {"L4_FORMA"  , SL4->L4_FORMA  , NIL})
    aadd(_aParcelas[Len(_aParcelas)], {"L4_ADMINIS", SL4->L4_ADMINIS, NIL})
    aadd(_aParcelas[Len(_aParcelas)], {"L4_NUMCART", SL4->L4_NUMCART, NIL})
    aadd(_aParcelas[Len(_aParcelas)], {"L4_FORMAID", SL4->L4_FORMAID, NIL})
    aadd(_aParcelas[Len(_aParcelas)], {"L4_MOEDA"  , SL4->L4_MOEDA  , NIL})
    SL4->(dbSkip())
EndDo
//SetFunName("LOJA701")
Begin Transaction
FWMsgRun(, {|| MSExecAuto({|a,b,c,d,e,f,g,h| Loja701(a,b,c,d,e,f,g,h)},.F.,4,"","",{},_aCab,_aItem ,_aParcelas) }, "Processando", "Ajustando Valores do Orçamento "+SL1->L1_NUM )
End Transaction

If lMsErroAuto
    cMsgErro := MostraErro()
    DisarmTransaction()
    Alert(cMsgErro)
Else
   RecLock('SZL',.T.)
   Replace SZL->ZL_FILIAL With SL1->L1_FILIAL
   Replace SZL->ZL_NUM With SL1->L1_NUM
   Replace SZL->ZL_CLIENTE With SL1->L1_CLIENTE
   Replace SZL->ZL_LOJA With SL1->L1_LOJA
   Replace SZL->Zl_VEND With SL1->L1_VEND
   Replace SZL->ZL_OBS With "Valores Negociados via orçamento gerencial por "+FwGetUserName(RetCodUsr())
   Replace SZL->ZL_RESPONS With FwGetUserName(RetCodUsr())
   Replace SZL->ZL_DATA With Date()
   Replace SZL->ZL_HORA With Time()
   Replace SZL->ZL_STATUS With SL1->L1_FLAG
   MsUnlock('SZL')
   MsgAlert("Orçamento "+SL1->L1_NUM+" Alterado.")
   oDlg:End()
EndIf
*/

Return()

Static Function fVldMul()

Local lRet := .F.
Local cMult := ''

//aItens[oBrowse:nAt,nPosQtd]
nQtdCx := RetField('SB1',1,xFilial('SB1')+aItens[oBrowse:nAt,nPosCod], 'B1_EMBCX')

If aItens[oBrowse:nAt,nPosQtd] % nQtdCx != 0

    For c := 2 To 10
        cMult += AllTrim(Str(c*nQtdCx))+" | "
    Next c

    MsgInfo('Utilizar Apenas múltiplos de caixa Fechada.'+Chr(13)+Chr(10)+cMult)
    lRet := .F.
Else
    lRet := .T.
    FWMsgRun(, {|| CalcTabs() }, "Analise de Valores Pedido "+SL1->L1_NUM , "Calculando Margem de Tabelas...")
    oBrwTabs:Refresh()
    oBrowse:Refresh()
EndIf

Return(lRet)

Static Function fInfoSB1(cProd)
    
    Local cRet := ""
    Local cQuery := ""
    Local cAlias := ""
    Local aArea := GetArea()

    cQuery := "SELECT B1_TPLIB TPLIB FROM SB1010 WHERE B1_FILIAL = '  ' AND B1_COD ='"+cProd+"' AND D_E_L_E_T_ = ' ' "
    cAlias := MpSysOpenQuery(cQuery)
    cRet := (cAlias)->TPLIB
    (cAlias)->(dbCloseArea())
    RestArea(aArea)

Return(cRet)
