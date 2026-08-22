#Include "Totvs.ch"
#INCLUDE 'FWMVCDEF.CH'

User Function MBACob01()

Local oFont1 := TFont():New("Arial",,018,,.F.,,,,,.F.,.F.)

Private aEst := {}
Private aTabs := {}
Private atitulos := {}
Private aHistAOB := {}

oSize := FWDefSize():New(.T.)
oSize:AddObject("MASTER" ,100,100,.T.,.T.)
oSize:AddObject("TOP" ,020,100,.T.,.T.)
oSize:AddObject("BROWSER" ,070,100,.T.,.T.)
oSize:AddObject("BOTTON" ,010,100,.T.,.T.)
oSize:lLateral := .F.				
oSize:lProp := .T.
oSize:Process()

//SetKey(VK_F3, { || BuscaTit() } )

Private nComboRc := 1
Private aVendedor := {'000   Todos Vendedores'}
Private aComboSup := {'000   Todos Supervisores'}

Private nComboano := 1
Private nComboMes := 1
Private nComboPos := 2
Private nComboSit := 2
Private nComboTip := 1
Private nComboCob := 1
Private nComboSup := 1
Private nTotal := 0
Private cGetBusca := Space(100)

Private aComboMes := {'Todos', 'Janeiro'     , 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho', 'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'}
Private aComboPos := {'Todos', 'Vencidos'     , 'A Vencer'}
Private aComboSit := {'Todos', 'Abertos','Baixados'}
Private aComboTip := {'Todos', 'BOL','NCC','NF ','RA '}
Private aComboCob := {'000000-Todos' }

Private oSayAno
Private oSayMes
Private oSayPos
Private oSaySit
Private oSayTipo
Private oSayTotal
Private oGetBusca
Private oGroup1
Private oGroup2
Private oGroup3
Private oGroup4

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Gestão de Cobranças MB") PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

@ 001, 001 GROUP oGroup1 TO 025, oSize:aWindSize[4]/2 OF oDlg COLOR 0, 16777215 PIXEL

//@ 20,550 Button oBtn RESOURCE "S4WB008N" 	SIZE 25,25 ACTION Calculadora()
//@ 002, 005 SAY oSay1 PROMPT "Operador:" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 010, 005 SAY oSay1 PROMPT FwGetUserName(RetCodUsr()) SIZE 250, 020 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 015, 005 SAY oSay1 PROMPT "Origem:" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 025, 005 SAY oSay1 PROMPT "Linha:" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL
//@ 035, 005 SAY oSay1 PROMPT "Tipo de Produto:" SIZE 050, 013 OF oDlg FONT oFont1 COLORS 0, 16777215 PIXEL

@ 002, 155 SAY oSayAno PROMPT "Ano" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 155 MSCOMBOBOX oComboAno VAR nComboAno ITEMS {'Todos','2024','2023','2022','2021','2020'} SIZE 50, 012 OF oDlg COLORS 0, 16777215 PIXEL

@ 002, 205 SAY oSayMes PROMPT "Mês" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 205 MSCOMBOBOX oComboMes VAR nComboMes ITEMS aComboMes SIZE 50, 012 OF oDlg COLORS 0, 16777215 PIXEL

@ 002, 255 SAY oSayPos PROMPT "Posição" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 255 MSCOMBOBOX oComboPos VAR nComboPos ITEMS aComboPos SIZE 50, 012 OF oDlg COLORS 0, 16777215 PIXEL

@ 002, 305 SAY oSaySit PROMPT "Situação" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 305 MSCOMBOBOX oComboSit VAR nCombosit ITEMS aComboSit SIZE 50, 012 OF oDlg COLORS 0, 16777215 PIXEL

@ 002, 355 SAY oSayTipo PROMPT "Tipo" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 355 MSCOMBOBOX oComboTip VAR nComboTip ITEMS aComboTip SIZE 50, 012 OF oDlg COLORS 0, 16777215 PIXEL

@ 002, 585 SAY oSayTotal PROMPT "Total: R$"+Transform(ntotal,'@E 99,999,999.99') +"   "+ Transform(Len(aTitulos),'@E 99,999')+" Títulos" SIZE 150, 013 OF oDlg COLORS 0, 16777215 PIXEL

@ 010, 585 MSGET oGetBusca VAR cGetBusca SIZE 070, 010 OF oDlg VALID xBusca() COLORS 0, 16777215 PIXEL

@ 026, 001 GROUP oGroup2 TO (oSize:aWindSize[3]/2)*0.8, oSize:aWindSize[4]/2  PROMPT "Títulos para cobrança"  OF oDlg COLOR 0, 16777215 PIXEL

@ 1+((oSize:aWindSize[3]/2)*0.8), 001 GROUP oGroup3 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2  PROMPT "Histórico de cobrança"  OF oDlg COLOR 0, 16777215 PIXEL

//@ (oSize:aWindSize[3]/2)-69, 001 GROUP oGroup3 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2  PROMPT "Resumo Tabelas"  OF oDlg COLOR 0, 16777215 PIXEL
//@ (oSize:aWindSize[3]/2)*0.4, 001 GROUP oGroup3 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/4  PROMPT "Tabelas de Preço"  OF oDlg COLOR 0, 16777215 PIXEL
//@ (oSize:aWindSize[3]/2)*0.4, oSize:aWindSize[4]/4 GROUP oGroup4 TO (oSize:aWindSize[3]/2), oSize:aWindSize[4]/2  PROMPT "Imagem Produto"  OF oDlg COLOR 0, 16777215 PIXEL

//Inicia Filtro já posicionado
oComboSit:nAt := 2
oComboPos:nAt := 2

Processa( {||  BuscaTitulo() }, "Aguarde...", "Analisando Posição financeira para cobrança...",.F.)

@ 002, 005 SAY oSay1 PROMPT "Vendedor" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 005 MSCOMBOBOX oComboRC VAR nComboRc ITEMS aVendedor SIZE 150, 012 OF oDlg COLORS 0, 16777215 PIXEL

@ 002, 405 SAY oSay1 PROMPT "Cobrador" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 405 MSCOMBOBOX oComboCob VAR nComboCob ITEMS aComboCob SIZE 50, 012 OF oDlg COLORS 0, 16777215 PIXEL

@ 002, 455 SAY oSay1 PROMPT "Supervisão" SIZE 050, 013 OF oDlg COLORS 0, 16777215 PIXEL
@ 010, 455 MSCOMBOBOX oComboSup VAR nComboSup ITEMS aComboSup SIZE 100, 012 OF oDlg COLORS 0, 16777215 PIXEL

oComboSup:Refresh(.t.)
oComboCob:refresh(.T.)

//------------------- broswer de historico --------------------------------------
oPan3 := tPanel():New(1+((oSize:aWindSize[3]/2)*0.8), 001, "Detalhes", oDlg, , , , RGB(000,000,000), RGB(254,254,254),  oSize:aWindSize[4]/2, (oSize:aWindSize[3]/2) )
oBrwHist := FWFormBrowse():New()
//oBrowse:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrwHist:SetDataArray()
oBrwHist:SetArray( aHistAOB )
oBrwHist:SetOwner(oPan3)
oBrwHist:DisableDetails()
oBrwHist:DisableReport()
//oBrowse:AddButton("Filt   ro Operadores",{|| FilOper() },,,,.F.,1)  
//oBrowse:AddButton("Imprimir Orçamento",{|| U_IsRped70() },,,,.F.,1)  
//oBrowse:AddButton("Gravar Alterações",{|| GrvPed() },,,,.F.,1)  
//oBrowse:SetEditCell( .T.,{||.T.} ) 
//oBrowse:SetPreEditCell( {||.T.}  )
oBrwHist:AddStatusColumns( { || BrwStHist() }, { || BrwLegHst() } )
oBrwHist:SetInsert(.F.)
//oBrwEst:BlDblClick := {|| FWMsgRun(, {|| fBrwPeds(aEst[oBrwEst:nAt][2])  }, "Processando...", "Consultando Pedidos em aberto" )}

aCampos := {}   

aadd(aCampos, {'aHistAOB[oBrwHist:nat,1]', 'Operador'          , 'C', 20 , 1, '@!', 'Operador'})
aadd(aCampos, {'aHistAOB[oBrwHist:nat,2]', 'Tipo Atendimento'          , 'C', 20 , 1, '@!', 'Operador'})
aadd(aCampos, {'aHistAOB[oBrwHist:nat,3]', 'Data Atendimento'  , 'D', 08 , 1, '@!', 'Data'})
aadd(aCampos, {'aHistAOB[oBrwHist:nat,4]', 'Retorno Programado', 'D', 08 , 1, '@!', 'Data'})
aadd(aCampos, {'aHistAOB[oBrwHist:nat,5]', 'Conteúdo'          , 'C', 150, 1, '@!', 'Conteúdo'})
aadd(aCampos, {'aHistAOB[oBrwHist:nat,6]', 'Cobrança OK'       , 'C', 10, 1, '@!', 'cobOk'})


For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwHist
Next nI

FWMsgRun(, {|| oBrwHist:Activate(oPan3)  }, "Processando...", "Iniciando Históricos" )

//-------------------------------------------------------------------------------


//oPan2 := tPanel():New(033, 001, "", oDlg, , , , RGB(000,000,000), RGB(254,254,254), (oSize:aWindSize[3]/2)*0.8, oSize:aWindSize[4]/2 )
oPan2 := tPanel():New(027, 001, "Titulos", oDlg, , , , RGB(000,000,000), RGB(254,254,254),  oSize:aWindSize[4]/2, (oSize:aWindSize[3]/2)*0.7 )
oBrwTit := FWFormBrowse():New()
//oBrowse:SetDescription("Informações Meu Painel") // "Contas Bancárias Unidade Gestora"
oBrwTit:SetDataArray()
oBrwTit:SetArray( atitulos )
oBrwTit:SetOwner(oPan2)
//oBrwTit:DisableDetails()
//oBrwTit:DisableReport()
//oBrowse:AddButton("Filt   ro Operadores",{|| FilOper() },,,,.F.,1)  
//oBrowse:AddButton("Imprimir Orçamento",{|| U_IsRped70() },,,,.F.,1)  
//oBrowse:AddButton("Gravar Alterações",{|| GrvPed() },,,,.F.,1)  
//oBrwtit:lOptionReport := .T.
//oBrwTit:SetUseFilter()
//oBrowse:SetEditCell( .T.,{||.T.} ) 
//oBrowse:SetPreEditCell( {||.T.}  )
//oBrowse:AddStatusColumns( { || BrwStatus() }, { || BrwLegend() } )
oBrwTit:SetInsert(.F.)
oBrwTit:BlDblClick := {|| FWMsgRun(, {|| fGrvCob(aTitulos[oBrwTit:Nat])  }, "Processando...", "Titulo de Cobrança" )}

aCampos := {}   

aadd(aCampos, {'aTitulos[oBrwTit:nat,1]' , 'Empresa'       , 'C', 10, 1, '@!', 'Empresa'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,2]' , 'Titulo'        , 'C', 20, 1, '@!', 'Titulo'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,3]' , 'Emissão'       , 'D', 08, 1, '@!', 'Emissao'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,4]' , 'Vencimento'    , 'D', 08, 1, '@!', 'vencto'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,5]' , 'Dias Atraso'   , 'N', 10, 1, '@E 9,999', 'dias'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,6]' , 'Valor Original', 'N', 10, 1, '@E 999,999.99', 'valor'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,7]' , 'Acréscimo', 'N', 10, 1, '@E 999,999.99', 'valor'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,8]' , 'Decréscimo', 'N', 10, 1, '@E 999,999.99', 'valor'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,9]' , 'Saldo'         , 'N', 10, 1, '@E 999,999.99', 'saldo'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,10]' , 'Tipo'          , 'C', 05, 1, '@!', 'tipo'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,11]' , 'Cliente'       , 'C', 50, 1, '@!', 'cliente'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,12]', 'Grupo'         , 'C', 50, 1, '@!', 'grupo'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,13]', 'Vendedor'      , 'C', 50, 1, '@!', 'vendedor'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,14]', 'Supervisão'       , 'C', 50, 1, '@!', 'vendedor'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,15]', 'Bordero'      , 'C', 50, 1, '@!', 'bordedor'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,16]', 'Pedido'      , 'C', 50, 1, '@!', 'Pedido'})
aadd(aCampos, {'aTitulos[oBrwTit:nat,17]', 'Responsavel Cobrança' , 'C', 50, 1, '@!', 'Respons_Cob'})

