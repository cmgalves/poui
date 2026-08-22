#Include "Protheus.ch"
#INCLUDE 'FWMVCDEF.CH'

User function MbPnlCmis()

Private cPerg := 'MBRELSE3  '
Private aComis := {}
Private cFiltro := ""
Private nComboRc := 1
Private aVendedor := {'000000 Todos Vendedores'}
Private nTotal := 0
If !Pergunte(cPerg,.T.)
    Return()
EndIf

oSize := FWDefSize():New(.T.)
oSize:AddObject("MASTER" ,100,100,.T.,.T.)
oSize:AddObject("TOP" ,020,100,.T.,.T.)
oSize:AddObject("BROWSER" ,070,100,.T.,.T.)
oSize:AddObject("BOTTON" ,010,100,.T.,.T.)
oSize:lLateral := .F.				
oSize:lProp := .T.
oSize:Process()

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Painel Conferência Comissões MB") PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

@ 001, 001 GROUP oGroup1 TO 025, oSize:aWindSize[4]/2 OF oDlg COLOR 0, 16777215 PIXEL

@ 026, 001 GROUP oGroup2 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2  PROMPT "Comissões"  OF oDlg COLOR 0, 16777215 PIXEL

Processa( {||  BuscaComis() }, "Aguarde...", "Analisando Comissões...",.F.)

@ 002, 005 SAY oSay1 PROMPT "Vendedor" SIZE 050, 013 OF oGroup1 COLORS 0, 16777215 PIXEL
@ 010, 005 MSCOMBOBOX oComboRC VAR nComboRc ITEMS aVendedor SIZE 150, 012 OF oGroup1 COLORS 0, 16777215 PIXEL
@ 010, 585 SAY oSay1 PROMPT "Total: R$"+Transform(ntotal,'@E 99,999,999.99') SIZE 150, 013 OF oGroup1 COLORS 0, 16777215 PIXEL

oComboRc:bChange := {|| FiltroComis(SubStr(oComboRC:aItems[oComboRc:nAt],1,6))}

oBrwSE3 := FWFormBrowse():New()
//oBrowse:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrwSE3:SetDataArray()
oBrwSE3:SetArray( Acomis )
oBrwSE3:SetOwner(oGroup2)
oBrwSE3:DisableDetails()
//oBrwTit:DisableReport()
//oBrowse:AddButton("Filt   ro Operadores",{|| FilOper() },,,,.F.,1)  
//oBrowse:AddButton("Imprimir Orçamento",{|| U_IsRped70() },,,,.F.,1)  
//oBrowse:AddButton("Gravar Alterações",{|| GrvPed() },,,,.F.,1)  
oBrwSE3:lOptionReport := .T.
oBrwSE3:SetUseFilter()
//oBrowse:SetEditCell( .T.,{||.T.} ) 
//oBrowse:SetPreEditCell( {||.T.}  )
//oBrowse:AddStatusColumns( { || BrwStatus() }, { || BrwLegend() } )
oBrwSE3:SetInsert(.F.)
oBrwSE3:BlDblClick := {|| FWMsgRun(, {|| fViewCom(aComis[oBrwSE3:Nat])  }, "Verificando informações...", "Titulo / Comissão" )}

aCampos := {}   

