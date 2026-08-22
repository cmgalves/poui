#include "protheus.ch"
#include "topconn.ch"

//Consulta o saldo da Natureza Financeira de um Período
User Function CONSLDNAT()
Local aArea     := GetArea()
Local cQuery    := ""
local CUSER     := RETCODUSR()
Local aParamBox := {}
Local aRet    	:= {}

Local aMes      := {}
Local lPode     := .F.
Local nMes1     := nMes2 := nMes3 := nMes4 := nMes5 := nMes6 := nMes7 := nMes8 := nMes9 := nMes10 := nMes11 := nMes12 := 0
Local nMes1SC   := nMes2SC := nMes3SC := nMes4SC := nMes5SC := nMes6SC := nMes7SC := nMes8SC := nMes9SC := nMes10SC := nMes11SC := nMes12SC := 0
Local nMes1PC   := nMes2PC := nMes3PC := nMes4PC := nMes5PC := nMes6PC := nMes7PC := nMes8PC := nMes9PC := nMes10PC := nMes11PC := nMes12PC := 0
Local nOrc1     := nOrc2 := nOrc3 := nOrc4 := nOrc5 := nOrc6 := nOrc7 := nOrc8 := nOrc9 := nOrc10 := nOrc11 := nOrc12 := 0
Local nSaldo1   := nSaldo2 := nSaldo3 := nSaldo4 := nSaldo5 := nSaldo6 := nSaldo7 := nSaldo8 := nSaldo9 := nSaldo10 := nSaldo11 := nSaldo12 := 0
Local nSaldoAC1 := nSaldoAC2 := nSaldoAC3 := nSaldoAC4 := nSaldoAC5 := nSaldoAC6 := nSaldoAC7 := nSaldoAC8 := nSaldoAC9 := nSaldoAC10 := nSaldoAC11 := nSaldoAC12 := 0


Private _cAno   := ""
Private aCols   := {}
Private aStru   := {}

Private oDlg
Private cNat		:= Space(3)
Private oDesc
Private oGetDB

aMes := {	OemToansi(""),;
            OemToansi("JAN"),;
            OemToansi("FEV"),;
            OemToansi("MAR"),;
            OemToansi("ABR"),;
            OemToansi("MAI"),;
            OemToansi("JUN"),;
    		OemToansi("JUL"),;
            OemToansi("AGO"),;
            OemToansi("SET"),;
            OemToansi("OUT"),;
            OemToansi("NOV"),;
            OemToansi("DEZ")}

Aadd( aStru,{ "Jan"     , "C", 03, 0 })
Aadd( aStru,{ "Fev"     , "C", 03, 0 })
Aadd( aStru,{ "Mar"     , "C", 03, 0 }) 
Aadd( aStru,{ "Abr"     , "C", 03, 0 })
Aadd( aStru,{ "Mai"     , "C", 03, 0 })
Aadd( aStru,{ "Jun"     , "C", 03, 0 })
Aadd( aStru,{ "Jul"     , "C", 03, 0 })
Aadd( aStru,{ "Ago"     , "C", 03, 0 })
Aadd( aStru,{ "Set"     , "C", 03, 0 })
Aadd( aStru,{ "Out"     , "C", 03, 0 })
Aadd( aStru,{ "Nov"     , "C", 03, 0 })
Aadd( aStru,{ "Dez"     , "C", 03, 0 })

Aadd( aStru,{ "ValorPed", "N", 12, 2 })
Aadd( aStru,{ "ValorNF",  "N", 12, 2 })
Aadd( aStru,{ "ValorOrc", "N", 12, 2 })
Aadd( aStru,{ "SaldoMes", "N", 12, 2 })
Aadd( aStru,{ "SaldoAC" , "N", 12, 2 })
Aadd( aStru,{ "DEL"     , "L", 01, 0 })
/*
// Cria arquivo temporario para GetDados
aAdd ( aHeader, { "Natureza"	, "Natureza"	, "@!"						, 03, 0, ""	, "", "C","", "" } )
aAdd ( aHeader, { "Mes"     	, "Mes"		    , "@!"						, 03, 0, ""	, "", "C","", "" } )
aAdd ( aHeader, { "ValorPed"	, "ValorPed"	, ""					    , 12, 2, "" , "", "N","", "" } )
aAdd ( aHeader, { "ValorOrc"	, "ValorOrc"	, ""					    , 12, 2, "" , "", "N","", "" } )
aAdd ( aHeader, { "Saldo"		, "Saldo"	    , ""					    , 12, 2, "" , "", "N","", "" } )


//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Cria arquivo de Trabalho   ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
If(oTmp <> NIL)
	oTmp:Delete()
	oTmp := NIL
EndIf
oTmp := FWTemporaryTable():New("TMP_SLD")  
oTmp:SetFields(aStru) 
oTmp:AddIndex("1", {aStru[1][1],aStru[2][1]})
//------------------
//Criação da tabela temporaria
//------------------
oTmp:Create()  
DBSELECTAREA("TMP_SLD")  
*/
aAdd(aParamBox,{1,"Informe o Ano:",Space(04),"","","","",0,.T.})
aAdd(aParamBox,{1,"Informe a Natureza:",Space(03),"","","","",0,.t.})
//aAdd(aParamBox,{1,"Produto Destino?",Space(TamSX3('B1_COD')[01]),"","","SB1","",0,.F.})

If ParamBox(aParamBox,"",@aRet)
	_cAno	:= aRet[1]	
    cNat    := aRet[2]	
Else
	Return (.T.)
Endif   

