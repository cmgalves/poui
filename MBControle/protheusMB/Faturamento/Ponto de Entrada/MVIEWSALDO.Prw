#include "Protheus.ch"

User Function MVIEWSALDO()

aSaldo := ParamIXB[3]

If ParamIxb[2]=="10"
    nSaldo := mbSaldoC6()
    nReserv := mbReserv()
    aSaldo[1][3] := nSaldo
    aSaldo[1][7] := nReserv
    aSaldo[1][1] := aSaldo[1][2]-aSaldo[1][7]
EndIf

Return(aSaldo)


Static Function mbSaldoC6()

Local cQuery := ""
Local cAlias := ""
local nRet := ""

cQuery += "SELECT SUM(C6_QTDVEN) qtd "
cQuery += "FROM "
cQuery += "SC6010 B WITH (NOLOCK) "
cQuery += "INNER JOIN SC5010 C5 WITH (NOLOCK) ON "
cQuery += "C5_NUM = C6_NUM AND C5.D_E_L_E_T_ = '' "
cQuery += "AND C5_ZZTPOPE <> '13' WHERE C6_FILIAL = '"+cFilant+"' "
cQuery += " AND C5_FILIAL = C6_FILIAL AND C6_BLQ = '' AND C6_QTDVEN > C6_QTDENT "
cQuery += "AND C6_PRODUTO = '"+ParamIxb[1]+"' AND C6_LOCAL ='"+ParamIXB[2]+"' "
cQuery += "AND B.D_E_L_E_T_ = '' "

cAlias := MpSysOpenQuery(cQuery)
If !(calias)->(Eof())
    nRet := (cAlias)->QTD
EndIf
(cAlias)->(dbCloseArea())

Return(nRet)

Static Function mbReserv()

Local cQuery := ""
Local cAlias := ""
Local nRet := 0

cQuery := " SELECT ISNULL(SUM(C9_QTDLIB),0) AS RESERVA FROM "+RetSqlName('SC9')+" C9 "
cQuery += " INNER JOIN SC6010 C6 ON "
cQuery += " C9_PEDIDO = C6_NUM "
cQuery += " AND C9_FILIAL = C6_FILIAL "
cQuery += " AND C9_PRODUTO = C6_PRODUTO "
cQuery += " AND C9_LOCAL = C6_LOCAL "
cQuery += " AND C9_ITEM = C6_ITEM "
//cQuery2   += " AND C6_ZZTPOPE <> '13' "
cQuery += " AND C6.D_E_L_E_T_ = '' "
cQuery += " INNER JOIN SF4010 F4 ON     
cQuery += " C6_TES = F4_CODIGO "     
cQuery += " AND F4_ESTOQUE = 'S' AND F4_FILIAL = C6_FILIAL " 
cQuery += " AND F4.D_E_L_E_T_ = '' "
cQuery += " WHERE "
cQuery += " C9_PRODUTO = '"+ParamIxb[1]+"' "
cQuery += " and C9_LOCAL = '"+ParamIxb[2]+"' "
cQuery += " and C9_FILIAL = '"+xFilial("SC5")+"'"
cQuery += " AND C9_NFISCAL = '' AND C9_BLEST = '' "
cQuery += " AND C9_BLCRED = '' "
cQuery += " AND C9.D_E_L_E_T_ = '' "

cAlias := MpSysOpenQuery(cQuery)
If !(calias)->(Eof())
    nRet := (cAlias)->RESERVA
EndIf
(cAlias)->(dbCloseArea())

Return(nRet)
