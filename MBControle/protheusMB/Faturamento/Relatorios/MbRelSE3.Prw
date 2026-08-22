#include "protheus.ch"

User Function MbRelSE3()

Private cPerg := 'MBRELSE3  '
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


oReport := TReport():New("RELATORIO_COMISSOES_"+Replace(Time(),':',''),'Relatorio Comissoes MB', cPerg, {|oReport| ReportPrint(oReport)},'Relatorio Comissoes MB' )
//oReport:SetLandScape(.T.)
//oReport:SetTotalInLine(.T.)		//Imprime o total em linha

oSection1 := TRSection():New(oReport,'Comissoes' ,,aOrdem)

TRCell():New(oSection1, "FILIAL"   , , 'Filial'        ,                  , 10, .F.,)
TRCell():New(oSection1, "BE" ,     , 'b/e'             ,                  , 10, .F.,)
TRCell():New(oSection1, "CODVEND" , , 'Cod'            ,                  , 10, .F.,)
TRCell():New(oSection1, "VENDEDOR" , , 'Vendedor'      ,                  , 50, .F.,)
TRCell():New(oSection1, "EMISSAO"  , , 'Emissão'       ,                  , 10, .F.,)
TRCell():New(oSection1, "NUMERO"   , , 'Numero'        ,                  , 10, .F.,)
TRCell():New(oSection1, "PARCELA"  , , 'Parcela'       ,                  , 10, .F.,)
TRCell():New(oSection1, "TIPO"     , , 'Tipo'          ,                  , 10, .F.,)
TRCell():New(oSection1, "PEDIDO"   , , 'Pedido'        ,                  , 10, .F.,)
TRCell():New(oSection1, "DESCONTO" , , 'Desconto'      , '@E 99.99%'      , 10, .F.,)
TRCell():New(oSection1, "TABELAS"  , , 'Tabelas'       ,                  , 10, .F.,)
TRCell():New(oSection1, "CLIENTE"  , , 'Cliente'       ,                  , 10, .F.,)
TRCell():New(oSection1, "VORIG"    , , 'Valor Orignal' , '@E 9,999,999.99', 15, .F.,)
TRCell():New(oSection1, "VBASE"    , , 'Valor Base'    , '@E 9,999,999.99', 15, .F.,)
TRCell():New(oSection1, "COMISS"   , , '% Comissao'    , '@E 99.99%'      , 08, .F.,)
TRCell():New(oSection1, "COMISSPED", , '% Comissao Ped', '@E 99.99%'      , 08, .F.,)
TRCell():New(oSection1, "IPI"      , , 'IPI'           , '@E 9,999,999.99', 15, .F.,)
TRCell():New(oSection1, "ST"       , , 'S.T'           , '@E 9,999,999.99', 15, .F.,)
TRCell():New(oSection1, "VERBA"    , , 'Verba/Contrato', '@E 9,999,999.99', 15, .F.,)
TRCell():New(oSection1, "VLCOMISS" , , 'Vlr Comissao'  , '@E 9,999,999.99', 15, .F.,)

return(oReport)

Static Function ReportPrint(oReport)

Local oSection1	:= oReport:Section(1) 
Local nOrdem 	:= oSection1:GetOrder()
Local oBreak
Local aDados    := {}
Private _cAlias := GetNextAlias()

fDados()

oSection1:Cell("FILIAL" ):SetBlock( { || (_cAlias)->FILIAL })
oSection1:Cell("CODVEND" ):SetBlock( { || (_cAlias)->CODVEND })
oSection1:Cell("VENDEDOR" ):SetBlock( { || (_cAlias)->VENDEDOR })
oSection1:Cell("EMISSAO" ):SetBlock( { || sTod((_cAlias)->EMISSAO) })
oSection1:Cell("NUMERO" ):SetBlock( { || (_cAlias)->NUMERO })
oSection1:Cell("PARCELA" ):SetBlock( { || (_cAlias)->PARCELA })
oSection1:Cell("TIPO" ):SetBlock( { || (_cAlias)->TIPO })
oSection1:Cell("PEDIDO" ):SetBlock( { || (_cAlias)->PEDIDO })
oSection1:Cell("VORIG" ):SetBlock( { || (_cAlias)->VBASE+(_cAlias)->IPI+(_cAlias)->ICMRET+(_cAlias)->VERBA })
oSection1:Cell("VBASE" ):SetBlock( { || (_cAlias)->VBASE })
oSection1:Cell("COMISS" ):SetBlock( { || (_cAlias)->COMISS })
oSection1:Cell("COMISSPED" ):SetBlock( { || (_cAlias)->COMISSPED })
oSection1:Cell("VLCOMISS" ):SetBlock( { || (_cAlias)->VLCOMISS })
oSection1:Cell("BE" ):SetBlock( { || (_cAlias)->BE })

oSection1:Cell("IPI" ):SetBlock( { || (_cAlias)->IPI })
oSection1:Cell("ST" ):SetBlock( { || (_cAlias)->ICMRET })
oSection1:Cell("VERBA" ):SetBlock( { || (_cAlias)->VERBA })

