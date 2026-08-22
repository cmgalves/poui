#include "totvs.ch""

// Ajustado por Delatorre em 22/03/2022 para os padrões DEV-TOTVS
// Ajustado para primeiro registar a aprovação pra depois enviar email

User Function MT110END()

Local nNumSC    := PARAMIXB[1]       // Numero da Solicitação de compras 
Local nOpca     := PARAMIXB[2]       // 1 = Aprovar; 2 = Rejeitar; 3 = Bloquear 
Local xcAsst    := "Nova Solicitacao Compra"
Local xcMail    := ""
Local xcCco     := ""   
Local xcPath    := ""
Local cSoli     := ""

Local aArea     := GetArea()
Local aAreaSC1  := GetArea("SC1")
Local cAprov    := ''

local CQUERY    := ""
local CQUERY2   := ""
local CQUERY3   := ""
local NVALPED   := 0
local NVALORC   := 0
local NSALDO    := 0
local NPERC     := 0
local NVALORCANO := 0
local XCMENS        := ""
local MESATU    := MONTH(DDATABASE)
local NANOATU   := YEAR(DDATABASE)
Local nValPre   := 0
lOCAL nvalSC    := GETMV("ZZ_VALSCBL")
Local lAviso    := .T.
Local nItemSC   := Val(SC1->C1_ITEM)
SC1->( DbSetOrder(1))
SC1->( DbSeek( xFilial("SC1") + nNumSC))

cSoli       := SC1->C1_USER
CNATDEB     := SC1->C1_EC05DB
MESATU      := MONTH(SC1->C1_DATPRF)
while SC1->C1_FILIAL = xFilial("SC1") .and. SC1->C1_NUM = nNumSC .and. ! SC1->( Eof())
    nValPre += SC1->C1_XVALPRE //Valor Previsto
    SC1->(DBSKIP())
end


