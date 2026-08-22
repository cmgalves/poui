#Include "Protheus.ch"
#Include "ParmType.ch"
#Include "FWMvcDef.CH"
#Include 'Topconn.ch'


function U_MBRFAT07()
local CDESC1 := "Este programa tem como objetivo imprimir relatorio "
local CDESC2 := "de acordo com os parametros informados pelo usuario."
local CDESC3 := "Relatorio de Vendas/Faturamento por Período"
local TITULO := "Relatorio de Vendas/Faturamento por Período"
local NLIN := 80
local CABEC1 := "REF             DESCRICAO                                      QUANT        VALOR  PREÇO MEDIO    QUANT       VALOR     LL MEDIO    LL TOTAL      MARKETING        DIRETORIA           INVESTIMENTO               ERRO "
local CABEC2 := "                                                               FATUR        FATUR                 VEND        VEND         %           R$       %         R$      %          R$       %            R$         %          R$"
//local IMPRIME :=  .T. 

private LEND :=  .F. 
private LABORTPRINT :=  .F. 
private CBTXT := ""
private LIMITE := 220
private TAMANHO := "G"
private NOMEPROG := "MBRFAT07"
private NTIPO := 18
private ARETURN := {"Zebrado",1,"Administracao",2,2,1,"",1}
private NLASTKEY := 0
private CPERG := "MBRFAT06  "
//private CBTXT := "          "
private CBCONT := 0
private CONTFL := 1
private M_PAG := 1
private WNREL := "MBRFAT07"
private CSTRING := "SD2"
VALIDPERG()

PERGUNTE(CPERG, .F. )

WNREL := SETPRINT(CSTRING,NOMEPROG,CPERG,@TITULO,CDESC1,CDESC2,CDESC3, .T. ,, .T. ,TAMANHO,, .T. )

if NLASTKEY==27
    return 
endif

NTIPO := iif(ARETURN[4]==1,15,18)

RPTSTATUS({||RUNREPORT(CABEC1,CABEC2,TITULO,NLIN)},TITULO)
return 

static function RUNREPORT(CABEC1,CABEC2,TITULO,NLIN)
//local NORDEM
private CNL := CHR(13)+CHR(10)
private (cAliasTmp) := GetNextAlias()

if FERASE(CPERG+".csv")==- (1)
    CCSV :=  alltrim(CPERG)+STRTRAN(TIME(),":","")+".csv"
else 
    CCSV := CPERG+".csv"
endif


if MV_PAR03==1
    NHANDLE := FCREATE(CCSV,0)

    ; if NHANDLE==- (1)
        iif(FINDFUNCTION("APMsgStop"),APMSGSTOP("Erro de abertura : FERROR "+STR(FERROR(),4),),MSGSTOP("Erro de abertura : FERROR "+STR(FERROR(),4),))
    else 
        FSEEK(NHANDLE,0,2)
        FWRITE(NHANDLE,"REF;DESCRICAO;QUANT FAT;VALOR FAT;PREÇO MEDIO;QUANT VEND; VALOR VEND;LL MEDIO %;LL TOTAL R$;MKT %;MKT R$;DIR %;DIR R$;INV %;INV R$;ERRO %;ERRO R$;AJUSTE %;AJUSTE R$ "+CNL)
    endif
endif

