#INCLUDE "PROTHEUS.CH"
#INCLUDE "TOPCONN.CH"       
#INCLUDE "TBICONN.CH"
/*
VENDAS E COMPONENTES ESTRUTURA

TIAGO H. STOCCO - OBIFY - 02/04/2023

*/
USER Function MBRFAT18()

Private cPerg := 'MBRFAT18'

//If FindFunction("TRepInUse") .And. TRepInUse()
	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Interface de impressao                                                  ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	oReport:=ReportDef()
	oReport:PrintDialog()
//Else
//	MATR225R3()
//EndIf

Return

Static Function ReportDef()
Local oReport
Local oSection1
Local oSection2
Local oSection3
//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³Criacao do componente de impressao                                      ³
//³                                                                        ³
//³TReport():New                                                           ³
//³ExpC1 : Nome do relatorio                                               ³
//³ExpC2 : Titulo                                                          ³
//³ExpC3 : Pergunte                                                        ³
//³ExpB4 : Bloco de codigo que sera executado na confirmacao da impressao  ³
//³ExpC5 : Descricao                                                       ³
//³                                                                        ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
oReport:= TReport():New("MBRFAT18","Relação de Vendas x Insumos","MBRFAT18", {|oReport| ReportPrint(oReport)},"Relação de Vendas x Insumos") 
oReport:SetLandscape()
//oReport:SetPortrait()

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Ajusta o Grupo de Perguntas                                  ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
//AjustaSX1()

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Verifica as perguntas selecionadas                           ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿

Pergunte(oReport:uParam,.F.)

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³Criacao da secao utilizada pelo relatorio                               ³
//³                                                                        ³
//³TRSection():New                                                         ³
//³ExpO1 : Objeto TReport que a secao pertence                             ³
//³ExpC2 : Descricao da seçao                                              ³
//³ExpA3 : Array com as tabelas utilizadas pela secao. A primeira tabela   ³
//³        sera considerada como principal para a secao.                   ³
//³ExpA4 : Array com as Ordens do relatorio                                ³
//³ExpL5 : Carrega campos do SX3 como celulas                              ³
//³        Default : False                                                 ³
//³ExpL6 : Carrega ordens do Sindex                                        ³
//³        Default : False                                                 ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Sessao 1                                                     ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
oSection1 := TRSection():New(oReport,"Itens da Nota",{"SD2","SG1","SB1"}) //"Itens da Nota"
oSection1:SetLineStyle()
TRCell():New(oSection1,'D2_FILIAL'  ,'SD2',/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection1,'D2_DOC'		,'SD2',/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection1,'D2_SERIE'   ,'SD2',/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection1,'D2_CLIENTE' ,'SD2',/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection1,'D2_LOJA'    ,'SD2',/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection1,'A1_NOME'    ,'SA1',/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection1,'D2_COD'		,'SD2',/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection1,'B1_DESC'	,'SB1',/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection1,'D2_QUANT'	,'SD2',/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection1,'D2_UM'	    ,'SD2',/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
//TRCell():New(oSection1,'B1_QB'		,'SB1',/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/, {|| IIf(RetFldProd(SB1->B1_COD,"B1_QB")==0,1,RetFldProd(SB1->B1_COD,"B1_QB"))})
//TRCell():New(oSection1,'B1_OPC'		,'SB1',/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/, {|| RetFldProd(SB1->B1_COD,"B1_OPC")})
//TRCell():New(oSection1,'TOTAL'      ,'  ' ,"Total"   ,PesqPict('SC6','C6_VALOR',14),TamSx3("C6_VALOR")[1],/*lPixel*/,/* {|| SC6->C6_VALOR + Round(MaFisRet(1,'IT_VALIPI'), 2) }*/ )
oSection1:SetNoFilter("SB1")
oSection1:SetHeaderBreak(.F.)



//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿ 
//³ Sessao 2                                                     ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
oSection2 := TRSection():New(oSection1,"Componente Utilizado",{'SG1','SB1'}) // "Componente Utilizado"

TRCell():New(oSection2,'G1_COMP'	    ,'SG1',"Insumo"	,/*Picture*/					,09         ,/*lPixel*/,/*{|| code-block de impressao }*/)
//TRCell():New(oSection2,'G1_TRT'		,'SG1',STR0021	,/*Picture*/				    ,3          ,/*lPixel*/,/*{|| code-block de impressao }*/)
//TRCell():New(oSection2,'B1_TIPO'  	,'SB1',STR0022	,/*Picture*/					,3          ,/*lPixel*/,/*{|| code-block de impressao }*/)
//TRCell():New(oSection2,'B1_GRUPO'	    ,'SB1',STR0023	,/*Picture*/					,,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection2,'B1_DESC'	    ,'SB1',"Descricao"	,/*Picture*/					,40,/*lPixel*/,/*{|| code-block de impressao }*/)
//TRCell():New(oSection2,'G1_OBSERV'	,'SG1',STR0025	,/*Picture*/				    ,25			,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection2,'QUANTITEM'	    ,'   ',"Quantidade"	,"@E 999,999.9999" 	            ,14	   		,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection2,'B1_UM'		    ,'SB1',"UN"	,/*Picture*/					        ,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection2,'VUNIT'	        ,'   ',"Preco.Unit"	,"@E 999,999.99"                ,14,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection2,'TOTAL'	        ,'   ',"Vl.Total"	,"@E 999,999,999.99"	        ,14	   		,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection2,'D1_PICM'	    ,'   ',"ICMS"	,"@E 999.99"  				        ,15,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection2,'TOTALICM'	    ,'   ',"Vl.Total ICMS","@E 999,999,999.99"  	    ,30	   		,/*lPixel*/,/*{|| code-block de impressao }*/)
TRCell():New(oSection2,'CHAVENFE'	    ,'   ',"Chave NFe(Entrada Insumos)",  	        ,70	   		,/*lPixel*/,/*{|| code-block de impressao }*/)

oSection2:SetHeaderPage()
oSection2:SetNoFilter("SB1")
//oSection2:SetHeaderBreak(.F.)


oBreak1 := TRBreak():New(oSection1,{||SD2->(D2_FILIAL+D2_DOC) })

//TRFunction():New(oSection2:Cell("TOTAL"),NIL,"SUM",nil,/*cTitulo*/,/*cPicture*/,/*uFormula*/)
//TRFunction():New(oSection2:Cell("TOTALICM"),NIL,"SUM",nil,/*cTitulo*/,/*cPicture*/,/*uFormula*/)

TRFunction():New(oSection2:Cell('TOTAL')      ,NIL,"SUM",oBreak1,NIL,NIL,NIL,.F.)
TRFunction():New(oSection2:Cell('TOTALICM')   ,NIL,"SUM",oBreak1,NIL,NIL,NIL,.F.)
//TRFunction():New(oSection2:Cell('BASEICM')   ,NIL,"SUM",oBreak1,NIL,NIL,NIL,.F.)
//TRFunction():New(oSection2:Cell('PERCIMP')   ,NIL,"SUM",oBreak1,NIL,NIL,NIL,.F.)
//TRFunction():New(oSection2:Cell('PERCNAC')   ,NIL,"SUM",oBreak1,NIL,NIL,NIL,.F.)
//TRFunction():New(oSection2:Cell('VALIMP')    ,NIL,"SUM",oBreak1,NIL,NIL,NIL,.F.)

oReport:SetTotalInLine(.F.)

Return(oReport)

/*/
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÚÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄ¿±±
±±³Programa  ³ReportPrint ³ Autor ³Marcos V. Ferreira   ³ Data ³16.05.2006³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄ´±±
±±³Descri‡…o ³A funcao estatica ReportPrint devera ser criada para todos  ³±±
±±³          ³os relatorios que poderao ser agendados pelo usuario.       ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
±±³Retorno   ³Nenhum                                                      ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
±±³Parametros³ExpO1: Objeto Report do Relatorio                           ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
±±³ Uso      ³ MATR225			                                          ³±±
±±ÀÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
/*/
Static Function ReportPrint(oReport)

Local oSection1 := oReport:Section(1)
Local oSection2 := oReport:Section(1):Section(1)
Local cQuery    := ""
Local cProduto  := ""
Local lImprime  := .T.

Private aEntr     := {}
Private nTotICM   := 0
Private nUnit     := 0
pRIVATE nICMS     := 0
pRIVATE nTot      := 0
Private nQtdItem  := 0
Private cDocEnt   := ""
Private cChave    := ""  
Private cAlias    := GetNextAlias()
Private lNegEstr  :=GETMV("MV_NEGESTR")

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³	Processando a Sessao 1                                       ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

cQuery    := " SELECT "
cQuery    += " D2_COD,"
cQuery    += " B1.B1_DESC AS 'DESC',"
cQuery    += " D2_QUANT AS 'QTDVEND',"
cQuery    += " D2_UM AS 'UM',"
cQuery    += " G1.G1_COMP,"
cQuery    += " G1.G1_QUANT,"
cQuery    += " G1B.G1_COMP as 'COMP', "
cQuery    += " G1B.G1_QUANT  AS 'QTDESTRU',"
cQuery    += " (G1B.G1_QUANT * G1.G1_QUANT) AS 'QTDE', "
cQuery    += " D2_QUANT / B1.B1_QB AS 'QBNF' "
cQuery    += " FROM SD2010 D2"
cQuery    += " INNER JOIN SB1010 B1 ON"
cQuery    += " D2_COD = B1_COD"
cQuery    += " AND B1.D_E_L_E_T_ = ''"
cQuery    += " INNER JOIN SG1010 G1 ON"
cQuery    += " G1_COD = D2_COD"
cQuery    += " AND G1.D_E_L_E_T_ = ''"
cQuery    += " LEFT JOIN SG1010 G1B ON"
cQuery    += " G1.G1_COMP = G1B.G1_COD"
cQuery    += " AND G1B.D_E_L_E_T_ = ''"
cQuery    += " INNER JOIN SB1010 B1B ON"
cQuery    += " G1B.G1_COMP = B1B.B1_COD"
cQuery    += " AND B1B.D_E_L_E_T_ = ''"
cQuery    += " AND B1B.B1_TIPO = 'MP'"
cQuery    += " WHERE"
cQuery    += " D2.D_E_L_E_T_ = ''"
cQuery    += " AND D2_DOC = '"+mv_par01+"' "
cQuery    += " AND D2_SERIE = '"+mv_par02+"' "
//UNION PARA TRAZER OS DEMAIS COMPONENTES
cQuery    += " UNION ALL "
cQuery    += " SELECT "
cQuery    += " D2_COD,"
cQuery    += " B1.B1_DESC AS 'DESC',"
cQuery    += " D2_QUANT AS 'QTDVEND',"
cQuery    += " D2_UM AS 'UM',"
cQuery    += " G1.G1_COMP,"
cQuery    += " G1.G1_QUANT,"
cQuery    += " G1.G1_COMP as 'COMP', "
cQuery    += " G1.G1_QUANT  AS 'QTDESTRU'," 
cQuery    += " G1.G1_QUANT AS 'QTDE', "
cQuery    += " D2_QUANT / B1.B1_QB AS 'QBNF' "
cQuery    += " FROM SD2010 D2"
cQuery    += " INNER JOIN SB1010 B1 ON"
cQuery    += " D2_COD = B1_COD"
cQuery    += " AND B1.D_E_L_E_T_ = ''"
cQuery    += " INNER JOIN SG1010 G1 ON"
cQuery    += " G1_COD = D2_COD"
cQuery    += " AND G1.D_E_L_E_T_ = ''"
cQuery    += " INNER JOIN SB1010 B1B ON"
cQuery    += " G1.G1_COMP = B1B.B1_COD"
cQuery    += " AND B1B.D_E_L_E_T_ = ''"
cQuery    += " AND B1B.B1_TIPO IN ('EM') "
cQuery    += " WHERE"
cQuery    += " D2.D_E_L_E_T_ = ''"
cQuery    += " AND D2_DOC = '"+mv_par01+"' "
cQuery    += " AND D2_SERIE = '"+mv_par02+"' "
cQuery    += " ORDER BY D2_COD"
TcQuery cQuery New Alias &cAlias
(cAlias)->(dbGotop())
If (cAlias)->(!Eof())
        
        oSection1:Init()
       
		
        While !(cAlias)->(Eof()) 
            
            dbSelectArea('SD2')
            dbSetOrder(3)
            MsSeek(xFilial('SD2')+mv_par01+mv_par02,.T.)
            
            DBSELECTAREA("SA1")
            DbSetorder(1)
            DbSeek(xFilial("SA1")+SD2->D2_CLIENTE+SD2->D2_LOJA)
            
            DBSELECTAREA("SB1")
            DbSetOrder(1)
            DbSeek(xFilial("SB1")+SD2->D2_COD)
            
            If cProduto == (cAlias)->D2_COD
               lImprime := .F.
            Else
               lImprime := .T.
                cProduto := (cAlias)->D2_COD
            EndIf

            oSection1:Cell('D2_COD' ):SetValue((cAlias)->D2_COD)
            oSection1:Cell('B1_DESC'):SetValue((cAlias)->DESC)
            oSection1:Cell('D2_QUANT'):SetValue((cAlias)->QTDVEND)
            oSection1:Cell('D2_UM'):SetValue((cAlias)->UM)
            If lImprime
                oReport:SkipLine() 
                oSection1:PrintLine()
            Endif
 
            //ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
            //³	Impressao da Sessao 2                                        ³
            //ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
            oSection2:Init()

            DBSELECTAREA("SB1")
            DbSetOrder(1)
            DbSeek(xFilial("SB1")+(cAlias)->COMP)

            aEntr := BuscaEntrada((cAlias)->COMP,SD2->D2_EMISSAO)
            If aEntr[01] <> 0 // Senão achar entrada não mostro o Item
                nICMS   := aEntr[03]
                cChave  := aEntr[04]
                nQtdItem := (cAlias)->QTDE * (cAlias)->QBNF
                nTot    := nQtdItem * aEntr[01]
                nTotICM := (nICMS/100) * nTot
                oSection2:Cell('G1_COMP'    ):SetValue((cAlias)->COMP)
                oSection2:Cell('QUANTITEM'	):SetValue(nQtdItem)
                oSection2:Cell('VUNIT'	    ):SetValue(aEntr[01])
                oSection2:Cell('TOTAL'	    ):SetValue(nTot)
                oSection2:Cell('D1_PICM'	):SetValue(nICMS)
                oSection2:Cell('TOTALICM'	):SetValue(nTotICM)
                oSection2:Cell('CHAVENFE'	):SetValue(cChave)
        
                oSection2:PrintLine()
            EndIf 
            oSection2:Finish()

            (cAlias)->(DbSkip())
        END
    oReport:ThinLine() //-- Impressao de Linha Simples
    oSection1:Finish()
ENDIF

/*
dbSelectArea('SD2')
dbSetOrder(3)
MsSeek(xFilial('SD2')+mv_par01+mv_par02,.T.)
While !oReport:Cancel() .And. !Eof() .And. SD2->D2_FILIAL+SD2->D2_DOC <= xFilial('SD2')+mv_par03
	
    oSection1:Init()
    DBSELECTAREA("SA1")
    DbSetorder(1)
    DbSeek(xFilial("SA1")+SD2->D2_CLIENTE+SD2->D2_LOJA)
    nQtdPA := SD2->D2_QUANT
    DBSELECTAREA("SB1")
    DbSetOrder(1)
    DbSeek(xFilial("SB1")+SD2->D2_COD)
    oSection1:PrintLine()
   // oReport:SkipLine()     
	oSection1:Finish()
    //ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
    //³	Impressao da Sessao 2                                        ³
    //ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
    oSection2:Init()

	ExplEstru(oReport,oSection2,SD2->D2_COD,SD2->D2_QUANT)
    
    oSection2:Finish()
	
    DbSelectArea("SD2")
    DbSkip()
    
    oReport:ThinLine() //-- Impressao de Linha Simples
EndDo
*/
Return


Static Function ExplEstru(oReport,oSection2,cProduto,nQtdPa)
Local aStru     := {}
Private nEstru  := 0  //Variavél utilizada pela função Estrut2

AADD(aStru,{ "CODPA"	    ,"C",09,0})
AADD(aStru,{ "CODPI"	    ,"C",09,0})
AADD(aStru,{ "CODMP"	    ,"C",09,0})
AADD(aStru,{ "QTDPI"	    ,"N",14,2})   
AADD(aStru,{ "QTDMP"	    ,"N",14,2})   
If Select("TRB_G1") > 0
	DbSelectArea("TRB_G1")
	DbCloseArea("TRB_G1")
EndIf
cSavAlias := Alias()
oTempTable:= FWTemporaryTable():New("TRB_G1")
oTempTable:SetFields(aStru)
oTempTable:AddIndex("01", {"CODPA","CODPI","CODMP"} )
oTempTable:Create()
cRealName1:= oTempTable:GetRealName()

_cNomeArq := Estrut2(cProduto,nQtdPa,"ESTRUT")
DbSelectArea("ESTRUT")
DbGoTop()
Do While ESTRUT->(!Eof())

    DBSELECTAREA("SB1")
    DbSetOrder(1)
    DbSeek(xFilial("SB1")+ESTRUT->COMP)
    If SUBSTR(SB1->B1_COD,1,3) == 'MSA'
        nQtdPI := ESTRUT->QUANT
    Endif        
    If SB1->B1_TIPO == "MP"
        DBSELECTAREA("TRB_G1")
        RECLOCK("TRB_G1", .T. )
        TRB_G1->CODPA   := SD2->D2_COD
        TRB_G1->CODPI   := ESTRUT->COD
        TRB_G1->CODMP   := ESTRUT->COMP
        TRB_G1->QTDPI   := nQtdPI
        TRB_G1->QTDMP   := ESTRUT->QUANT
        MSUNLOCK()
        nQuantItem := ESTRUT->QUANT
//        oSection2:Cell('BASEICM'    ):SetValue(_aProd[1] * nQuantItem)
//        oSection2:Cell('ORIGEM'     ):SetValue(_aProd[2])
    EndIf
    
    DbSelectArea("ESTRUT")
    DbSkip()
End
FimEstrut2(Nil,_cNomeArq)

DBSELECTAREA("TRB_G1")
DBGOTOP()
while TRB_G1->(!Eof())
    DBSELECTAREA("SB1")
    DbSetOrder(1)
    DbSeek(xFilial("SB1")+TRB_G1->CODMP)
    oSection2:Cell('G1_COMP'    ):SetValue(TRB_G1->CODMP)
    oSection2:Cell('QUANTITEM'	):SetValue(TRB_G1->QTDMP)
    
    oSection2:PrintLine()
    
    TRB_G1->(DbSkip())
end
DbCloseArea("TRB_G1")
Return


/*
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÚÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄ¿±±
±±³ Fun‡…o   ³MR225ExplG³ Autor ³ Marcos V. Ferreira    ³ Data ³ 17/05/06 ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄ´±±
±±³ Descri‡…o³ Faz a explosao de uma estrutura                            ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
±±³ Sintaxe  ³ MR225Expl(ExpO1,ExpO2,ExpC3,ExpN4,ExpN5,ExpC6,ExpN7,ExpC8) ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
±±³Parametros³ ExpO1 = Objeto do Relatorio                                ³±±
±±³          ³ ExpO2 = Sessao a ser impressa                              ³±±
±±³          ³ ExpC3 = Codigo do produto a ser explodido                  ³±±
±±³          ³ ExpN4 = Quantidade do pai a ser explodida                  ³±±
±±³          ³ ExpN5 = Nivel a ser impresso                               ³±±
±±³          ³ ExpC6 = Opcionais do produto                               ³±±
±±³          ³ ExpN7 = Quantidade do Produto Nivel Anterior               ³±±
±±³          ³ ExpC8 = Numero da Revisao                                  ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
±±³ Uso      ³ Generico                                                   ³±±
±±ÀÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
*/
Static Function MR225ExplG(oReport,oSection2,cProduto,nQuantPai,nNivel,cOpcionais,nQtdBase,cRevisao)
Local nReg 		  := 0
Local nQuantItem    := 0
Local nPrintNivel   := 0
Local cAteNiv        := If(mv_par03=Space(3),"999",mv_par03)
Local _aProd         := {}

dbSelectArea('SG1')
While !oReport:Cancel() .And. !Eof() .And. G1_FILIAL+G1_COD == xFilial('SG1')+cProduto
	oReport:IncMeter()
	nReg       := Recno()
	nQuantItem := ExplEstr(nQuantPai,,cOpcionais,cRevisao)
	dbSelectArea('SG1')
	If nNivel <= Val(cAteNiv) // Verifica ate qual Nivel devera ser impresso
		If (lNegEstr .Or. (!lNegEstr .And. QtdComp(nQuantItem,.T.) > QtdComp(0) )) .And. (QtdComp(nQuantItem,.T.) # QtdComp(0,.T.))
		
			dbSelectArea('SB1')
			dbSetOrder(1)
			MsSeek(xFilial('SB1')+SG1->G1_COMP)
		
			//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
			//³ Impressao da Sessao 2			                ³
			//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
			nPrintNivel:=IIf(nNivel>17,17,nNivel-2)
			
			_aProd := fRetBaseICM(SG1->G1_COMP)
			oSection2:Cell('NIVEL'		):SetValue(Space(nPrintNivel)+StrZero(nNivel,3))
			oSection2:Cell('QUANTITEM'	):SetValue(nQuantItem)
			oSection2:Cell('BASEICM'    ):SetValue(_aProd[1] * nQuantItem)
            oSection2:Cell('ORIGEM'     ):SetValue(_aProd[2])
            If _aProd[2] $ '1,2,3,6,7'
                oSection2:Cell('PERCIMP'    ):SetValue(((_aProd[1] * nQuantItem) / SC6->C6_PRCVEN)*100)
                oSection2:Cell('PERCNAC'    ):SetValue(0)
                oSection2:Cell('VALIMP'     ):SetValue(_aProd[1] * nQuantItem) 
                
            Else
                oSection2:Cell('PERCIMP'    ):SetValue(0)
                oSection2:Cell('PERCNAC'    ):SetValue(((_aProd[1] * nQuantItem) / SC6->C6_PRCVEN)*100)
                oSection2:Cell('VALIMP'     ):SetValue(0) 
            EndIf
			oSection2:PrintLine()
		
			//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
			//³ Verifica se existe sub-estrutura                ³
			//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
			dbSelectArea('SG1')
			MsSeek(xFilial('SG1')+G1_COMP)
			If Found()
				MR225ExplG(oReport,oSection2,G1_COD,nQuantItem,nNivel+1,cOpcionais,IIf(RetFldProd(SB1->B1_COD,"B1_QB")==0,1,RetFldProd(SB1->B1_COD,"B1_QB")),SB1->B1_REVATU,0)
			EndIf

			dbGoto(nReg)

		EndIf
	EndIf
	dbSkip()
EndDo

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºFuncao    ³AjustaSX1 ºAutor³Felipe Nunes de Toledoº Data ³ 27/07/2006  º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºUso       ³ MATR225                                                    º±±
±±ÈÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
*/
Static Function AjustaSX1()

Local aHelpPor :={} 
Local aHelpEng :={} 
Local aHelpSpa :={} 
      
/*-----------------------MV_PAR03--------------------------*/
Aadd( aHelpPor, "Informe ate qual nivel da estrutura "     )
Aadd( aHelpPor, "deseja visualizar. Se preenchido como "   )
Aadd( aHelpPor, "(branco), ira exibir todos os niveis."    )

Aadd( aHelpEng, "Enter up to which level of structure "    )
Aadd( aHelpEng, "you want to view. If it left (in blank)"  )
Aadd( aHelpEng, ", all levels will be displayed."          )

Aadd( aHelpSpa, "Informe hasta que nivel de la estructura ")
Aadd( aHelpSpa, "desea visualizar. Si se deja en blanco, " )
Aadd( aHelpSpa, "se mostraran todos los niveles."          )

PutSx1( "RFAT017","03","Imprime Ate Nivel ?","¿Imprime hasta Nivel ?","Print To Level ?","mv_ch3",;
"C",3,0,0,"G","","","","S","mv_par03","","","","","","","","","","","","","","","","",;
aHelpPor,aHelpEng,aHelpSpa)

Return Nil


/*--------------------------------*/
Static Function BuscaEntrada(_cProd,_emiss)
/*--------------------------------*/
Local _cAlias := GetNextAlias()
Local _aRet := {} 

BeginSQL Alias _cAlias
    SELECT TOP 1
    D1_DOC,
    D1_SERIE,
    D1_VUNIT,
    D1_DTDIGIT,
    D1_PICM,
    F1_EMISSAO,
    F1_CHVNFE
    FROM SD1010 D1
    INNER JOIN SF1010 F1 ON
    D1_FILIAL = F1_FILIAL
    AND D1_DOC = F1_DOC
    AND D1_SERIE = F1_SERIE
    AND D1_FORNECE = F1_FORNECE
    AND D1_LOJA = F1_LOJA
    AND SUBSTRING(D1_CF,2,3) = '101'
    AND D1_TIPO = 'N'
    AND F1.%notdel%
    WHERE
    D1.%notdel%
    AND D1_COD = %Exp:_cProd%
    AND D1_DTDIGIT <= %Exp:DTOS(_emiss)%
    ORDER BY D1_DTDIGIT DESC
EndSQL
//GetLastQuery()

_aRet := {(_cAlias)->D1_VUNIT,(_cAlias)->D1_DOC,(_cAlias)->D1_PICM,(_cAlias)->F1_CHVNFE}

(_cAlias)->(dbCloseArea())

Return(_aRet)


/*--------------------------------*/
Static Function fRetBaseICM(_cProd)
/*--------------------------------*/

Local _cAlias := GetNextAlias()
Local _aRet := {} 

BeginSQL Alias _cAlias
    SELECT * 
    FROM ( SELECT D1_BASEICM/D1_QUANT AS D1_BASEICM, SUBSTR(D1_CLASFIS,1,1) AS ORIGEM
            FROM %Table:SD1% D1
              INNER JOIN %Table:SB1% B1
              ON D1_COD = B1_COD
            WHERE D1.%notdel% 
              AND B1.%notdel% 
              AND D1_COD     = %Exp:_cProd%
              AND D1_BASEICM > 0
              AND D1_QUANT > 0
              AND SUBSTR(D1_CF,2,3) = '101'
            ORDER BY D1_DTDIGIT DESC )
    WHERE ROWNUM = 1
EndSQL

_aRet := { (_cAlias)->D1_BASEICM , (_cAlias)->ORIGEM }

(_cAlias)->(dbCloseArea())

Return(_aRet)