dbselectarea("DBK")
if DBSEEK(XFILIAL("DBK")+CUSER)
    while DBK->DBK_FILIAL+DBK->DBK_USER==XFILIAL("DBK")+CUSER
        //CFILTRO += " ' "+Alltrim(DBK->DBK_EC05DB)+" ', "
        If cNat == Alltrim(DBK->DBK_EC05DB)
            lPode := .T.
        EndIf
    DBSKIP()
    END
EndIf

If !lPode
    MSGALERT( "Voce não pode consultar essa natureza", "Erro" )
    RestArea(aArea)
    RETURN
EndIf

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
CQUERY += " E2_EMISSAO BETWEEN '"+_cAno+"0101' AND '"+Dtos(Date())+"' "
CQUERY += " AND E2.D_E_L_E_T_ = '' "
//CQUERY += " AND E2_TIPO NOT IN ('TX','ADI','FOL','131','IPE','RES','FGT','PA') "
CQUERY += " AND E2_TIPO NOT IN ('TX','ADI','131','IPE','RES','FGT','PA') "
//CQUERY += " AND E2_PREFIXO <> 'GPE' "
CQUERY += " AND E2_MULTNAT <> '1' "
CQUERY += " AND ED_EC05DB = '"+ alltrim(cNat)+"' "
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
CQUERY += " AND E2_EMISSAO BETWEEN '"+_cAno+"0101' AND '"+Dtos(Date())+"' "
//CQUERY += " AND E2_TIPO NOT IN ('TX','ADI','FOL','131','IPE','RES','FGT','PA') "
CQUERY += " AND E2_TIPO NOT IN ('TX','ADI','131','IPE','RES','FGT','PA') "
//CQUERY += " AND E2_PREFIXO <> 'GPE' "
CQUERY += " INNER JOIN "+RETSQLNAME("SED")+" ED ON " 
CQUERY += " ED_CODIGO = EV_NATUREZ "
CQUERY += " AND ED.D_E_L_E_T_ = '' "
CQUERY += " AND ED_EC05DB <> '' "
CQUERY += " WHERE "
CQUERY += " EV.D_E_L_E_T_ = '' "
CQUERY += " AND ED_EC05DB = '"+ alltrim(cNat)+"' "
CQUERY += " GROUP BY MONTH(E2_EMISSAO),ED_EC05DB "
CQUERY += " ORDER BY NATORC, Mes "
CQUERY := CHANGEQUERY(CQUERY)
DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,CQUERY),"TRB1", .F. , .T. )
dbselectarea("TRB1")
TRB1->(DbGotop())
cMes := TRB1->Mes
nVal := 0
While TRB1->(!Eof())

    Do case 
        Case TRB1->Mes == 1
            nMes1 += TRB1->VALOR
        Case TRB1->Mes == 2
            nMes2 += TRB1->VALOR
        Case TRB1->Mes == 3
            nMes3 += TRB1->VALOR
        Case TRB1->Mes == 4
            nMes4 += TRB1->VALOR
        Case TRB1->Mes == 5
            nMes5 += TRB1->VALOR
        Case TRB1->Mes == 6
            nMes6 += TRB1->VALOR
        Case TRB1->Mes == 7
            nMes7 += TRB1->VALOR
        Case TRB1->Mes == 8
            nMes8 += TRB1->VALOR
        Case TRB1->Mes == 9
            nMes9 += TRB1->VALOR
        Case TRB1->Mes == 10
            nMes10 += TRB1->VALOR
        Case TRB1->Mes == 11
            nMes11 += TRB1->VALOR
        Case TRB1->Mes == 12
            nMes12 += TRB1->VALOR
    EndCase
TRB1->(DBskip())
End
TRB1->(DBCLOSEAREA())

CQUERY2 := " SELECT "
CQUERY2 += " CV1_PERIOD,"
CQUERY2 += " CV1_VALOR,"
CQUERY2 += " CV1_E05INI"
CQUERY2 += " FROM "+RETSQLNAME("CV1")+" CV1 "
CQUERY2 += " WHERE CV1_E05INI = '"+ alltrim(cNat)+"' "
CQUERY2 += " AND D_E_L_E_T_ = ''"
CQUERY2 += " AND CV1_DTINI >= '"+_cAno+"0101' " 
//CQUERY2 += " AND CV1_DTFIM <= '"+Dtos(Date())+"' "
DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,CQUERY2),"TRB2", .F. , .T. )
dbselectarea("TRB2")
DBGOTOP()
While TRB2->(!EOF())
    Do case 
        Case TRB2->CV1_PERIOD == "01"
            nOrc1 += TRB2->CV1_VALOR
        Case TRB2->CV1_PERIOD == "02"
            nOrc2 += TRB2->CV1_VALOR
        Case TRB2->CV1_PERIOD == "03"
            nOrc3 += TRB2->CV1_VALOR
        Case TRB2->CV1_PERIOD == "04"
            nOrc4 += TRB2->CV1_VALOR
        Case TRB2->CV1_PERIOD == "05"
            nOrc5 += TRB2->CV1_VALOR
        Case TRB2->CV1_PERIOD == "06"
            nOrc6 += TRB2->CV1_VALOR
        Case TRB2->CV1_PERIOD == "07"
            nOrc7 += TRB2->CV1_VALOR
        Case TRB2->CV1_PERIOD == "08"
            nOrc8 += TRB2->CV1_VALOR
        Case TRB2->CV1_PERIOD == "09"
            nOrc9 += TRB2->CV1_VALOR
        Case TRB2->CV1_PERIOD == "10"
            nOrc10 += TRB2->CV1_VALOR
        Case TRB2->CV1_PERIOD == "11"
            nOrc11 += TRB2->CV1_VALOR
        Case TRB2->CV1_PERIOD == "12"
            nOrc12 += TRB2->CV1_VALOR
    EndCase
