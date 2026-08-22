#Include "Protheus.ch"

// Função exclusiva para a Matriz (01)
User Function MbrDre02()

Private cAlias :=''
Private aStruc := {}
Private oExcel
Private cArquivo := GetTempPath()+'DRE_Matriz01_'+Replace(FwGetUserName(RetCodUsr()),' ','')+'_'+DtoS(date())+'_'+Replace(Time(),':','')+'.xml'
Private cPerg     := "TRBONI"
Private oSay

Pergunte(cPerg,.T.)

FwMsgRun(,{|oSay| GrDados() },"Processando Dados - Matriz 01","Aguarde o fim da execução...")

FwMsgRun(,{|| ExpPlan() },"Exportando Planilha","Inserindo dados na planilha DRE...")

Return()


Static function GrDados()

Local cQuery := ""
Local cCHR := CHR(13)+CHR(10)

cQuery += "SELECT * FROM (" + cCHR

// ==========================================
// SAÍDAS - FILIAL 01
// ==========================================
cQuery += "SELECT " + cCHR
cQuery += "'SAIDA' TIPO, " + cCHR
cQuery += "D2_CLIENTE+D2_LOJA +' ' +A1_NOME CLIENTE, " + cCHR
cQuery += "A1_EST UF, " + cCHR
cQuery += "D2_SERIE SERIE, " + cCHR
cQuery += "D2_DOC DOCUMENTO, " + cCHR
cQuery += "CAST(D2_EMISSAO AS date) EMISSAO , " + cCHR
cQuery += "D2_COD REF, " + cCHR
cQuery += "B1_DESC DESCRICAO , " + cCHR
cQuery += "B1_POSIPI NCM, " + cCHR
cQuery += "B1_ZZVLIND CUSTO, " + cCHR
cQuery += "D2_PRCVEN VENDA, " + cCHR
cQuery += "D2_QUANT QTD, " + cCHR
cQuery += "D2_TOTAL TOTAL, " + cCHR
cQuery += "D2_TES TES , " + cCHR
cQuery += "D2_IPI IPI, " + cCHR
cQuery += "D2_CF CFOP, " + cCHR
cQuery += "D2_PICM ALIQ_ICMS, " + cCHR
cQuery += "D2_VALICM VALOR_ICMS, " + cCHR
cQuery += "D2_ICMSRET ST , " + cCHR
cQuery += "D2_COMIS1 COMISSAO, " + cCHR
cQuery += "ROUND((D2_TOTAL*D2_COMIS1*0.01),2) VLR_COMISS, " + cCHR
cQuery += "ROUND((D2_TOTAL*D2_ALQPIS*0.01),2) PIS, " + cCHR
cQuery += "ROUND((D2_TOTAL*D2_ALQCOF*0.01),2) COFINS, " + cCHR
cQuery += "ROUND((D2_TOTAL*D2_ALQCSL*0.01),2) IRCSLL, " + cCHR
cQuery += "ISNULL((SELECT SUM(AOB_XPERCE) FROM AOB010 WHERE AOB_FILIAL = '  ' AND AOB_ENTIDA = 'SA1' AND AOB_CHAVE = A1_FILIAL+A1_COD+A1_LOJA AND D_E_L_E_T_ = ' ' AND UPPER(AOB_XDCVRB) ='VERBA'),0)VERBA " + cCHR
cQuery += "FROM SD2010 SD2, SB1010 SB1, SA1010 SA1 " + cCHR
cQuery += "WHERE D2_FILIAL = '01' " + cCHR
cQuery += "AND SD2.D_E_L_E_T_ = ' ' AND SB1.D_E_L_E_T_ = ' ' AND D2_COD = B1_COD AND B1_FILIAL = D2_FILIAL AND A1_FILIAL = '  ' AND A1_COD = D2_CLIENTE AND A1_LOJA = D2_LOJA " + cCHR
cQuery += "AND D2_TIPO ='N' AND SA1.D_E_L_E_T_= ' ' " + cCHR
cQuery += "AND D2_EMISSAO BETWEEN '"+Dtos(MV_PAR01)+"' AND '"+dtos(MV_PAR02)+"' " + cCHR

cQuery += "UNION ALL " + cCHR