If nItemSC <= 1

    Do Case

    Case nOpca == 1 //aprovar

            xcMail := "compras@plasticosmb.com.br"// "tiago.stocco@obify.com.br"
            cAprov := 'L'

            if SELECT("TRB1")<>0
                dbselectarea("TRB1")
                DBCLOSEAREA()
            endif
            //Efetuado Troca para pegar valores direto da SC1 conforme solicitado pelo Denilson 17/07/2024
            /*
            CQUERY := " SELECT SUM(C7_TOTAL) AS TOTPED "
            CQUERY += " FROM "+RETSQLNAME("SC7")+" SC7 "
            CQUERY += " WHERE SC7.D_E_L_E_T_ = ' ' "
            CQUERY += " AND C7_FILIAL = '"+XFILIAL("SC7")+"' "
            CQUERY += " AND C7_RESIDUO <> 'S' "
            CQUERY += " AND MONTH(C7_DATPRF) = "+STR(MESATU)
            CQUERY += " AND YEAR(C7_DATPRF) = "+STR(NANOATU)
            CQUERY += " AND C7_EC05DB = '"+ alltrim(CNATDEB)+"' "
            */
            CQUERY := " SELECT SUM(C1_XVALPRE) AS TOTPED "
            CQUERY += " FROM "+RETSQLNAME("SC1")+" SC1 "
            CQUERY += " WHERE SC1.D_E_L_E_T_ = ' ' "
            CQUERY += " AND C1_FILIAL = '"+XFILIAL("SC1")+"' "
            CQUERY += " AND C1_RESIDUO <> 'S' "
            CQUERY += " AND C1_APROV <> 'B' "
            CQUERY += " AND MONTH(C1_DATPRF) = "+STR(MESATU)
            CQUERY += " AND YEAR(C1_DATPRF) = "+STR(NANOATU)
            CQUERY += " AND C1_EC05DB = '"+ alltrim(CNATDEB)+"' "
            CQUERY += " AND C1_QUANT > C1_QUJE "
            CQUERY := CHANGEQUERY(CQUERY)
            DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,cQuery),"TRB1", .F. , .T. )
            dbselectarea("TRB1")
            DBGOTOP()
            if TRB1->(!EOF())
                NVALPED := TRB1->TOTPED
            endif
            TRB1->(DBCLOSEAREA())


            CQUERY := " SELECT "
            CQUERY += " SUM(E2_VALOR) AS 'VALOR',"
            CQUERY += " MONTH(E2_EMISSAO) AS Mes,"
            CQUERY += " ED_EC05DB AS 'NATORC' "
            CQUERY += " FROM "+RETSQLNAME("SE2")+" E2 "
            CQUERY += " INNER JOIN "+RETSQLNAME("SED")+" ED ON "
            CQUERY += " E2_NATUREZ = ED_CODIGO "
            CQUERY += " AND ED.D_E_L_E_T_ = '' "
            CQUERY += " AND ED_EC05DB <> '' "
            CQUERY += " WHERE "
            CQUERY += " MONTH(E2_EMISSAO) = "+STR(MESATU)
            CQUERY += " AND YEAR(E2_EMISSAO) = "+STR(NANOATU)
            CQUERY += " AND E2.D_E_L_E_T_ = '' "
            //CQUERY += " AND E2_TIPO NOT IN ('TX','ADI','FOL','131','IPE','RES','FGT','PA') "
            CQUERY += " AND E2_TIPO NOT IN ('TX','ADI','131','IPE','RES','FGT','PA') "
            //CQUERY += " AND E2_PREFIXO <> 'GPE' "
            CQUERY += " AND E2_MULTNAT <> '1' "
            CQUERY += " AND ED_EC05DB = '"+ alltrim(CNATDEB)+"' "
            CQUERY += " GROUP BY MONTH(E2_EMISSAO),ED_EC05DB "
            CQUERY += " UNION ALL "
            CQUERY += " SELECT "
            CQUERY += " Sum(EV_VALOR) AS 'VALOR',"
            CQUERY += " MONTH(E2_EMISSAO) AS Mes,"
            CQUERY += " ED_EC05DB AS 'NATORC' "
            CQUERY += " FROM "+RETSQLNAME("SEV")+" EV "
            CQUERY += " INNER JOIN "+RETSQLNAME("SE2")+" E2 ON "
            CQUERY += " EV_PREFIXO = E2_PREFIXO "
            CQUERY += " AND EV_NUM = E2_NUM "
            CQUERY += " AND EV_CLIFOR = E2_FORNECE "
            CQUERY += " AND EV_LOJA = E2_LOJA "
            CQUERY += " AND EV_PARCELA = E2_PARCELA "
            CQUERY += " AND E2_MULTNAT = '1' "
            CQUERY += " AND E2.D_E_L_E_T_ = '' "
            CQUERY += " AND MONTH(E2_EMISSAO) = "+STR(MESATU)
            CQUERY += " AND YEAR(E2_EMISSAO) = "+STR(NANOATU)
            //CQUERY += " AND E2_TIPO NOT IN ('TX','ADI','FOL','131','IPE','RES','FGT','PA') "
            CQUERY += " AND E2_TIPO NOT IN ('TX','ADI','131','IPE','RES','FGT','PA') "
            //CQUERY += " AND E2_PREFIXO <> 'GPE' "
            CQUERY += " INNER JOIN "+RETSQLNAME("SED")+" ED ON " 
            CQUERY += " ED_CODIGO = EV_NATUREZ "
            CQUERY += " AND ED.D_E_L_E_T_ = '' "
            CQUERY += " AND ED_EC05DB <> '' "
            CQUERY += " WHERE "
            CQUERY += " EV.D_E_L_E_T_ = '' "
            CQUERY += " AND ED_EC05DB = '"+ alltrim(CNATDEB)+"' "
            CQUERY += " GROUP BY MONTH(E2_EMISSAO),ED_EC05DB "
            CQUERY += " ORDER BY NATORC, Mes "
            CQUERY := CHANGEQUERY(CQUERY)
            DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,CQUERY),"TRB1", .F. , .T. )
            dbselectarea("TRB1")
            TRB1->(DbGotop())
            While TRB1->(!Eof())
                NVALPED += TRB1->VALOR
                TRB1->(DbSkip())
            End
            TRB1->(DBCLOSEAREA())
            
            CQUERY := " SELECT SUM(C7_TOTAL) AS TOTPED, MONTH(C7_DATPRF) AS Mes "
            CQUERY += " FROM "+RETSQLNAME("SC7")+" SC7 "
            CQUERY += " WHERE SC7.D_E_L_E_T_ = ' ' "
            CQUERY += " AND C7_FILIAL = '"+XFILIAL("SC7")+"' "
            CQUERY += " AND C7_RESIDUO <> 'S' "
            //CQUERY += " AND C1_APROV <> 'B' "
            CQUERY += " AND MONTH(C7_DATPRF) = "+STR(MESATU)
            CQUERY += " AND YEAR(C7_DATPRF) = "+STR(NANOATU)
            CQUERY += " AND C7_EC05DB = '"+ alltrim(CNATDEB)+"' "
            CQUERY += " AND C7_QUANT > C7_QUJE "
            CQUERY += " GROUP BY MONTH(C7_DATPRF) "
            CQUERY := CHANGEQUERY(CQUERY)
            DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,cQuery),"TRB5", .F. , .T. )
            dbselectarea("TRB5")
            DBGOTOP()
            dbselectarea("TRB5")
            TRB5->(DbGotop())
            if TRB5->(!EOF())
                NVALPED += TRB5->TOTPED
            endif
            TRB5->(DBCLOSEAREA())
            if SELECT("TRB2")<>0
                dbselectarea("TRB2")
                DBCLOSEAREA()
            endif
                
            CQUERY2 := " SELECT "
            CQUERY2 += " CV1_VALOR "
            CQUERY2 += " FROM "+RETSQLNAME("CV1")+" CV1 "
            CQUERY2 += " WHERE CV1_E05INI = '"+ alltrim(CNATDEB)+"' "
            CQUERY2 += " AND D_E_L_E_T_ = ''"
            CQUERY2 += " AND CV1_PERIOD = "+iif(MESATU<10, strzero(MESATU,2),STR(MESATU))
            CQUERY2 += " AND YEAR(CV1_DTINI) = "+STR(NANOATU)
            DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,CQUERY2),"TRB2", .F. , .T. )
            dbselectarea("TRB2")
            DBGOTOP()
            if TRB2->(!EOF())
                NVALORC := TRB2->CV1_VALOR
            endif
            TRB2->(DBCLOSEAREA())
                
            CQUERY3 := " SELECT "
            CQUERY3 += " Sum(CV1_VALOR) as VALANO "
            CQUERY3 += " FROM "+RETSQLNAME("CV1")+" CV1 "
            CQUERY3 += " WHERE CV1_E05INI = '"+ alltrim(CNATDEB)+"' "
            CQUERY3 += " AND D_E_L_E_T_ = ''"
            CQUERY3 += " AND YEAR(CV1_DTINI) = "+STR(NANOATU)
            DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,CQUERY3),"TRB3", .F. , .T. )
            dbselectarea("TRB3")
            DBGOTOP()
            if TRB3->(!EOF())
                NVALORCANO := TRB3->VALANO
            endif
            TRB3->(DBCLOSEAREA())

        
    Case nOpca = 2
            xcMail  := UsrRetMail(cSoli)
            cAprov  := 'R'

    Case nOpca = 3
            xcMail  := UsrRetMail(cSoli)
            cAprov  := 'B'

    End

    NSALDO  := NVALORC-NVALPED+nValPre //Adicionado o valor da SC atual pq o sistema ja liberou na SC1 e entra na query duplicado o valor da SC corrente
    CMSG    := "Natureza: "+ alltrim(CNATDEB)+" - "+POSICIONE("CV0",1,XFILIAL("CV0")+"05"+CNATDEB,"CV0_DESC")+CHR(13)+CHR(10)+CHR(13)+CHR(10)+"Budget Mês "+CVALTOCHAR(MESATU)+" : "+TRANSFORM(NVALORC,"@E 999,999,999.99")+CHR(13)+CHR(10)+CHR(13)+CHR(10)+"Valor Utilizado no Mês "+CVALTOCHAR(MESATU)+" : "+TRANSFORM(NVALPED,"@E 999,999,999.99")+CHR(13)+CHR(10)+CHR(13)+CHR(10)+"Saldo Atual no Mês  "+CVALTOCHAR(MESATU)+" : "+TRANSFORM(NSALDO,"@E 999,999,999.99")+CHR(13)+CHR(10)+CHR(13)+CHR(10)
   
    AVISO("Orcamento Mensal","Abaixo os valores referente ao Bugdet Mensal"+CHR(13)+CHR(10)+CHR(13)+CHR(10)+CMSG,{"OK"},3)
    lAviso := .F.

   If NSALDO <= 0 .AND. !__cUserID $ GetMV("ZZ_USRAPSC")
        AVISO("Orcamento Mensal","Solicitação ficará Bloqueada por falta de Budget, falar com financeiro!"+CHR(13)+CHR(10)+CHR(13)+CHR(10)+CMSG,{"OK"},3)
        cAprov  := 'B'
        nOpca   := 2
    EndIf

    If nValPre > nvalSC .and. !__cUserID $ GetMV("ZZ_USRAPSC")
        AVISO("Orcamento Mensal","Solicitação ficará Bloqueada devido valor previsto acima do permitido, falar com financeiro!"+CHR(13)+CHR(10)+CHR(13)+CHR(10)+CMSG,{"OK"},3)
        cAprov  := 'B'
        nOpca   := 2
    EndIf

    cUsrSol   := UsrFullName(cSoli)
    xcMens	:=	'<html><head> '
    xcMens	+=	'<meta http-equiv="Content-Language" content="pt-br"> '
    xcMens	+=	'<meta http-equiv="Content-Type" content="text/html; charset=windows-1252"> '
    xcMens	+=	'<title>Solicitação de Compras '+Iif(nOpca==1,"Aprovada","Reprovada")+'</title> '
    xcMens	+=	'</head><body>

    If nOpca == 1
        xcMens	+=	'<p style="text-align: left;">Nova Solicitação de Compras: '+nNumSC+' incluída, solicitante:'+Alltrim(cUsrSol)+'&nbsp;</p> '
    Else
        xcMens	+=	'<p style="text-align: left;">Solicitação de Compras: '+nNumSC+' Solicitante:'+Alltrim(cUsrSol)+'&nbsp;</p>'
    Endif

    xcMens	+=	'<div style="color: rgb(34, 34, 34); font-family: arial, sans-serif; font-size: 13px; font-style: normal; font-variant: normal; font-weight: normal; letter-spacing: normal; line-height: normal; orphans: auto; text-indent: 0px; text-transform: none; white-space: normal; widows: auto; word-spacing: 0px; -webkit-text-stroke-width: 0px; background-color: rgb(255, 255, 255); text-align: center;"> '

    If nOpca == 1
        xcMens	+=	'<p style="text-align: left;">solicitação acima foi aprovada, favor dar andamento na compra .</p> '
    Else
        xcMens	+=	'<p style="text-align: left;">solicitação acima foi reprovada, favor falar com supervisor .</p> '
    EndIf

    //xcMens	+=	'	<p style="text-align: left;">Budget Mês '+Transform(nValOrc,"999,999,999.9999")+'.</p> '
    ///xcMens	+=	'	<p style="text-align: left;">Valor Utilizado no Mês: '+Transform(nValPed,"999,999,999.9999")+'.</p> '
    //xcMens	+=	'	<p style="text-align: left;">Saldo Atual: '+Transform(nSaldo,"999,999,999.9999")+'.</p> '
    xcMens	+=	'	<p>&nbsp;</p> '
    xcMens	+=	'	<p style="text-align: left;">Atenciosamente, &nbsp;</p> '
    //xcMens	+=	'	<p style="text-align: left;">Departamento Financeiro &nbsp;</p> '
    xcMens	+=	'<p style="text-align: left"> '
    xcMens	+=	'<img border="0" src=http://plasticosmb.com.br/2009/img/images/png/logo.png></p>'
    xcMens	+=	'</body></html> '
    If !EMPTY( xcMail )
        U_MBEnvMail(xcAsst,xcMail,xcCco,xcMens,xcPath)
    EndIf
EndIf

begin transaction
    SC1->( DbSeek( xFilial("SC1") + nNumSC))
    while SC1->C1_FILIAL = xFilial("SC1") .and. SC1->C1_NUM = nNumSC .and. ! SC1->( Eof())

        RecLock("SC1", .f.)
            SC1->C1_XDTAPRO := ddatabase
            SC1->C1_APROV   := cAprov
        MsUnlock()

        SC1->(DbSkip())
    end
End transaction

RestArea( aAreaSC1)
RestArea( aArea)

Return