CQUERY := "SELECT "+CHR(13)+CHR(10)
CQUERY += "		a.D2_COD, "+CHR(13)+CHR(10)
CQUERY += "		b.B1_DESC, "+CHR(13)+CHR(10)
CQUERY += "		a.D2_QUANT, "+CHR(13)+CHR(10)
CQUERY += "		a.D2_TOTAL, "+CHR(13)+CHR(10)
CQUERY += "		c.C6_QTDVEN, "+CHR(13)+CHR(10)
CQUERY += "		c.C6_VALOR, "+CHR(13)+CHR(10)
CQUERY += "		ISNULL(c.C6_ZZVLL,0) C6_ZZVLL, "+CHR(13)+CHR(10)
CQUERY += "		0 C6_ZZPLL, "+CHR(13)+CHR(10)
CQUERY += "		isnull(c.C6_ZZVLDIR,0) C6_ZZVLDIR, "+CHR(13)+CHR(10)
CQUERY += "		isnull(c.C6_ZZVLIND,0) C6_ZZVLIND, "+CHR(13)+CHR(10)
CQUERY += "		isnull(c.C6_ZZVLINV,0) C6_ZZVLINV, "+CHR(13)+CHR(10)
CQUERY += "		isnull(c.C6_ZZVLMKT,0) C6_ZZVLMKT, "+CHR(13)+CHR(10)
CQUERY += "		isnull(c.C6_ZZMERRO,0) C6_ZZMERRO, "+CHR(13)+CHR(10)
CQUERY += "		isnull(c.C6_ZZAJUER,0) C6_ZZAJUER "+CHR(13)+CHR(10)
CQUERY += "	FROM   "+CHR(13)+CHR(10)
CQUERY += "		"+RETSQLNAME("SD2")+" a LEFT JOIN  "+CHR(13)+CHR(10)
CQUERY += "		"+RETSQLNAME("SB1")+" b ON  "+CHR(13)+CHR(10)
CQUERY += "		b.B1_COD		=	a.D2_COD	and  "+CHR(13)+CHR(10)
CQUERY += "		b.D_E_L_E_T_	=	' '			LEFT JOIN  "+CHR(13)+CHR(10)
CQUERY += "		"+RETSQLNAME("SC6")+" c ON  "+CHR(13)+CHR(10)
CQUERY += "		c.C6_NUM		=	a.D2_PEDIDO	and  "+CHR(13)+CHR(10)
CQUERY += "		c.C6_ITEM		=	a.D2_ITEMPV	and  "+CHR(13)+CHR(10)
CQUERY += "		c.D_E_L_E_T_	= ''  "+CHR(13)+CHR(10)
CQUERY += "	WHERE  "+CHR(13)+CHR(10)
CQUERY += "		a.D_E_L_E_T_  =  ' '  "+CHR(13)+CHR(10)
CQUERY += "	AND	a.D2_TP IN('PA','PI')  "+CHR(13)+CHR(10)
CQUERY += "	AND	a.D2_EMISSAO	between '"+DTOS(MV_PAR01)+"' and '"+DTOS(MV_PAR02)+"' "+CHR(13)+CHR(10)
CQUERY += "	AND	a.D2_CLIENTE BETWEEN '"+MV_PAR04+"' AND '"+MV_PAR05+"' "+CHR(13)+CHR(10)
CQUERY += "	AND	c.C6_ZZTPOPE IN ('01', '09', '12')  "+CHR(13)+CHR(10)
CQUERY += "	ORDER BY  "+CHR(13)+CHR(10)
CQUERY += "		a.D2_COD  "+CHR(13)+CHR(10)
cQuery := changequery(cQuery)

MEMOWRITE("mbrfat07.SQL",CQUERY)

DbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),(cAliasTmp),.F.,.T.)

SETREGUA(RECCOUNT())

NTOTQTD := 0
NTOTVLR := 0
NTOTVLL := 0

NTOTQTDV := 0
NTOTVLRV := 0

NTOTMKT := 0
NTOTDIR := 0
NTOTINV := 0
NTOTERR := 0
NTOTAJE := 0

(cAliasTmp)->(DBGOTOP())
CCODIGO := (cAliasTmp)->D2_COD
CDESCR := (cAliasTmp)->B1_DESC

