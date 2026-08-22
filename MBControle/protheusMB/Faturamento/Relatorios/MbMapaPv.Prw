#include 'Totvs.ch'
#Include "Protheus.ch"

user function MbMapaPv()

Private cPerg := 'MBMAPAPV  '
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


oReport := TReport():New("MAPAPEDIDOS_"+Replace(Time(),':',''),'Mapa Pedidos', cPerg, {|oReport| ReportPrint(oReport)},'Mapa de Vendas3 ' )
//oReport:SetLandScape(.T.)
//oReport:SetTotalInLine(.T.)		//Imprime o total em linha

oSection1 := TRSection():New(oReport,'Mapa Pedidos' ,,aOrdem)

TRCell():New(oSection1, "FILIAL"  , , 'Filial'            ,                   , 6 , .F.,)
TRCell():New(oSection1, "PEDIDO"  , , 'Pedido'            ,                   , 6 , .F.,)
TRCell():New(oSection1, "CLIENTE" , , 'Cliente'           ,                   , 50, .F.,)
TRCell():New(oSection1, "UF"      , , 'UF'                ,                   , 10, .F.,)
TRCell():New(oSection1, "CIDADE"  , , 'Cidade'            ,                   , 10, .F.,)
TRCell():New(oSection1, "CONDPG"  , , 'Cond. Pgto'        ,                   , 20, .F.,)
TRCell():New(oSection1, "TABELA"  , , 'Tabela'            ,                   , 5 , .F.,)
TRCell():New(oSection1, "VALOR"   , , 'Valor'             , '@E 9,999,999.99' , 15, .F.,)
TRCell():New(oSection1, "DESCON"  , , '% Desconto'        , '@E 99.99'        , 15, .F.,)

TRCell():New(oSection1, "FRETE"   , , 'Frete',      , 20, .F.,)
TRCell():New(oSection1, "PONTOS"  , , 'Pontos'            , '@E 999.999'      , 10, .F.,)
TRCell():New(oSection1, "DTEMISS" , , 'Dt. Emissão'       ,                   , 10, .F.,)
TRCell():New(oSection1, "DTRECEP" , , 'Dt. Recebimento'   ,                   , 10, .F.,)

TRCell():New(oSection1, "VENDEDOR", , 'RC'                ,                   , 50, .F.,)
TRCell():New(oSection1, "SUPERVIS", , 'Ger. Regional'     ,                   , 50, .F.,)

TRCell():New(oSection1, "CUBAGEM", , 'Cubagem'            ,                   , 20, .F.,)
TRCell():New(oSection1, "CEP"    , , 'Cep'                ,                   , 15, .F.,)

TRCell():New(oSection1, "DIASEMP", , 'Dias Empresa'       ,                   , 5, .F.,)

TRCell():New(oSection1, "DATASTATUS", , 'Data Status'       ,                   , 10, .F.,)
TRCell():New(oSection1, "DIASSTATUS", , 'Dias Status'       ,                   , 5, .F.,)

TRCell():New(oSection1, "DIASFAT", , 'Dias Faturado'      ,                   , 5, .F.,)

TRCell():New(oSection1, "STATUS"   , , 'Status Pedido'   ,                   , 50, .F.,)
//TRCell():New(oSection1, "PORTAL"   , , 'Status Portal'    ,                   , 50, .F.,)
TRCell():New(oSection1, "DTFAT"   , , 'Dt. Faturamento'   ,                   , 10, .F.,)
TRCell():New(oSection1, "NOTA"    , , 'Nota Fiscal'       ,                   , 15, .F.,)
TRCell():New(oSection1, "VPEDFAT" , , 'Pedidos Faturados' , '@E 99,999,999.99', 15, .F.,)
TRCell():New(oSection1, "SITUACAO", , 'Situação'          ,                   , 10, .F.,)
TRCell():New(oSection1, "ULTSTAT", , 'Ultimo Status'      ,                   , 220, .F.,)
TRCell():New(oSection1, "SUBSIT" , , 'Sub Status'         ,                   , 30 , .F.,)
TRCell():New(oSection1, "RESPONS" , , 'Responsável'       ,                   , 100 , .F.,)


return(oReport)

Static Function ReportPrint(oReport)

Local oSection1	:= oReport:Section(1) 
Local nOrdem 	:= oSection1:GetOrder()
Local oBreak
Local aDados    := {}
Private _cAlias := GetNextAlias()
fDados()