TRB2->(DBskip())
END
TRB2->(DBCLOSEAREA())

If alltrim(cNat) == 'DCO'       
    CQUERY := " SELECT "
    CQUERY += " SUM(D2_VALBRUT) AS 'VALOR',"
    CQUERY += " MONTH(D2_EMISSAO) AS Mes "
    CQUERY += " FROM "+RETSQLNAME("SD2")+" D2 "
    CQUERY += " WHERE "
    CQUERY += " D2_EMISSAO BETWEEN '"+_cAno+"0101' AND '"+Dtos(Date())+"' "
    CQUERY += " AND D2.D_E_L_E_T_ = '' "
    CQUERY += " AND D2_CF IN ('5910','6910') 
    CQUERY += " GROUP BY MONTH(D2_EMISSAO) "
    CQUERY := CHANGEQUERY(CQUERY)
    DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,CQUERY),"TRB3", .F. , .T. )
    dbselectarea("TRB3")
    TRB3->(DbGotop())
    While TRB3->(!EOF())
      Do case 
        Case TRB3->Mes == 1
            nMes1 += TRB3->VALOR
        Case TRB3->Mes == 2
            nMes2 += TRB3->VALOR
        Case TRB3->Mes == 3
            nMes3 += TRB3->VALOR
        Case TRB3->Mes == 4
            nMes4 += TRB3->VALOR
        Case TRB3->Mes == 5
            nMes5 += TRB3->VALOR
        Case TRB3->Mes == 6
            nMes6 += TRB3->VALOR
        Case TRB3->Mes == 7
            nMes7 += TRB3->VALOR
        Case TRB3->Mes == 8
            nMes8 += TRB3->VALOR
        Case TRB3->Mes == 9
            nMes9 += TRB3->VALOR
        Case TRB3->Mes == 10
            nMes10 += TRB3->VALOR
        Case TRB3->Mes == 11
            nMes11 += TRB3->VALOR
        Case TRB3->Mes == 12
            nMes12 += TRB3->VALOR
    EndCase
        TRB3->(DBskip())
    End
    TRB3->(DBCLOSEAREA())
EndIf


CQUERY := " SELECT SUM(C1_XVALPRE) AS TOTPED, MONTH(C1_DATPRF) AS Mes "
CQUERY += " FROM "+RETSQLNAME("SC1")+" SC1 "
CQUERY += " WHERE SC1.D_E_L_E_T_ = ' ' "
CQUERY += " AND C1_FILIAL = '"+XFILIAL("SC1")+"' "
CQUERY += " AND C1_RESIDUO <> 'S' "
CQUERY += " AND C1_APROV <> 'B' "
CQUERY += " AND C1_DATPRF >= '"+_cAno+"0101' " 
CQUERY += " AND C1_EC05DB = '"+ alltrim(cNat)+"' "
CQUERY += " AND C1_QUANT > C1_QUJE "
CQUERY += " GROUP BY MONTH(C1_DATPRF) "
CQUERY := CHANGEQUERY(CQUERY)
DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,cQuery),"TRB4", .F. , .T. )
dbselectarea("TRB4")
DBGOTOP()
dbselectarea("TRB4")
TRB4->(DbGotop())
While TRB4->(!EOF())
   Do case 
        Case TRB4->Mes == 1
            nMes1SC += TRB4->TOTPED
        Case TRB4->Mes == 2
            nMes2SC += TRB4->TOTPED
        Case TRB4->Mes == 3
            nMes3SC += TRB4->TOTPED
        Case TRB4->Mes == 4
            nMes4SC += TRB4->TOTPED
        Case TRB4->Mes == 5
            nMes5SC += TRB4->TOTPED
        Case TRB4->Mes == 6
            nMes6SC += TRB4->TOTPED
        Case TRB4->Mes == 7
            nMes7SC += TRB4->TOTPED
        Case TRB4->Mes == 8
            nMes8SC += TRB4->TOTPED
        Case TRB4->Mes == 9
            nMes9SC += TRB4->TOTPED
        Case TRB4->Mes == 10
            nMes10SC += TRB4->TOTPED
        Case TRB4->Mes == 11
            nMes11SC += TRB4->TOTPED
        Case TRB4->Mes == 12
            nMes12SC += TRB4->TOTPED
    EndCase
    TRB4->(!DbSkip())
End
TRB4->(DBCLOSEAREA())


