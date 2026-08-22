#Include "Protheus.ch"
#INCLUDE 'FWMVCDEF.CH'

User Function MbPedStatus()

//Local oFont1 := TFont():New("MS Sans Serif",,016,,.T.,,,,,.F.,.F.)
Local oFont1 := TFont():New("Arial",,018,,.F.,,,,,.F.,.F.)
Local nPosOri := 0

If FunName()=="MBPV001"
    nPosOri := oMsNewCrd:NAT
EndIf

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

oGetEmb := nil
oGetOp := nil
oGetSai := nil
oGetRes := Nil
oGetComis := Nil
oGetContra := Nil


If FunName()=="MBPV001" 
    dbSelectArea('SC5')
    dbSetOrder(1)
    dbSeek(xFilial('SC5')+oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed])
EndIf

dbSelectArea('SA1')
dbSetOrder(1)
dbSeek(xFilial('SA1')+SC5->C5_CLIENT+SC5->C5_LOJACLI)

//nGetContra := SA1->A1_UCONTRA
//nIcm := If(SA1->A1_EST == 'SC',12,4)
//aAdd(aFuncoes, { "Posicao Produto"	, "Posicao Produto"	, "BTN_BITMAP_INFO2"			,{|| ExecBlock("ISS011" , .F. , .F. ,{.T.,alltrim(aCols[n,1])})},.T.,.T.,4,{7,"Ctrl+G"}})	

/*SetKey( VK_F4,	{ || FWMsgRun(, {|| fPosProd()  }, "Processando", "Consultando Posição Produto" ) } )
SetKey( VK_F5,	{ || FWMsgRun(, {|| fVerHist() }, "Processando", "Consultando Histórico do Cliente X Produto" ) } )
SetKey( VK_F6,	{ || FWMsgRun(, {|| fReport() }, "Processando", "Gerando Dados para Relatório" ) } )*/
//SetKey( K_CTRL_P,	{ ||  fPesqPRD()  } )
//SetKey( VK_F4,	{|| ExecBlock("ISS015" , .F. , .F. ,{.T.,alltrim(aItens[oBrowse:nAt,nPosCod])})} )

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Status Pedido MB " + SC5->C5_NUM+ " | "+SA1->A1_COD+"/"+SA1->A1_LOJA+"-"+AllTrim(SA1->A1_NOME)) PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

@ 002, 002 FOLDER oFldZZ5 SIZE oSize:aWindSize[4]/2,oSize:aWindSize[3]/2 OF oDlg ITEMS "Histórico Pedido","Análise Cliente","Análise Grupo","Análise Serasa/Políticas" COLORS 0, 16777215 PIXEL

//@ 001, 001 GROUP oGroup2 TO (oSize:aWindSize[3]/2)-280, oSize:aWindSize[4]/2  PROMPT "Histórico Aprovação"  OF oDlg COLOR 0, 16777215 PIXEL
//@ (oSize:aWindSize[3]/2)-279, 001 GROUP oGroup3 TO (oSize:aWindSize[3]/2)-140, oSize:aWindSize[4]/2  PROMPT "Análises Automáticas MB Cliente"  OF oFldZZ5:aDialogs[1] COLOR 0, 16777215 PIXEL
//@ (oSize:aWindSize[3]/2)-139, 001 GROUP oGroup4 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2  PROMPT "Análises Automáticas MB Grupo"  OF oFldZZ5:aDialogs[2] COLOR 0, 16777215 PIXEL

aHistZB8 := fZB8()

oBrowse := FWFormBrowse():New()
//oBrowse:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrowse:SetDataArray()
oBrowse:SetArray( aHistZB8 )
oBrowse:SetOwner(oFldZZ5:aDialogs[1])
oBrowse:DisableDetails()
oBrowse:DisableReport()
//oBrowse:AddButton("Filt   ro Operadores",{|| FilOper() },,,,.F.,1)  
//oBrowse:AddButton("Imprimir Orçamento",{|| U_IsRped70() },,,,.F.,1)  
//oBrowse:AddButton("Gravar Alterações",{|| GrvPed() },,,,.F.,1)  
//oBrowse:lOptionReport := .T.
//oBrowse:SetEditCell( .T.,{||.T.} ) 
//oBrowse:SetPreEditCell( {||.T.}  )
//oBrowse:AddStatusColumns( { || BrwStatus() }, { || BrwLegend() } )
oBrowse:SetInsert(.F.)

