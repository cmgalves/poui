#include 'Totvs.ch'
#Include "Protheus.ch"

user function MbMapaXls()

Private cPerg := 'MBMAPAXLS '
Private _cAlias := GetNextAlias()

If Pergunte(cPerg,.T.)
	oReport := ReportDef()
	oReport:PrintDialog()
EndIF

Return()

Static Function ReportDef()
Local oReport
Local oSection1
Local aOrdem := {}	          
Local cPerg := ''    


oReport := TReport():New("MAPAGERAL_"+Replace(Time(),':',''),'Mapa Geral', cPerg, {|oReport| ReportPrint(oReport)},'Mapa Geral ' )
//oReport:SetLandScape(.T.)
//oReport:SetTotalInLine(.T.)		//Imprime o total em linha

oSection1 := TRSection():New(oReport,'Mapa Geral' ,,aOrdem)

TRCell():New(oSection1, "PEDIDO"  , , 'Pedido'        ,                   , 6  , .F.,)
TRCell():New(oSection1, "TIPO"    , , 'Tipo'          ,                   , 10 , .F.,)
TRCell():New(oSection1, "GUARANI" , , 'Numero Guarani',                   , 50 , .F.,)
TRCell():New(oSection1, "ANOMES"  , , 'AnoMes'        ,                   , 10 , .F.,)
TRCell():New(oSection1, "RC"      , , 'RC'            ,                   , 10 , .F.,)
TRCell():New(oSection1, "STATUSRC", , 'Status RC'     ,                   , 20 , .F.,)
TRCell():New(oSection1, "DTINICI" , , 'Data Inicio'   ,                   , 5  , .F.,)
TRCell():New(oSection1, "SUPERVIS", , 'Supervisor'    ,                   , 15 , .F.,)
TRCell():New(oSection1, "CLIENTE" , , 'Cliente'       ,                   , 15 , .F.,)
TRCell():New(oSection1, "GRUPO"   , , 'Grupo'         ,                   , 20 , .F.,)
TRCell():New(oSection1, "UF"      , , 'UF'            ,                   , 10 , .F.,)
TRCell():New(oSection1, "MUNIC"   , , 'Municipio'     ,                   , 10 , .F.,)
TRCell():New(oSection1, "CEP"     , , 'CEP'           ,                   , 10 , .F.,)
TRCell():New(oSection1, "CONDPG"  , , 'Cond. Pgto'    ,                   , 50 , .F.,)
TRCell():New(oSection1, "FRETE"   , , 'Frete'         ,                   , 20 , .F.,)
TRCell():New(oSection1, "STATUS"  , , 'Status'        ,                   , 15 , .F.,)
TRCell():New(oSection1, "PRODUTO" , , 'Produto'       ,                   , 5  , .F.,)
TRCell():New(oSection1, "TABELA"  , , 'Tabela'        ,                   , 10 , .F.,)
TRCell():New(oSection1, "QUANT"   , , 'Quant.'        ,  '@E 999,999'     , 10 , .F.,)
TRCell():New(oSection1, "PRCUNI"  , , 'Prc.Unitário'  ,  '@E 999.99'      , 10 , .F.,)
TRCell():New(oSection1, "TOTAL"   , , 'Total'         ,  '@E 999.99'      , 10 , .F.,)
TRCell():New(oSection1, "PRCLIQ"  , , 'Prc. Liq.'     ,  '@E 999.99'      , 10 , .F.,)
TRCell():New(oSection1, "PRCTAB"  , , 'Prc.Tabela'    ,  '@E 999.99'      , 10 , .F.,)
TRCell():New(oSection1, "PCOMIS"  , , '% Comiss.'     ,  '@E 999.99'      , 10 , .F.,)
TRCell():New(oSection1, "BCOMIS"  , , 'Base Comissao' , '@E 99,999,999.99', 15 , .F.,)
TRCell():New(oSection1, "PFRETE"  , , '% Frete'       ,  '@E 99.99'       , 10 , .F.,)
//TRCell():New(oSection1, "VFRETE"  , , 'Val.Frete'     ,  '@E 99,999.99'   , 15, .F.,)
TRCell():New(oSection1, "NOTAFIS" , , 'Nota Fiscal'   ,                   , 30 , .F.,)


return(oReport)

Static Function ReportPrint(oReport)

