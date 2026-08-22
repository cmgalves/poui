#include "Protheus.ch"

User Function MbMsgNf(cFilPv, cNumPv)

Local aArea := GetArea()
Local cQuery := ""
Local calias := ""
Local cMsg := ""

cQuery := "SELECT RTRIM(A1_NOME) +' - NOTA FISCAL:'+C5_NOTA+' OC:'+ISNULL((SELECT RTRIM(MAX(C6_NUMPCOM)) FROM SC6010 SC6 WHERE C5_FILIAL = C5_FILIAL AND C6_NUM = C5_NUM AND SC6.D_E_L_E_T_ =' ' ),' ')+"
cQuery += "' EMISSAO: '+SUBSTRING(C5_ZDATFAT,7,2)+'/'+SUBSTRING(C5_ZDATFAT,5,2)+'/'+SUBSTRING(C5_ZDATFAT,1,4)+' CNPJ:'+"
cQuery += "SUBSTRING(A1_CGC,1,2) + '.' + SUBSTRING(A1_CGC,3,3) + '.' + SUBSTRING(A1_CGC,6,3) + '/' + SUBSTRING(A1_CGC,9,4) + '-' + SUBSTRING(A1_CGC,13,2) +' IE:'+A1_INSCR MSG "
cQuery += "FROM SC5010 SC5, SA1010 SA1 "
cQuery += "WHERE C5_FILIAL ='"+cFilPv+"' AND C5_NUM = '"+cNumPv+"' "
cQuery += "AND A1_FILIAL = '  ' AND A1_COD = C5_CLIENT AND A1_LOJA = C5_LOJACLI "
cQuery += "AND SC5.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_ = ' ' "

cAlias   := MpSysOpenQuery(cQuery)

If !(cAlias)->(Eof())
    cMsg := AllTrim( (calias)->MSG )
EndIf
(cAlias)->(dbCloseArea())

Return(cMsg)


User function TstMsgNf()

MsgRun("Preparando Ambiente","Teste Msg Notas" , { || RPCSetEnv( '01', '01', ,,,, {}) } )

cMsg := U_MbMsgNf('01','196059')

Return()