aCampos := {}   
//aZZ5 := fZZ5()
//aAdd(aWHistor,{dToc( Stod((cAlias)->DATALOG) ),(cAlias)->HORA, (cAlias)->RESPON,(cAlias)->ORIGEM,(cAlias)->DEST,(cAlias)->MENSAGEM})

aadd(aCampos, {'aHistZB8[oBrowse:nat,nPosData]'  , 'Data'       , 'C', 08 , 1, '@!', 'DATA'    , .T.})
aadd(aCampos, {'aHistZB8[oBrowse:nat,nPosHora]'  , 'Hora'       , 'C', 10 , 1, '@!', 'HORA'    , .T.})
aadd(aCampos, {'aHistZB8[oBrowse:nat,nPosResp]'  , 'Responsável', 'C', 30 , 1, '@!', 'RESPON'  , .T.})
aadd(aCampos, {'aHistZB8[oBrowse:nat,nPosOrigem]', 'Origem'     , 'C', 05 , 1, '@!', 'ORIGEM'  , .T.})
aadd(aCampos, {'aHistZB8[oBrowse:nat,nPosDest]'  , 'Destino'    , 'C', 05 , 1, '@!', 'DESTINO' , .T.})
aadd(aCampos, {'aHistZB8[oBrowse:nat,nPosMens]'  , 'Mensagem'   , 'C', 200, 1, '@!', 'MENSAGEM', .T.})

//                        10-11-14-
//nValMc     := (cAlias)->VENDA - (cAlias)->CUSTO - nValPis - nValCof - nValIRPJ - nValIcms - nValComis - nValContra 

nPosData   := aScan(aCampos,{|x| x[7]=="DATA"})
nPosHora   := aScan(aCampos,{|x| x[7]=="HORA"})
nPosResp   := aScan(aCampos,{|x| x[7]=="RESPON"})
nPosOrigem := aScan(aCampos,{|x| x[7]=="ORIGEM"})
nPosDest   := aScan(aCampos,{|x| x[7]=="DESTINO"})
nPosMens   := aScan(aCampos,{|x| x[7]=="MENSAGEM"})

For nI := 1 To Len( aCampos )
    If aCampos[ni][8]
        ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrowse
    EndIf
Next nI

//FWMsgRun(, {|| CalcSug() }, "Analise de Valores..." , "Calculando Sugestão de vendas...")

//oBrowse:bldblclick := {|| ExecBlock("ISS015" , .F. , .F. ,{.T.,alltrim(aItens[oBrowse:nAt,nPosCod])})} 
//oBrowse:bldblclick := {|| fOptLinha()}

oBrowse:Activate()

/*aAdd(aTabs,{'T2', 52823.35, 30.25, 6771.92, 3826.34, 76.99, 2220.69, 32.79, 36, 3.21 })
aAdd(aTabs,{'T8', 52823.35, 0, 6771.92, 3826.34, 76.99, 2220.69, 32.79, 36, 3.21 })*/

//FWMsgRun(, {|| CalcTabs() }, "Analise de Valores Pedido "+SL1->L1_NUM , "Calculando Margem de Tabelas...")
cAlias := Getnextalias()
cQuery := "SELECT  ZZ5_SEQUEN SEQUEN ,"
cQuery += " substring(ZZ5_DTENTR,7,2)+'/'+substring(ZZ5_DTENTR,5,2)+'/'+substring(ZZ5_DTENTR,1,4) DTREG,"
cQuery += " ZZ5_HRENTR HORA, ZZ5_CLINOV CLINOVO, ZZ5_LCCLI LCCLI, ZZ5_TITABE TITABE,ZZ5_TITATR TITATR, ZZ5_PEDABE PEDABE, "
cQuery += "substring(ZZ5_DTCAD,7,2)+'/'+substring(ZZ5_DTCAD,5,2)+'/'+SUBSTRING(ZZ5_DTCAD,1,4) DTCAD, "
cQuery += " ZZ5_ACU12M ACU12M, ZZ5_ACUMUL ACUMUL, ZZ5_TICKET TICKET, ZZ5_FEIRIN , ZZ5_FEIROK, "
cQuery += "SubsTring(ZZ5_ULTCOM,7,2)+'/'+Substring(ZZ5_ULTCOM,5,2)+'/'+substring(ZZ5_ULTCOM,1,4) ULTCOM, ZZ5_DIASUC DIASUC, ZZ5_SALDOL SALDOL "
cQuery += "FROM ZZ5010 WHERE ZZ5_FILIAL ='  ' AND D_E_L_E_T_= ' ' AND ZZ5_PEDIDO = '"+If(FunName()=="MBPV001",oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed],SC5->C5_NUM) + "' "
cQuery += " ORDER By R_E_C_N_O_ DESC"

