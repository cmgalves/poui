#INCLUDE "PROTHEUS.CH"

User Function F010CQTA()
    
    Local cQuery := paramixb[1]
    Local nCons := 1
    Local lGrupo := .F.
    
    If !Empty(SA1->A1_GRPVEN)
        nCons  := Aviso("Consulta Histórico", 'Selecione o tipo de consulta que deseja realizar.', { "Apenas Cliente/Loja", "Grupo" }, 1)
        lGrupo := nCons > 1
    else
        MsgInfo('Cliente sem grupo para consulta. A consulta seguirá com padrão "por cliente".')
        lGrupo := .F.
    EndIf
    
    cQuery := Replace(cQuery,"SE1.E1_FILIAL  = '01'","SE1.E1_FILIAL  >= '01'")
    
    cQuery := "SELECT E1_LOJA, E1_FILORIG,E1_PREFIXO,E1_NUM,E1_PARCELA,E1_TIPO, A1_COD+'/'+A1_LOJA+'-'+A1_NOME E1_NFELETR,E1_CLIENTE,E1_EMISSAO,E1_VENCTO,E1_BAIXA,E1_VENCREA,E1_VALOR,E1_VLCRUZ,E1_SDACRES,"
    cQuery += "E1_SDDECRE,E1_VALJUR,E1_SALDO,E1_NATUREZ,E1_PORTADO,E1_NUMBCO,E1_NUMLIQ,E1_HIST,E1_CHQDEV,E1_SITUACA,E1_PORCJUR,E1_MOEDA,E1_VALOR,E1_TXMOEDA,SE1.R_E_C_N_O_ SE1RECNO, "
    cQuery += "FRV.FRV_DESCRI ,SE1.E1_FILIAL "
    cQuery += "FROM SE1010 SE1,FRV010 FRV, SA1010 SA1 WHERE SE1.E1_FILIAL  >= '01' "
    If lGrupo
        cQuery += "AND A1_FILIAL = '  ' AND A1_GRPVEN ='"+SA1->A1_GRPVEN+"' "
    Else
        cQuery += "AND A1_FILIAL = '  ' AND A1_COD+A1_LOJA ='"+SA1->A1_COD+SA1->A1_LOJA+"' "
    EndIf
    cQuery += "AND SE1.E1_CLIENTE= A1_COD "
    cQuery += "AND SE1.E1_LOJA= A1_LOJA AND "
    cQuery += "SE1.E1_EMISSAO>='"+Dtos(MV_PAR01)+"' AND "
    cQuery += "SE1.E1_EMISSAO<='"+Dtos(MV_PAR02)+"' AND "
    cQuery += "SE1.E1_VENCREA>='"+Dtos(MV_PAR03)+"' AND "
    cQuery += "SE1.E1_VENCREA<='"+Dtos(MV_PAR04)+"' "
    cQuery += "AND SE1.E1_PREFIXO>='   ' "
    cQuery += "AND SE1.E1_PREFIXO<='ZZZ' "
    cQuery += "AND SE1.E1_SALDO > 0 "
    cQuery += "AND SE1.D_E_L_E_T_<>'*' "
    cQuery += "AND SA1.D_E_L_E_T_ <> '*' "
    cQuery += "AND FRV.FRV_FILIAL = '  ' "
    cQuery += "AND FRV.FRV_CODIGO = SE1.E1_SITUACA  "
    cQuery += "AND FRV.D_E_L_E_T_<>'*' AND SE1.E1_TIPO NOT IN ('AB-','CF-','CS-','FU-','I2-','IM-','IN-','IR-','IS-','PI-','FC-','FE-')  "
    cQuery += "ORDER BY  E1_CLIENTE,E1_LOJA,E1_PREFIXO,E1_NUM,E1_PARCELA,SE1RECNO "
    
    aHeader[7][1] := "Cliente/Loja"
    aHeader[7][4] := 60

Return cQuery

User Function F010CQTR()

Local cQuery := paramixb[1]
Local nCons  := 1
Local lGrupo := .F.
Local aArea := GetArea()

If !Empty(SA1->A1_GRPVEN)
    nCons  := Aviso("Consulta Histórico", 'Selecione o tipo de consulta que deseja realizar.', { "Apenas Cliente/Loja", "Grupo" }, 1)
EndIf

lGrupo := nCons > 1