For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwtit
Next nI

oBrwtit:bChange   := {|| BrwDet() }
oBrwtit:bGotFocus := {|| BrwDet() }

FWMsgRun(, {|| oBrwTit:Activate()  }, "Processando...", "Iniciando Interface de atendimento" )

oComboRc:bChange := {|| fIltroCob(SubStr(oComboRC:aItems[oComboRc:nAt],1,6))}
oComboAno:bChange := {|| fIltroCob(SubStr(oComboRC:aItems[oComboRc:nAt],1,6))}
oComboMes:bChange := {|| fIltroCob(SubStr(oComboRC:aItems[oComboRc:nAt],1,6))}
oComboPos:bChange := {|| fIltroCob(SubStr(oComboRC:aItems[oComboRc:nAt],1,6))}
oComboTip:bChange := {|| fIltroCob(SubStr(oComboRC:aItems[oComboRc:nAt],1,6))}
oComboCob:bChange := {|| fIltroCob(SubStr(oComboRC:aItems[oComboRc:nAt],1,6))}
oComboSup:bChange := {|| fIltroCob(SubStr(oComboRC:aItems[oComboRc:nAt],1,6))}
oComboSit:bChange := {|| fIltroCob(SubStr(oComboRC:aItems[oComboRc:nAt],1,6))}