oBrwZZ5 := FWFormBrowse():New()
oBrwZZ5:SetAlias(cAlias)
oBrwZZ5:SetDataQuery()
oBrwZZ5:SetQuery(cQuery)
oBrwZZ5:SetOwner(oFldZZ5:aDialogs[2])
oBrwZZ5:DisableDetails()
oBrwZZ5:DisableReport()

aCampos := {}

aadd(aCampos, {'SEQUEN' , 'Sequencia'       , 'C', 3 , 0, '@!'})
aadd(aCampos, {'DTREG'   , 'Data'           , 'C', 08, 0, '@!'})
aadd(aCampos, {'HORA'   , 'Hora'            , 'C', 10, 0, '@!'})
aadd(aCampos, {'CLINOVO', 'Cli.Novo ?'      , 'C', 3 , 0, '@!'})
aadd(aCampos, {'LCCLI'  , 'LC. Cliente'     , 'N', 12, 2, '@E 999,999.99'})
aadd(aCampos, {'SALDOL' , 'Saldo LC'        , 'N', 12, 2, '@E 999,999.99'})
aadd(aCampos, {'TITABE' , 'Titulos Aberto'  , 'N', 12, 2, '@E 999,999.99'})
aadd(aCampos, {'TITATR' , 'Titulos Atrasado', 'N', 12, 2, '@E 999,999.99'})
aadd(aCampos, {'DTCAD'  , 'Dt. Cadastro'    , 'C', 08, 2, '@!'})
aadd(aCampos, {'ACU12M' , 'Acumulo 12m'     , 'N', 12, 2, '@E 999,999.99'})
aadd(aCampos, {'ACUMUL' , 'Acumulo Total'   , 'N', 12, 2, '@E 999,999.99'})
aadd(aCampos, {'TICKET' , 'Ticket Médio'    , 'N', 12, 2, '@E 999,999.99'})
aadd(aCampos, {'ULTCOM' , 'Ultima Compra'   , 'C', 08, 2, '@!'})
aadd(aCampos, {'DIASUC' , 'Dias'            , 'N', 12, 2, '@E 999,999.99'})

For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ |oBrwZZ5| ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  PICTURE aCampos[nI][6] Of oBrwZZ5
Next nI

oBrwZZ5:Activate()