while .not. ((cAliasTmp)->(EOF())); 

    NVALMKT := 0
    NVALDIR := 0
    NVALINV := 0
    NVALERR := 0
    NVALAJE := 0

    NQUANT := 0
    NVALTOT := 0
    NVALMED := 0

    NQUANTV := 0
    NVALTOTV := 0

    NVALLL := 0
    NPERLL := 0

    NPERMKT := 0
    NPERDIR := 0
    NPERINV := 0
    NPERERR := 0
    NPERAJE := 0

    ;while .not. (((cAliasTmp))->(EOF())) .and. CCODIGO=(cAliasTmp)->D2_COD; 
        ; if LABORTPRINT
            PRINTOUT(NLIN,0,"*** CANCELADO PELO OPERADOR ***",,)
            exit 
        endif

        ; if NLIN>70
            CABEC(TITULO,CABEC1,CABEC2,NOMEPROG,TAMANHO,NTIPO)
            NLIN := 9
        endif

        NVALMKT += (((cAliasTmp)->C6_ZZVLMKT) / (100)) * ((cAliasTmp)->D2_TOTAL)
        NVALDIR += (((cAliasTmp)->C6_ZZVLDIR) / (100)) * ((cAliasTmp)->D2_TOTAL)
        NVALINV += (((cAliasTmp)->C6_ZZVLINV) / (100)) * ((cAliasTmp)->D2_TOTAL)
        NVALERR += (((cAliasTmp)->C6_ZZMERRO) / (100)) * ((cAliasTmp)->D2_TOTAL)
        NVALAJE += (((cAliasTmp)->C6_ZZAJUER) / (100)) * ((cAliasTmp)->D2_TOTAL)

        NQUANT += (cAliasTmp)->D2_QUANT
        NVALTOT += (cAliasTmp)->D2_TOTAL

        NQUANTV += (cAliasTmp)->C6_QTDVEN
        NVALTOTV += (cAliasTmp)->C6_VALOR

        NVALLL += (((cAliasTmp)->C6_ZZPLL) / (100)) * ((cAliasTmp)->D2_TOTAL)

        ((cAliasTmp))->(DBSKIP()); end



    NVALMED := (NVALTOT) / (NQUANT)
    NPERLL := ((NVALLL) / (NVALTOT)) * (100)

    NPERMKT := ((NVALMKT) / (NVALTOT)) * (100)
    NPERDIR := ((NVALDIR) / (NVALTOT)) * (100)
    NPERINV := ((NVALINV) / (NVALTOT)) * (100)
    NPERERR := ((NVALERR) / (NVALTOT)) * (100)
    NPERAJE := ((NVALAJE) / (NVALTOT)) * (100)

    PRINTOUT(NLIN,1,CCODIGO,,)
    PRINTOUT(NLIN,17, substr(CDESCR,1,40),,)
    PRINTOUT(NLIN,59,PADR(TRANSFORM(NQUANT,"@E 9,999,999.99"),15),,)
    PRINTOUT(NLIN,70,PADR(TRANSFORM(NVALTOT,"@E 999,999,999.99"),15),,)
    PRINTOUT(NLIN,85,PADR(TRANSFORM(NVALMED,"@E 9999.99"),7),,)

    PRINTOUT(NLIN,93,PADR(TRANSFORM(NQUANTV,"@E 9,999,999.99"),15),,)
    PRINTOUT(NLIN,105,PADR(TRANSFORM(NVALTOTV,"@E 999,999,999.99"),15),,)

    PRINTOUT(NLIN,120,PADR(TRANSFORM(NPERLL,"@E 999.99"),6),,)
    PRINTOUT(NLIN,127,PADR(TRANSFORM(NVALLL,"@E 99,999,999.99"),13),,)

    PRINTOUT(NLIN,141,PADR(TRANSFORM(NPERMKT,"@E 999.99"),6),,)
    PRINTOUT(NLIN,148,PADR(TRANSFORM(NVALMKT,"@E 9,999,999.99"),12),,)

    PRINTOUT(NLIN,161,PADR(TRANSFORM(NPERDIR,"@E 999.99"),6),,)
    PRINTOUT(NLIN,168,PADR(TRANSFORM(NVALDIR,"@E 9,999,999.99"),12),,)

    PRINTOUT(NLIN,181,PADR(TRANSFORM(NPERINV,"@E 999.99"),6),,)
    PRINTOUT(NLIN,188,PADR(TRANSFORM(NVALINV,"@E 9,999,999.99"),12),,)

    PRINTOUT(NLIN,201,PADR(TRANSFORM(NPERERR,"@E 999.99"),6),,)
    PRINTOUT(NLIN,208,PADR(TRANSFORM(NVALERR,"@E 9,999,999.99"),12),,)

    NTOTQTD += NQUANT
    NTOTVLR += NVALTOT
    NTOTVLL += NVALLL

    NTOTQTDV += NQUANTV
    NTOTVLRV += NVALTOTV

    NTOTMKT += NVALMKT
    NTOTDIR += NVALDIR
    NTOTINV += NVALINV
    NTOTERR += NVALERR
    NTOTAJE += NVALAJE

    NLIN++

    ; if MV_PAR03==1
        _CTXT := ""
        _CTXT := CCODIGO+";"

















        _CTXT += CDESCR+";"+TRANSFORM(NQUANT,"@E 9,999,999.99")+";"+TRANSFORM(NVALTOT,"@E 999,999,999.99")+";"+TRANSFORM(NVALMED,"@E 999,999.9999")+";"+TRANSFORM(NQUANTV,"@E 9,999,999.99")+";"+TRANSFORM(NVALTOTV,"@E 999,999,999.99")+";"+TRANSFORM(NPERLL,"@E 999,999.9999")+";"+TRANSFORM(NVALLL,"@E 99,999,999.9999")+";"+TRANSFORM(NPERMKT,"@E 999.99")+";"+TRANSFORM(NVALMKT,"@E 9,999,999.99")+";"+TRANSFORM(NPERDIR,"@E 999.99")+";"+TRANSFORM(NVALDIR,"@E 9,999,999.99")+";"+TRANSFORM(NPERINV,"@E 999.99")+";"+TRANSFORM(NVALINV,"@E 9,999,999.99")+";"+TRANSFORM(NPERERR,"@E 999.99")+";"+TRANSFORM(NVALERR,"@E 9,999,999.99")+";"+TRANSFORM(NPERAJE,"@E 999.99")+";"+TRANSFORM(NVALAJE,"@E 9,999,999.99")
        FSEEK(NHANDLE,0,2)
        FWRITE(NHANDLE,_CTXT+CNL)
    endif
    
    CCODIGO := (cAliasTmp)->D2_COD
    CDESCR := (cAliasTmp)->B1_DESC; end