cQuery := "SELECT E1_LOJA,E1_FILORIG,E1_PREFIXO,E1_NUM,E1_PARCELA,E1_TIPO, A1_COD+'/'+A1_LOJA+'-'+A1_NOME E1_NFELETR,E1_MOEDA,E1_EMISSAO,E1_VENCTO,E1_VENCREA,E5_DATA,E5_DTDISPO,' ' TESTE,E1_VALOR,E1_VLCRUZ,E5_VLJUROS,E5_VLMULTA,E5_VLCORRE,E5_VLDESCO, " 
cQuery += "E5_VLACRES,E5_VLDECRE,E5_VALOR,E5_VLMOED2,E5_TXMOEDA,E5_MOEDA,E1_NATUREZ,E1_NUMLIQ,E5_BANCO,E5_IDORIG,E5_FILIAL,E5_AGENCIA,E5_CONTA,E5_HISTOR,E5_MOTBX,E5_CNABOC,E5_TIPODOC,E1_VALJUR,E1_TXMOEDA,E1_ORIGEM,SE5.R_E_C_N_O_ SE5RECNO, "
cQuery += "SE5.E5_DOCUMEN E5_DOCUMEN,SE1.E1_CLIENTE,SE1.E1_LOJA,FK7.FK7_IDDOC  "
cQuery += "FROM SE1010 SE1 INNER JOIN SE5010 SE5 ON (SE5.E5_FILIAL >= '01' OR SE5.E5_FILORIG >= '01' ) AND SE5.E5_FILORIG = SE1.E1_FILIAL AND SE5.E5_NATUREZ=SE1.E1_NATUREZ  "
cQuery += "AND SE5.E5_PREFIXO=SE1.E1_PREFIXO AND SE5.E5_NUMERO=SE1.E1_NUM "
cQuery += "AND SE5.E5_PARCELA=SE1.E1_PARCELA AND SE5.E5_TIPO=SE1.E1_TIPO AND SE5.E5_CLIFOR=SE1.E1_CLIENTE AND SE5.E5_LOJA=SE1.E1_LOJA AND SE5.E5_DATA >= SE1.E1_EMISSAO  "
cQuery += "AND (SE5.E5_RECPAG ='R' OR (SE5.E5_RECPAG='P' AND SE5.E5_TIPO IN ('NCC' , 'RA ') ) )AND SE5.E5_TIPODOC <> 'RA ' AND SE5.E5_TIPODOC IN ('VL' , 'BA' , 'V2' , 'CP' , 'LJ' , 'R$') AND SE5.E5_SITUACA <>'C' AND SE5.D_E_L_E_T_ = ' ' "
cQuery += "AND NOT EXISTS  "
cQuery += "(	SELECT A.E5_NUMERO FROM SE5010 A WHERE  A.E5_FILIAL = SE5.E5_FILIAL AND A.E5_NATUREZ=SE5.E5_NATUREZ AND A.E5_PREFIXO=SE5.E5_PREFIXO AND A.E5_NUMERO=SE5.E5_NUMERO AND A.E5_PARCELA=SE5.E5_PARCELA AND A.E5_TIPO=SE5.E5_TIPO "
cQuery += "AND A.E5_CLIFOR=SE5.E5_CLIFOR AND A.E5_LOJA=SE5.E5_LOJA AND A.E5_SEQ=SE5.E5_SEQ AND A.E5_TIPODOC='ES' AND A.E5_RECPAG<>'R' AND A.D_E_L_E_T_= ' ' "
cQuery += ")  "
cQuery += "LEFT JOIN FK7010 FK7 ON FK7_FILIAL = E1_FILIAL AND FK7_ALIAS = 'SE1'  "
cQuery += "AND FK7_CHAVE = E1_FILORIG + '|' + E1_PREFIXO + '|' + E1_NUM + '|' + E1_PARCELA + '|' + E1_TIPO + '|' + E1_CLIENTE + '|' + E1_LOJA + SPACE(67) AND FK7.D_E_L_E_T_ = ' ' "
//Wheber - 15/10/2024 - Inner Join na SA1 para filtrar pro grupo.
If !lGrupo
    cQuery += "INNER JOIN SA1010 SA1 ON A1_FILIAL = '  ' AND A1_COD+A1_LOJA ='"+SA1->A1_COD+SA1->A1_LOJA+"' AND SA1.D_E_L_E_T_ = ' ' "
Else
    cQuery += "INNER JOIN SA1010 SA1 ON A1_FILIAL = '  ' AND A1_GRPVEN ='"+SA1->A1_GRPVEN+"' AND SA1.D_E_L_E_T_ = ' ' "
