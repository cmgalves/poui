#Include "Totvs.ch"
#INCLUDE 'FWMVCDEF.CH'

User Function MbProdGer(cProd)

Local oFont1 := TFont():New("Arial",,018,,.F.,,,,,.F.,.F.)
Default cProd := ""

aInfoProd  := {}
aDescriCpo := {}
aMeses := {}
aFornec := {}
aSolic := {}
aAprov := {}
nIpi := 0
cSt := "Não"
cLinha := Space(15)


oSize := FWDefSize():New(.T.)
oSize:AddObject("MASTER" ,100,100,.T.,.T.)
oSize:AddObject("TOP" ,020,100,.T.,.T.)
oSize:AddObject("BROWSER" ,070,100,.T.,.T.)
oSize:AddObject("BOTTON" ,010,100,.T.,.T.)
oSize:lLateral := .F.				
oSize:lProp := .T.
oSize:Process()

_dPrevCh := ''
cGetCod := Space(15)
cGetDescr := Space(100)
nGetPrc := 0
nGetCusto := 0
nGetMkp := 0
cGetNcm := "0.00.00.00"
nGetCx  := 0
aGiros := {}
dUltCom := Stod('')
nUltcom := 0
dRecebe := Stod('')
nRecebe := 0
cGetObs := Space(150)

fDadosProd()
aPedcom := fPedSC7()

If !Empty(_dPrevCh)
	cEntrega := "PREVISAO DE RECEBIMENTO EM: " + DTOC(stod(_dPrevCh))
Else
    cEntrega := "*** RECEBIMENTO NÃO AGENDADO ***"
EndIf
nPrcVen := 0

dbSelectArea('DA1')
dbSetOrder(1)
If dbSeek(xfilial('DA1')+'001'+SB1->B1_COD)
    nPrcVen := DA1->DA1_PRCVEN
    cVenda := "Venda: "+Transform(DA1->DA1_PRCVEN,'@E 999.99') +" "+Transform((SB1->B1_ZZVLIND/DA1->DA1_PRCVEN)*100,'@E 999.99%')
Else
    cVenda := "Preço de Venda não cadastrado!"
EndIf

SetKey( VK_F10,	{ || FWMsgRun(, {|| VwImg() }, "Processando", "Abrindo Imagem do Produto..." ) } )

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Visão Gerencial de Produtos MB [F10] Visualiza Foto Produto") PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

@ 001, 001 GROUP oGroup1 TO 60, oSize:aWindSize[4]/2 Prompt "Dados do Produto" OF oDlg COLOR 0, 16777215 Pixel

@ 012, 002 Say oSayCod Prompt "Código" Size 38,10 of oDlg Color 0,16777215 Pixel
@ 020, 002 MSGET oGetCod VAR cGetCod SIZE 060, 010 OF oDlg VALID fBuscaCod() F3 "SB1" COLORS 0, 16777215 PIXEL

@ 012, 080 Say oSayDesc Prompt "Descricao" Size 38,10 of oDlg Color 0,16777215 Pixel
@ 020, 080 MSGET oGetDesc VAR cGetDescr SIZE 200, 010 OF oDlg COLORS 0, 16777215 When .F. PIXEL

@ 012, 282 Say oSayDesc Prompt "Cx. Master" Size 38,10 of oDlg Color 0,16777215 Pixel
@ 020, 282 MSGET oGetCx VAR nGetCx SIZE 38, 010 OF oDlg PICTURE "@E 9,999.99" COLORS 0, 16777215 When .F. PIXEL

@ 012, 322 Say oSayDesc Prompt "Custo" Size 38,10 of oDlg Color 0,16777215 Pixel
@ 020, 322 MSGET oGetCusto VAR nGetCusto SIZE 38, 010 OF oDlg PICTURE "@E 9,999.99" COLORS 0, 16777215 When .F. PIXEL

@ 012, 362 Say oSayDesc Prompt "Prc. Venda" Size 38,10 of oDlg Color 0,16777215 Pixel
@ 020, 362 MSGET oGetVnd VAR nGetPrc SIZE 38, 010 OF oDlg PICTURE "@E 9,999.99" COLORS 0, 16777215 When .F. PIXEL