ACTIVATE MSDIALOG oDlg CENTERED

Return()

Static Function BuscaTitulo(cFiltro)

Local cAlias := ""
Local cQuery := ""
Default cFiltro := ""

aTitulos := {}
ntotal := 0

ProcRegua(-1)

cQuery := "SELECT E1_FILIAL FILIAL, E1_CLIENTE+E1_LOJA+' '+A1_NOME CLIENTE,  "
cquery += "A1_GRPVEN+' '+ISNULL((SELECT ACY_DESCRI FROM ACY010 ACY WHERE ACY_FILIAL = A1_FILIAL AND ACY_GRPVEN = A1_GRPVEN AND ACY.D_E_L_E_T_= ' ' ),' ') GRUPO, "
cquery += "CASE WHEN E1_VEND1 !='      ' THEN "
cquery += "E1_VEND1+A3_NOME "
cquery += "ELSE ' ' END VENDEDOR, "
cquery += "( SELECT A3_COD+A3_NOME FROM SA3010 A3 WHERE A3.A3_FILIAL =  SA3.A3_FILIAL AND A3.A3_COD = SA3.A3_SUPER AND A3.D_E_L_E_T_ =' ' )SUPERV, "
cquery += "E1_PREFIXO + E1_NUM + '/'+E1_PARCELA TITULO, E1_EMISSAO EMISSAO, E1_VENCREA VENCTO,E1_VALOR VALOR, E1_ACRESC ACRESC, E1_DECRESC DECRESC, (E1_SALDO+E1_SDACRES-E1_SDDECRE) SALDO, E1_TIPO TIPO, E1_SDACRES SALDO_ACRES, E1_SDDECRE SALDO_DECRES, E1_NUMBOR BORDERO, E1_PEDIDO PEDIDO, "
cquery += "DATEDIFF(d,CAST(E1_VENCREA AS DATETIME),GETDATE()) DIAS_ATRASO, "
cQuery += "A3_ZZCOBRA+'-'+(SELECT Z4_ZZDESC FROM SZ4010 SZ4 WHERE Z4_FILIAL = '  ' AND Z4_ZZCOD = A3_ZZCOBRA AND SZ4.D_E_L_E_T_ = ' ') COBRANCA "
cQuery += "FROM SE1010 SE1, SA1010 SA1, SA3010 SA3 "
cQuery += "WHERE E1_FILIAL IN('01','02') "
//cQuery += "AND E1_VENCREA <= '"+Dtos(Date()-2)+"' AND  AND E1_EMISSAO >='"+DTOS(DATE()-730)+"' "
cQuery += "AND A1_COD = E1_CLIENTE AND A1_LOJA = E1_LOJA "
If !Empty(cFiltro)
    cQuery += "AND E1_VEND1 ='"+cFiltro+"' "
EndIF
If !Empty(cGetBusca)
    cQuery += " AND ( E1_NUM LIKE '%"+AllTrim(cGetBusca)+"%' OR A1_NOME LIKE '%"+Upper(AllTrim(cGetBusca))+"%' OR A1_NREDUZ LIKE '%"+Upper(AllTrim(cGetBusca))+"%' OR ( ISNULL((SELECT ACY_DESCRI FROM ACY010 ACY WHERE ACY_FILIAL = A1_FILIAL AND ACY_GRPVEN = A1_GRPVEN AND ACY.D_E_L_E_T_= ' ' ),' ') ) LIKE '%"+Upper(AllTrim(cGetBusca))+"%' OR A1_GRPVEN ='"+cGetBusca+"' )"
EndIf

If ocomboAno:nAt > 1
    cquery += " AND SubString(E1_VENCREA,1,4)='"+nComboAno+"' " 
else
    //cQuery += "AND E1_VENCREA >='"+dtos(date()-365)+"' "
    cQuery += "AND E1_VENCREA >='20000101' "
    MsgInfo('<b>Filtrando títulos a partir de 01/01/2000')
EndIf
If oComboMes:nAt >1
    cquery += " AND SubString(E1_VENCREA,5,2)='"+StrZero(oComboMes:nAt-1,2)+"' "
EndIf

If Type("oComboCob")=="O"
    If oComboCob:nAt>1
        cquery += " AND A3_ZZCOBRA ='"+SubStr( oComboCob:aItems[oComboCob:nat],1,6 )+"' "
    EndIf
EndIf

If Type("oComboSup")=="O"
    If oComboSup:nAt>1
        cQuery += " AND ( SELECT A3_COD+A3_NOME FROM SA3010 A3 WHERE A3.A3_FILIAL =  SA3.A3_FILIAL AND A3.A3_COD = SA3.A3_SUPER AND A3.D_E_L_E_T_ =' ' ) ='"+oComboSup:aItems[oComboSup:nat]+"' "
    EndIf