aadd(aCampos, {'aComis[oBrwSE3:nat,1]' , 'Filial'      , 'C', 5 , 1, '@!'           , 'filial'})
aadd(aCampos, {'aComis[oBrwSE3:nat,2]' , 'B/E'         , 'C', 1 , 1, '@!'           , 'be'})
aadd(aCampos, {'aComis[oBrwSE3:nat,23]' , 'Cod RCA'    , 'C', 06, 1, '@!'           , 'codvend'})
aadd(aCampos, {'aComis[oBrwSE3:nat,3]' , 'Nome RCA'    , 'C', 10, 1, '@!'           , 'vendedor'})
aadd(aCampos, {'aComis[oBrwSE3:nat,4]' , 'Emissao'     , 'D', 5 , 1, '@!'           , 'emissao'})
aadd(aCampos, {'aComis[oBrwSE3:nat,5]' , 'Numero'      , 'C', 5 , 1, '@!'           , 'numero'})
aadd(aCampos, {'aComis[oBrwSE3:nat,6]' , 'Parcela'     , 'C', 1 , 1, '@!'           , 'parcela'})
aadd(aCampos, {'aComis[oBrwSE3:nat,7]' , 'Tipo'        , 'C', 1 , 1, '@!'           , 'tipo'})
aadd(aCampos, {'aComis[oBrwSE3:nat,8]' , 'Pedido'      , 'C', 5 , 1, '@!'           , 'pedido'})
aadd(aCampos, {'aComis[oBrwSE3:nat,9]' , 'Desconto'    , 'N', 10, 1, '@E 999.99%'   , 'desconto'})
aadd(aCampos, {'aComis[oBrwSE3:nat,10]', 'Tabelas'     , 'C', 5 , 1, '@!'           , 'tabelas'})
aadd(aCampos, {'aComis[oBrwSE3:nat,12]', 'V. Original' , 'N', 5 , 1, '@E 999,999.99', 'vorig'})
aadd(aCampos, {'aComis[oBrwSE3:nat,13]', 'V. Base'     , 'N', 5 , 1, '@E 999,999.99', 'vbase'})
aadd(aCampos, {'aComis[oBrwSE3:nat,14]', '% Comiss'    , 'N', 5 , 1, '@E 999.99%'   , 'pcomis'})
aadd(aCampos, {'aComis[oBrwSE3:nat,15]', '% Comis. Ped', 'N', 2 , 1, '@E 999.99%'   , 'pcomped'})
aadd(aCampos, {'aComis[oBrwSE3:nat,20]', 'Frete'       , 'N', 1 , 1, '@E 999,999.99', 'frete'})
aadd(aCampos, {'aComis[oBrwSE3:nat,16]', 'IPI'         , 'N', 1 , 1, '@E 999,999.99', 'ipi'})
aadd(aCampos, {'aComis[oBrwSE3:nat,17]', 'ICMSRET'     , 'C', 1 , 1, '@E 999,999.99', 'icmst'})
aadd(aCampos, {'aComis[oBrwSE3:nat,18]', 'Verba'       , 'C', 1 , 1, '@E 999,999.99', 'verba'})
aadd(aCampos, {'aComis[oBrwSE3:nat,19]', 'Vl Comiss'   , 'C', 1 , 1, '@E 999,999.99', 'vrcom'})
aadd(aCampos, {'aComis[oBrwSE3:nat,11]', 'Cliente'     , 'C', 50, 1, '@!'           , 'cliente'})
aadd(aCampos, {'aComis[oBrwSE3:nat,24]', 'Supervisor'  , 'C', 50, 1, '@!'           , 'super'})

For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwSE3
Next nI
//oBrwtit:bChange := {|| BrwDet() }
FWMsgRun(, {|| oBrwSE3:Activate()  }, "Processando...", "Iniciando Interface para consulta" )

ACTIVATE MSDIALOG oDlg CENTERED
Return()