@ 012, 402 Say oSayDesc Prompt "% Mkp" Size 38,10 of oDlg Color 0,16777215 Pixel
@ 020, 402 MSGET oGetMkp VAR nGetMkp SIZE 38, 010 OF oDlg PICTURE "@E 999.99%" COLORS 0, 16777215 When .F. PIXEL

@ 012, 442 Say oSayDesc Prompt "NCM" Size 38,10 of oDlg Color 0,16777215 Pixel
@ 020, 442 MSGET oGetNcm VAR cGetNCM SIZE 38, 010 OF oDlg PICTURE PesqPict("SB1","B1_POSIPI") COLORS 0, 16777215 When .F. PIXEL

@ 012, 482 Say oSayDesc Prompt "IPI" Size 38,10 of oDlg Color 0,16777215 Pixel
@ 020, 482 MSGET oGetNcm VAR nIpi SIZE 38, 010 OF oDlg PICTURE PesqPict("SB1","B1_IPI") COLORS 0, 16777215 When .F. PIXEL

@ 012, 522 Say oSayDesc Prompt "ST" Size 38,10 of oDlg Color 0,16777215 Pixel
@ 020, 522 MSGET oGetNcm VAR cSt SIZE 100, 010 OF oDlg PICTURE COLORS 0, 16777215 When .F. PIXEL

@ 012, 624 Say oSayDesc Prompt "Sit. Produto" Size 38,10 of oDlg Color 0,16777215 Pixel
@ 020, 624 MSGET oGetNcm VAR cLinha SIZE 38, 010 OF oDlg  COLORS 0, 16777215 When .F. PIXEL

@ 035, 002 Say oSayCod Prompt "Ult. Compra" Size 38,10 of oDlg Color 0,16777215 Pixel
@ 043, 002 MSGET oGetDUltCom VAR dUltcom SIZE 50, 010 OF oDlg When .F. COLORS 0, 16777215  PIXEL
@ 043, 054 MSGET oGetUltCom VAR nUltcom SIZE 38, 010 OF oDlg Picture "@E 999,999" When .F. COLORS 0, 16777215 PIXEL

@ 035, 124 Say oSayCod Prompt "Recebimento" Size 38,10 of oDlg Color 0,16777215 Pixel
@ 043, 124 MSGET oGetRec VAR dRecebe SIZE 50, 010 OF oDlg When .F. COLORS 0, 16777215 PIXEL
@ 043, 176 MSGET oGetQRec VAR nRecebe SIZE 50, 010 OF oDlg Picture "@E 999,999" When .F. COLORS 0, 16777215 PIXEL

@ 035, 228 Say oSayCod Prompt "Obs. Produto" Size 38,10 of oDlg Color 0,16777215 Pixel
@ 043, 228 MSGET oGetObs VAR cGetObs SIZE 250, 010 OF oDlg When .F. COLORS 0, 16777215 PIXEL

@ 005, (oSize:aWindSize[4]/2)-80 BUTTON oBtnCompra PROMPT "Pedidos de Compra" SIZE 050, 012 OF oDlg ACTION fBrwSC7() PIXEL
@ 019, (oSize:aWindSize[4]/2)-80 BUTTON oBtnCompra PROMPT "Pedidos de Venda" SIZE 050, 012 OF oDlg ACTION fBuscaSC5() PIXEL
@ 033, (oSize:aWindSize[4]/2)-80 BUTTON oBtnCompra PROMPT "Cadastro Produto" SIZE 050, 012 OF oDlg ACTION  FWMsgRun(, {|| A010Visul()  }, "Processando cadastro de Produto", "Organizando informações de "+Trim(SB1->B1_DESC) ) PIXEL
@ 047, (oSize:aWindSize[4]/2)-80 BUTTON oBtnCompra PROMPT "Anexos Produto" SIZE 050, 012 OF oDlg ACTION U_MbBrwZZK() PIXEL