EndIf

If oComboSit:nAt>1
    If oComboSit:Nat==2
        //cQuery += "AND (E1_SALDO+E1_SDACRES-E1_SDDECRE) > 0 "
        cQuery += " AND E1_STATUS != 'B' "
    Else
        //cQuery += "AND (E1_SALDO+E1_SDACRES-E1_SDDECRE) = 0 "
        cQuery += " AND E1_STATUS = 'B' "
    EndIf
EndIf

If oComboPos:nAt>1
    If oComboPos:nAt == 2
        cquery += "AND E1_VENCREA < '"+dtos(Date())+"' "
    EndIf

    If oComboPos:nAt == 3
        cquery += "AND E1_VENCREA >='"+dtos(Date())+"' "
    EndIf
EndIf

If oComboTip:Nat > 1
    cquery += " AND E1_TIPO = '"+oComboTip:aItems[oComboTip:nat]+"' "
EndIf
//(E1_SALDO+E1_SDACRES-E1_SDDECRE)
cQuery += "AND (E1_SALDO+E1_SDACRES-E1_SDDECRE) > 0 "
cQuery += "AND A3_COD = E1_VEND1 "
cQuery += "AND SE1.D_E_L_E_T_ = ' ' AND SA3.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_ =' ' "
cQuery += "ORDER BY E1_CLIENTE, E1_LOJA"

cAlias := MpSysOpenQuery(cQuery)
While !(calias)->(Eof())
    
    IncProc('Inserindo título '+(calias)->TITULO)

    aAdd(aTitulos,{If((cAlias)->FILIAL=='01',"MB","MB Importados"),;
    (calias)->TITULO,;
    stod((calias)->EMISSAO),;
    stod((calias)->VENCTO),;
    (cAlias)->DIAS_ATRASO,;
    (calias)->VALOR,;
    (calias)->ACRESC,;
    (calias)->DECRESC,;
    (calias)->SALDO,;
    (calias)->TIPO,;
    (cAlias)->CLIENTE,;
    (cAlias)->GRUPO,;
    (cAlias)->VENDEDOR,;
    (cAlias)->SUPERV,;
    (cAlias)->BORDERO,;
    (cAlias)->PEDIDO ,;
    (cAlias)->COBRANCA})
    nTotal += (cAlias)->SALDO
    nPosVnd := aScan(aVendedor,{|x| AllTrim(x)==AllTrim((cAlias)->VENDEDOR)})
    
    If nPosVnd == 0 .And. Empty(cFiltro)
        aAdd(aVendedor,AllTrim((cAlias)->VENDEDOR))
    EndIf

    nposSup := aScan(aComboSup,{|x| AllTrim(x)==AllTrim((cAlias)->SUPERV)})
    If nposSup == 0 .and. empty(cfiltro)
        aAdd(aComboSup,AllTrim((calias)->SUPERV ) )
    EndIf

    nPoscob := aScan(aComboCob,{|x| AllTrim(x)==AllTrim((cAlias)->COBRANCA)})
    If nPosCob == 0 .and. empty(cfiltro)
        aAdd(aComboCob,AllTrim((calias)->COBRANCA))
    EndIf
    
    (cAlias)->(dbSkip())
Enddo

aSort(aVendedor)
aSort(aComboSup)
asort(aComboCob)

(calias)->(DBCloseArea())

Return()

Static Function fIltroCob(cVendedor)
    
    If cVendedor == "000   "
        cVendedor := ""
    EndIf
    Processa( {||  BuscaTitulo(cVendedor) }, "Aguarde...", "Analisando Posição financeira para cobrança vendedor "+cVendedor,.F.)

    oBrwTit:SetDataArray()
    oBrwTit:SetArray( atitulos )
    oBrwTit:Refresh()
    oComboRC:refresh()
    oGroup1:Refresh()
    oComboSup:Refresh()
    oComboCob:Refresh()
    oDlg:Refresh()
    oBrwTit:nAt := 1

Return()

Static Function BrwDet()

Local cQuery := ""
Local cAlias := ""

aHistAOB := {}

cPref := subStr(aTitulos[oBrwTit:Nat][2],1,3)
cNum  := subStr(aTitulos[oBrwTit:Nat][2],4,9)
cParc := subStr(aTitulos[oBrwTit:Nat][2],14,3)

cQuery := "SELECT ISNULL(CONVERT(VARCHAR(2047), CONVERT(VARBINARY(2047), AOB_CONTEU)),'') AS OBS, AOB_DTNOTA DTANOTA, AOB_NOMFUN RESPONS,AOB_DTINCL DTINCLUSAO , AOB_XDTRET DTRETORNO, AOB_COBOK,"
cQuery += " ISNULL((SELECT rtrim(X5_DESCRI) FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND X5_TABELA = 'Z3' AND X5_CHAVE = AOB_XTPCOB AND SX5.D_E_L_E_T_ =' '),' ') TIPO "
cQuery += "FROM AOB010 WHERE AOB_FILIAL = '  ' AND  AOB_XPARCE = '"+cParc+"' AND AOB_XTITUL = '"+cNum+"' AND AOB_XPREFI = '"+cPref+"' AND D_E_L_E_T_ = ' ' ORDER BY R_E_C_N_O_ DESC "

cAlias := MpSysOpenQuery(cQuery)
While !(calias)->(Eof())
    aadd(aHistAOB, {(cAlias)->RESPONS,(calias)->TIPO, Stod((cAlias)->DTANOTA),stod( (calias)->DTRETORNO ), (cAlias)->OBS,If((cAlias)->AOB_COBOK=="S",'Sim','Não')})
    (calias)->(dbSkip())
EndDo
(cAlias)->(DBCloseArea())
oBrwHist:SetDataArray()
oBrwHist:SetArray( aHistAOB )
oBrwHist:Refresh()

Return()

Static Function fGrvCob(aTitulox)