EndIf
cQuery += "WHERE  SE1.E1_FILIAL >= '01' AND SE1.E1_CLIENTE= A1_COD AND SE1.E1_LOJA= A1_LOJA AND "
cQuery +=       "SE1.E1_EMISSAO>='"+Dtos(MV_PAR01)+"' AND "
cQuery +=       "SE1.E1_EMISSAO<='"+Dtos(MV_PAR02)+"' AND "
cQuery +=       "SE1.E1_VENCREA>='"+Dtos(MV_PAR03)+"' AND "
cQuery +=       "SE1.E1_VENCREA<='"+Dtos(MV_PAR04)+"' AND "
If ( MV_PAR05 == 2 )
	cQuery +=   "SE1.E1_TIPO<>'PR ' AND "
EndIf					
If ( MV_PAR15 == 2 )
	cQuery +=   "SE1.E1_TIPO<>'RA ' AND "
EndIf					
cQuery +=       "SE1.E1_PREFIXO>='"+MV_PAR06+"' AND "
cQuery +=       "SE1.E1_PREFIXO<='"+MV_PAR07+"' AND "
cQuery +=		"SE1.D_E_L_E_T_<>'*' AND "
cQuery += " SE1.E1_TIPO NOT IN " + FormatIn(MVABATIM,"|")
cQuery += " ORDER BY SE1.E1_CLIENTE,SE1.E1_LOJA,SE1.E1_PREFIXO,SE1.E1_NUM,SE1.E1_PARCELA "

aHeader[6][1] := "Cliente/Loja"
aHeader[6][4] := 60

RestArea(aArea)

Return(cQuery)

User Function FC010LIST()
//Local aList := ParamIxb[1]
Local aList := ParamIxb

If !Empty(SA1->A1_GRPVEN)
    cAliasGrp := MpSysOpenQuery("SELECT COUNT(*) LOJAS FROM SA1010 WHERE A1_GRPVEN = '"+SA1->A1_GRPVEN+"' AND D_E_L_E_T_ =' '") 
    
    aBkpList := AClone(aList)
    alist := {}
    dbSelectArea('ACY')
    dbSetOrder(1)
    If dbSeek(xFilial('ACY')+SA1->A1_GRPVEN)
        cGrupo := ACY->ACY_DESCRI
    EndIf
    aAdd( aList , {'Grupo' , SA1->A1_GRPVEN,AllTrim(Transform((cAliasGrp)->LOJAS,"@E 999"))+" Lojas " ," ", cGrupo, " "})
    For l := 1 To Len(aBkpList)
        aAdd(aList,aBkpList[l])
    Next l

    (cAliasGrp)->(DBCloseArea())
EndIf

Return(aList)

User Function F010CQFT()

Local cQuery := ParamIxb[1]
Local nCons := 1
Local lGrupo := .F.

If !Empty(SA1->A1_GRPVEN)
    nCons  := Aviso("Consulta Histórico", 'Selecione o tipo de consulta que deseja realizar.', { "Apenas Cliente/Loja", "Grupo" }, 2)
    lGrupo := nCons > 1
EndIf

If lGrupo
    
    cQuery := "SELECT SF2.F2_FILIAL,SF2.F2_DOC F2_DOC,  SF2.F2_LOJA F2_LOJA,  SF2.F2_SERIE F2_SERIE,  SF2.F2_EMISSAO F2_EMISSAO,  SF2.F2_DUPL F2_DUPL,  SF2.F2_VALFAT F2_VALFAT,   SF2.F2_FRETE F2_FRETE,   SF2.F2_HORA F2_HORA,   SF2.F2_TRANSP F2_TRANSP, "
    cQuery += "A1_COD+'/'+A1_LOJA+'-'+A1_NOME F2_NFELETR,  SF2.R_E_C_N_O_ SF2RECNO  "
    cQuery += "FROM SF2010 SF2 , SA1010 SA1 "
    cQuery += "WHERE SF2.F2_FILIAL  >= '01' "
    cQuery += "AND  A1_FILIAL ='  ' AND A1_GRPVEN= '"+SA1->A1_GRPVEN+"' "
    cQuery += "AND SF2.F2_CLIENTE = A1_COD AND  SF2.F2_LOJA = A1_LOJA "
    cQuery += "AND SF2.F2_TIPO NOT IN('D','B')  "
	cQuery += "AND SF2.F2_EMISSAO>='"+DTOS(MV_PAR01)+"' "
	cQuery += "AND SF2.F2_EMISSAO<='"+DTOS(MV_PAR02)+"' "
    cQuery += "AND SF2.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_ =' ' ORDER BY F2_EMISSAO DESC"
    
    aHeader[4][1] := "Cliente/Loja"
    aHeader[4][4] := 60
