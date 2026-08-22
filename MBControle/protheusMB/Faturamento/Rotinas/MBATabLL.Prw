#Include "Protheus.ch"
#INCLUDE 'FWMVCDEF.CH'

User Function MbATabLL()

Local oFont1 := TFont():New("Arial",,018,,.F.,,,,,.F.,.F.)

Private aEst := {}
Private aTabs := {}
Private atitulos := {}
Private aHistAOB := {}
Private aItens := {}

Private oGetDesc
Private cGetDesc := 0

Private oGetComis
Private cGetComis := 0

Private oGetContr 
Private cGetContr := 0

Private oGetfrete 
Private cGetFrete := 0

Private oComboICM
Private nComboIcm

oSize := FWDefSize():New(.T.)
oSize:AddObject("MASTER" ,100,100,.T.,.T.)
oSize:AddObject("TOP" ,020,100,.T.,.T.)
oSize:AddObject("BROWSER" ,070,100,.T.,.T.)
oSize:AddObject("BOTTON" ,010,100,.T.,.T.)
oSize:lLateral := .F.				
oSize:lProp := .T.
oSize:Process()

Private aComboMes := {'Todos', 'Janeiro'     , 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho', 'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'}
Private aComboPos := {'Todos', 'Vencidos'     , 'A Vencer'}
Private aComboSit := {'Todos', 'Abertos','Baixados'}
Private aComboTip := {'Todos', 'BOL','NCC','NF ','RA '}
Private aComboCob := {'000000-Todos' }

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Analise LL MB Tabela "+DA0->DA0_CODTAB+' '+DA0->DA0_DESCRI) PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

@ 001, 001 GROUP oGroup1 TO 050, oSize:aWindSize[4]/2 OF oDlg COLOR 0, 16777215 PIXEL

@ 002, 10 SAY oSay1 PROMPT "Desconto" SIZE 50, 013 OF oGroup1 COLORS 0, 16777215 PIXEL
@ 010, 10 MSGET oGetDesc VAR cGetDesc SIZE 030, 010 OF oGroup1 VALID fPrecos() PICTURE "@E 99.99%" COLORS 0, 16777215 PIXEL

@ 002, 60 SAY oSay1 PROMPT "Comissão" SIZE 50, 013 OF oGroup1 COLORS 0, 16777215 PIXEL
@ 010, 60 MSGET oGetComis VAR cGetComis SIZE 030, 010 OF oGroup1 VALID fPrecos() PICTURE "@E 99.99%" COLORS 0, 16777215 PIXEL

@ 002, 110 SAY oSay1 PROMPT "Contrato" SIZE 50, 013 OF oGroup1 COLORS 0, 16777215 PIXEL
@ 010, 110 MSGET oGetContr VAR cGetContr SIZE 030, 010 OF oGroup1 VALID fPrecos() PICTURE "@E 99.99%" COLORS 0, 16777215 PIXEL

@ 002, 160 SAY oSay1 PROMPT "Frete" SIZE 50, 013 OF oGroup1 COLORS 0, 16777215 PIXEL
@ 010, 160 MSGET oGetfrete VAR cGetfrete SIZE 030, 010 OF oGroup1 VALID fPrecos() PICTURE "@E 99.99%" COLORS 0, 16777215 PIXEL

@ 002, 210 SAY oSay1 PROMPT "ICMS" SIZE 50, 013 OF oGroup1 COLORS 0, 16777215 PIXEL
@ 010, 210 MSCOMBOBOX oComboICM VAR nComboIcm ITEMS {"0","7","12","18"} SIZE 034, 012 OF oGroup1 VALID fPrecos() FONT oFont1 COLORS 0, 16777215 PIXEL

@ 051, 001 GROUP oGroup2 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2  PROMPT "Itens Tabela de Preço"  OF oDlg COLOR 0, 16777215 PIXEL

oBrwIt := FWFormBrowse():New()
//oBrowse:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrwIt:SetDataArray()
oBrwIt:SetArray( aItens )
oBrwIt:SetOwner(oGroup2)
oBrwIt:DisableDetails()
//oBrwTit:DisableReport()
//oBrowse:AddButton("Filt   ro Operadores",{|| FilOper() },,,,.F.,1)  
//oBrowse:AddButton("Imprimir Orçamento",{|| U_IsRped70() },,,,.F.,1)  
//oBrowse:AddButton("Gravar Alterações",{|| GrvPed() },,,,.F.,1)  
oBrwIt:lOptionReport := .T.
oBrwIt:SetUseFilter()
oBrwIt:SetEditCell( .T.,{||.T.} ) 
//oBrowse:SetPreEditCell( {||.T.}  )
//oBrowse:AddStatusColumns( { || BrwStatus() }, { || BrwLegend() } )
oBrwIt:SetInsert(.F.)
//oBrwTit:BlDblClick := {|| FWMsgRun(, {|| fGrvCob(aTitulos[oBrwTit:Nat])  }, "Processando...", "Titulo de Cobrança" )}

oBrwIt:AddStatusColumns( { || BrwStatus() }, { || BrwLegend() } )

aCampos := {}   

MontaItens()

aadd(aCampos, {'aItens[oBrwIt:nat,1]' , 'Ref.'        , 'C', 10, 1, '@!'            , 'REF'})
aadd(aCampos, {'aItens[oBrwIt:nat,2]' , 'Descrição'   , 'C', 20, 1, '@!'            , 'DESCRI'})
aadd(aCampos, {'aItens[oBrwIt:nat,3]' , 'Prc Tab'     , 'N', 12, 1, '@E 9,999.9999' , 'PRCTAB'})
aadd(aCampos, {'aItens[oBrwIt:nat,4]' , 'Vlr Venda'   , 'N', 12, 1, '@E 9,999.9999' , 'VENDA'})
aadd(aCampos, {'aItens[oBrwIt:nat,5]' , '% Desconto'  , 'N', 12, 1, '@E 999.99%'     , 'PDESC'})
aadd(aCampos, {'aItens[oBrwIt:nat,6]' , '%LL'         , 'N', 12, 1, '@E 999.99%'     , 'LL'})
aadd(aCampos, {'aItens[oBrwIt:nat,7]' , 'Custo'       , 'N', 12, 1, '@E 999.9999'   , 'CUSTO'})
aadd(aCampos, {'aItens[oBrwIt:nat,8]' , 'Contrato'    , 'N', 12, 1, '@E 999.9999'   , 'CONTRATO'})
aadd(aCampos, {'aItens[oBrwIt:nat,9]' , 'Comissão'    , 'N', 12, 1, '@E 999.9999'   , 'COMISSAO'})
aadd(aCampos, {'aItens[oBrwIt:nat,10]', 'Comissão Ger', 'N', 12, 1, '@E 999.9999'   , 'COMISSAOG'})
aadd(aCampos, {'aItens[oBrwIt:nat,11]', 'Comissão Dir', 'N', 12, 1, '@E 999.9999'   , 'COMISSAOD'})
aadd(aCampos, {'aItens[oBrwIt:nat,12]', 'Frete'       , 'N', 12, 1, '@E 999.9999'   , 'FRETE'})
aadd(aCampos, {'aItens[oBrwIt:nat,13]', 'ICMS'        , 'N', 12, 1, '@E 999.9999'   , 'ICMS'})
aadd(aCampos, {'aItens[oBrwIt:nat,14]', 'PIS/COFINS'  , 'N', 12, 1, '@E 999.9999'   , 'PISCOF'})
aadd(aCampos, {'aItens[oBrwIt:nat,15]', 'IRPJ/CSLL'   , 'N', 12, 1, '@E 999.9999'   , 'IRPJ'})
aadd(aCampos, {'aItens[oBrwIt:nat,16]', 'Custos(23%)' , 'N', 12, 1, '@E 999.9999'   , 'CUSTOS'})
aadd(aCampos, {'aItens[oBrwIt:nat,17]', 'Manga'       , 'N', 12, 1, '@E 999.9999'   , 'MANGA'})


nPosRef    := aScan(aCampos,{|x| x[7]=="REF"})
nPosDescr  := aScan(aCampos,{|x| x[7]=="DESCRI"})
nPosPrcTab := aScan(aCampos,{|x| x[7]=="PRCTAB"})
nPosPrcVnd := aScan(aCampos,{|x| x[7]=="VENDA"})
nPosPDesc  := aScan(aCampos,{|x| x[7]=="PDESC"})
nPosLL     := aScan(aCampos,{|x| x[7]=="LL"})
nPosCusto  := aScan(aCampos,{|x| x[7]=="CUSTO"})
nPosContra := aScan(aCampos,{|x| x[7]=="CONTRATO"})
nPosComiss := aScan(aCampos,{|x| x[7]=="COMISSAO"})
nPosComG   := aScan(aCampos,{|x| x[7]=="COMISSAOG"})
nPosComD   := aScan(aCampos,{|x| x[7]=="COMISSAOD"})
nPosFrete  := aScan(aCampos,{|x| x[7]=="FRETE"})
nPosICMS   := aScan(aCampos,{|x| x[7]=="ICMS"})
nPosPiscof := aScan(aCampos,{|x| x[7]=="PISCOF"})
nPosIrpj   := aScan(aCampos,{|x| x[7]=="IRPJ"})
nPosDespFx := aScan(aCampos,{|x| x[7]=="CUSTOS"})
nPosManga  := aScan(aCampos,{|x| x[7]=="MANGA"})


For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwIt
Next nI
ADD MARKCOLUMN oColumn 	DATA { || If( .F. , 'checked_15', 'unchecked_15' ) } ;
								DOUBLECLICK { || fMarkOne() } ;
								HEADERCLICK { || fMarkAll() } OF oBrwIt

For c := 1 To Len(oBrwIt:aColumns)
    If Upper(oBrwIt:aColumns[c]:cTitle) == "VLR VENDA"
        oBrwIt:aColumns[c]:lEdit    := .T.
        oBrwIt:aColumns[c]:cReadVar := 'aItens[oBrwIt:nat,nPosPrcVnd]'
        oBrwIt:aColumns[c]:bValid   := {|| fVldPrc()}
    EndIf
Next c

oBrwIt:Activate()

ACTIVATE MSDIALOG oDlg CENTERED

Return()

Static Function MontaItens()

dbSelectArea('DA1')
dbSetOrder(1)
If dbSeek(xFilial('DA1')+DA0->DA0_CODTAB)
    While !DA1->(Eof()) .And. DA1->DA1_FILIAL+DA1->DA1_CODTAB == DA0->DA0_FILIAL+DA0->DA0_CODTAB
        dbSelectArea('SB1')
        dbSetOrder(1)
        dbSeek('01'+DA1->DA1_CODPRO)

        lImport := SB1->B1_XTPPROD == "I"
        nTxPisCof := If(lImport,3.65,9.25)

        nContra := DA1->DA1_PRCVEN*(0/100)
        nCusto  := B1_ZZVLIND
        nFrete  := 0
        nComis  := 0
        nComisG := (DA1->DA1_PRCVEN*(0.6/100))
        nComisD := (DA1->DA1_PRCVEN*(0.6/100))
        nIcms   := (DA1->DA1_PRCVEN*(Val(nComboIcm)/100))
        nPisCof := ( DA1->DA1_PRCVEN - ( DA1->DA1_PRCVEN * (12/100) ) )*(nTxPisCof/100)
        nIRCSLL := ( DA1->DA1_PRCVEN - ( DA1->DA1_PRCVEN * (12/100) ) )*(3.0/100)
        nCustos := DA1->DA1_PRCVEN*(23/100)
        nManga  := DA1->DA1_PRCVEN*(2/100)
        nValLL  := DA1->DA1_PRCVEN - (nCusto + nFrete + nComis + nComisG + nComisD + nIcms + nPisCof + nIRCsll + nCustos + nManga)
        nPll    := (nValLL/DA1->DA1_PRCVEN)*100

        aAdd(aItens,{ DA1->DA1_CODPRO, SB1->B1_DESC, DA1->DA1_PRCVEN,DA1->DA1_PRCVEN,0,nPll,B1_ZZVLIND,nContra,nComis,nComisG,nComisD,nFrete,nIcms,nPisCof,nIrCsll, nCustos, nManga, .F. } )
        
        DA1->(dbSkip())
    EndDo
EndIf

Return()

Static Function BrwStatus()
Return Iif(aItens[oBrwIt:nAt][6]>=10,"BR_VERDE","BR_VERMELHO")

Static Function BrwLegend()
Local oLegend := FWLegend():New()

oLegend:Add("","BR_VERDE" , "VERDE" ) 
 oLegend:Add("","BR_VERMELHO", "VERMELHO" ) 
 oLegend:Activate()
 oLegend:View()
 oLegend:DeActivate()

Return()


Static Function fPrecos()

Local lRet := .T.

nIcms := Val(nComboIcm)

For i := 1 to Len(aItens)

    dbSelectArea('SB1')
    dbSetOrder(1)
    dbSeek(xFilial('01')+aItens[i][nPosRef])
    lImport := SB1->B1_XTPPROD == "I"
    nTxPisCof := If(lImport,3.65,9.25)

    aItens[i][nPosPDesc]  := cGetDesc
    aItens[i][nPosPrcVnd] := aItens[i][nPosPrcTab] - ( aItens[i][nPosPrcTab] * (cGetDesc/100) )
    
    aItens[i][nPosContra] := aItens[i][nPosPrcVnd] * (cGetContr/100)
    aItens[i][nPosComiss] := aItens[i][nPosPrcVnd] * (cGetComis/100)
    aItens[i][nPosComD]   := aItens[i][nPosPrcVnd] * (0.6/100)
    aItens[i][nPosComG]   := aItens[i][nPosPrcVnd] * (0.6/100)
    aItens[i][nPosFrete]  := aItens[i][nPosPrcVnd] * (cGetFrete/100)
    aItens[i][nPosICMS]   := aItens[i][nPosPrcVnd] * (nIcms/100)
    aItens[i][nPosPisCof] := (aItens[i][nPosPrcVnd]- aItens[i][nPosICMS])*(nTxPisCof/100)
    aItens[i][nPosIrpj]   := (aItens[i][nPosPrcVnd]- aItens[i][nPosICMS])*(3/100)
    aItens[i][nPosDespFx] := aItens[i][nPosPrcVnd] * (23/100)
    aItens[i][nPosManga]  := aItens[i][nPosPrcVnd] * (2/100)
    
    nValLL := aItens[i][nPosPrcVnd] - ( aItens[i][nPosCusto]+ aItens[i][nPosContra]+aItens[i][nPosComiss]+aItens[i][nPosComD]+aItens[i][nPosComG]+aItens[i][nPosFrete]+aItens[i][nPosICMS]+ aItens[i][nPosPisCof] +aItens[i][nPosIrpj]+aItens[i][nPosDespFx]+aItens[i][nPosManga] )
    
    aItens[i][nPosLL] := (nValLL/aItens[i][nPosPrcVnd]) * 100

Next i

oBrwIt:refresh()

Return(lRet)

Static Function fVldPrc()

Local lRet := .T.
Local i := oBrwIt:nAt
Local nIcms := Val(nComboIcm)

dbSelectArea('SB1')
dbSetOrder(1)
dbSeek(xFilial('01')+aItens[i][nPosRef])
lImport := SB1->B1_XTPPROD == "I"
nTxPisCof := If(lImport,3.65,9.25)

aItens[i][nPosPDesc]  := (1-(aItens[i][nPosPrcVnd]/aItens[i][nPosPrcTab]))*100
//aItens[i][nPosPrcVnd] := aItens[i][nPosPrcTab] - ( aItens[i][nPosPrcTab] * (cGetDesc/100) )
    
aItens[i][nPosContra] := aItens[i][nPosPrcVnd] * (cGetContr/100)
aItens[i][nPosComiss] := aItens[i][nPosPrcVnd] * (cGetComis/100)
aItens[i][nPosComD]   := aItens[i][nPosPrcVnd] * (0.6/100)
aItens[i][nPosComG]   := aItens[i][nPosPrcVnd] * (0.6/100)
aItens[i][nPosFrete]  := aItens[i][nPosPrcVnd] * (cGetFrete/100)
aItens[i][nPosICMS]   := aItens[i][nPosPrcVnd] * (nIcms/100)
aItens[i][nPosPisCof] := (aItens[i][nPosPrcVnd]- aItens[i][nPosICMS])*(nTxPisCof/100)
aItens[i][nPosIrpj]   := (aItens[i][nPosPrcVnd]- aItens[i][nPosICMS])*(3/100)
aItens[i][nPosDespFx] := aItens[i][nPosPrcVnd] * (23/100)
aItens[i][nPosManga]  := aItens[i][nPosPrcVnd] * (2/100)
   
nValLL := aItens[i][nPosPrcVnd] - ( aItens[i][nPosCusto] + aItens[i][nPosContra] + aItens[i][nPosComiss] + aItens[i][nPosComD] + aItens[i][nPosComG] + aItens[i][nPosFrete] + aItens[i][nPosICMS] + aItens[i][nPosPisCof] + aItens[i][nPosIrpj] + aItens[i][nPosDespFx]+aItens[i][nPosManga] )
   
aItens[i][nPosLL] := (nValLL/aItens[i][nPosPrcVnd]) * 100
oBrwIt:Refresh()

Return(lRet)