oPan2 := tPanel():New(61, 001, "Dados Estoque/Compras", oDlg, , , , RGB(000,000,000), RGB(254,254,254),  oSize:aWindSize[4]/2, ((oSize:aWindSize[3]/2)*0.5)-60,.F.,.F. )

oBrwProd := FWFormBrowse():New()
oBrwProd:SetDescription("Estoques/Giros")
oBrwProd:SetDataArray()
oBrwProd:SetArray( aInfoProd )
oBrwProd:SetOwner(oPan2)
oBrwProd:DisableDetails()
oBrwProd:DisableReport()
oBrwProd:SetInsert(.F.)

aCampos := {}
aadd(aCampos, {'aInfoProd[oBrwProd:nat,01]', aDescriCpo[01], 'C', 05, 1, '@!'        , 'Armazem'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,02]', aDescriCpo[02], 'C', 05, 1, '@!'        , 'Armazem'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,03]', aDescriCpo[03], 'N', 10, 0, '@E 999,999', 'PrevEntr'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,04]', aDescriCpo[04], 'N', 10, 0, '@E 999,999', 'Estoque'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,05]', aDescriCpo[05], 'N', 10, 0, '@E 999,999', 'pedidos'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,06]', aDescriCpo[06], 'N', 10, 0, '@E 999,999', 'saldo'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,07]', aDescriCpo[07], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,08]', aDescriCpo[08], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,09]', aDescriCpo[09], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,10]', aDescriCpo[10], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,11]', aDescriCpo[11], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,12]', aDescriCpo[12], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,13]', aDescriCpo[13], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,14]', aDescriCpo[14], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,15]', aDescriCpo[15], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,16]', aDescriCpo[16], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,17]', aDescriCpo[17], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,18]', aDescriCpo[18], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,19]', aDescriCpo[19], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,20]', aDescriCpo[20], 'N', 10, 0, '@E 999,999', 'Durabilidade'})
aadd(aCampos, {'aInfoProd[oBrwProd:nat,21]', aDescriCpo[21], 'N', 10, 0, '@E 999,999', 'Durabilidade'})


For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwProd
Next nI

FWMsgRun(, {|| oBrwProd:Activate(oPan2)  }, "Processando...", "Iniciando Históricos" )

oPan3 := tPanel():New( ((oSize:aWindSize[3]/2)*0.5)+10 , 001, "Análise de performance", oDlg, , , , RGB(100,000,000), RGB(254,254,254),  oSize:aWindSize[4]/2, (oSize:aWindSize[3]/2)*0.45,.F.,.T. )

ACTIVATE MSDIALOG oDlg CENTERED

Return()

Static Function pergunta()
	Local aPergs   := {}
    aAdd(aPergs,{1,"Produto",Space(TamSX3('B1_COD')[01]),"","","SB1","",0,.F.})

Return ParamBox(aPergs, "Selecione o Produto")


Static Function fDadosProd()

aAdd(aDescriCpo,'Filial')
aAdd(aDescriCpo,'Armazem')
aAdd(aDescriCpo,'Prev. Entrada')
aAdd(aDescriCpo,'Estoque')
aAdd(aDescriCpo,'Em Pedidos')
aAdd(aDescriCpo,'Saldo')
aAdd(aDescriCpo,'Durabilidade (Em dias)')
aAdd(aDescriCpo,'Giro Total')
aAdd(aDescriCpo,'Giro Atual')

lModify := .F.

lObj :=  Type('oGetCod') =="O"
If lObj 
    If oGetCod:lModified
        lModify := .T.
    EndIf
EndIf

If !lModify .And. !Empty(cGetCod) 
    Return()
EndIf

aInfoProd := {}
aGiros    := {}
aMeses    := {}

nMes := Month(Date())
cCpoQry := " Case When ZZG_FILIAL='01' then 'Matriz' Else 'Filial' End ZZG_FILIAL, ZZG_GIROAT"
aAdd(aMeses,'Mês Atual')
For m := 1 to 12
    nMes--
    cCampo := "ZZG_GIRO"+StrZero(nMes,2)
    cCpoQry += ', '+cCampo
    aAdd(aDescriCpo,MesExtenso(nMes))
    aAdd(aMeses,MesExtenso(nMes))
    nMes := If(nMes==1, 13, nMes)