Else

cQuery := Replace(cQuery,"SF2.F2_FILIAL  = '01'","SF2.F2_FILIAL  >= '01' ")

EndIf

If MsgYesNo('Exporta Planilha Excel ?')
    MbCliXls('SF2','Pedidos_Faturados')
EndIf

//TButton():New(19, axPosObj1[1,3]-60,'Excel MB',oScrPanel,{||Fc010Excel(cAlias,aHeader,aParam,nBrowse)},26,10,,,,.T.) 			

Return(cQuery)

/*
User Function FC010LIST()
Local aCols := paramixb
Local nTOTVS1 := 0
Local nTOTVS2 := 0
Aadd(aCols,{"TOTVS",TRansform(Round(Noround(xMoeda(nTOTVS1, nTOTVS2 ,1, dDataBase,MsDecimais(1)+1 ),2),MsDecimais(1)),PesqPict("SA1","A1_MSALDO",14,1)),;            
TRansform(nTOTVS1,PesqPict("SA1","A1_MSALDO",14,nTOTVS2))," ","TOTVS",""})             
Return aCols 
*/


User Function F010CQPE()

Local cQuery := ParamIxb[1]
Local nCons := 1
Local lGrupo := .F.

If !Empty(SA1->A1_GRPVEN)
    nCons  := Aviso("Consulta Histórico", 'Selecione o tipo de consulta que deseja realizar.', { "Apenas Cliente/Loja", "Grupo" }, 2)
    lGrupo := nCons > 1
EndIf

cQuery := "SELECT CASE WHEN SC5.C5_FILIAL='01' THEN 'MB' ELSE 'MB IMPORTADOS' END C5_FILIAL,SC5.C5_NUM PEDIDO,SC5.C5_LOJACLI C5_LOJACLI,SC5.C5_EMISSAO EMISSAO,SC5.C5_MOEDA MOEDA,SC5.C5_FRETE FRETE,SC5.R_E_C_N_O_ SC5RECNO, "
cQuery += "A1_COD+A1_LOJA+' '+A1_NOME CLIENTE, C5_XVALIPI IPI, C5_XVALST ST, "
cQuery += "(C6_QTDVEN-C6_QTDEMP-C6_QTDENT) QTDVEN,C6_PRCVEN PRCVEN,1 TIPO,C5_EMISSAO DATALIB,C6_BLQ BLCRED "
cQuery += "FROM SC5010 SC5,SC6010 SC6,SF4010 SF4, SA1010 SA1 "
cQuery += "WHERE SC5.C5_FILIAL  >= '01'  "
cQuery += "AND C5_CLIENT = A1_COD AND C5_LOJACLI = A1_LOJA "
cQuery += "AND A1_FILIAL = '  ' "
If lGrupo 
    cQuery += "AND A1_GRPVEN = '"+SA1->A1_GRPVEN+"' "
Else
    cQuery += "AND A1_COD = '"+SA1->A1_COD+"' AND A1_LOJA ='"+SA1->A1_LOJA+"' "
EndIf
cQuery += "AND SC5.C5_TIPO NOT IN('D','B') AND SC5.C5_EMISSAO >='"+DTOS(MV_PAR01)+"'  "
cQuery += "AND SC5.C5_EMISSAO <='"+DTOS(MV_PAR02)+"' AND SC5.D_E_L_E_T_ = ' ' "
cQuery += "AND SC6.C6_FILIAL = SC5.C5_FILIAL AND SC6.C6_NUM=SC5.C5_NUM "
cQuery += "AND SC6.C6_BLQ NOT IN('R ') AND (SC6.C6_QTDVEN-SC6.C6_QTDEMP-SC6.C6_QTDENT) > 0  "
cQuery += "AND SC6.D_E_L_E_T_ = ' ' AND SF4.F4_FILIAL=SC6.C6_FILIAL " 
cQuery += "AND SF4.F4_CODIGO=SC6.C6_TES AND SF4.D_E_L_E_T_ = ' ' "
cQuery += "UNION ALL "
cQuery += "SELECT CASE WHEN SC5.C5_FILIAL='01' THEN 'MB' ELSE 'MB IMPORTADOS' END C5_FILIAL,C5_NUM PEDIDO,SC5.C5_LOJACLI C5_LOJACLI,C5_EMISSAO EMISSAO,C5_MOEDA MOEDA,C5_FRETE FRETE,SC5.R_E_C_N_O_ SC5RECNO,"
cQuery += "A1_COD+A1_LOJA+' '+A1_NOME CLIENTE, C5_XVALIPI IPI, C5_XVALST ST, "
cQuery += "C9_QTDLIB QTDVEN,C9_PRCVEN PRCVEN, 2 TIPO,C9_DATALIB DATALIB, C9_BLCRED BLCRED " 
cQuery += "FROM SC5010 SC5,SC6010 SC6,SF4010 SF4,SC9010 SC9, SA1010 SA1 "
cQuery += "WHERE SC5.C5_FILIAL  >= '01'  "
cQuery += "AND A1_FILIAL = '  ' "
If lGrupo 
    cQuery += "AND A1_GRPVEN = '"+SA1->A1_GRPVEN+"' "