Local cPref := subStr(aTitulos[oBrwTit:Nat][2],1,3)
Local cNum  := subStr(aTitulos[oBrwTit:Nat][2],4,9)
Local cParc := subStr(aTitulos[oBrwTit:Nat][2],14,3)
Local cCliente := aTitulox[11]

nAcao := Aviso("Ação de Cobrança", "Selecione os Pedidos para visualizacao", { "Registro de Cobrança", "Visualizar Título","Cadastro do Cliente","Cancelar" }, 2)

dbSelectArea('SE1')
dbSetOrder(1)
dbSeek(xFilial('SE1')+cPref+cNum+cParc)

//AOB_XPARCE ='1' AND AOB_XTITUL = '000150426' AND AOB_XPREFI ='01'
If nAcao == 1
    /*If MsgYesNo('<b>Gera Atualização de cobrança para o título '+cPref+cNum+' '+cParc+' Cliente: '+cCliente+' ?')
        aTitCob := RetTitCli(SubStr(cCliente,1,6),SubStr(cCliente,7,2) )
        
        If Len(aTitCob)>0
            MbVwCob(aTitCob)
        Else
            Return()
        EndIf
    EndIf*/
    aTitCob := RetTitCli(SubStr(cCliente,1,6),SubStr(cCliente,7,2) )
    If Len(aTitCob)>0
        MbVwCob(aTitCob)
    Else
        MsgInfo('Sem itens para consulta de cobrança.')
        Return()
    EndIf
ElseIf nAcao == 2
    cCadastro:="Visualização de Título"
    AxVisual( "SE1", SE1->( Recno() ), 2 )
Elseif nAcao == 3
    fAltCli(SubStr(cCliente,1,8))
EndIf

Return()


User function MBACOBAOB()

    M->AOB_XPARCE := SE1->E1_PARCELA
    M->AOB_XTITUL := SE1->E1_NUM
    M->AOB_XPREFI := SE1->E1_PREFIXO
    M->AOB_XTIPO := SE1->E1_TIPO
    M->AOB_TITULO := "COBRANCA TOTVS"
    M->AOB_ENTIDA := "SA1"
    M->AOB_CHAVE := xFilial('SA1')+E1_CLIENTE+E1_LOJA
    M->AOB_NOMFUN := FwGetUserName(RetCodUsr())


Return(.t.)


Static Function fAltCli(cKeySa1)

Local  aBotoes := {}
Private aArea	:= GetArea()
Private cTitOri	:= "Atualiza Cliente"
//Private aMemos	:= {{"A1_CODMARC","A1_VM_MARC"},{"A1_OBS","A1_VM_OBS"}}

dbSelectArea('SA1')
dbSetOrder(1)
DbSeek(xFilial('SA1')+cKeySA1)

cCadastro	:= "Visualizacao do Cliente: " + SA1->A1_COD + '/' + SA1->A1_LOJA + " - " + SA1->A1_NOME
Private Altera  := .T.
Private Inclui := .F.

//AADD(aBotoes, {"HISTORIC", MsDocument(), 'Conhecimento','Conhecimento'})
nAxAlt := AxVisual("SA1",SA1->(RECNO()),4,,,,,,,,)

RestArea(aArea)
Return()  


Static Function xBusca()

fIltroCob(SubStr(oComboRC:aItems[oComboRc:nAt],1,6))

Return()

Static Function RetTitCli(cCodCli, cLojCli)

Local cQuery := ""
Local cAlias := ""
Local aRet := {}
Local nCons  := 0
Local lGrup := .F.

dbSelectArea('SA1')
dbSetOrder(1)
dbSeek(xFilial('SA1')+cCodCli+cLojCli)

If !Empty(SA1->A1_GRPVEN)
    nCons  := Aviso("Consulta Cobrança", 'Selecione o tipo de consulta que deseja realizar.', { "Apenas Cliente/Loja", "Grupo" }, 1)
    lGrupo := nCons > 1
else
    lGrupo := .F.
EndIf

cQuery := "SELECT E1_FILIAL FILIAL, E1_CLIENTE+E1_LOJA+' '+A1_NOME CLIENTE,  E1_PARCELA, E1_NUM, E1_PREFIXO, E1_TIPO, A1_FILIAL+A1_COD+A1_LOJA KEYSA1, "
cquery += "A1_GRPVEN+' '+ISNULL((SELECT ACY_DESCRI FROM ACY010 ACY WHERE ACY_FILIAL = A1_FILIAL AND ACY_GRPVEN = A1_GRPVEN AND ACY.D_E_L_E_T_= ' ' ),' ') GRUPO, "
cquery += "CASE WHEN E1_VEND1 !='      ' THEN "
cquery += "E1_VEND1+A3_NOME "
cquery += "ELSE ' ' END VENDEDOR, "
cquery += "( SELECT A3_COD+A3_NOME FROM SA3010 A3 WHERE A3.A3_FILIAL =  SA3.A3_FILIAL AND A3.A3_COD = SA3.A3_SUPER AND A3.D_E_L_E_T_ =' ' )SUPERV, "
cquery += "E1_PREFIXO + E1_NUM + '/'+E1_PARCELA TITULO, E1_EMISSAO EMISSAO, E1_VENCREA VENCTO,E1_VALOR VALOR, E1_ACRESC ACRESC, E1_DECRESC DECRESC, (E1_SALDO+E1_SDACRES-E1_SDDECRE) SALDO, E1_TIPO TIPO, E1_SDACRES SALDO_ACRES, E1_SDDECRE SALDO_DECRES, E1_NUMBOR BORDERO, E1_PEDIDO PEDIDO, "
cquery += "DATEDIFF(d,CAST(E1_VENCREA AS DATETIME),GETDATE()) DIAS_ATRASO, "
cQuery += "A3_ZZCOBRA+'-'+(SELECT Z4_ZZDESC FROM SZ4010 SZ4 WHERE Z4_FILIAL = '  ' AND Z4_ZZCOD = A3_ZZCOBRA AND SZ4.D_E_L_E_T_ = ' ') COBRANCA "
cQuery += "FROM SE1010 SE1, SA1010 SA1, SA3010 SA3 "
cQuery += "WHERE E1_FILIAL IN('01','02') AND E1_CLIENTE = A1_COD AND E1_LOJA = A1_LOJA "