// ==========================================
// DEVOLUÇÕES - FILIAL 01
// ==========================================
cQuery += "SELECT " + cCHR
cQuery += "'DEVOLUCAO' TIPO, " + cCHR
cQuery += "D1_FORNECE+D1_LOJA +' ' +A1_NOME CLIENTE, " + cCHR
cQuery += "A1_EST UF, " + cCHR
cQuery += "D1_SERIE SERIE, " + cCHR
cQuery += "D1_DOC DOCUMENTO, " + cCHR
cQuery += "CAST(D1_EMISSAO AS date) EMISSAO , " + cCHR
cQuery += "D1_COD REF, " + cCHR
cQuery += "B1_DESC DESCRICAO, " + cCHR
cQuery += "B1_POSIPI NCM, " + cCHR
cQuery += "B1_ZZVLIND CUSTO, " + cCHR
cQuery += "D1_VUNIT VENDA, " + cCHR
cQuery += "D1_QUANT QTD, " + cCHR
cQuery += "D1_TOTAL TOTAL, " + cCHR
cQuery += "D1_TES TES , " + cCHR
cQuery += "D1_IPI IPI, " + cCHR
cQuery += "D1_CF CFOP, " + cCHR
cQuery += "D1_PICM ALIQ_ICMS, " + cCHR
cQuery += "D1_VALICM VALOR_ICMS, " + cCHR
cQuery += "D1_ICMSRET ST , " + cCHR
cQuery += "ISNULL(NULLIF((SELECT TOP 1 D2_COMIS1 FROM SD2010 SD2_ORI WHERE SD2_ORI.D2_FILIAL = SD1.D1_FILIAL AND SD2_ORI.D2_DOC = SD1.D1_NFORI AND SD2_ORI.D2_SERIE = SD1.D1_SERIORI AND SD2_ORI.D2_COD = SD1.D1_COD AND SD2_ORI.D2_CLIENTE = SD1.D1_FORNECE AND SD2_ORI.D_E_L_E_T_ = ' '), 0), 5) COMISSAO, " + cCHR
cQuery += "ROUND((D1_TOTAL * ISNULL(NULLIF((SELECT TOP 1 D2_COMIS1 FROM SD2010 SD2_ORI WHERE SD2_ORI.D2_FILIAL = SD1.D1_FILIAL AND SD2_ORI.D2_DOC = SD1.D1_NFORI AND SD2_ORI.D2_SERIE = SD1.D1_SERIORI AND SD2_ORI.D2_COD = SD1.D1_COD AND SD2_ORI.D2_CLIENTE = SD1.D1_FORNECE AND SD2_ORI.D_E_L_E_T_ = ' '), 0), 5) * 0.01), 2) VLR_COMISS, " + cCHR
cQuery += "ROUND((D1_TOTAL*D1_ALQPIS*0.01),2) PIS, " + cCHR
cQuery += "ROUND((D1_TOTAL*D1_ALQCOF*0.01),2) COFINS, " + cCHR
cQuery += "ROUND((D1_TOTAL*D1_ALQCSL*0.01),2) IRCSLL, " + cCHR
cQuery += "ISNULL((SELECT SUM(AOB_XPERCE) FROM AOB010 WHERE AOB_FILIAL = '  ' AND AOB_ENTIDA = 'SA1' AND AOB_CHAVE = A1_FILIAL+A1_COD+A1_LOJA AND D_E_L_E_T_ = ' ' AND UPPER(AOB_XDCVRB) ='VERBA'),0)VERBA " + cCHR
cQuery += "FROM SD1010 SD1, SB1010 SB1, SA1010 SA1 " + cCHR
cQuery += "WHERE D1_FILIAL = '01' " + cCHR
cQuery += "AND SD1.D_E_L_E_T_ = ' ' AND SB1.D_E_L_E_T_ = ' ' AND D1_COD = B1_COD AND B1_FILIAL = '01' AND A1_FILIAL = '  ' AND A1_COD = D1_FORNECE AND A1_LOJA = D1_LOJA " + cCHR
cQuery += "AND D1_TIPO ='D' AND SA1.D_E_L_E_T_= ' ' " + cCHR
cQuery += "AND D1_EMISSAO BETWEEN '"+Dtos(MV_PAR01)+"' AND '"+dtos(MV_PAR02)+"' " + cCHR
cQuery += ") AS RESULT ORDER BY TIPO DESC, EMISSAO" + cCHR

cAlias := MpSysOpenQuery(cquery)

aStruc := (cAlias)->(dbStruct())

Return()


Static Function ExpPlan()

lExcel := ApOleClient('MsExcel')

oFWMsExcel := FWMsExcelEx():New()

cWorkSheet := "DRE Matriz 01"
cTable := "DRE Matriz 01 "+dToc(mv_par01)+' A '+DTOC(MV_PAR02)

oFWMsExcel:AddworkSheet(cWorkSheet) 
oFWMsExcel:AddTable(cWorkSheet,cTable,.T.)

For c:= 1 To Len(aStruc)
    oFWMsExcel:AddColumn(cWorkSheet,cTable,aStruc[c][1],1,If(aStruc[c][2]=="N",2,1) ) 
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

If lExcel
    oFWMsExcel := MsExcel():New()           
    oFWMsExcel:WorkBooks:Open(cArquivo)     
    oFWMsExcel:SetVisible(.T.)              
EndIf
oFWMsExcel:Destroy()   

Return()