oSection1:Cell("TABELAS" ):SetBlock( { || (_cAlias)->TABELAS })
oSection1:Cell("CLIENTE" ):SetBlock( { || (_cAlias)->CLIENTE })
oSection1:Cell("DESCONTO" ):SetBlock( { || (_cAlias)->DESCONTO })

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
cQuery += "E3_FILIAL FILIAL,RTRIM(E3_VEND) CODVEND, rtrim(A3_NOME) VENDEDOR, E3_EMISSAO  EMISSAO,  E3_NUM NUMERO, E3_PARCELA PARCELA, E3_TIPO TIPO, E3_PEDIDO PEDIDO, E3_BASE VBASE, E3_PORC COMISS, " 
cQuery += "ISNULL((SELECT C5_COMIS1 FROM SC5010 SC5 WHERE C5_FILIAL = E3_FILIAL AND E3_PEDIDO = C5_NUM AND SC5.D_E_L_E_T_ = ' '),0) COMISSPED, "
cQuery += "ISNULL( (SELECT STRING_AGG(TABELA,',') FROM ( SELECT DISTINCT C6_ZTABELA TABELA FROM SC6010 SC6 WHERE C6_FILIAL = E3_FILIAL AND C6_NUM = E3_PEDIDO AND SC6.D_E_L_E_T_= ' '	) AS RESULT ),' ') TABELAS,"
cQuery += "ISNULL((SELECT C5_XPERDES FROM SC5010 SC5 WHERE C5_FILIAL = E3_FILIAL AND C5_NUM = E3_PEDIDO AND SC5.D_E_L_E_T_= ' '),' ') DESCONTO,"
cQuery += "ISNULL((SELECT C5_CLIENT+C5_LOJACLI+' '+C5_ZZNOMFC FROM SC5010 SC5 WHERE C5_FILIAL = E3_FILIAL AND C5_NUM = E3_PEDIDO AND SC5.D_E_L_E_T_= ' '),' ') CLIENTE,"
cQuery += "E3_BASE VAL_BASE, E3_COMIS VLCOMISS, E3_ZVALIPI IPI, E3_ZICMRET ICMRET, E3_BAIEMI BE, E3_ZVERBA VERBA "
cQuery += "FROM SE3010  SE3, SA3010 SA3 WHERE E3_FILIAL IN('01','02') "
cQuery += "AND E3_DATA =' ' "
cQuery += "AND SE3.D_E_L_E_T_ = ' ' AND E3_EMISSAO >='"+DTOS(MV_PAR01)+"' AND E3_EMISSAO <='"+dtos(MV_PAR02)+"' AND SA3.D_E_L_E_T_ =' ' AND SA3.A3_FILIAL = '  ' AND A3_COD = E3_VEND "
cQuery += "AND E3_VEND NOT IN('001','000001') "
cQuery += "ORDER BY E3_VEND, E3_FILIAL, E3_PEDIDO "

/*cQuery := "SELECT "
cQuery += "E3_FILIAL FILIAL,RTRIM(E3_VEND)+ ' '+A3_NOME  VENDEDOR, E3_EMISSAO  EMISSAO,  E3_NUM NUMERO, E3_TIPO TIPO, E3_PEDIDO PEDIDO, E3_BASE VBASE, E3_PORC COMISS, "
cQuery += "A1_COD+A1_LOJA+' ' +A1_NOME CLIENTE, "
cQuery += "(SELECT STRING_AGG(TABELA,',') FROM ( SELECT DISTINCT C6_ZTABELA TABELA FROM SC6010 SC6 WHERE C6_FILIAL = C5_FILIAL AND C6_NUM = C5_NUM AND SC6.D_E_L_E_T_= ' '	) AS RESULT ) TABELAS, "
cQuery += "C5_XPERDES DESCONTO, "
cQuery += "ISNULL((SELECT C5_COMIS1 FROM SC5010 SC5 WHERE C5_FILIAL = E3_FILIAL AND E3_PEDIDO = C5_NUM AND SC5.D_E_L_E_T_ = ' '),0) COMISSPED,  "
cQuery += "E3_BASE VAL_BASE, E3_COMIS VLCOMISS  "
cQuery += "FROM SE3010  SE3, SA3010 SA3, SC5010 SC5, SA1010 SA1 "
cQuery += "WHERE E3_FILIAL IN('01','02') "
cQuery += "AND C5_FILIAL = E3_FILIAL AND C5_NUM = E3_PEDIDO AND A1_COD = C5_CLIENT AND C5_LOJACLI = A1_LOJA "
cQuery += "AND E3_DATA =' '  "
cQuery += "AND SE3.D_E_L_E_T_ = ' ' AND E3_EMISSAO >='"+DTOS(MV_PAR01)+"' AND E3_EMISSAO <='"+dtos(MV_PAR02)+"' AND SA3.D_E_L_E_T_ =' ' AND SA3.A3_FILIAL = '  ' AND A3_COD = E3_VEND "
cQuery += "AND SA3.D_E_L_E_T_ = ' ' AND SC5.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_ =' ' "
cQuery += "AND E3_VEND NOT IN('001','000001') "
cQuery += "ORDER BY E3_VEND, E3_FILIAL, E3_PEDIDO "*/

dbUseArea( .T., "TOPCONN", TCGENQRY(,,cQuery),_cAlias, .F., .T.)

Return()