If lGrupo
    cQuery += "AND A1_FILIAL = '  ' AND A1_GRPVEN ='"+SA1->A1_GRPVEN+"' "
Else
    cQuery += "AND A1_FILIAL = '  ' AND A1_COD+A1_LOJA ='"+SA1->A1_COD+SA1->A1_LOJA+"' "
EndIf

If ocomboAno:nAt > 1
    cquery += " AND SubString(E1_VENCREA,1,4)='"+nComboAno+"' " 
else
    cQuery += "AND E1_VENCREA >='20000101' "
EndIf
If oComboMes:nAt >1
    cquery += " AND SubString(E1_VENCREA,5,2)='"+StrZero(oComboMes:nAt-1,2)+"' "
EndIf

If Type("oComboCob")=="O"
    If oComboCob:nAt>1
        cquery += " AND A3_ZZCOBRA ='"+SubStr( oComboCob:aItems[oComboCob:nat],1,6 )+"' "
    EndIf
EndIf

If Type("oComboSup")=="O"
    If oComboSup:nAt>1
        cQuery += " AND ( SELECT A3_COD+A3_NOME FROM SA3010 A3 WHERE A3.A3_FILIAL =  SA3.A3_FILIAL AND A3.A3_COD = SA3.A3_SUPER AND A3.D_E_L_E_T_ =' ' ) ='"+oComboSup:aItems[oComboSup:nat]+"' "
    EndIf
EndIf


If oComboSit:nAt>1
    If oComboSit:Nat==2
        //cQuery += "AND (E1_SALDO+E1_SDACRES-E1_SDDECRE) > 0 "
        cQuery += " AND E1_STATUS != 'B' "
    Else
        //cQuery += "AND (E1_SALDO+E1_SDACRES-E1_SDDECRE) = 0 "
        cQuery += " AND E1_STATUS = 'B' "
    EndIf
EndIf

If oComboPos:nAt>1
    If oComboPos:nAt == 2
        cquery += "AND E1_VENCREA < '"+dtos(Date())+"' "
    EndIf

    If oComboPos:nAt == 3
        cquery += "AND E1_VENCREA >='"+dtos(Date())+"' "
    EndIf
EndIf

If oComboTip:Nat > 1
    cquery += " AND E1_TIPO = '"+oComboTip:aItems[oComboTip:nat]+"' "
EndIf
//(E1_SALDO+E1_SDACRES-E1_SDDECRE)
cQuery += "AND (E1_SALDO+E1_SDACRES-E1_SDDECRE) > 0 "
cQuery += "AND A1_COD = E1_CLIENTE AND A1_LOJA = E1_LOJA "
cQuery += "AND A3_COD = E1_VEND1 "
cQuery += "AND SE1.D_E_L_E_T_ = ' ' AND SA3.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_ =' ' "
cQuery += "ORDER BY E1_CLIENTE, E1_LOJA"
cAlias := MpSysOpenQuery(cQuery)

While !(cAlias)->(Eof())
    
    aAdd(aRet,{(cAlias)->FILIAL,;
         (cAlias)->CLIENTE,;
         (cAlias)->TITULO,;
         (cAlias)->EMISSAO,;
         (cAlias)->VENCTO,;
         (cAlias)->SALDO,;
         (calias)->DIAS_ATRASO,;
         (calias)->VENDEDOR,;
         (cAlias)->COBRANCA,;
         fHistAob((cAlias)->E1_PREFIXO, (cAlias)->E1_NUM, (calias)->E1_PARCELA),;
         (cAlias)->E1_PREFIXO,;
         (cAlias)->E1_NUM,;
         (cAlias)->E1_PARCELA,;
         (calias)->KEYSA1,;
         (cAlias)->E1_TIPO })
    (cAlias)->(dbSkip())
EndDo
(cAlias)->(DBCloseArea())

Return(aRet)

Static Function MbVwCob(aTitCob)

	local aSize     	:= 	FWGetDialogSize( oMainWnd )
	local cCabecalho	:= 	"Gestão de Cobrança MB"
	local lOK       	:= 	.F.
	local xcNumDe   	:= 	Space(9)
	local xcNumTe   	:= 	Space(9)
	local lInvert   	:= 	.F.
	local aCampos 		:= {{"OK","",""},{"FILIAL","","Filial"},{"CLIENTE","","Cliente"},{"TITULO","","Titulo"},{"EMISSAO","","Emissão"},{"VENCTO","","Vencimento"},{"VALOR","","Valor","@E 999,999,999.99"},{"DIAS","","Dias"},{"ULTATEN","","Ultimo Atendimento"},{"VEND","","Vendedor"},{"RESP","","Respons. Cobrança"}}
	private cArqOP
	Private xaAlias 	:= { {Alias()},{"SE1"}}
	Private xcQuery		:=	""
	Private xcR			:=	Char(13) + Char(10)
	Private aCores		:=	{}
	private cMarca    	:= 	""
	Private cGrupocli   := ""
	private oDlg, oObserv, oMarkF, oAtendimento
    Private cAtendimento := ""
    Private dDtRet := ctod('')
    Private oDtRet
    Private oComboSit
    Private nComboSit
    Private osayx
    Private cDescri := " "
    Private oSayTp
    Private cTpAten := "   "

    dbSelectArea('SA1')
    dbSetOrder(1)
    dbSeeK(xfilial('SA1')+substr(aTitCob[1][2],1,8))

	//Marck Browse Linha.
	aStrut := {}
	aadd(aStrut, {"OK"     , "C", 02 , 0})
	aadd(aStrut, {"FILIAL" , "C", 02 , 0})
	aadd(aStrut, {"CLIENTE", "C", 30 , 0})
	aadd(aStrut, {"TITULO" , "C", 50 , 0})
	aadd(aStrut, {"EMISSAO", "D", 08 , 0})
	aadd(aStrut, {"VENCTO" , "D", 08 , 0})
	aadd(aStrut, {"VALOR"  , "N", 12 , 2})
    aadd(aStrut, {"ULTATEN", "C", 150, 0})
	aadd(aStrut, {"DIAS"   , "N", 08 , 0})
    aadd(aStrut, {"VEND"   , "C", 30 , 0})
    aadd(aStrut, {"RESP"   , "C", 30 , 0})
	aadd(aStrut, {"KEYSA1" , "C", 10 , 0})
    aadd(aStrut, {"PREFIXO", "C", 03 , 0})
    aadd(aStrut, {"NUMERO" , "C", 09 , 0})
    aadd(aStrut, {"PARCELA", "C", 02 , 0})
    aadd(aStrut, {"TIPO"   , "C", 03 , 0})
    aadd(aStrut, {"LEG"    , "N", 06 , 0})

	cArqCOB := CriaTrab(aStrut)

	If select("XCOB") > 0
		XCOB->(dbclosearea())
	Endif

	dbUseArea(.T.,,cArqCOB,"XCOB",.F.,.F.)