Static Function BuscaComis(cFiltro)
Local cAlias := ""
Local cQuery := ""
Default cfiltro := "000000"
aComis := {}
nTotal := 0
cQuery := "SELECT "
cQuery += "E3_FILIAL FILIAL,RTRIM(E3_VEND) CODVEND, rtrim(A3_NOME) VENDEDOR, E3_VEND+rtrim(A3_NOME) XCODVEND , E3_EMISSAO  EMISSAO,  E3_NUM NUMERO, E3_PARCELA PARCELA, E3_TIPO TIPO, E3_PEDIDO PEDIDO, E3_BASE VBASE, E3_PORC COMISS, " +chr(13)+chr(10)
cQuery += "ISNULL((SELECT C5_COMIS1 FROM SC5010 SC5 WHERE C5_FILIAL = E3_FILIAL AND E3_PEDIDO = C5_NUM AND SC5.D_E_L_E_T_ = ' '),0) COMISSPED, "+chr(13)+chr(10)
cQuery += "ISNULL( (SELECT STRING_AGG(TABELA,',') FROM ( SELECT DISTINCT C6_ZTABELA TABELA FROM SC6010 SC6 WHERE C6_FILIAL = E3_FILIAL AND C6_NUM = E3_PEDIDO AND SC6.D_E_L_E_T_= ' '	) AS RESULT ),' ') TABELAS,"+chr(13)+chr(10)
//cQuery += "ISNULL((SELECT C5_XPERDES FROM SC5010 SC5 WHERE C5_FILIAL = E3_FILIAL AND C5_NUM = E3_PEDIDO AND SC5.D_E_L_E_T_= ' '),' ') DESCONTO, "
cQuery += "ISNULL((SELECT Round((C5_XVLDESC / (C5_ZTOTPED + C5_XVLDESC)) * 100,2) FROM SC5010 SC5 WHERE C5_FILIAL = E3_FILIAL AND C5_NUM = E3_PEDIDO AND SC5.D_E_L_E_T_= ' ' AND C5_XVLDESC > 0 ),0) DESCONTO, "+chr(13)+chr(10)
cQuery += " E3_ZZFRETE FRETE, "
//cQuery += "ISNULL((SELECT C5_CLIENT+C5_LOJACLI+' '+C5_ZZNOMFC FROM SC5010 SC5 WHERE C5_FILIAL = E3_FILIAL AND C5_NUM = E3_PEDIDO AND SC5.D_E_L_E_T_= ' '),' ') CLIENTE,"
cQuery += "ISNULL((SELECT A1_COD+A1_LOJA+' '+A1_NOME FROM SA1010 SA1 WHERE A1_FILIAL = '  ' AND A1_COD+A1_LOJA = E3_CODCLI+E3_LOJA AND SA1.D_E_L_E_T_= ' '),' ') CLIENTE, "+chr(13)+chr(10)
cQuery += "ISNULL((SELECT SE1.R_E_C_N_O_ FROM SE1010 SE1 WHERE E1_FILIAL = E3_FILIAL AND E3_NUM = E1_NUM AND E3_PREFIXO = E1_SERIE AND E1_PARCELA = E3_PARCELA AND SE1.D_E_L_E_T_ =' '),0)RECSE1, "+chr(13)+chr(10)
cQuery += "SE3.R_E_C_N_O_ RECSE3,"+chr(13)+chr(10)
cQuery += "E3_BASE VAL_BASE, E3_COMIS VLCOMISS, E3_ZVALIPI IPI, E3_ZICMRET ICMRET, E3_BAIEMI BE, E3_ZVERBA VERBA "+chr(13)+chr(10)
cQuery += "FROM SE3010  SE3, SA3010 SA3 WHERE E3_FILIAL IN('01','02') "+chr(13)+chr(10)
If cFiltro !="000000"
    cQuery += "AND E3_VEND = '"+cFiltro+"' "+chr(13)+chr(10)
EndIf
cQuery += "AND E3_DATA =' ' "+chr(13)+chr(10)
cQuery += "AND SE3.D_E_L_E_T_ = ' ' AND E3_EMISSAO >='"+DTOS(MV_PAR01)+"' AND E3_EMISSAO <='"+dtos(MV_PAR02)+"' AND SA3.D_E_L_E_T_ =' ' AND SA3.A3_FILIAL = '  ' AND A3_COD = E3_VEND "+chr(13)+chr(10)
cQuery += "AND E3_VEND NOT IN('001','000001') "+chr(13)+chr(10)
cQuery += "ORDER BY E3_VEND, E3_FILIAL, E3_PEDIDO "
cAlias   := MpSysOpenQuery(cQuery)