Next m
    
If Empty(cGetCod) 
    aAdd(aInfoProd,{'00',00,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0})
Else
    //Busca Estoques...
    cQryEst := "SELECT B2_FILIAL, B2_LOCAL, B2_QATU, "
    cQryEst += "(SELECT ISNULL(SUM(C6_QTDVEN),0) FROM SC6010 SC6, SC5010 SC5 WHERE C5_FILIAL = B2_FILIAL AND C5_NUM = C6_NUM AND C6_FILIAL = C5_FILIAL AND C5_ZSTATUS NOT IN('  ') AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_= ' ' AND C6_PRODUTO = B2_COD AND C6_LOCAL = B2_LOCAL AND C5_ZZTPOPE <> '13' AND C6_BLQ = '' AND C6_QTDVEN > C6_QTDENT) PEDIDOS "
    cQryEst += " FROM SB2010 WHERE B2_FILIAL >='01' AND B2_COD = '"+cGetCod+"' AND B2_LOCAL IN('10','11','30') AND D_E_L_E_T_= ' ' ORDER BY B2_FILIAL, B2_LOCAL"
    cAliasEst := MpSysOpenQuery(cQryEst)
    While !(caliasEst)->(Eof())
        aAdd(aInfoProd,{If((cAliasEst)->B2_FILIAL=="01","Matriz","Filial"), (cAliasEst)->B2_LOCAL, 0 , (cAliasEst)->B2_QATU,(cAliasEst)->PEDIDOS,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0})
        (cAliasEst)->(dbskip())
    Enddo
    (cAliasEst)->(dbCloseArea())

    
    cQryGiro := "SELECT "+cCpoQry+" FROM "+RetSqlName('ZZG')+" WHERE ZZG_FILIAL >='01' AND ZZG_COD ='"+cGetCod+"' AND D_E_L_E_T_ =' ' ORDER BY ZZG_FILIAL "
    cAliasGiro := MpSysOpenQuery(cQryGiro)
    
    If !(cAliasGiro)->(Eof())

        nPosgiro := aScan(aInfoProd,{|x| x[1] == (cAliasGiro)->ZZG_FILIAL})

        If nPosGiro > 0
            aInfoProd[nPosgiro][09] := (caliasGiro)->(fieldGet(2))
            aInfoProd[nPosgiro][10] := (caliasGiro)->(fieldGet(3))
            aInfoProd[nPosgiro][11] := (caliasGiro)->(fieldGet(4))
            aInfoProd[nPosgiro][12] := (caliasGiro)->(fieldGet(5))
            aInfoProd[nPosgiro][13] := (caliasGiro)->(fieldGet(6))
            aInfoProd[nPosgiro][14] := (caliasGiro)->(fieldGet(7))
            aInfoProd[nPosgiro][15] := (caliasGiro)->(fieldGet(8))
            aInfoProd[nPosgiro][16] := (caliasGiro)->(fieldGet(9))
            aInfoProd[nPosgiro][17] := (caliasGiro)->(fieldGet(10))
            aInfoProd[nPosgiro][18] := (caliasGiro)->(fieldGet(11))
            aInfoProd[nPosgiro][19] := (caliasGiro)->(fieldGet(12))
            aInfoProd[nPosgiro][20] := (caliasGiro)->(fieldGet(13))
            aInfoProd[nPosgiro][21] := (caliasGiro)->(fieldGet(14))

            For g := 1 to 13
                
                If g == 1
                    cLabel := "Mês Atual"
                Else
                EndIf
                aAdd(aGiros,{aMeses[g] , (caliasGiro)->(fieldGet(g+1)) })
            Next

        EndIf
    EndIf

    //Calculos do produto
    For l := 1 to Len(aInfoProd)
        aInfoProd[l][6] := aInfoProd[l][4]-aInfoProd[l][5]
        nGiros := 0;nTotgr := 0;nMedGr := 0
        For g := 9 To 21
            If aInfoProd[l][g] > 0
                nGiros++
                ntotGr += aInfoProd[l][g]
            EndIf
        Next g
        nMedGr := ntotgr/nGiros
        aInfoProd[l][7] := Round(aInfoProd[l][6]/(nMedGr/30),0)
        aInfoProd[l][8] := nTotgr
    next l

    (caliasGiro)->(dbCloseArea())

    //Analises de compras...
    cQryUltCom := "SELECT TOP 1 D1_DTDIGIT, D1_EMISSAO, D1_QUANT FROM SD1010 WHERE D1_TIPO = 'N' AND D1_COD = '"+cGetCod+"' AND D1_PEDIDO !='      ' AND D_E_L_E_T_ =' ' ORDER BY 1 DESC "
    cAliasUltC := MpSysOpenQuery(cQryUltcom)
    If !(caliasUltC)->(Eof())
        //cUltcom := dtoc(stod((cAliasUltC)->D1_DTDIGIT))+ ' '+Transform((cAliasUltC)->D1_QUANT,'@E 999,999')+' PCs'
        dUltCom := stod((cAliasUltC)->D1_DTDIGIT)
        nUltcom := (cAliasUltC)->D1_QUANT
    Else
        nUltcom := 0
        dUltCom := Stod('') 
    EndIf
    (cAliasUltC)->(dbCloseArea())
    oGetDUltCom:refresh()
    oGetUltCom:refresh()
    
    oBrwProd:SetArray( aInfoProd )
    oBrwProd:Refresh()
    fChart()