CQUERY := " SELECT SUM(C7_TOTAL) AS TOTPED, MONTH(C7_DATPRF) AS Mes "
CQUERY += " FROM "+RETSQLNAME("SC7")+" SC7 "
CQUERY += " WHERE SC7.D_E_L_E_T_ = ' ' "
CQUERY += " AND C7_FILIAL = '"+XFILIAL("SC7")+"' "
CQUERY += " AND C7_RESIDUO <> 'S' "
//CQUERY += " AND C1_APROV <> 'B' "
CQUERY += " AND C7_DATPRF >= '"+_cAno+"0101' " 
CQUERY += " AND C7_EC05DB = '"+ alltrim(cNat)+"' "
CQUERY += " AND C7_QUANT > C7_QUJE "
CQUERY += " GROUP BY MONTH(C7_DATPRF) "
CQUERY := CHANGEQUERY(CQUERY)
DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,cQuery),"TRB5", .F. , .T. )
dbselectarea("TRB5")
DBGOTOP()
dbselectarea("TRB5")
TRB5->(DbGotop())
While TRB5->(!EOF())
   Do case 
        Case TRB5->Mes == 1
            nMes1PC += TRB5->TOTPED
        Case TRB5->Mes == 2
            nMes2PC += TRB5->TOTPED
        Case TRB5->Mes == 3
            nMes3PC += TRB5->TOTPED
        Case TRB5->Mes == 4
            nMes4PC += TRB5->TOTPED
        Case TRB5->Mes == 5
            nMes5PC += TRB5->TOTPED
        Case TRB5->Mes == 6
            nMes6PC += TRB5->TOTPED
        Case TRB5->Mes == 7
            nMes7PC += TRB5->TOTPED
        Case TRB5->Mes == 8
            nMes8PC += TRB5->TOTPED
        Case TRB5->Mes == 9
            nMes9PC += TRB5->TOTPED
        Case TRB5->Mes == 10
            nMes10PC += TRB5->TOTPED
        Case TRB5->Mes == 11
            nMes11PC += TRB5->TOTPED
        Case TRB5->Mes == 12
            nMes12PC += TRB5->TOTPED
    EndCase
    TRB5->(!DbSkip())
End
TRB5->(DBCLOSEAREA())

nSaldo1 := nOrc1 - nMes1 - nMes1SC - nMes1PC
nSaldo2 := nOrc2 - nMes2 - nMes2SC - nMes2PC
nSaldo3 := nOrc3 - nMes3 - nMes3SC - nMes3PC
nSaldo4 := nOrc4 - nMes4 - nMes4SC - nMes4PC
nSaldo5 := nOrc5 - nMes5 - nMes5SC - nMes5PC
nSaldo6 := nOrc6 - nMes6 - nMes6SC - nMes6PC
nSaldo7 := nOrc7 - nMes7 - nMes7SC - nMes7PC
nSaldo8 := nOrc8 - nMes8 - nMes8SC - nMes8PC
nSaldo9 := nOrc9 - nMes9 - nMes9SC - nMes9PC
nSaldo10 := nOrc10 - nMes10 - nMes10SC - nMes10PC
nSaldo11 := nOrc11 - nMes11 - nMes11SC - nMes11PC
nSaldo12 := nOrc12 - nMes12 - nMes12SC - nMes12PC
nSaldoAC1 := nSaldo1
nSaldoAC2 := nSaldoAC1 + nSaldo2
nSaldoAC3 := nSaldoAC2 + nSaldo3
nSaldoAC4 := nSaldoAC3 + nSaldo4
nSaldoAC5 := nSaldoAC4 + nSaldo5
nSaldoAC6 := nSaldoAC5 + nSaldo6
nSaldoAC7 := nSaldoAC6 + nSaldo7
nSaldoAC8 := nSaldoAC7 + nSaldo8
nSaldoAC9 := nSaldoAC8 + nSaldo9
nSaldoAC10 := nSaldoAC9 + nSaldo10
nSaldoAC11 := nSaldoAC10 + nSaldo11
nSaldoAC12 := nSaldoAC11 + nSaldo12


AADD(aCols,{"Orçado",nOrc1,nOrc2,nOrc3,nOrc4,nOrc5,nOrc6,nOrc7,nOrc8,nOrc9,nOrc10,nOrc11,nOrc12})
AADD(aCols,{"Solicitacoes",nMes1SC,nMes2SC,nMes3SC,nMes4SC,nMes5SC,nMes6SC,nMes7SC,nMes8SC,nMes9SC,nMes10SC,nMes11SC,nMes12SC})
AADD(aCols,{"Pedido Compra",nMes1PC,nMes2PC,nMes3PC,nMes4PC,nMes5PC,nMes6PC,nMes7PC,nMes8PC,nMes9PC,nMes10PC,nMes11PC,nMes12PC})
AADD(aCols,{"Nota Fiscal",nMes1,nMes2,nMes3,nMes4,nMes5,nMes6,nMes7,nMes8,nMes9,nMes10,nMes11,nMes12})
AADD(aCols,{"SaldoMes",nSaldo1,nSaldo2,nSaldo3,nSaldo4,nSaldo5,nSaldo6,nSaldo7,nSaldo8,nSaldo9,nSaldo10,nSaldo11,nSaldo12})
AADD(aCols,{"SaldoAC",nSaldoAC1,nSaldoAC2,nSaldoAC3,nSaldoAC4,nSaldoAC5,nSaldoAC6,nSaldoAC7,nSaldoAC8,nSaldoAC9,nSaldoAC10,nSaldoAC11,nSaldoAC12})

// Cria arquivo temporario
//For nX := 1 To Len(aHeader)
//	aAdd ( aArq, { aHeader[nX][2], aHeader[nX][8], aHeader[nX][4], aHeader[nX][5], .F. } )
//Next

//cArq := CriaTrab( aArq, .T. )
//dbUseArea( .T.,,cArq, "TMP_SLD")