While !(cAlias)->(Eof())

    dbSelectArea('SE1')
    SE1->(dbGoto((cAlias)->RECSE1))
    If (cAlias)->TIPO =="NCC"
        cCli := ""
    EndIf
    
    dbSelectArea('SA3')
    dbSetOrder(1)
    dbSeek(xFilial('SA3')+(cAlias)->CODVEND)
    cSuper := SA3->A3_SUPER
    dbSelectArea('SA3')
    dbSetOrder(1)
    dbSeek(xFilial('SA3')+cSuper)
    cSupervis := SA3->A3_COD+SA3->A3_NOME

    aAdd(aComis,{(cAlias)->FILIAL,;
                    (cAlias)->BE,;
                    (calias)->VENDEDOR,;
                    stod((calias)->EMISSAO),;
                    (cAlias)->NUMERO,;
                    (cAlias)->Parcela,;
                    (cAlias)->TIPO,;
                    (cAlias)->PEDIDO,;
                    (cAlias)->DESCONTO,;
                    allTrim((cAlias)->TABELAS),;
                    (cAlias)->CLIENTE,;
                    (calias)->VBASE+(cAlias)->IPI+(calias)->ICMRET+(cAlias)->VERBA+(cAlias)->FRETE,;
                    (calias)->VBASE,;
                    (cAlias)->COMISS,;
                    (cAlias)->COMISSPED,;
                    (cAlias)->IPI,;
                    (calias)->ICMRET,;
                    (cAlias)->VERBA,;
                    (calias)->VLCOMISS,;
                    (calias)->FRETE,;
                    (cAlias)->RECSE1,;
                    (cAlias)->RECSE3,;
                    (cAlias)->CODVEND,;
                    cSuperVis } )
                    nTotal += (calias)->VLCOMISS
    (cAlias)->(dbSkip())
    
    If cfiltro == "000000"
        nPosVnd := aScan(aVendedor,{|x| AllTrim(x)==AllTrim((cAlias)->XCODVEND)})
        If nPosVnd == 0 .And. !Empty(AllTrim((cAlias)->XCODVEND))
            aAdd(aVendedor,AllTrim((cAlias)->XCODVEND))
        EndIf
    EndIf

EndDo

aSort(aVendedor)

(cAlias)->(dbCloseArea())

Return()

Static Function fIltroComis(cVendedor)
    
    If cVendedor == "000   "
        cVendedor := ""
    EndIf
    Processa( {||  BuscaComis(cVendedor) }, "Aguarde...", "Filtrando Registros de comissoes "+cVendedor,.F.)
    oBrwSE3:SetDataArray()
    oBrwSE3:SetArray( aComis )
    oBrwSE3:nAt := 1
    oBrwSE3:Refresh()
    oSay1:Refresh()
    //oComboRC:refresh()
    //oGroup1:Refresh()
    //oComboSup:Refresh()
    //oComboCob:Refresh()
    oDlg:Refresh()

Return()

Static Function fViewCom(aComis)

Local aArea := GetArea()
nTipo := Aviso("Opção de Rotina", "O que deseja visualizar ?", { "Titulo", "Comissão" }, 2)
L490AUTO := .F.

If aComis[1]!=cFilAnt  
    MsgInfo('Não é possível acessar dado financeiro/comissão de outra filial')
    Return()
EndIF

If nTipo == 1
    dbSelectArea('SE1')
    SE1->(dbGoto(aComis[21]))
    cCadastro := "Visualização Título "+SE1->E1_NUM
    FA280Visua('SE1',SE1->(Recno()),2)
else
    cCadastro := "Manutenção Comissão "+SE3->E3_NUM
    dbSelectArea('SE3')
    SE3->(dbGoto(aComis[22]))
    //A490Altera('SE3',SE3->(Recno()),4)
    Axaltera('SE3',SE3->(Recno()),4)
    
EndIf

RestArea(aArea)

Return()