oSection1:Cell("FILIAL" ):SetBlock( { || (_cAlias)->FILIAL })
oSection1:Cell("PEDIDO" ):SetBlock( { || (_cAlias)->PEDIDO })
oSection1:Cell("CLIENTE" ):SetBlock( { || (_cAlias)->CLIENTE })
oSection1:Cell("UF" ):SetBlock( { || (_cAlias)->UF })
oSection1:Cell("CIDADE" ):SetBlock( { || (_cAlias)->CIDADE })
oSection1:Cell("CONDPG" ):SetBlock( { || (_cAlias)->CONDPG })
oSection1:Cell("TABELA" ):SetBlock( { || (_cAlias)->TABELA })
oSection1:Cell("VALOR" ):SetBlock( { || (_cAlias)->VALOR })
oSection1:Cell("DESCON" ):SetBlock( { || (_cAlias)->DESCON })
oSection1:Cell("VENDEDOR" ):SetBlock( { || (_cAlias)->VENDEDOR })
oSection1:Cell("SUPERVIS" ):SetBlock( { || (_cAlias)->SUPERV })


oSection1:Cell("FRETE" ):SetBlock( { || (_cAlias)->FRETE })
oSection1:Cell("PONTOS" ):SetBlock( { || (_cAlias)->PONTOS })
oSection1:Cell("DTEMISS" ):SetBlock( { || dtoc(stod((_cAlias)->DTEMISS)) })
oSection1:Cell("DTRECEP" ):SetBlock( { || dtoc(stod((_cAlias)->DTENT)) })
oSection1:Cell("DTFAT" ):SetBlock( { || dtoc(stod((_cAlias)->DATAFAT)) })
oSection1:Cell("NOTA" ):SetBlock( { || (_cAlias)->NOTA })
oSection1:Cell("SITUACAO" ):SetBlock( { || (_cAlias)->SITUACAO })
oSection1:Cell("STATUS" ):SetBlock( { || (_cAlias)->STATUS })
//oSection1:Cell("PORTAL" ):SetBlock( { || (_cAlias)->PORTAL })

oSection1:Cell("DATASTATUS" ):SetBlock( { || Dtoc(Stod((_cAlias)->DATASTATUS)) })
oSection1:Cell("DIASSTATUS" ):SetBlock( { || (_cAlias)->DIASSTATUS })

oSection1:Cell("ULTSTAT" ):SetBlock( { || (_cAlias)->LOG })

oSection1:Cell("CEP" ):SetBlock( { || (_cAlias)->CEP })
oSection1:Cell("CUBAGEM" ):SetBlock( { || (_cAlias)->CUBAGEM })

oSection1:Cell("DIASEMP" ):SetBlock( { || (_cAlias)->DIASEMP })
oSection1:Cell("DIASFAT" ):SetBlock( { || (_cAlias)->DIASFAT })
oSection1:Cell("RESPONS" ):SetBlock( { || (_cAlias)->RESPONS })
oSection1:Cell("SUBSIT"  ):SetBlock( { || (_cAlias)->SUBSIT  })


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


cQuery := "SELECT "
cQuery += "C5_FILIAL FILIAL, C5_NUM PEDIDO, C5_CLIENTE+'/'+C5_LOJACLI+'-'+C5_ZZNOMFC CLIENTE, "
cQuery += "C5_XEST UF , "
cQuery += "C5_XCIDADE CIDADE, "
cQuery += "C5_CONDPAG+'-'+E4_DESCRI CONDPG, "
cQuery += "C5_TABELA TABELA, "
cQuery += "RTRIM(C5_VEND1)+'-'+A3_NOME VENDEDOR, "
cQuery += "(SELECT RTRIM(A3_COD)+'-'+A3_NOME FROM SA3010 SA3 WHERE A3_FILIAL = '  ' AND A3_COD = C5_VEND2 AND SA3.D_E_L_E_T_ = '  ' )SUPERV,"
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
cQuery += "WHERE C5_FILIAL >= '01' AND A3_FILIAL = '  ' AND A3_COD = C5_VEND1 AND A1_FILIAL = '  ' AND A1_COD = C5_CLIENT AND A1_LOJA = C5_LOJACLI "
cQuery += "AND E4_FILIAL = '"+xFilial('SE4')+"' AND SC5.C5_CONDPAG = SE4.E4_CODIGO "
cQuery += "AND SA3.D_E_L_E_T_ = ' ' AND SE4.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_ = ' ' "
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

dbUseArea( .T., "TOPCONN", TCGENQRY(,,cQuery),_cAlias, .F., .T.)

Return()