DEFINE FONT oFont1 NAME "Arial" SIZE 0,-12
DEFINE FONT oFont2 NAME "Arial" SIZE 0,-14 BOLD

    //DEFINE MSDIALOG oDlg FROM	0,0 TO 310,520 TITLE "Saldo Por Natureza" OF oMainWnd
    //DEFINE MSDIALOG oDlg FROM	09,0 TO 30,85 TITLE cCadastro OF oMainWnd
    DEFINE MSDIALOG oDlg FROM	09,0 TO 25,130 TITLE "Saldo Por Natureza" OF oMainWnd
	@ 002,005 SAY "Natureza:" SIZE 025,07 OF oDlg PIXEL //"Nome"
	@ 010,005 MSGET cNat     SIZE 070,09 WHEN .F. OF oDlg PIXEL
    @ 002,105 SAY "Ano:" SIZE 025,07 OF oDlg PIXEL //"Nome"
	@ 010,105 MSGET _cAno     SIZE 050,09 WHEN .F. OF oDlg PIXEL
    //@ 002,205 SAY "Exportar Excel:" SIZE 025,07 OF oDlg PIXEL //"Nome"
	oBtn := TButton() :New(010,205,'Exportar Excel',oDlg,{|| Expxls() },60,10,,,,.T.)  
    oBtn := TButton() :New(010,405,'Fechar',oDlg,{|| oDlg:End() },40,10,,,,.T.)  

    //@ 001,002 TO 043, 267 OF oDlg	PIXEL
    //@ 130,002 TO 154, 114 OF oDlg	PIXEL
	//@ 130,121 TO 154, 267 OF oDlg	PIXEL

    oLbx := RDListBox(1.7, .4, 480, 80, aCols, aMes)
    //oLbx := RDListBox(3.5, .42, 264, 70, aCols, aMes)   
    //oLbx := RDListBox(3.5, .42, 264, 70, aCols, aHeader,{38,51,51,11,50,63})   
    ACTIVATE DIALOG oDlg CENTERED


/*
DEFINE MSDIALOG oDlg TITLE "Saldo Por Natureza" From 0,0 To 600, 800 PIXEL of oMainWnd

	    //MsGetDB(): New ( < nTop>, < nLeft>, < nBottom>, < nRight>, < nOpc>, [ cLinhaOk], [ cTudoOk], [ cIniCpos], [ lDelete], [ aAlter], [ nFreeze], [ lEmpty], [ uPar1], < cTRB>, [ cFieldOk], [ uPar2], [ lAppend], [ oWnd], [ lDisparos], [ uPar3], [ cDelOk], [ cSuperDel] ) --> oObj
    oGetDB := MSGETDB():NEW(070, 020, 200, 380, 2,,,, .F.,,,,,"TRB",,,,oDlg,,.F.)
    
//	DEFINE sButton oBut1 From 250, 250 PIXEL Type 1 Enable of oDlg Action {|| Atualiza() }
	DEFINE sButton oBut2 From 250, 280 PIXEL Type 2 Enable of oDlg Action {|| oDlg:End() }                 
	
ACTIVATE MSDIALOG oDlg CENTERED
*/
RestArea(aArea)
Return

Static Function Expxls()
Local oFWMsExcel
Local oExcel
Local  CQUERY       := ""
Local aItens        := {}
local CUSER         := RETCODUSR()
Local aParamBox := {}
Local aRet    	:= {}
Local cImpAllNat   := "2"
Local cUsersNat    := GetMV("MB_SLDNAT") //Usuários que podem gerar de todas naturezas
Local cDirSrv      := "tmpxls\"
Local cArquivo     := "saldoNat" + cNat + ;
                  SUBSTR(Time(),1,2) + SUBSTR(Time(),4,2) + SUBSTR(Time(),7,2) + ".xml"
Local cWebArq := "C:\TEMP"+cArquivo  // ESTE É O IMPORTANTE


If CUSER $ cUsersNat
    aAdd(aParamBox,{2,"Gerar de TODAS Naturezas?",1,{"1=Sim","2=Nao"},50,"",.T.})
    //aAdd(aParamBox,{1,"Informe a Natureza:",Space(03),"","","","",0,.t.})
    //aAdd(aParamBox,{1,"Produto Destino?",Space(TamSX3('B1_COD')[01]),"","","SB1","",0,.F.})

    If ParamBox(aParamBox,"",@aRet)
        cImpAllNat	:= CVALTOCHAR(aRet[1])  
    Else
        Return (.T.)
    Endif   
EndIf
/*
If !ApOleClient('MsExcel')
	MsgStop( 'MsExcel nao instalado')
	Return
EndIf   
*/
//Criando o objeto que irá gerar o conteúdo do Excel
oFWMsExcel := FWMSExcel():New()
 //Aba 01
oFWMsExcel:AddworkSheet("Dados") //Não utilizar número junto com sinal de menos. Ex.: 1-
//Criando a Tabela
oFWMsExcel:AddTable("Dados","Valores Por Natureza")
//Criando Colunas Codigo de formatação ( 1-General,2-Number,3-Monetário,4-DateTime )
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Mes",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Doc",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Serie",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Tipo",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","CodCliFor",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","LojaCliFor",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Nome",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Emissao",1,1) //4 = DATA
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Natureza",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Valor",3,3) //3 = Valor com R$
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Dt.DigNF",1,1) //1 - Texto
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Pedido",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Produto",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Descr.",1,1) //1 = Modo Texto
oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Obs",1,1) //1 = Modo Texto
//oFWMsExcel:AddColumn("Dados","Valores Por Natureza","Col2",2,2) //2 = Valor sem R$