If !Empty(SA1->A1_GRPVEN)

    cAliasGrp := GetNextAlias()
    cQueryG := "SELECT ZZ5_SEQUEN SEQUEN, "
    cQueryG += "substring(ZZ5_DTENTR,7,2)+'/'+substring(ZZ5_DTENTR,5,2)+'/'+substring(ZZ5_DTENTR,1,4) DTREG, "
    cQueryG += "ZZ5_HRENTR HORA, ZZ5_LCGRP LCGRP, ZZ5_TITABG TITABG, ZZ5_TITATG TITATG,ZZ5_PEDGRP PEDGRP, "
    cQueryG += "SUBSTRING(ZZ5_UCOMGR,7,2)+'/'+SUBSTRING(ZZ5_UCOMGR,5,2)+'/'+SUBSTRING(ZZ5_UCOMGR,1,4) UCOMGR, "
    cQueryG += "ZZ5_SLDLCG SLDLCG, "
    cQueryG += "ISNULL((SELECT ZZ5_GRUPO +'-'+rTrim(ACY_DESCRI) FROM ACY010 ACY WHERE ACY_FILIAL = '  ' AND ACY_GRPVEN = ZZ5_GRUPO ),' ') GRUPO, ZZ5_LOJASG LOJASG "
    cQueryG += "FROM ZZ5010 WHERE ZZ5_FILIAL ='  ' AND D_E_L_E_T_= ' ' AND ZZ5_PEDIDO = '"+If(FunName()=="MBPV001",oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed],SC5->C5_NUM) +"'  ORDER By R_E_C_N_O_ DESC "

    oBrwZZ5G := FWFormBrowse():New()
    oBrwZZ5G:SetAlias(cAliasGrp)
    oBrwZZ5G:SetDataQuery()  
    oBrwZZ5G:SetQuery(cQueryG)
    oBrwZZ5G:SetOwner(oFldZZ5:aDialogs[3])
    oBrwZZ5G:DisableDetails()
    oBrwZZ5G:DisableReport()
	
    aCampos := {}

    aadd(aCampos, {'SEQUEN', 'Sequencia'       , 'C', 3 , 0, '@!'})
    aadd(aCampos, {'DTREG' , 'Data'            , 'C', 08, 0, '@!'})
    aadd(aCampos, {'HORA'  , 'Hora'            , 'C', 10, 0, '@!'})
    aadd(aCampos, {'LCGRP' , 'LC. Grupo'       , 'N', 12, 2, '@E 9,999,999.99'})
    aadd(aCampos, {'TITABG', 'Titulos Aberto'  , 'N', 12, 2, '@E 9,999,999.99'})
    aadd(aCampos, {'TITATG', 'Titulos Atrasado', 'N', 12, 2, '@E 9,999,999.99'})
    aadd(aCampos, {'PEDGRP', 'Pedidos Grupo'   , 'N', 12, 2, '@E 9,999,999.99'})
    aadd(aCampos, {'UCOMGR', 'Ultima Compra'   , 'C', 08, 0, '@!'})
    aadd(aCampos, {'GRUPO' , 'Grupo'           , 'C', 90, 0, '@!'})
    aadd(aCampos, {'LOJASG' , 'Lojas'           , 'N', 08, 0, '@E 99,999'})
    

    For nI := 1 To Len( aCampos )
        ADD COLUMN oColumn DATA &( '{ |oBrwZZ5G| ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  PICTURE aCampos[nI][6] Of oBrwZZ5G
    Next nI

    oBrwZZ5G:Activate()


EndIf

@ 001, 001 GROUP oGrpJOB1 TO (oSize:aWindSize[3]/2)*0.2, oSize:aWindSize[4]/2  PROMPT "Histórico Consultas"  OF oFldZZ5:aDialogs[4] COLOR 0, 16777215 PIXEL

cMultiGe1 := ''
@ ((oSize:aWindSize[3]/2)*0.2)+5, 002 GET oMultiGe1 VAR cMultiGe1 OF oFldZZ5:aDialogs[4] MULTILINE SIZE  (oSize:aWindSize[4]/2)-4,(oSize:aWindSize[3]/2)*0.6 COLORS 0, 16777215 HSCROLL PIXEL When .F.

cAliasJob := GetNextAlias()
cQueryJob := "SELECT substring(ZZ5_DTJOB,7,2)+'/'+substring(ZZ5_DTJOB,5,2)+'/'+substring(ZZ5_DTJOB,1,4) DTJOB, "
cQueryjob += " ZZ5_HRJOB HRJOB, ZZ5_RETJOB RETJOB, R_E_C_N_O_ RECNO, "
cQueryJob += " case when ZZ5_RETJOB='S' then 'Ok' Else 'Reprovado' end SERASA, "
cQueryJob += "case when ZZ5_VLDOC='S' then 'Ok' Else 'Validar Ordem de compra' end OC, "
cQueryJob += "case when ZZ5_VLDTES ='S' then 'Ok' Else 'Validar Tes no pedido' end TES, "
cQueryJob += "case When ZZ5_VLDOBS = 'S' then 'Ok' Else 'Verificar Observações no Pedido' end OBS, "
cQueryJob += "ISNULL(CAST(CAST(ZZ5_RETCON AS VARBINARY(8000)) AS VARCHAR(8000)),'') RETCON, "
cQueryJob += "ISNULL(CAST(CAST(ZZ5_ANALIS AS VARBINARY(8000)) AS VARCHAR(8000)),'') ANALIS "
cQueryjob += " FROM ZZ5010 WHERE "
cQueryJob += "ZZ5_FILIAL = '  ' AND ZZ5_PEDIDO ='"+If(FunName()=="MBPV001",oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed],SC5->C5_NUM) +"' AND ZZ5_DTJOB !='      '"

oBrwJob := FWFormBrowse():New()
oBrwJob:SetAlias(cAliasJob)
oBrwJob:SetDataQuery()  
oBrwJob:SetQuery(cQueryJob)
oBrwJob:SetOwner(oGrpJOB1)
oBrwJob:DisableDetails()
oBrwJob:DisableReport()
//oBrwJob:bChange := {|| cMultiGe1 := (cAliasJob)->HRJOB+' ---> ' +(cAliasJob)->RETCON }
oBrwJob:bChange := {|| fUpdRetJob() }
oBrwJob:AddStatusColumns( { || If(SubSTr((cAliasJob)->RETJOB,1,1)=="S",'BR_VERDE','BR_VERMELHO') }, { || } )
aCampos := {}

