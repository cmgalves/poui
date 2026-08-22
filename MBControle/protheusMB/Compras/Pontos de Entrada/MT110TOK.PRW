#include "totvs.ch""

User function MT110TOK()

local AAREA := GETAREA()
local _NPOSSOL,_NPOSENT,_NPOSITE,_NPOSNAT
local LRETORNO :=  .T. 
local CQUERY := ""
local CQUERY2 := ""
local CQUERY3 := ""
local NMES := MONTH(DA110DATA)
local NANO := YEAR(DA110DATA)
local NVALPED := 0
local NVALORC := 0
local NSALDO := 0
local NPERC := 0
local NVALORCANO := 0
local XCMENS := ""
local XCASST := "Orcamento Compras"
local XCMAIL := ""
local XCCCO := ""
local XCPATH := ""
local LENV :=  .F. 
local CUSRSOL := USRFULLNAME(__CUSERID)
local MESATU := MONTH(DDATABASE)
local NANOATU := YEAR(DDATABASE)

if (INCLUI) .or. (ALTERA)
    _NPOSSOL := ASCAN(AHEADER,{|X| alltrim(X[2])=="C1_USER"})
    _NPOSENT := ASCAN(AHEADER,{|X| alltrim(X[2])=="C1_DATPRF"})
    _NPOSITE := ASCAN(AHEADER,{|X| alltrim(X[2])=="C1_ITEM"})
    _NPOSNAT := ASCAN(AHEADER,{|X| alltrim(X[2])=="C1_EC05DB"})
    _NPOSVALPRE := ASCAN(AHEADER,{|X| alltrim(X[2])=="C1_XVALPRE"})
    _NPOSDATE := ASCAN(AHEADER,{|X| alltrim(X[2])=="C1_DATPRF"})
    CNATDEB := ACOLS[1][_NPOSNAT]
    MESATU  := MONTH(ACOLS[1][_NPOSDATE])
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
    
    NSALDO := NVALORC-NVALPED
    CMSG := "Natureza: "+ alltrim(CNATDEB)+" - "+POSICIONE("CV0",1,XFILIAL("CV0")+"05"+CNATDEB,"CV0_DESC")+CHR(13)+CHR(10)+CHR(13)+CHR(10)+"Budget Mês "+CVALTOCHAR(MESATU)+" : "+TRANSFORM(NVALORC,"@E 999,999,999.99")+CHR(13)+CHR(10)+CHR(13)+CHR(10)+"Valor Utilizado no Mês "+CVALTOCHAR(MESATU)+" : "+TRANSFORM(NVALPED,"@E 999,999,999.99")+CHR(13)+CHR(10)+CHR(13)+CHR(10)+"Saldo Atual no Mês  "+CVALTOCHAR(MESATU)+" : "+TRANSFORM(NSALDO,"@E 999,999,999.99")+CHR(13)+CHR(10)+CHR(13)+CHR(10)
             AVISO("Orcamento Mensal","Abaixo os valores referente ao Bugdet Mensal"+CHR(13)+CHR(10)+CHR(13)+CHR(10)+CMSG,{"OK"},3)
    if NVALPED==0
        NVALPED := 1
    endif
    NPERC :=  round(((NVALPED) / (NVALORC)) * (100),0)
    if NPERC>=50
        LENV :=  .T. 
    endif
    
    dbselectarea("CV0")
    DBSETORDER(1)
    DBSEEK(XFILIAL("CV0")+"05"+CNATDEB)
    
    if NPERC>=50 .and. NPERC<70
        XCMAIL := CV0->CV0_XEMAIL
    elseif NPERC>=70 .and. NPERC<90
        XCMAIL := "fin01@plasticosmb.com.br,"+CV0->CV0_XEMAIL
    elseif NPERC>=90
        XCMAIL := "dir01@plasticosmb.com.br,fin01@plasticosmb.com.br,"+CV0->CV0_XEMAIL
    endif
    XCMENS := "<html><head> "
    XCMENS += '<meta http-equiv="Content-Language" content="pt-br"> '
    XCMENS += '<meta http-equiv="Content-Type" content="text/html; charset=windows-1252"> '
    XCMENS += "<title>Orçamento Compras</title> "
    XCMENS += "</head><body>"
    XCMENS += '<p style="text-align: left;">Solicitação de Compras: '+CA110NUM+" Solicitante:"+ alltrim(CUSRSOL)+"&nbsp;</p> "
    XCMENS += '<div style="color: rgb(34, 34, 34); font-family: arial, sans-serif; font-size: 13px; font-style: normal; font-variant: normal; font-weight: normal; letter-spacing: normal; line-height: normal; orphans: auto; text-indent: 0px; text-transform: none; white-space: normal; widows: auto; word-spacing: 0px; -webkit-text-stroke-width: 0px; background-color: rgb(255, 255, 255); text-align: center;"> '
    XCMENS += '	<p style="text-align: left;">Natureza '+ alltrim(CNATDEB)+" - "+POSICIONE("CV0",1,XFILIAL("CV0")+"05"+CNATDEB,"CV0_DESC")+" com budget em "+TRANSFORM(NPERC,"999.99")+"% .</p> "
    XCMENS += '	<p style="text-align: left;">Budget Anual: '+TRANSFORM(NVALORCANO,"@E 999,999,999.99")+".</p> "
    XCMENS += '	<p style="text-align: left;">Budget Mês '+CVALTOCHAR(MESATU)+" : "+TRANSFORM(NVALORC,"999,999,999.9999")+".</p> "
    XCMENS += '	<p style="text-align: left;">Valor Utilizado no Mês '+CVALTOCHAR(MESATU)+" : "+TRANSFORM(NVALPED,"999,999,999.9999")+".</p> "
    XCMENS += '	<p style="text-align: left;">Saldo Atual Mês '+CVALTOCHAR(MESATU)+" : "+TRANSFORM(NSALDO,"999,999,999.9999")+".</p> "
    XCMENS += "	<p>&nbsp;</p> "
    XCMENS += '	<p style="text-align: left;">Atenciosamente, &nbsp;</p> '
    XCMENS += '	<p style="text-align: left;">Departamento Financeiro &nbsp;</p> '
    XCMENS += '<p style="text-align: left"> '
    XCMENS += '<img border="0" src="http://plasticosmb.com.br/2009/img/images/png/logo.png></p> '
    XCMENS += "</body></html> "
    
    if LENV
        U_MBENVMAIL(XCASST,XCMAIL,XCCCO,XCMENS,XCPATH)
    endif
endif
RESTAREA(AAREA)
return LRETORNO