// ******************** Monta query para selecao de dados no banco
	cMarca := XCOB->(GetMark())
	
    Processa( { || xTitcob(aTitCob) })

	Aadd(aCores, {'XCOB->LEG == 0 ',"BR_VERDE"	})	//RISCO C
	Aadd(aCores, {'XCOB->LEG == 1 ',"BR_VERMELHO"	})	//"Risco não Preenchido

	DbSelectArea( "XCOB" )
	XCOB->( DbGoTop() )

	oFont20  := TFont():New("Arial",9,20,.T.,.T.,5,.T.,5,.T.,.F.)
    oFont10  := TFont():New("Arial",4,10,.T.,.T.,5,.T.,5,.T.,.F.)

	PRIVATE aButtons :=	{}
	//Aadd(aButtons, {"Legend", {|| MBLegen()} , "Legend...", "Legenda      "		, {|| .T.}} )
    
    // ******************** Interface com usuario
	Define MsDialog oDlg Title cCabecalho From aSize[1], aSize[2] To aSize[3], aSize[4] Pixel

	//oMarkF := MsSelect():New( "XCOB","OK",,aCampos,@lInvert,@cMarca ,{34,05,(oDlg:nHeight/2)-120,(oDlg:nWidth/2)-05},,,,,aCores)
    oMarkF := MsSelect():New( "XCOB","OK",,aCampos,@lInvert,@cMarca ,{34,05,(oDlg:nHeight/2)-120,(oDlg:nWidth/2)-05},,,,,)
	oMarkF:oBrowse:blDbLClick := {|| nRec := XCOB->(Recno()), RecLock("XCOB", .F.), XCOB->OK := Iif( XCOB->OK == cMarca, ' ', cMarca), MsUnLock(),XCOB->(DbGoTo(nRec)), fRecalc(),oMarkF:oBrowse:Refresh() }
	oMarkF:oBrowse:bAllMark   := {|| nRec := XCOB->(Recno()), XCOB->(DbEval( {|| (RecLock("XCOB", .F.), XCOB->OK := Iif( XCOB->OK == cMarca, ' ', cMarca), MsUnLock()) })), XCOB->(DbGoTo(nRec)), fRecalc(),oMarkF:oBrowse:Refresh() }

	@ (oDlg:nHeight/2)-118, 005 SAY oSay1 PROMPT "Cliente: "+AllTrim(SA1->A1_NOME)+" Tel: ("+AllTrim(SA1->A1_DDD)+')'+SA1->A1_TEL  SIZE 360, 15 OF oDlg COLORS 0, 16777215 PIXEL
    @ (oDlg:nHeight/2)-108, 005 SAY oSayx PROMPT cDescri  SIZE 360, 15 OF oDlg COLORS 0, 16777215 PIXEL
    @ (oDlg:nHeight/2)-88, 005 SAY oSay1 PROMPT "Atendimento"  SIZE 60, 15 OF oDlg COLORS 0, 16777215 FONT oFont20 PIXEL
	@ (oDlg:nHeight/2)-80, 005 GET oAtendimento VAR cAtendimento SIZE 290,050  OF oDlg MULTILINE HSCROLL PIXEL
	@ (oDlg:nHeight/2)-88, 310 SAY oSay1 PROMPT "Data Retorno"  SIZE 60, 15 OF oDlg COLORS 0, 16777215  PIXEL
	@ (oDlg:nHeight/2)-80, 310 MSGET  oDtRet VAR dDtRet SIZE 50,012  OF oDlg  PIXEL

    @ (oDlg:nHeight/2)-88, 410 SAY oSayTp PROMPT "Tipo Atendimento"  SIZE 60, 15 OF oDlg COLORS 0, 16777215  PIXEL
	@ (oDlg:nHeight/2)-80, 410 MSGET oTpAten VAR cTpAten  F3 "Z3" SIZE 50,012  OF oDlg  PIXEL

	//@ (oDlg:nHeight/2)-80, 250 BUTTON "Filtrar" SIZE 060, 017 PIXEL OF oDlg ACTION (xfBuscar(xcNumDe, xcNumTe))
    @ (oDlg:nHeight/2)-58, 310 SAY oSay1 PROMPT "Solucionado ?"  SIZE 60, 15 OF oDlg COLORS 0, 16777215  PIXEL
    @ (oDlg:nHeight/2)-50, 310 MSCOMBOBOX oComboSit VAR nComboSit ITEMS {'Selecione','Sim','Não'} SIZE 50, 012 OF oDlg COLORS 0, 16777215 PIXEL

	Activate MsDialog oDlg ON INIT EnchoiceBar(oDlg,{|| Processa( {||GrvCob(cMarca),oDlg:End()})},{|| lOK := .F., oDlg:End()},,@aButtons) Centered
	// ACTIVATE MSDIALOG oDlg ON INIT EnchoiceBar(oDlg,{||lOK:=.T., Alert(                },{||           , oDlg:End()},,@aButtons)
    
Return()

Static Function GrvCob(cMarca)

Local cLink := ""
Local aArea := GetArea()
Local nRecSC5 := SC5->(Recno())