aadd(aCampos, {'DTJOB', 'Data Job'       , 'D', 8 , 0, '@!'})
aadd(aCampos, {'HRJOB' , 'Hora'            , 'C', 08, 0, '@!'})
aadd(aCampos, {'SERASA' , 'Serasa'            , 'C', 30, 0, '@!'})
aadd(aCampos, {'OC' , 'Ordem. Compra'            , 'C', 30, 0, '@!'})
aadd(aCampos, {'TES' , 'TES'            , 'C', 30, 0, '@!'})
aadd(aCampos, {'OBS' , 'Observações'            , 'C', 35, 0, '@!'})
//aadd(aCampos, {'ANALIS' , 'Analise Pedido'            , 'C', 150, 0, '@!'})


//aadd(aCampos, {'RETJOB'  , 'Retorno'            , 'C', 1, 0, '@!'})
//aadd(aCampos, {'RECNO' , 'Registro'       , 'N', 10, 0, '@!'})
//aadd(aCampos, {'RECNO' , 'Registro'       , 'N', 10, 0, '@!'})

For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ |oBrwJob| ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  PICTURE aCampos[nI][6] Of oBrwJob
Next nI

//ADD STATUSCOLUMN oColumn DATA { || If(SubSTr((cAliasJob)->RETJOB,1,1)=="S",'BR_VERDE','BR_VERMELHO') }
oBrwJob:Activate()


ACTIVATE MSDIALOG oDlg CENTERED

If FunName()=="MBPV001"
    oMsNewCrd:Goto(nPosOri)
    oMsNewCrd:OBROWSE:SetFocus()
EndIf

Return()

Static Function fUpdRetJob()

    cMultiGe1 := (cAliasJob)->DTJOB+' - '+(cAliasJob)->HRJOB+Chr(13)+Chr(10)+(cAliasJob)->RETCON+Chr(13)+Chr(10)+'***Validações Política***'+Chr(13)+Chr(10)+(cAliasJob)->ANALIS
    oMultiGe1:refresh()

Return()


Static Function BrwStatus()
Return Iif(aItens[oBrowse:nAt][nPosFinal]>=0,"BR_VERDE","BR_VERMELHO")

Static Function BrwStTab()
Return .t.
//Iif(aTabs[oBrwZZ5:nAt][2]>=0,"BR_VERDE","BR_VERMELHO")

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

cQuery := "SELECT L2_ITEM ITEM, L2_PRODUTO PRODUTO, L2_TABELA TABELA, SubStr(B1_DESC,1,20) DESCRICAO, B1_EMBCX EMBCX, L2_QUANT QUANT, L2_PRCTAB*2 PRCTAB, B1_UPRC*2 CUSTO, "
cQuery += "TRUNC((( L2_PRCTAB/B1_UPRC-1))*100,2) MKPTAB, "
cQuery += "L2_DESC DESCONTO,L2_VRUNIT*2 VENDA, "
cQuery += "TRUNC((( L2_VRUNIT/B1_UPRC-1))*100,2) MKPVENDA "
cQuery += "FROM SL2010 SL2, SB1020 SB1 "
cQuery += "WHERE L2_FILIAL ='"+SL1->L1_FILIAL+"' AND L2_NUM = '"+SL1->L1_NUM+"' "
cQuery += "AND B1_FILIAL = '  ' AND B1_COD = L2_PRODUTO "
cQuery += "AND SL2.D_E_L_E_T_ = ' ' AND SB1.D_E_L_E_T_ = ' ' "
cQuery += "ORDER BY L2_TABELA, L2_PRODUTO"

FWMsgRun(, {|| dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.) }, "Orçamento Gerencial", "Buscando Informações do Pedido "+SL1->L1_NUM)