EndIf
    

Return()

Static Function fBuscaCod()

dbSelectArea('SB1')
dbSetOrder(1)
If dbSeek(xFilial('SB1')+cGetCod)
    cGetDescr := SB1->B1_DESC
    dbSelectArea('DA1')
    dbSetOrder(1)
    If dbSeek(xFilial('DA1')+'001'+cGetCod)
        nGetPrc := DA1->DA1_PRCVEN
        nMkp := ((1-(DA1->DA1_PRCVEN/SB1->B1_ZZVLIND))*-1)*100 
    Else
        MsgInfo('Produto sem preço de venda cadastrado.')
        nGetPrc := 0
        nMkp := 0
    EndIf
    nGetCusto := SB1->B1_ZZVLIND
    cGetNCM   := SB1->B1_POSIPI
    nGetMkp   := nMkp
    nGetCx    := SB1->B1_CONV
    cGetObs   := SB1->B1_ZZOBS1
    nIpi      := SB1->B1_IPI
    cLinha    := X3Combo('B1_ZFORLIN',SB1->B1_ZFORLIN)
    cSt       := fRetSt()
    fDadosProd()

    aPedC7 := fPedSC7(SB1->B1_COD)
    dRecebe := aPedC7[2]
    nRecebe := aPedC7[1]

    oBrwProd:nAt := 1
    oBrwProd:SetFocus()

Else
    MsgInfo('Produto não encontrado.')
    cGetCod := Space(15)
    oGetCod:SetFocus()
EndIf

//oGetCod:SetFocus()

Return()

Static function fChart()

aSerie := {}
ntotal := 0

oPan3 := tPanel():New( ((oSize:aWindSize[3]/2)*0.5)+10 , 001, "Análise de performance", oDlg, , , , RGB(100,000,000), RGB(254,254,254),  oSize:aWindSize[4]/2, (oSize:aWindSize[3]/2)*0.45,.F.,.T. )

oChart := FWChartFactory():New()
oChart:SetOwner(oPan3)

If Len(aGiros)>0
    For g := 1 To Len(aGiros)
        oChart:addSerie(agiros[g][1]    ,   agiros[g][2] )
        aAdd(aSerie,{aMeses[g], agiros[g][2] })
        nTotal += aGiros[g][2]
    Next g    
EndIf

