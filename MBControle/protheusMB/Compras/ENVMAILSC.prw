#INCLUDE 'PROTHEUS.CH'
#INCLUDE 'PARMTYPE.CH'
#INCLUDE 'FWCOMMAND.CH'
#INCLUDE 'TBICONN.CH'

User Function ENVMAILSC()
Local cQuery        := ""
Local cAliasQry     := ""
Private cNatDeb     := ""
Private xcMens1     := ""

If Isblind()
    PREPARE ENVIRONMENT EMPRESA '01' FILIAL '01' MODULO 'FAT'
EndIf

cAliasQry := GetNextAlias()

cQuery := " SELECT "
cQuery += " DISTINCT (C1_NUM),"
cQuery += " C1_EC05DB"
cQuery += " FROM SC1010"
cQuery += " WHERE"
cQuery += " D_E_L_E_T_ ='' "
cQuery += " AND C1_PEDIDO = '' "
cQuery += " AND C1_RESIDUO  = '' "
cQuery += " AND C1_APROV = 'B' "
cQuery += " GROUP BY C1_EC05DB, C1_NUM "
cQuery += " ORDER BY C1_EC05DB, C1_NUM "
cQuery := ChangeQuery(cQuery)
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAliasQry)



DbSelectArea("SC1")
DbSetOrder(1)
cNatDeb := (cAliasQry)->C1_EC05DB
While (cAliasQry)->(!Eof())
    
    If (cAliasQry)->C1_EC05DB <> cNatDeb
        EnvMail(cNatDeb)
        cNatDeb := (cAliasQry)->C1_EC05DB
        xcMens1 := ""
    EndIf
    xcMens1	+=	'<p style="text-align: left;">Solicitação de Compras: '+(cAliasQry)->C1_NUM+' esta aguardando aprovação. &nbsp;</p> '
    
    (cAliasQry)->(DbSkip())
End
If Isblind()
    RESET ENVIRONMENT
Endif

Return


Static Function EnvMail(cNatDeb)

Local xcAsst    := "SC Aguardando Aprovação"
Local xcMail    := ""
Local xcCco     := ""
Local xcPath    := ""
Local xcMens    := ""

DbSelectArea("CV0")
DbSetOrder(1)
DbSeek(xFilial("CV0")+"05"+cNatDeb)

xcMail := CV0->CV0_XEMAIL

xcMens	:=	'<html><head> '
xcMens	+=	'<meta http-equiv="Content-Language" content="pt-br"> '
xcMens	+=	'<meta http-equiv="Content-Type" content="text/html; charset=windows-1252"> '
xcMens	+=	'<title>Aprovação de Solicitação de Compras</title> '
xcMens	+=	'</head><body>
xcMens	+=  xcMens1
xcMens	+=	'	<p>&nbsp;</p> '
xcMens	+=	'	<p style="text-align: left;">Atenciosamente, &nbsp;</p> '
xcMens	+=	'<p style="text-align: left"> '
xcMens	+=	'<img border="0" src=http://plasticosmb.com.br/2009/img/images/png/logo.png></p>'
xcMens	+=	'</body></html> '
U_MBEnvMail(xcAsst,xcMail,xcCco,xcMens,xcPath)

Return