Local oSection1	:= oReport:Section(1) 
Local nOrdem 	:= oSection1:GetOrder()
Local oBreak
Local aDados    := {}
Private _cAlias := GetNextAlias()
fDados()

oSection1:Cell("PEDIDO" ):SetBlock( { || (_cAlias)->PEDIDO })
oSection1:Cell("TIPO" ):SetBlock( { || (_cAlias)->TIPO })
oSection1:Cell("GUARANI" ):SetBlock( { || (_cAlias)->GUARANI })
oSection1:Cell("ANOMES" ):SetBlock( { || (_cAlias)->ANOMES })
oSection1:Cell("RC" ):SetBlock( { || (_cAlias)->RC })
oSection1:Cell("STATUSRC" ):SetBlock( { || (_cAlias)->STATUSRC })
oSection1:Cell("DTINICI"):SetBlock( { || (_cAlias)->DTINICI })
oSection1:Cell("SUPERVIS" ):SetBlock( { || (_cAlias)->SUPERVIS })
oSection1:Cell("CLIENTE" ):SetBlock( { || (_cAlias)->CLIENTE })
oSection1:Cell("GRUPO" ):SetBlock( { || (_cAlias)->GRUPO })
oSection1:Cell("UF" ):SetBlock( { || (_cAlias)->UF })
oSection1:Cell("MUNIC" ):SetBlock( { || (_cAlias)->MUNIC })
oSection1:Cell("CEP" ):SetBlock( { || (_cAlias)->CEP })
oSection1:Cell("CONDPG" ):SetBlock( { || (_cAlias)->CONDPG })
oSection1:Cell("FRETE" ):SetBlock( { || (_cAlias)->FRETE })
oSection1:Cell("STATUS" ):SetBlock( { || (_cAlias)->STATUS })
oSection1:Cell("PRODUTO" ):SetBlock( { || (_cAlias)->PRODUTO })
oSection1:Cell("TABELA" ):SetBlock( { || (_cAlias)->TABELA })
oSection1:Cell("QUANT" ):SetBlock( { || (_cAlias)->QUANT })
oSection1:Cell("PRCUNI" ):SetBlock( { || (_cAlias)->PRCUNI })
oSection1:Cell("TOTAL" ):SetBlock( { || (_cAlias)->TOTAL })
oSection1:Cell("PRCLIQ" ):SetBlock( { || (_cAlias)->PRCLIQ })
oSection1:Cell("PRCTAB" ):SetBlock( { || (_cAlias)->PRCTAB })
oSection1:Cell("PCOMIS" ):SetBlock( { || (_cAlias)->PCOMIS })
oSection1:Cell("BCOMIS" ):SetBlock( { || (_cAlias)->BCOMIS })
oSection1:Cell("PFRETE" ):SetBlock( { || (_cAlias)->PFRETE })
//oSection1:Cell("VFRETE" ):SetBlock( { || (_cAlias)->VFRETE })
oSection1:Cell("NOTAFIS" ):SetBlock( { || (_cAlias)->NOTAFIS })


oSection1:SetHeaderPage(.F.)
oSection1:Init()

If (_cAlias)->(Eof())
	MsgAlert('Não Existe informação a ser impressa')
	Return()
Else
	While !(_cAlias)->(Eof())
  	oSection1:PrintLine()	
	(_cAlias)->(dbSkip())
	EndDo
EndIf
oSection1:Finish()
(_cAlias)->(dbCloseArea())

Return()

Static Function fDados()

Local cQuery := ''
Local aArea := GetArea()

cQuery := "SELECT 
cQuery += "Case 
cQuery += "	When C5_TIPO ='N' Then 'Normal'
cQuery += "	When C5_TIPO ='C' Then 'Complemento de Preco'
cQuery += "	When C5_TIPO = 'I' Then 'Complemento IPI'
cQuery += "	When C5_TIPO = 'D' Then 'Dev. Compras'
cQuery += "	When C5_TIPO = 'B' Then 'Utiliza Fornecedor' 
cQuery += "End Tipo, "
cQuery += "C5_NUM  PEDIDO, C5_XPEDEMP GUARANI, SUBSTRING(C5_EMISSAO,1,6) ANOMES,C5_EMISSAO EMISSAO, TRIM(A3_COD)+'-'+TRIM(A3_NOME) RC, "
cQuery += "CASE WHEN A3_MSBLQL = '1' THEN 'BLOQUEADO' ELSE 'ATIVO' END STATUSRC, "
cQuery += "cast(SUBSTRING(A3_XDTINIC,7,2) + '/' + SUBSTRING(A3_XDTINIC,5,2) + '/' + SUBSTRING(A3_XDTINIC,3,2) as varchar(10)) AS DTINICI, "