Else
    cQuery += "AND A1_COD = '"+SA1->A1_COD+"' AND A1_LOJA ='"+SA1->A1_LOJA+"' "
EndIf
cQuery += "AND SC5.C5_CLIENTE= A1_COD AND SC5.C5_LOJACLI= A1_LOJA "
cQuery += "AND SC5.C5_TIPO NOT IN('D','B')  "
cQuery += "AND SC5.C5_EMISSAO >='"+DTOS(MV_PAR01)+"' AND SC5.C5_EMISSAO <='"+DTOS(MV_PAR02)+"' AND SC5.D_E_L_E_T_ =  ' ' AND SC6.C6_FILIAL = SC5.C5_FILIAL  "
cQuery += "AND SC6.C6_NUM=SC5.C5_NUM AND SC6.D_E_L_E_T_ = ' ' AND SC6.C6_BLQ NOT IN('R ') AND SF4.F4_FILIAL  = C5_FILIAL "
cQuery += "AND SF4.F4_CODIGO=SC6.C6_TES AND SF4.F4_FILIAL=SC6.C6_FILIAL AND SF4.D_E_L_E_T_ = ' ' AND SC9.C9_FILIAL = SC5.C5_FILIAL  "
cQuery += "AND SC9.C9_PEDIDO=SC5.C5_NUM AND SC9.C9_ITEM=SC6.C6_ITEM AND SC9.C9_PRODUTO=SC6.C6_PRODUTO AND  "
cQuery += "SC9.C9_NFISCAL='         ' AND SC9.D_E_L_E_T_ = ' ' "

//cQuery := Replace(cQuery,"SF2.F2_FILIAL  = '01'","SF2.F2_FILIAL  >= '01' ")

Return(cQuery)

User Function Fc010Pedi()

//Local aHead := ParamIxb[1]
//Local aStru := ParamIxb[2]

Local aHead := {}
Local aStru := {}

dbSelectArea('SX3')
dbSeek('A1_NOME')
aadd(aHead , { "Cliente","CLIENTE",SX3->X3_PICTURE,SX3->X3_TAMANHO,SX3->X3_DECIMAL,SX3->X3_VALID,SX3->X3_USADO,SX3->X3_TIPO,SX3->X3_ARQUIVO,SX3->X3_CONTEXT } )
aadd(aStru , { "CLIENTE","C",50,0 } )

aadd(aHead , { "IPI","IPI",SX3->X3_PICTURE,SX3->X3_TAMANHO,SX3->X3_DECIMAL,SX3->X3_VALID,SX3->X3_USADO,SX3->X3_TIPO,SX3->X3_ARQUIVO,SX3->X3_CONTEXT } )
aadd(aStru , { "IPI","N",12,2 } )

aadd(aHead , { "S.T","ST",SX3->X3_PICTURE,SX3->X3_TAMANHO,SX3->X3_DECIMAL,SX3->X3_VALID,SX3->X3_USADO,SX3->X3_TIPO,SX3->X3_ARQUIVO,SX3->X3_CONTEXT } )
aadd(aStru , { "ST","N",12,2 } )

Return({aHead,aStru})

Static Function MbCliXls(cQuery, cNomeArq)

Private cAlias :=''
Private aStruc := {}
Private oExcel
Private cArquivo := ''
Private oSay

cArquivo :=  GetTempPath()+cNomeArq+'_'+Replace(FwGetUserName(RetCodUsr()),' ','')+'_'+DtoS(date())+'_'+Replace(Time(),':','')+'.xml'

FwMsgRun(,{|oSay| GrDados(cQuery) },"Processando Dados","Aguarde o fim da execução...")