CQUERY := " SELECT "
//CQUERY += " SUM(E2_VALOR) AS 'VALOR',"
CQUERY += " E2_VALOR AS 'VALOR',"
CQUERY += " MONTH(E2_EMISSAO) AS Mes,"
CQUERY += " E2_NUM AS 'DOC',"
CQUERY += " E2_PREFIXO AS 'SERIE',"
CQUERY += " E2_TIPO AS 'TIPO',"
CQUERY += " E2_FORNECE AS 'CODCLIFOR',"
CQUERY += " E2_LOJA AS 'LOJACLIFOR',"
CQUERY += " E2_NOMFOR AS 'NOME',"
CQUERY += " E2_EMISSAO AS 'EMISSAO',"
CQUERY += " ED_EC05DB AS 'NATORC', "
CQUERY += " D1_DTDIGIT AS 'DIGITNFE', D1_PEDIDO AS 'PEDIDO' "
CQUERY += " FROM "+RETSQLNAME("SE2")+" E2 "
CQUERY += " INNER JOIN "+RETSQLNAME("SED")+" ED ON "
CQUERY += " E2_NATUREZ = ED_CODIGO "
CQUERY += " AND ED.D_E_L_E_T_ = '' "
CQUERY += " AND ED_EC05DB <> '' "
CQUERY += " LEFT JOIN "+RETSQLNAME("SD1")+" D1 ON "
CQUERY += " E2_NUM = D1_DOC
CQUERY += " AND E2_PREFIXO = D1_SERIE
CQUERY += " AND E2_FORNECE = D1_FORNECE
CQUERY += " AND E2_LOJA = D1_LOJA
CQUERY += " AND D1.D_E_L_E_T_ = ''
CQUERY += " AND D1_ITEM = '0001'
CQUERY += " WHERE "
//CQUERY += " E2_EMISSAO BETWEEN '"+_cAno+"0101' AND '"+Dtos(Date())+"' "
CQUERY += " E2_EMISSAO BETWEEN '"+_cAno+"0101' AND '"+_cAno+"1231' "
CQUERY += " AND E2.D_E_L_E_T_ = '' "
CQUERY += " AND E2_TIPO NOT IN ('TX','ADI','131','IPE','RES','FGT','PA') "
CQUERY += " AND E2_MULTNAT <> '1' "
If cImpAllNat == "1"
    CQUERY += " AND ED_EC05DB between 'CVD' and 'ZZZ' "
Else
    CQUERY += " AND ED_EC05DB = '"+ alltrim(cNat)+"' "
EndIf
//CQUERY += " GROUP BY MONTH(E2_EMISSAO),ED_EC05DB "
CQUERY += " UNION ALL "
CQUERY += " SELECT "
//CQUERY += " Sum(EV_VALOR) AS 'VALOR',"
CQUERY += " EV_VALOR AS 'VALOR',"
CQUERY += " MONTH(E2_EMISSAO) AS Mes,"
CQUERY += " EV_NUM AS 'DOC',"
CQUERY += " EV_PREFIXO AS 'SERIE',"
CQUERY += " EV_TIPO AS 'TIPO',"
CQUERY += " EV_CLIFOR AS 'CODCLIFOR',"
CQUERY += " EV_LOJA AS 'LOJACLIFOR',"
CQUERY += " E2_NOMFOR AS 'NOME',"
CQUERY += " E2_EMISSAO AS 'EMISSAO',"
CQUERY += " ED_EC05DB AS 'NATORC', "
CQUERY += " D1_DTDIGIT AS 'DIGITNFE', D1_PEDIDO AS 'PEDIDO' "
CQUERY += " FROM "+RETSQLNAME("SEV")+" EV "
CQUERY += " INNER JOIN "+RETSQLNAME("SE2")+" E2 ON "
CQUERY += " EV_PREFIXO = E2_PREFIXO "
CQUERY += " AND EV_NUM = E2_NUM "
CQUERY += " AND EV_CLIFOR = E2_FORNECE "
CQUERY += " AND EV_LOJA = E2_LOJA "
CQUERY += " AND EV_PARCELA = E2_PARCELA "
CQUERY += " AND E2_MULTNAT = '1' "
CQUERY += " AND E2.D_E_L_E_T_ = '' "
//CQUERY += " AND E2_EMISSAO BETWEEN '"+_cAno+"0101' AND '"+Dtos(Date())+"' "
CQUERY += " AND E2_EMISSAO BETWEEN '"+_cAno+"0101' AND '"+_cAno+"1231' "
CQUERY += " AND E2_TIPO NOT IN ('TX','ADI','131','IPE','RES','FGT','PA') "
CQUERY += " LEFT JOIN "+RETSQLNAME("SD1")+" D1 ON "
CQUERY += " E2_NUM = D1_DOC
CQUERY += " AND E2_PREFIXO = D1_SERIE
CQUERY += " AND E2_FORNECE = D1_FORNECE
CQUERY += " AND E2_LOJA = D1_LOJA
CQUERY += " AND D1.D_E_L_E_T_ = ''
CQUERY += " AND D1_ITEM = '0001'
CQUERY += " INNER JOIN "+RETSQLNAME("SED")+" ED ON " 
CQUERY += " ED_CODIGO = EV_NATUREZ "
CQUERY += " AND ED.D_E_L_E_T_ = '' "
CQUERY += " AND ED_EC05DB <> '' "
CQUERY += " WHERE "
CQUERY += " EV.D_E_L_E_T_ = '' "
If cImpAllNat == "1"
    CQUERY += " AND ED_EC05DB between 'CVD' and 'ZZZ' "
Else
    CQUERY += " AND ED_EC05DB = '"+ alltrim(cNat)+"' "