NLIN++
PRINTOUT(NLIN,2,"TOTAL ",,)
PRINTOUT(NLIN,59,PADR(TRANSFORM(NTOTQTD,"@E 9,999,999.99"),12),,)
PRINTOUT(NLIN,93,PADR(TRANSFORM(NTOTQTDV,"@E 9,999,999.99"),12),,)
PRINTOUT(NLIN,120,PADR(TRANSFORM(((NTOTVLL) / (NTOTVLR)) * (100),"@E 999.99"),6),,)
PRINTOUT(NLIN,141,PADR(TRANSFORM(((NTOTMKT) / (NTOTVLR)) * (100),"@E 999.99"),6),,)
PRINTOUT(NLIN,161,PADR(TRANSFORM(((NTOTDIR) / (NTOTVLR)) * (100),"@E 999.99"),6),,)
PRINTOUT(NLIN,181,PADR(TRANSFORM(((NTOTINV) / (NTOTVLR)) * (100),"@E 999.99"),6),,)
PRINTOUT(NLIN,201,PADR(TRANSFORM(((NTOTERR) / (NTOTVLR)) * (100),"@E 999.99"),6),,)
NLIN++
PRINTOUT(NLIN,71,PADR(TRANSFORM(NTOTVLR,"@E 999,999,999.99"),14),,)
PRINTOUT(NLIN,85,PADR(TRANSFORM((NTOTVLR) / (NTOTQTD),"@E 9,999.9999"),10),,)
PRINTOUT(NLIN,105,PADR(TRANSFORM(NTOTVLRV,"@E 999,999,999.99"),14),,)
PRINTOUT(NLIN,127,PADR(TRANSFORM(NTOTVLL,"@E 999,999,999.99"),14),,)
PRINTOUT(NLIN,148,PADR(TRANSFORM(NTOTMKT,"@E 9,999,999.99"),12),,)
PRINTOUT(NLIN,168,PADR(TRANSFORM(NTOTDIR,"@E 9,999,999.99"),12),,)
PRINTOUT(NLIN,188,PADR(TRANSFORM(NTOTINV,"@E 9,999,999.99"),12),,)
PRINTOUT(NLIN,208,PADR(TRANSFORM(NTOTERR,"@E 9,999,999.99"),12),,)