While !(cAlias)->(Eof())

    //aComis := U_CalComis((cAlias)->PRCTAB, (cAlias)->VENDA, (cAlias)->TABELA)
    nPComis := 0

    nValEmb    := (cAlias)->VENDA*nEmb
    nValPis    := (nValEmb* (1-(nIcm/100)) )*0.0065
    nValCof    := (nValEmb* (1-(nIcm/100)) )*0.03
    nValIRPJ   := (nValEmb* (1-(nIcm/100)) )*0.0308
    nValIcms   := nValEmb*(nIcm/100)
    nValComis  := (cAlias)->VENDA*(nPComis/100)
    nValContra := (cAlias)->VENDA*(nGetContra/100)
    nValMc     := (cAlias)->VENDA - (cAlias)->CUSTO - nValPis - nValCof - nValIRPJ - nValIcms - nValComis - nValContra 
    nPmc       := (nValMC/(cAlias)->VENDA)*100

    lPromo := RetField('SB1',1,xFilial('SB1')+(calias)->PRODUTO,'B1_TPLIB') == "R"
    cDescri := If(lPromo,'[PROMO]','')+(cAlias)->DESCRICAO

    aAdd(aItens,{(cAlias)->ITEM,;
                (cAlias)->PRODUTO,;
                'T'+(cAlias)->TABELA,;
                cDescri,;
                (cAlias)->EMBCX,;
                (cAlias)->QUANT,;
                (cAlias)->PRCTAB,;
                (cAlias)->MKPTAB,;
                (cAlias)->DESCONTO,;
                0,;
                (cAlias)->VENDA,;
                nPmc,;
                nPMcMin,;
                nPmc - nPMcMin,;
                (cAlias)->CUSTO,;
                (cAlias)->MKPVENDA,;
                nValEmb,;
                nValPis,;
                nValCof,;
                nValIRPJ,;
                nValIcms,;
                nPComis,;
                nValComis,;
                nValContra,;
                nValMc})
                /*
                nPmc,;
                nPMcMin,;
                nPmc - nPMcMin  } )*/

    (cAlias)->(dbSkip())
    nGetEmb += ( (cAlias)->VENDA * (cAlias)->QUANT) * nEmb

ENDDO
(cAlias)->(dbCloseArea())

Return(aItens)

Static Function fZB8()

Local cAlias := GetNextAlias()
Local cQuery := ""
Local aZB8 := {}

cQuery := "SELECT ZB8_DATA DATALOG, ZB8_HORA HORA, ZB8_RESPON RESPON,ZB8_DEST DEST,ZB8_ORIGEM ORIGEM, ZB8_MSG MENSAGEM "
cQuery += "FROM ZB8010 "
cQuery += "WHERE ZB8_FILIAL = '01' "
cQuery += " AND ZB8_NUM ='" + If(FunName()=="MBPV001",oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed],SC5->C5_NUM) + "' "
cQuery += " AND D_E_L_E_T_ = ' ' ORDER BY R_E_C_N_O_ DESC "
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),(cAlias),.T.,.T.)
While !(cAlias)->(Eof())
	aAdd(aZB8,{dToc( Stod((cAlias)->DATALOG) ),(cAlias)->HORA, (cAlias)->RESPON,(cAlias)->ORIGEM,(cAlias)->DEST,(cAlias)->MENSAGEM})
	(cAlias)->(dbSkip())
EndDo
(cAlias)->(dbCloseArea())

Return(aZB8)


Static Function fZZ5()

Local cAlias := ""
Local cQuery := ""
Local aZZ5 := {}

cQuery := "SELECT CASE WHEN ZZ5_SEQUEN='   ' THEN '001' ELSE ZZ5_SEQUEN END SEQUEN ,ZZ5_DTENTR DATA, ZZ5_HRENTR HORA, ZZ5_CLINOV, ZZ5_LCCLI LCLI, ZZ5_TITABE, "
cQuery += "ZZ5_TITATR, ZZ5_PEDABE, ZZ5_DTCAD, ZZ5_ACU12M, ZZ5_ACUMUL, ZZ5_TICKET, ZZ5_FEIRIN, ZZ5_FEIROK, ZZ5_ULTCOM, ZZ5_DIASUC, ZZ5_SALDOL, ZZ5_TITABG, ZZ5_TITATG, ZZ5_UCOMGR, ZZ5_SLDLCG "
cQuery += "FROM ZZ5010 WHERE ZZ5_FILIAL ='  ' AND D_E_L_E_T_= ' ' AND ZZ5_PEDIDO = '"+If(FunName()=="MBPV001",oMsNewCrd:aCols[oMsNewCrd:NAT][_nPosPed],SC5->C5_NUM) + "' "
cAlias := MpSysOpenQuery(cQuery) 

aStru := dbStruct()
aRet := {}

While !(cAlias)->(Eof())
    
    For c := 1 to Fcount()
        aAdd(aLinha,FIELDGET(c))
    Next c
    aAdd(aRet,aLinha)
    aLinha := {}
    (cAlias)->(DbSkip())
EndDo

Return()