EndIf
//CQUERY += " GROUP BY MONTH(E2_EMISSAO),ED_EC05DB "
CQUERY += " ORDER BY NATORC, Mes "
CQUERY := CHANGEQUERY(CQUERY)
DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,CQUERY),"TRB4", .F. , .T. )
dbselectarea("TRB4")
TRB4->(DbGotop())
While TRB4->(!EOF())
    
    aItens    := {}
	AaDd(aItens, CVALTOCHAR(MES))
	AaDd(aItens, TRB4->DOC)
    AaDd(aItens, TRB4->SERIE)
	AaDd(aItens, TRB4->TIPO)
	AaDd(aItens, TRB4->CODCLIFOR)
    AaDd(aItens, TRB4->LOJACLIFOR)
    AaDd(aItens, TRB4->NOME)
    AaDd(aItens, Stod(TRB4->EMISSAO))
    AaDd(aItens, TRB4->NATORC)
    AaDd(aItens, TRB4->VALOR)
    AaDd(aItens, Stod(TRB4->DIGITNFE))
    AaDd(aItens, TRB4->PEDIDO)
    AaDd(aItens, "")
    AaDd(aItens, "")
    AaDd(aItens, "") //obs vazia 
    oFWMsExcel:AddRow("Dados","Valores Por Natureza",aItens)
    TRB4->(DbSkip())
END


If alltrim(cNat) == 'DCO'       
    CQUERY := " SELECT "
    CQUERY += " D2_VALBRUT AS 'VALOR',"
    CQUERY += " MONTH(D2_EMISSAO) AS Mes, "
    CQUERY += " D2_DOC AS 'DOC',"
    CQUERY += " D2_SERIE AS 'SERIE',"
    CQUERY += " 'BONI' AS 'TIPO',"
    CQUERY += " D2_CLIENTE AS 'CODCLIFOR',"
    CQUERY += " D2_LOJA AS 'LOJACLIFOR',"
    CQUERY += " '' AS 'NOME',"
    CQUERY += " D2_EMISSAO AS 'EMISSAO',"
    CQUERY += " 'DCO' AS 'NATORC' "
    CQUERY += " FROM "+RETSQLNAME("SD2")+" D2 "
    CQUERY += " WHERE "
    //CQUERY += " D2_EMISSAO BETWEEN '"+_cAno+"0101' AND '"+Dtos(Date())+"' "
    CQUERY += " D2_EMISSAO BETWEEN '"+_cAno+"0101' AND '"+_cAno+"1231' "
    CQUERY += " AND D2.D_E_L_E_T_ = '' "
    CQUERY += " AND D2_CF IN ('5910','6910') 
    CQUERY += " ORDER BY NATORC, Mes "
   // CQUERY += " GROUP BY MONTH(D2_EMISSAO) "
    CQUERY := CHANGEQUERY(CQUERY)
    DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,CQUERY),"TRB5", .F. , .T. )
    dbselectarea("TRB5")
    TRB5->(DbGotop())
    While TRB5->(!EOF())
        aItens    := {}
       
        AaDd(aItens, CVALTOCHAR(MES))
        AaDd(aItens, TRB5->DOC)
        AaDd(aItens, TRB5->SERIE)
        AaDd(aItens, TRB5->TIPO)
        AaDd(aItens, TRB5->CODCLIFOR)
        AaDd(aItens, TRB5->LOJACLIFOR)
        AaDd(aItens, Posicione("SA1",1,Xfilial("SA1")+TRB5->CODCLIFOR+TRB5->LOJACLIFOR,"A1_NOME"))
        AaDd(aItens, Stod(TRB5->EMISSAO))
        AaDd(aItens, TRB5->NATORC)
        AaDd(aItens, TRB5->VALOR)
        AaDd(aItens, "")
        AaDd(aItens, "")
        AaDd(aItens, "")
        AaDd(aItens, "")
        AaDd(aItens, "")//obs
        oFWMsExcel:AddRow("Dados","Valores Por Natureza",aItens)
        TRB5->(DBskip())
    End
    TRB5->(DBCLOSEAREA())
EndIf

CQUERY := " SELECT C1_NUM,C1_XVALPRE, C1_DATPRF,C1_PRODUTO,C1_EC05DB,C1_DESCRI,MONTH(C1_DATPRF) AS Mes, C1_OBS "
CQUERY += " FROM "+RETSQLNAME("SC1")+" SC1 "
CQUERY += " WHERE SC1.D_E_L_E_T_ = ' ' "
CQUERY += " AND C1_FILIAL = '"+XFILIAL("SC1")+"' "
CQUERY += " AND C1_RESIDUO <> 'S' "
CQUERY += " AND C1_APROV <> 'B' "
//CQUERY += " AND C1_DATPRF BETWEEN '"+_cAno+"0101' AND '"+Dtos(LastDate(Date()))+"' "
CQUERY += " AND C1_DATPRF BETWEEN '"+_cAno+"0101' AND '"+_cAno+"1231' "
If cImpAllNat == "1"
    CQUERY += " AND C1_EC05DB between 'CVD' and 'ZZZ' "
Else
    CQUERY += " AND C1_EC05DB = '"+ alltrim(cNat)+"' "
EndIf
//CQUERY += " AND C1_EC05DB = '"+ alltrim(cNat)+"' "
CQUERY += " AND C1_QUANT > C1_QUJE "
CQUERY += " ORDER BY C1_EC05DB, Mes "
CQUERY := CHANGEQUERY(CQUERY)
DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,cQuery),"TRB6", .F. , .T. )
dbselectarea("TRB6")
DBGOTOP()
dbselectarea("TRB6")
TRB6->(DbGotop())
While TRB6->(!EOF())
    
    aItens    := {}
	AaDd(aItens, CVALTOCHAR(MES))
	AaDd(aItens, TRB6->C1_NUM)
    AaDd(aItens, "")
	AaDd(aItens, "SC")
	AaDd(aItens, "")
    AaDd(aItens, "")
    AaDd(aItens, Alltrim(TRB6->C1_PRODUTO)+"-"+ALLTRIM(TRB6->C1_DESCRI))
    AaDd(aItens, Stod(TRB6->C1_DATPRF))
    AaDd(aItens, TRB6->C1_EC05DB)
    AaDd(aItens, TRB6->C1_XVALPRE)
    AaDd(aItens, "")
    AaDd(aItens, "")
    AaDd(aItens, Alltrim(TRB6->C1_PRODUTO))
    AaDd(aItens, ALLTRIM(TRB6->C1_DESCRI))
    AaDd(aItens, TRB6->C1_OBS)
    oFWMsExcel:AddRow("Dados","Valores Por Natureza",aItens)
    TRB6->(DbSkip())