cQuery += "(SELECT TRIM(A3_COD)+'-'+TRIM(A3_NOME) FROM SA3010 X WHERE X.A3_FILIAL = '  ' AND X.A3_COD = SA3.A3_SUPER AND X.D_E_L_E_T_ ='  ') SUPERVIS, "
cQuery += "A1_COD+'/'+A1_LOJA+'-'+A1_NOME CLIENTE, A1_GRPVEN+'-'+ISNULL((SELECT ACY_DESCRI FROM ACY010 ACY WHERE ACY_FILIAL = '  ' AND ACY_GRPVEN = A1_GRPVEN AND ACY.D_E_L_E_T_ = ' ' ),'') GRUPO,A1_EST UF, A1_MUN MUNIC, A1_CEP CEP, "
cQuery += "C5_CONDPAG+'-'+E4_DESCRI CONDPG, "

cQuery += "CASE "
cQuery += "WHEN C5_FRETEMB = '1' THEN 'CIF-RED' "
cQuery += "WHEN C5_FRETEMB = '2' THEN 'CIF-CLIENTE' "
cQuery += "WHEN C5_FRETEMB = '3' THEN 'FOB-RED' "
cQuery += "WHEN C5_FRETEMB = '4' THEN 'FOB-RETIRA' "
cQuery += "END FRETE, "
cQuery += "C5_ZSTATUS+'-'+(SELECT X5_DESCRI FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND  X5_TABELA = 'Z0' AND X5_CHAVE = C5_ZSTATUS AND SX5.D_E_L_E_T_  =' ') STATUS, "
/*--ISNULL(( SELECT TOP 1 RTRIM(ZB8_RESPON)+' - '+SUBSTRING(ZB8_DATA,7,2)+'/'+SUBSTRING(ZB8_DATA,5,2)+'/'+SUBSTRING(ZB8_DATA,3,2)+'-'+ZB8_HORA+' - '+TRIM(ZB8_MSG) FROM ZB8010 
--WHERE ZB8_FILIAL = '01' AND ZB8_NUM = C5_NUM AND D_E_L_E_T_ = ' ' ORDER BY R_E_C_N_O_ DESC),'')LOG, 
--ISNULL((SELECT TOP 1 ZB8_SUBSIT+'-'+(SELECT X5_DESCRI FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND X5_TABELA = 'Z2' AND D_E_L_E_T_ = ' ' AND X5_CHAVE = ZB8_SUBSIT) FROM ZB8010 WHERE ZB8_FILIAL = C5_FILIAL AND C5_NUM = ZB8_NUM AND ZB8010.D_E_L_E_T_ = ' ' ORDER BY R_E_C_N_O_ DESC),'') SUBSIT, 
*/
cQuery += "TRIM(C6_PRODUTO)+'-'+C6_DESCRI PRODUTO ,C6_ZTABELA+'-'+(SELECT DA0_DESCRI FROM DA0010 WHERE DA0_CODTAB = C6_ZTABELA AND DA0010.D_E_L_E_T_ =' ') TABELA, C6_QTDVEN QUANT, C6_PRCVEN PRCUNI, C6_VALOR+(C6_VALOR*(B1_IPI/100)) TOTAL , C6_ZPRCUNI PRCLIQ ,C6_ZPRTAB PRCTAB,C6_ZPCOMIS PCOMIS, C6_ZBASCOM BCOMIS, C6_ZPERFRT PFRETE,  C6_NOTA NOTAFIS "