oChart:setPicture("@E 999,999,999.99")
oChart:setMask("*@*")
oChart:SetLegend(CONTROL_ALIGN_BOTTOM)
oChart:setTitle("Analise de performance produto - "+ cGetCod , CONTROL_ALIGN_CENTER)
oChart:SetAlignSerieLabel(CONTROL_ALIGN_RIGHT)
oChart:EnableMenu(.F.)
oChart:SetChartDefault(COLUMNCHART)
oChart:Activate()

Return()

Static Function fBuscaSC5()

Static oDlgPv

Local cQuery := ""
Local cAlias := ""
Local aPeds := {}
//cQuery += "AND C5_ZSTATUS IN('10','20','30','40','60') AND C5_NOTA = '         ' "

cQuery := "SELECT C5_NUM PEDIDO, C5_CLIENT+C5_LOJACLI+ ' '+ A1_NOME CLIENTE, RTRIM(C5_VEND1)+' '+A3_NOME RC, C6_QTDVEN QTD, C5_ZSTATUS STATUS " 
cQuery += "FROM SC5010 SC5, SC6010 SC6, SA1010 SA1, SA3010 SA3 "
cQuery += "WHERE C6_FILIAL >= '01' AND C5_FILIAL = C6_FILIAL AND A1_FILIAL = '  ' "
cQuery += "AND A3_FILIAL = '  ' AND A3_COD = C5_VEND1 AND A1_LOJA = C5_LOJACLI AND A1_COD = C5_CLIENT "
cQuery += "AND C6_NUM = C5_NUM  AND C6_BLQ = '' AND C6_QTDVEN > C6_QTDENT "
cQuery += "AND C6_PRODUTO = '"+cGetCod+"' "
cQuery += "AND C6_BLQ = '' AND C6_QTDVEN > C6_QTDENT "
cQuery += "AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_  =' ' AND SA3.D_E_L_E_T_ = ' ' "
cQuery += "ORDER BY C5_ZSTATUS, C5_EMISSAO" 
cAlias := MpSysOpenQuery(cQuery)

While !(cAlias)->(Eof())
    aAdd(aPeds,{(cAlias)->PEDIDO, (cAlias)->CLIENTE, (cAlias)->RC, (cAlias)->QTD, (cAlias)->STATUS+' '+Tabela("Z0", (cAlias)->STATUS )  } )
    (cAlias)->(dbSkip())
EndDo
(cAlias)->(dbCloseArea())

DEFINE MSDIALOG oDlgPv TITLE OemTOAnsi("Analise de Pedidos com item "+AllTrim(SB1->B1_COD) +' '+ AllTrim(SB1->B1_DESC) ) PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4]

oBrwPed := FWFormBrowse():New()
//oBrowse:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrwPed:SetDataArray()
oBrwPed:SetArray( aPeds )
oBrwPed:SetOwner(oDlgPv)
oBrwPed:DisableDetails()
//oBrwPed:DisableReport()
oBrwPed:SetInsert(.F.)

aCampos := {}   

aadd(aCampos, {'aPeds[oBrwPed:nat,1]', 'Pedido'       , 'C', 10 , 1, '@!'        , 'TABELA'})
aadd(aCampos, {'aPeds[oBrwPed:nat,4]', 'Qtd Pedido'   , 'C', 10 , 1, '@E 999,999', 'INI'})
aadd(aCampos, {'aPeds[oBrwPed:nat,2]', 'Cliente'      , 'C', 100, 1, '@!'        , 'DESCRI'})
aadd(aCampos, {'aPeds[oBrwPed:nat,5]', 'Status Pedido', 'C', 50 , 1, '@E'        , 'FIM'})
aadd(aCampos, {'aPeds[oBrwPed:nat,3]', 'Vendedor'     , 'N', 100, 1, '@E '       , 'PRC'})

For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwPed
Next nI

oBrwPed:Activate()

ACTIVATE MSDIALOG oDlgPv CENTERED

Return()


Static Function fBrwSC7()

Static oDlgPvC7

Local cQuery := ""
Local cAlias := ""
Local aPeds := {}
//cQuery += "AND C5_ZSTATUS IN('10','20','30','40','60') AND C5_NOTA = '         ' "