END


CQUERY := " SELECT C7_NUM,C7_ITEM,C7_TOTAL, C7_DATPRF,C7_PRODUTO,C7_EC05DB,C7_DESCRI,MONTH(C7_DATPRF) AS Mes, "
CQUERY += " C7_FORNECE, C7_LOJA, A2_NOME, C7_OBS "
CQUERY += " FROM "+RETSQLNAME("SC7")+" SC7 "
CQUERY += " INNER JOIN "+RETSQLNAME("SA2")+" SA2 ON "
CQUERY += " C7_FORNECE = A2_COD "
CQUERY += " AND C7_LOJA = A2_LOJA "
CQUERY += " AND SA2.D_E_L_E_T_ = ' ' "
CQUERY += " WHERE SC7.D_E_L_E_T_ = ' ' "
CQUERY += " AND C7_FILIAL = '"+XFILIAL("SC1")+"' "
CQUERY += " AND C7_RESIDUO <> 'S' "
//CQUERY += " AND C7_DATPRF BETWEEN '"+_cAno+"0101' AND '"+Dtos(LastDate(Date()))+"' "
CQUERY += " AND C7_DATPRF BETWEEN '"+_cAno+"0101' AND '"+_cAno+"1231' "
If cImpAllNat == "1"
    CQUERY += " AND C7_EC05DB between 'CVD' and 'ZZZ' "
Else
    CQUERY += " AND C7_EC05DB = '"+ alltrim(cNat)+"' "
EndIf
//CQUERY += " AND C7_EC05DB = '"+ alltrim(cNat)+"' "
CQUERY += " AND C7_QUANT > C7_QUJE "
CQUERY += " ORDER BY C7_EC05DB, Mes "
CQUERY := CHANGEQUERY(CQUERY)
DBUSEAREA( .T. ,"TOPCONN",TcGenQry(,,cQuery),"TRB7", .F. , .T. )
dbselectarea("TRB7")
DBGOTOP()
dbselectarea("TRB7")
TRB7->(DbGotop())
While TRB7->(!EOF())
    
    aItens    := {}
	AaDd(aItens, CVALTOCHAR(MES))
	AaDd(aItens, TRB7->C7_NUM)
    AaDd(aItens, TRB7->C7_ITEM)
	AaDd(aItens, "PC")
	AaDd(aItens, TRB7->C7_FORNECE)
    AaDd(aItens, TRB7->C7_LOJA)
    AaDd(aItens, TRB7->A2_NOME)
    AaDd(aItens, Stod(TRB7->C7_DATPRF))
    AaDd(aItens, TRB7->C7_EC05DB)
    AaDd(aItens, TRB7->C7_TOTAL)
    AaDd(aItens, "")
    AaDd(aItens, TRB7->C7_NUM)
    AaDd(aItens, TRB7->C7_PRODUTO)
    AaDd(aItens, TRB7->C7_DESCRI)
    AaDd(aItens, TRB7->C7_OBS)
    oFWMsExcel:AddRow("Dados","Valores Por Natureza",aItens)
    TRB7->(DbSkip())
END

//Debug: verificar se há dados para exportar
ConOut("=== DEBUG EXPORTAÇÃO ===")
ConOut("Caminho do arquivo: " + cDirSrv+cArquivo)
ConOut("Natureza (cNat): " + cNat)
ConOut("Ano (_cAno): " + _cAno)

//Ativando o arquivo e gerando o xml
ConOut("Ativando FWMSExcel...")
oFWMsExcel:Activate()

ConOut("Tentando gerar arquivo XML...")
If oFWMsExcel:GetXMLFile(cDirSrv+cArquivo)
    ConOut("GetXMLFile retornou .T.")
    If File(cDirSrv+cArquivo)
        CpyS2T(cDirSrv+cArquivo, "C:\TEMP" )
         MsgInfo( ;
            "O arquivo foi exportado com sucesso!" + CRLF + ;
            CRLF + ;
            "Local onde o arquivo foi salvo:" + CRLF + ;
            "C:\Temp\" + cArquivo + CRLF + ;
            CRLF + ;
            "Abra o arquivo manualmente no Excel.", ;
            "Exportação Concluída" ;
        )
    EndIf
Else
    MsgAlert("GetXMLFile retornou FALSO!", "Erro na Geração")
    ConOut("ERRO: GetXMLFile retornou .F.")
EndIf

//Abrindo o excel e abrindo o arquivo xml
oExcel := MsExcel():New()           //Abre uma nova conexão com Excel
oExcel:WorkBooks:Open(cWebArq)     //Abre uma planilha
oExcel:SetVisible(.T.)              //Visualiza a planilha
oExcel:Destroy()                    //Encerra o processo do gerenciador de tarefas

TRB4->(DBCLOSEAREA())
TRB6->(DBCLOSEAREA())
TRB7->(DBCLOSEAREA())
Return