cQuery += "FROM SC5010 SC5, SC6010 SC6, SA1010 SA1, SA3010 SA3, SE4010 SE4, SB1010 SB1 "
cQuery += "WHERE C5_FILIAL = '01' AND B1_FILIAL = '01' AND B1_COD = C6_PRODUTO AND SB1.D_E_L_E_T_ = ' ' "
cQuery += "AND C6_FILIAL = C5_FILIAL "
cQuery += "AND C6_NUM = C5_NUM "
cQuery += "AND E4_FILIAL = '"+xFilial('SE4')+"' AND C5_CONDPAG = E4_CODIGO "
cQuery += "AND C5_CLIENT = A1_COD AND C5_LOJACLI  = A1_LOJA "
cQuery += "AND C5_VEND1 = A3_COD "
cQuery += "AND A3_FILIAL = '  ' AND A1_FILIAL = '  ' "
cQuery += "AND SC5.D_E_L_E_T_ = ' ' AND SC6.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_ = ' ' AND SA3.D_E_L_E_T_ = ' ' AND SE4.D_E_L_E_T_ = ' ' "
cQuery += "AND C5_EMISSAO between '"+Dtos(MV_PAR01)+"' AND '"+dtos(MV_PAR02)+"' "
//cQuery += "AND C5_TIPO IN('B','N')
cQuery += "ORDER BY C5_NUM"