cQuery := "SELECT SC7.C7_FILIAL FILIAL,SC7.C7_NUM PEDIDO,  C7_ZSTATUS+(SELECT RTRIM(X5_DESCRI) FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND X5_TABELA = 'ZD' AND X5_CHAVE = C7_ZSTATUS AND SX5.D_E_L_E_T_ = ' ') STATUS, SC7.C7_EMISSAO EMISSAO,SC7.C7_DATPRF ENTREGA, SC7.C7_QUANT QUANT, C7_QUJE ENTREGUE, (C7_QUANT - C7_QUJE) SALDO, C7_PRECO PRECO, CASE WHEN C7_TXMOEDA >0 THEN C7_PRECO*C7_TXMOEDA ELSE C7_PRECO END PRECO_FINAL, C7_TXMOEDA CAMBIO , C7_OBS OBS, C7_FORNECE+A2_LOJA+' '+A2_NOME FORNECE, C7_CONTATO CONTATO, C7_OBS OBS, C7_USER USUARIO, C7_ENCER ENCER, C7_RESIDUO RESIDUO "
cQuery += "FROM SC7010 SC7, SA2010 SA2 "
cQuery += " WHERE SC7.C7_FILIAL IN ('01','02') "
cQuery += " AND SC7.C7_PRODUTO = '"+cGetCod+"' "
cQuery += " AND A2_FILIAL = '  ' AND A2_COD + A2_LOJA = C7_FORNECE+SC7.C7_LOJA "
cQuery += " AND SC7.D_E_L_E_T_= ' ' AND SA2.D_E_L_E_T_ = ' ' " 
cQuery += "ORDER BY C7_EMISSAO DESC"
cAlias := MpSysOpenQuery(cQuery)

While !(cAlias)->(Eof())
    aAdd(aPeds, { If((cAlias)->FILIAL=="01","Matriz","Filial"), (cAlias)->PEDIDO, (cAlias)->STATUS, sTod((cAlias)->EMISSAO), sTod((cAlias)->ENTREGA), (cAlias)->QUANT, (cAlias)->ENTREGUE, (cAlias)->SALDO, (cAlias)->PRECO, (cAlias)->CAMBIO, (calias)->PRECO_FINAL ,(calias)->OBS, (calias)->FORNECE, (cAlias)->CONTATO, FwGetUserName((cAlias)->USUARIO ), (cAlias)->ENCER, (calias)->RESIDUO  } )
    (cAlias)->(dbSkip())
EndDo
(cAlias)->(dbCloseArea())

DEFINE MSDIALOG oDlgPvC7 TITLE OemTOAnsi("Analise de Pedidos de compras com item "+AllTrim(SB1->B1_COD) +' '+ AllTrim(SB1->B1_DESC) ) PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4]

oBrwPedC7 := FWFormBrowse():New()
//oBrowse:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrwPedC7:SetDataArray()
oBrwPedC7:SetArray( aPeds )
oBrwPedC7:SetOwner(oDlgPvC7)
oBrwPedC7:DisableDetails()
//oBrwPed:DisableReport()
oBrwPedC7:SetInsert(.F.)

aCampos := {}   

aadd(aCampos, {'aPeds[oBrwPedC7:nat,1]' , 'Filial'   , 'C', 10 , 1, '@!'        , 'TABELA'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,2]' , 'Pedido'   , 'C', 10 , 1, '@!'        , 'TABELA'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,3]' , 'Status'   , 'C', 30 , 1, '@!'        , 'TABELA'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,4]' , 'Emissão'  , 'D', 10 , 1, ''          , 'INI'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,5]' , 'Entrega'  , 'D', 10 , 1, ''          , 'DESCRI'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,6]' , 'Quant.'   , 'N', 10 , 1, '@E 999,999', 'FIM'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,7]' , 'Entregue' , 'N', 10 , 1, '@E 999,999', 'PRC'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,8]' , 'Saldo'    , 'N', 10 , 1, '@E 999,999', 'PRC'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,9]' , 'Vlr. Unit', 'N', 10 , 1, '@E 999,999.99', 'PRC'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,10]' , 'Tx. Moeda', 'N', 10 , 1, '@E 999,999.99', 'PRC'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,11]' , 'Vlr. Unit. Final'    , 'N', 10 , 1, '@E 999,999.99', 'PRC'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,12]' , 'Obs'      , 'C', 10 , 1, '@!'        , 'PRC'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,13]' , 'Fornece'  , 'C', 10, 1, '@!'        , 'PRC'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,14]', 'Contato'  , 'C', 10 , 1, '@!'        , 'PRC'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,15]', 'Usuário'  , 'C', 10 , 1, '@!'        , 'PRC'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,16]', 'Encerrado', 'C', 5  , 1, '@!'        , 'PRC'})
aadd(aCampos, {'aPeds[oBrwPedC7:nat,17]', 'Residuo'  , 'C', 5  , 1, '@!'        , 'PRC'})