XCOB->(dbGoTop())
While !(XCOB->(EOF()))
	If alltrim(XCOB->OK) != cMarca
		XCOB->(dbSkip())
		Loop
    Else
        //Gravando Cobrança....
        //cIdCob := GetSX8Num("AOB","AOB_IDNOTA")
        //ConfirmSX8()
        RecLock('AOB',.T.)
        Replace AOB_IDNOTA With fGetIdAOB()
        Replace AOB_ENTIDA With 'SA1'
        Replace AOB_TITULO With "COBRANÇA TOTVS"
        Replace AOB_DTNOTA with Date()
        Replace AOB_CONTEU With Upper(cAtendimento)
        Replace AOB_NOMFUN With FwGetUserName(RetCodUsr())
        Replace AOB_DTINCL With Date()
        Replace AOB_MSBLQL With "2"
        Replace AOB_OWNER With RetCodUsr()
        Replace AOB_XPREFI With XCOB->PREFIXO
        Replace AOB_XTITUL With XCOB->NUMERO
        Replace AOB_XPARCE With XCOB->PARCELA
        Replace AOB_XTIPO With  XCOB->TIPO
        Replace AOB_ENTIDA With "SA1"    
        Replace AOB_CHAVE With XCOB->KEYSA1
        Replace AOB_XDTRET With dDtRet
        Replace AOB_COBOK With If(oComboSit:nat == 2,'S','N')
        Replace AOB_XTPCOB With cTpAten
        MsUnlock('AOB')
	endIf
	XCOB->(dbSkip())
EndDo
RestArea(aArea)

Return()

Static Function fRecalc()

Local nRecAt := XCOB->(Recno())
Local nTotal := 0
Local nSelec := 0

XCOB->(dbGoTop())
While !XCOB->(Eof())
    If AllTrim(XCOB->(OK)) == cMarca
        ntotal+= XCOB->VALOR
        nSelec++
    EndIf
    xCOB->(dbSkip())
    
Enddo

XCOB->(dbGoTo(nRecAt))

cDescri := Transform(nSelec,'@E 999' )+' Titulo(s) selecionado(s), Total R$ '+Transform(nTotal,'@R 99,999,999.99')

oSayx:Refresh()
oDlg:Refresh()

Return()

Static function xTitcob(aTitCob)
	
For t := 1 To Len(aTitCob)

	dbSelectArea("XCOB")
	RecLock("XCOB",.T.)
	XCOB->OK      := ''
	XCOB->FILIAL  := aTitCob[t][1]
	XCOB->CLIENTE := aTitCob[t][2]
	XCOB->TITULO  := aTitCob[t][3]
    XCOB->EMISSAO := stod(aTitCob[t][4])
    XCOB->VENCTO  := stod(aTitCob[t][5])
	XCOB->VALOR   := aTitCob[t][6]
	XCOB->DIAS    := aTitCob[t][7]
    XCOB->VEND    := aTitCob[t][8]
    XCOB->RESP    := aTitCob[t][9]
    XCOB->LEG     := 0
    XCOB->ULTATEN := aTitCob[t][10]
    XCOB->PREFIXO := aTitCob[t][11]
    XCOB->NUMERO  := aTitCob[t][12]
    XCOB->PARCELA := aTitCob[t][13]
    XCOB->TIPO    := aTitCob[t][15]
    XCOB->KEYSA1  := aTitCob[t][14]

Next t

XCOB->(dbGoTop())

Return()

Static Function MBLegen()
	local aCores := {}

	Aadd(aCores, {"BR_VERMELHO"	,"Emitido"})
	Aadd(aCores, {"BR_VERDE"   	,"Emitir" })

	BrwLegenda("IMPRESSAO DE BOLETOS","LEGENDAS",aCores)//"Prepara‡„o dos Documentos de Sa¡da"/"Legenda"

Return(.T.)


Static Function fHistAob(cPrefix, cNum, cParc)

Local cquery := ""
Local cAlias := ""
Local cRet:= " "
Local aArea := GetArea()

cQuery := "SELECT top 1 "
cquery += "substring(AOB_DTNOTA,7,2)+'/'+substring(AOB_DTNOTA,5,2)+'/'+SUBSTRING(AOB_DTNOTA,1,4)+' - '+ "
cquery += "ISNULL(CONVERT(VARCHAR(2047), CONVERT(VARBINARY(2047), AOB_CONTEU)),'') AS OBS "
//cquery += "AOB_DTNOTA DTANOTA, AOB_NOMFUN RESPONS,AOB_DTINCL DTINCLUSAO , AOB_XDTRET DTRETORNO,  "
//cquery += "ISNULL((SELECT rtrim(X5_DESCRI) FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND X5_TABELA = 'Z3' AND X5_CHAVE = AOB_XTPCOB AND SX5.D_E_L_E_T_ =' '),' ') TIPO  "
cquery += "FROM AOB010 WHERE AOB_FILIAL = '  ' AND AOB_XPARCE = '"+cParc+"' AND AOB_XTITUL = '"+cNum+"' AND AOB_XPREFI = '"+cPrefix+"' AND D_E_L_E_T_ = ' ' ORDER BY AOB_IDNOTA DESC "
cAlias := MpSysOpenQuery(cQuery)
If !(calias)->(Eof())
    cRet := (cAlias)->(OBS)
EndIf
(cAlias)->(dbclosearea())
RestArea(aArea)

Return(cRet)

Static Function BrwStHist()
Return Iif(aHistAOB[oBrwHist:nAt][6]=="Sim","BR_VERDE","BR_VERMELHO")


Static Function BrwLegHst()
Local oLegend := FWLegend():New()

oLegend:Add("","BR_VERDE" , "VERDE" ) 
 oLegend:Add("","BR_VERMELHO", "VERMELHO" ) 
 oLegend:Activate()
 oLegend:View()
 oLegend:DeActivate()
Return()


Static Function fGetIdAOB()

Local nID := 0
Local cRet := Replicate("0",6)
Local cAlias := ""
Local cQuery := ""
Local aArea := GetArea()

cQuery := "SELECT MAX(AOB_IDNOTA)+1 ID FROM "+RetSqlName('AOB')+" WHERE AOB_FILIAL = '"+FWxFilial('AOB')+"' AND  D_E_L_E_T_ =' '"
cAlias := MpSysOpenQuery(cQuery)
If!(cAlias)->(Eof())
    nRet := (cAlias)->ID
EndIf
cRet := StrZero(nRet,6)
(cAlias)->(dbclosearea())
RestArea(aArea)

Return(cRet)