/*
cQuery := "SELECT "
cQuery += "C5_NUM PEDIDO, C5_CLIENTE+'/'+C5_LOJACLI+'-'+C5_ZZNOMFC CLIENTE, "
cQuery += "C5_XEST UF , "
cQuery += "C5_XCIDADE CIDADE, "
cQuery += "C5_CONDPAG+'-'+E4_DESCRI CONDPG, "
cQuery += "C5_TABELA TABELA, "
cQuery += "RTRIM(C5_VEND1)+'-'+A3_NOME VENDEDOR, "
cQuery += "CASE "
	cQuery += "WHEN C5_FRETEMB = '1' THEN 'CIF-RED' "
	cQuery += "WHEN C5_FRETEMB = '2' THEN 'CIF-CLIENTE' "
	cQuery += "WHEN C5_FRETEMB = '3' THEN 'FOB-RED' "
	cQuery += "WHEN C5_FRETEMB = '4' THEN 'FOB-RETIRA' "
cQuery += "END FRETE, "
cQuery += "UPPER(C5_XSTSOBS) PORTAL, "
cQuery += "ISNULL(C5_ZSTATUS+'-'+(SELECT X5_DESCRI FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND X5_TABELA = 'Z0' AND D_E_L_E_T_ = ' ' AND X5_CHAVE = C5_ZSTATUS),' ') STATUS,"
cQuery += "C5_XSTSHOR, C5_XRESULT PONTOS, "
cQuery += "C5_ZZOBPED OBSPED, C5_ZZOBEXP OBSEXP, "
cQuery += "ISNULL(( SELECT TOP 1 RTRIM(ZB8_RESPON)+' - '+SUBSTRING(ZB8_DATA,7,2)+'/'+SUBSTRING(ZB8_DATA,5,2)+'/'+SUBSTRING(ZB8_DATA,3,2)+'-'+ZB8_HORA+' - '+TRIM(ZB8_MSG) FROM ZB8010 "
cQuery += " WHERE ZB8_FILIAL = '01' AND ZB8_NUM = C5_NUM AND D_E_L_E_T_ = ' ' ORDER BY R_E_C_N_O_ DESC),'')LOG, "
cQuery += " ISNULL((SELECT TOP 1 ZB8_SUBSIT+'-'+(SELECT X5_DESCRI FROM SX5010 SX5 WHERE X5_FILIAL = '  ' AND X5_TABELA = 'Z2' AND D_E_L_E_T_ = ' ' AND X5_CHAVE = ZB8_SUBSIT) FROM ZB8010 WHERE ZB8_FILIAL = C5_FILIAL AND C5_NUM = ZB8_NUM AND ZB8010.D_E_L_E_T_ = ' ' ORDER BY R_E_C_N_O_ DESC),'') SUBSIT, "
cQuery += "C5_ZZDTENT DTENT, "
cQuery += "C5_ZZOBSRG OBSRG,"
cQuery += "C5_ZMENSTA MENSTA,"
cQuery += "C5_ZZOBCAD OBCAD, "
cQuery += "C5_ZTOTPED VALOR, "
cQuery += "C5_XPEDEMP PEDEMP, "
cQuery += "CASE WHEN C5_NOTA !='      ' THEN "
cQuery += "	DATEDIFF(day, CAST(C5_ZZDTENT AS date) ,CAST( C5_ZDATFAT AS date) ) "
cQuery += "ELSE "
cQuery += "	DATEDIFF(day, C5_ZZDTENT , GETDATE()) "
cQuery += "END DIASEMP, "

cQuery += "(SELECT MAX(ZB8_DATA) FROM ZB8010 WHERE ZB8_FILIAL = C5_FILIAL AND ZB8_NUM = C5_NUM AND ZB8_DEST = C5_ZSTATUS AND D_E_L_E_T_ = ' ' )DATASTATUS, "
cQuery += "DATEDIFF(day,(SELECT MAX(ZB8_DATA) FROM ZB8010 WHERE ZB8_FILIAL = C5_FILIAL AND ZB8_NUM = C5_NUM AND ZB8_DEST = C5_ZSTATUS AND D_E_L_E_T_ = ' ' ), getdate()) DIASSTATUS, "

cQuery += "CASE WHEN C5_NOTA !='      ' "
cQuery += "	THEN DATEDIFF(day, CAST(C5_ZZDTENT AS date) ,CAST( C5_ZDATFAT AS date) ) "
cQuery += "ELSE ' ' "
cQuery += "END DIASFAT,"
cQuery += "ISNULL((SELECT TOP 1 TRIM(UPPER(ZB8_RESPON))+'-'+SUBSTRING(ZB8_DATA,7,2)+'/'+SUBSTRING(ZB8_DATA,5,2)+'/'+SUBSTRING(ZB8_DATA,3,2)+'-'+ZB8_HORA FROM ZB8010 WHERE ZB8_FILIAL = C5_FILIAL AND C5_NUM = ZB8_NUM AND ZB8010.D_E_L_E_T_ = ' ' ORDER BY R_E_C_N_O_ DESC),' ')RESPONS, "
cQuery += "C5_ZZCUBA CUBAGEM, A1_CEP CEP ,"
cQuery += "CASE WHEN SC5.C5_NOTA = '      ' THEN ' ' ELSE TRIM(C5_SERIE)+'-'+C5_NOTA END NOTA,  C5_ZDATFAT DATAFAT, C5_EMISSAO DTEMISS,"
cQuery += "C5_XSITPOL, C5_XSITCRE, C5_XSITCLI, C5_XPOLITC, C5_XDSCEXT, C5_XDESCPO, C5_XDESC DESCON ,"
cQuery += "CASE WHEN SC5.D_E_L_E_T_ = ' ' THEN 'ATIVO' ELSE 'CANCELADO' END SITUACAO "
cQuery += "FROM SC5010 SC5, SA3010 SA3, SE4010 SE4, SA1010 SA1 "
cQuery += "WHERE C5_FILIAL = '01' AND A3_FILIAL = '  ' AND A3_COD = C5_VEND1 AND A1_FILIAL = '  ' AND A1_COD = C5_CLIENT AND A1_LOJA = C5_LOJACLI "
cQuery += "AND E4_FILIAL = '01' AND SC5.C5_CONDPAG = SE4.E4_CODIGO "
cQuery += "AND SC5.D_E_L_E_T_ = ' ' AND SA3.D_E_L_E_T_ = ' ' AND SE4.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_ = ' ' "
If MV_PAR05 == 1
    cQuery += "AND SC5.C5_NOTA =  '      ' "
ElseIf MV_PAR05 == 2
    cQuery += "AND SC5.C5_NOTA !=  '      ' "
    cQuery += "AND C5_ZDATFAT >= '"+dtos(MV_PAR03)+"' AND C5_ZDATFAT <='"+Dtos(MV_PAR04)+"' "
EndIF

If MV_PAR06 == 1
    cQuery += "AND SC5.D_E_L_E_T_ = ' ' "
ElseIf MV_PAR06 == 2
    cQuery += "AND SC5.D_E_L_E_T_ = '*' "
EndIF

cQuery += "AND C5_TIPO IN('N','B') "
cQuery += "AND C5_EMISSAO >='"+dtos(MV_PAR01)+"' AND C5_EMISSAO <='"+dtos(MV_PAR02)+"' "
cQuery += " ORDER BY SC5.D_E_L_E_T_ , C5_NUM"
*/
dbUseArea( .T., "TOPCONN", TCGENQRY(,,cQuery),_cAlias, .F., .T.)

Return()