For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwPedC7
Next nI

oBrwPedC7:Activate()

ACTIVATE MSDIALOG oDlgPvC7 CENTERED

Return()


Static Function fPedSC7(cProduto)

Local cAlias := ""
Local cQuery := ""
Local nQtd := 0
Local dPrev := STOD(" ")
Default cProduto :=""

If Empty(cProduto)
    Return({ nQtd, dPrev })
EndIf

cQuery := " SELECT TOP 1 SC7.C7_FILIAL,SC7.C7_NUM, SC7.C7_EMISSAO,SC7.C7_DATPRF,SUM((SC7.C7_QUANT-SC7.C7_QUJE)-SC7.C7_QTDACLA) SALDO, SC7.C7_QUJE "
cQuery += " FROM "+RetSqlName("SC7")+" SC7 "                                                                                                
cQuery += " WHERE SC7.C7_FILIAL IN ('01','02') "
cQuery += " AND SC7.C7_PRODUTO = '"+cProduto+"' "
cQuery += " AND SC7.C7_ENCER = ' ' AND SC7.C7_RESIDUO = ' ' AND SC7.C7_QUANT > SC7.C7_QUJE "
cQuery += " AND SC7.D_E_L_E_T_<> '*' "
cQuery += " GROUP BY SC7.C7_FILIAL,SC7.C7_NUM, SC7.C7_EMISSAO, SC7.C7_DATPRF ,SC7.C7_QUJE ORDER BY C7_DATPRF DESC"

cAlias := MpSysOpenQuery(cQuery)

If !(calias)->(eof())
    nQtd := (cAlias)->SALDO
    dPrev := stod((cAlias)->C7_DATPRF)
EndIf
(calias)->(dbCloseArea())

Return({ nQtd, dPrev })  

Static Function VwImg()                        
Local oBitmap1
Static oDlgImg

  DEFINE MSDIALOG oDlgImg TITLE "Imagem "+AllTrim(SB1->B1_COD) FROM 000, 000  TO 700, 700 COLORS 0, 16777215 PIXEL

    @ 000, 000 BITMAP oBitmap1 SIZE 349, 349 OF oDlgImg FILENAME "IMGPROD\"+AllTrim(SB1->B1_COD)+".jpg" NOBORDER ADJUST PIXEL

  ACTIVATE MSDIALOG oDlgImg CENTERED

Return()

Static function fRetSt()

Local cAlias := ""
Local cQuery := ""
Local cRet := "SEM ST"

If !Empty(SB1->B1_GRTRIB)

    cQuery := "SELECT RTRIM(STRING_AGG(F7_EST,'/')) UF_ST FROM SF7010 WHERE D_E_L_E_T_ = ' ' AND F7_GRTRIB = '"+SB1->B1_GRTRIB+"' AND F7_MARGEM !=' '  AND F7_FILIAL='"+If(SB1->B1_XTPPROD=="I",'02','01')+"' AND F7_TIPOCLI ='R' AND F7_GRPCLI = '   ' "
    
    cAlias := MpSysOpenQuery(cQuery)
    If !(calias)->(Eof())
        cRet := (cAlias)->UF_ST
    EndIf

EndIf

Return(cRet)
