#Include "Protheus.ch"

User Function MbrDre01()

Private cAlias :=''
Private aStruc := {}
Private oExcel
Private cArquivo := GetTempPath()+'DRE_Importados_'+Replace(FwGetUserName(RetCodUsr()),' ','')+'_'+DtoS(date())+'_'+Replace(Time(),':','')+'.xml'
Private cPerg     := "TRBONI"
Private oSay

Pergunte(cPerg,.T.)

/*If Empty(Funname())
    MsgRun("Preparando Ambiente","Relatório B2B" , { || RPCSetEnv( '01', '02', ,,,, {}) } )
EndIf*/

FwMsgRun(,{|oSay| GrDados() },"Processando Dados","Aguarde o fim da execu��o...")

FwMsgRun(,{|| ExpPlan() },"Exportando Planilha","Inserindo dados na planilha DRE...")

Return()

Static function GrDados()

Local cQuery := ""
Local cCHR := CHR(13)+CHR(10)

cQuery += "SELECT * FROM ("
cQuery += "SELECT 'SAIDA' TIPO,D2_CLIENTE+D2_LOJA +' ' +A1_NOME CLIENTE, A1_EST UF,D2_SERIE SERIE, D2_DOC DOCUMENTO, CAST(D2_EMISSAO AS date) EMISSAO ,D2_COD REF, B1_DESC DESCRICAO ,B1_POSIPI NCM, B1_ZZVLIND CUSTO, D2_PRCVEN VENDA,D2_QUANT QTD, D2_TOTAL TOTAL, D2_TES TES ,D2_IPI IPI, D2_CF CFOP,D2_PICM ALIQ_ICMS, D2_VALICM VALOR_ICMS, D2_ICMSRET ST ,5 COMISSAO, D2_TOTAL*0.05 VLR_COMISS,"+cCHR
cQuery += "D2_TOTAL*0.0065 PIS, D2_TOTAL*0.03 COFINS, D2_TOTAL*0.0308 IRCSLL,"+cCHR
cQuery += "ISNULL((SELECT SUM(AOB_XPERCE) FROM AOB010 WHERE AOB_FILIAL = '  ' AND AOB_ENTIDA = 'SA1' AND AOB_CHAVE = A1_FILIAL+A1_COD+A1_LOJA AND D_E_L_E_T_ = ' ' AND UPPER(AOB_XDCVRB) ='VERBA'),0)VERBA"+cCHR
cQuery += "FROM SD2010 SD2, SB1010 SB1, SA1010 SA1"+cCHR
cQuery += "WHERE D2_FILIAL = '02'"+cCHR
cQuery += "AND SD2.D_E_L_E_T_ = ' ' AND SB1.D_E_L_E_T_ = ' ' AND D2_COD = B1_COD AND B1_FILIAL = D2_FILIAL AND A1_FILIAL = '  ' AND A1_COD = D2_CLIENTE AND A1_LOJA = D2_LOJA"+cCHR
cQuery += "AND D2_TIPO ='N' AND SA1.D_E_L_E_T_= ' '"+cCHR
cQuery += "AND D2_EMISSAO BETWEEN '"+Dtos(MV_PAR01)+"' AND '"+dtos(MV_PAR02)+"' "
cQuery += "UNION ALL"+cCHR
cQuery += "SELECT 'DEVOLUCAO' TIPO,D1_FORNECE+D1_LOJA +' ' +A1_NOME CLIENTE, A1_EST UF,D1_SERIE SERIE, D1_DOC DOCUMENTO, CAST(D1_EMISSAO AS date) EMISSAO ,D1_COD REF, B1_DESC DESCRICAO,B1_POSIPI NCM, B1_ZZVLIND CUSTO, D1_VUNIT VENDA,D1_QUANT QTD, D1_TOTAL TOTAL, D1_TES TES ,D1_IPI IPI, D1_CF CFOP,D1_PICM ALIQ_ICMS, D1_VALICM VALOR_ICMS, D1_ICMSRET ST ,5 COMISSAO, D1_TOTAL*0.05 VLR_COMISS,"+cCHR
cQuery += "D1_TOTAL*0.0065 PIS, D1_TOTAL*0.03 COFINS, D1_TOTAL*0.0308 IRCSLL,"+cCHR
cQuery += "ISNULL((SELECT SUM(AOB_XPERCE) FROM AOB010 WHERE AOB_FILIAL = '  ' AND AOB_ENTIDA = 'SA1' AND AOB_CHAVE = A1_FILIAL+A1_COD+A1_LOJA AND D_E_L_E_T_ = ' ' AND UPPER(AOB_XDCVRB) ='VERBA'),0)VERBA"+cCHR
cQuery += "FROM SD1010 SD1, SB1010 SB1, SA1010 SA1"+cCHR
cQuery += "WHERE D1_FILIAL = '02'"+cCHR
cQuery += "AND SD1.D_E_L_E_T_ = ' ' AND SB1.D_E_L_E_T_ = ' ' AND D1_COD = B1_COD AND B1_FILIAL = '02' AND A1_FILIAL = '  ' AND A1_COD = D1_FORNECE AND A1_LOJA = D1_LOJA"+cCHR
cQuery += "AND D1_TIPO ='D' AND SA1.D_E_L_E_T_= ' '"+cCHR
cQuery += "AND D1_EMISSAO BETWEEN '"+Dtos(MV_PAR01)+"' AND '"+dtos(MV_PAR02)+"' "+cCHR
cQuery += ") AS RESULT ORDER BY TIPO DESC, EMISSAO"+cCHR
cAlias := MpSysOpenQuery(cquery)

aStruc := (cAlias)->(dbStruct())

Return()

Static Function ExpPlan()

lExcel := ApOleClient('MsExcel')

//Criando o objeto que irá gerar o conteúdo do Excel
oFWMsExcel := FWMsExcelEx():New()

cWorkSheet := "DRE Importados"
cTable := "DRE Importados "+dToc(mv_par01)+' A '+DTOC(MV_PAR02)

 //Aba 01
oFWMsExcel:AddworkSheet(cWorkSheet) //Não utilizar número junto com sinal de menos. Ex.: 1-
//Criando a Tabela
oFWMsExcel:AddTable(cWorkSheet,cTable,.T.)


For c:= 1 To Len(aStruc)
    oFWMsExcel:AddColumn(cWorkSheet,cTable,aStruc[c][1],1,If(aStruc[c][2]=="N",2,1) ) //1 = Modo Texto
Next c

While !(cAlias)->(Eof())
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