if MV_PAR03==1
    _CTXT := ""
    _CTXT := ";"
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    _CTXT += "TOTAL;"+TRANSFORM(NTOTQTD,"@E 9,999,999.99")+";"+TRANSFORM(NTOTVLR,"@E 999,999,999.99")+";"+TRANSFORM((NTOTVLR) / (NTOTQTD),"@E 999,999.9999")+";"+TRANSFORM(NTOTQTDV,"@E 9,999,999.99")+";"+TRANSFORM(NTOTVLRV,"@E 999,999,999.99")+";"+TRANSFORM(((NTOTVLL) / (NTOTVLR)) * (100),"@E 999,999.9999")+";"+TRANSFORM(NTOTVLL,"@E 99,999,999.9999")+";"+TRANSFORM(((NTOTMKT) / (NTOTVLR)) * (100),"@E 999.99")+";"+TRANSFORM(NTOTMKT,"@E 9,999,999.99")+";"+TRANSFORM(((NTOTDIR) / (NTOTVLR)) * (100),"@E 999.99")+";"+TRANSFORM(NTOTDIR,"@E 9,999,999.99")+";"+TRANSFORM(((NTOTINV) / (NTOTVLR)) * (100),"@E 999.99")+";"+TRANSFORM(NTOTINV,"@E 9,999,999.99")+";"+TRANSFORM(((NTOTERR) / (NTOTVLR)) * (100),"@E 999.99")+";"+TRANSFORM(NTOTERR,"@E 9,999,999.99")+";"+TRANSFORM(((NTOTAJE) / (NTOTVLR)) * (100),"@E 999.99")+";"+TRANSFORM(NTOTAJE,"@E 9,999,999.99")
    FSEEK(NHANDLE,0,2)
    FWRITE(NHANDLE,_CTXT+CNL)
endif

(cAliasTmp)->(DBCLOSEAREA())

SET(20,"SCREEN")

if ARETURN[5]==1
    DBCOMMITALL()
    SET(24,"")
    OURSPOOL(WNREL)
endif

MS_FLUSH()

if MV_PAR03==1
    FCLOSE(NHANDLE)
    U_FOPENXLS(CCSV)
endif

return 

static function VALIDPERG()
Local I := 0

_AAREA := GETAREA()

dbselectarea("SX1")
DBSETORDER(1)
CPERG := PADR(CPERG, len(SX1->X1_GRUPO))

AREGS := {}
AADD(AREGS,{CPERG,"01","Data De ? ","mv_ch01","D",8,0,0,"G","","MV_PAR01","","","","","","","","","","","","","","",""})
AADD(AREGS,{CPERG,"02","Data Ate ? ","mv_ch02","D",8,0,0,"G","","MV_PAR02","","","","","","","","","","","","","","",""})
AADD(AREGS,{CPERG,"03","Gera Planilha?","mv_ch03","N",1,0,0,"C","","MV_PAR03","Sim","","","Não","","","","","","","","","","",""})






for I := 1 to ( len(AREGS)) step 1
    ; if .not. (DBSEEK(CPERG+AREGS[I][2]))
        RECLOCK("SX1", .T. )
        SX1->X1_GRUPO := AREGS[I][1]
        SX1->X1_ORDEM := AREGS[I][2]
        SX1->X1_PERGUNT := AREGS[I][3]
        SX1->X1_VARIAVL := AREGS[I][4]
        SX1->X1_TIPO := AREGS[I][5]
        SX1->X1_TAMANHO := AREGS[I][6]
        SX1->X1_DECIMAL := AREGS[I][7]
        SX1->X1_PRESEL := AREGS[I][8]
        SX1->X1_GSC := AREGS[I][9]
        SX1->X1_VALID := AREGS[I][10]
        SX1->X1_VAR01 := AREGS[I][11]
        SX1->X1_DEF01 := AREGS[I][12]
        SX1->X1_CNT01 := AREGS[I][13]
        SX1->X1_VAR02 := AREGS[I][14]
        SX1->X1_DEF02 := AREGS[I][15]
        SX1->X1_CNT02 := AREGS[I][16]
        SX1->X1_VAR03 := AREGS[I][17]
        SX1->X1_DEF03 := AREGS[I][18]
        SX1->X1_CNT03 := AREGS[I][19]
        SX1->X1_VAR04 := AREGS[I][20]
        SX1->X1_DEF04 := AREGS[I][21]
        SX1->X1_CNT04 := AREGS[I][22]
        SX1->X1_VAR05 := AREGS[I][23]
        SX1->X1_DEF05 := AREGS[I][24]
        SX1->X1_CNT05 := AREGS[I][25]
        SX1->X1_F3 := AREGS[I][26]
        MSUNLOCK()
        DBCOMMIT()
    endif
next

return 