Processa({||ExpPlan()},"Gravando Planilha","Inserindo Dados, aguarde...")

Return()

Static function GrDados(cQuery)

lGrupo := .F.

If !Empty(SA1->A1_GRPVEN)
    nCons  := Aviso("Consulta Histórico", 'Selecione o tipo de consulta que deseja realizar.', { "Apenas Cliente/Loja", "Grupo" }, 2)
    lGrupo := nCons > 1
EndIf

If cQuery == 'SF2'
    cQuery := "SELECT CASE WHEN SF2.F2_FILIAL='01' THEN 'MB' ELSE 'MB IMPORTADOS' END FILIAL, "
    cQuery += "SF2.F2_DOC DOCUMENTO,    SF2.F2_SERIE SERIE,  "
    cQuery += "SF2.F2_EMISSAO EMISSAO,  SF2.F2_HORA HORA,  "
    cQuery += "SF2.F2_DUPL DUPLICATA,  SF2.F2_VALFAT VALOR,  "  
    cQuery += "ISNULL(SF2.F2_TRANSP+' '+(SELECT A4_NOME FROM SA4010 WHERE A4_COD = F2_TRANSP AND A4_FILIAL = '  ' AND D_E_L_E_T_ = ' '),' ') TRANSPORTADORA, "
    cQuery += "A1_COD+'/'+A1_LOJA+'-'+A1_NOME CLIENTE "
    cQuery += "FROM SF2010 SF2 , SA1010 SA1 "
    cQuery += "WHERE SF2.F2_FILIAL  >= '01' "
    //cQuery += "AND  A1_FILIAL ='  ' AND A1_GRPVEN= '"+SA1->A1_GRPVEN+"' "
    If lGrupo
        cQuery += "AND A1_FILIAL = '  ' AND A1_GRPVEN ='"+SA1->A1_GRPVEN+"' "
    Else
        cQuery += "AND A1_FILIAL = '  ' AND A1_COD+A1_LOJA ='"+SA1->A1_COD+SA1->A1_LOJA+"' "
    EndIf
    cQuery += "AND SF2.F2_CLIENTE = A1_COD AND  SF2.F2_LOJA = A1_LOJA "
    cQuery += "AND SF2.F2_TIPO NOT IN('D','B')  "
	cQuery += "AND SF2.F2_EMISSAO>='"+DTOS(MV_PAR01)+"' "
	cQuery += "AND SF2.F2_EMISSAO<='"+DTOS(MV_PAR02)+"' "
    cQuery += "AND SF2.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_ =' ' ORDER BY F2_EMISSAO DESC"
EndIf
cAlias := MpSysOpenQuery(cquery)

aStruc := (cAlias)->(dbStruct())

Return()

Static Function ExpPlan()

lExcel := ApOleClient('MsExcel')

ProcRegua(1)

//Criando o objeto que irá gerar o conteúdo do Excel
oFWMsExcel := FWMsExcelEx():New()

cWorkSheet := "Pedidos Faturados"
cTable := "Dados"

 //Aba 01
oFWMsExcel:AddworkSheet(cWorkSheet) //Não utilizar número junto com sinal de menos. Ex.: 1-
//Criando a Tabela
oFWMsExcel:AddTable(cWorkSheet,cTable,.F.)


For c:= 1 To Len(aStruc)
    oFWMsExcel:AddColumn(cWorkSheet,cTable,aStruc[c][1],1,If(aStruc[c][2]=="N",2,1) ) //1 = Modo Texto
Next c
DbSelectArea(cAlias)
While !(cAlias)->(Eof())
    
    IncProc('Inserindo Item '+(cAlias)->(FieldGet(3)))
    
    aRow := {}
    For l := 1 to Len(aStruc)  
        aAdd(arow,(cAlias)->(FieldGet(l)))
    Next l
    oFWMsExcel:AddRow(cWorkSheet, cTable, aRow)
    (cAlias)->(dbSkip())
EndDo
(cAlias)->(dbCloseArea())

oFWMsExcel:Activate()
oFWMsExcel:GetXMLFile(cArquivo)

//Abrindo o excel e abrindo o arquivo xml
If lExcel
    oFWMsExcel := MsExcel():New()           //Abre uma nova conexão com Excel
    oFWMsExcel:WorkBooks:Open(cArquivo)     //Abre uma planilha
    oFWMsExcel:SetVisible(.T.)              //Visualiza a planilha
EndIf
oFWMsExcel:Destroy()   

Return()
