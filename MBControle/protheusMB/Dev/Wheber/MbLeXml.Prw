#Include "Protheus.ch"

User Function MbLexml()

Private aFiles := {}
Private aCte := {}
Private cAviso := ''
Private cErro := ''
Private cXml := ''
Private cBaseDir := ''

Processa({||ProcXml()},"Leitura XML","Lendo Arquivo XML, aguarde...")

If Len(aCte) > 0
    oReport := ReportDef()
    FWMsgRun(, {|| oReport:PrintDialog() }, "Processando", "Lendo XML..." )
EndIf

Return()

Static Function ProcXml()

cBaseDir:= cGetFile( '*.xml|*.xml' , 'CTE (Xml)', 1, 'C:\', .F., nOR( GETF_LOCALHARD, GETF_LOCALFLOPPY, GETF_RETDIRECTORY ),.T., .T. )

If !ExistDir( cBaseDir+"Report" )
    MakeDir( cBaseDir+"Report" )
Endif

If !ExistDir( cBaseDir+"Processado" )
    MakeDir( cBaseDir+"Processado" )
Endif

If !ExistDir(cBaseDir+"Processado\"+Dtos(Date()) )
    MakeDir(cBaseDir+"Processado\"+Dtos(Date()) )
    MakeDir(cBaseDir+"Processado\"+Dtos(Date())+'\problema' )
EndIf

aFiles := Directory(cBaseDir+'*.xml')

ProcRegua(Len(aFiles))

If Len(aFiles)> 0

    For f := 1 To Len(aFiles)
        IncProc(aFiles[f][1])
        aDoc := {}
        nArq := fOpen( cBaseDir + aFiles[f][1])
        nRead := fRead(nArq,@cXml,40960)
        fClose(nArq)
        oCte :=  XmlParser(cXml,"_",@cAviso,@cErro)
        If (oCte == NIL )
            MsgAlert("Falha ao gerar Objeto XML : "+cErro+" / "+cAviso,aFiles[f][1])
            __CopyFile(cBaseDir+aFiles[f][1],cBaseDir+"Processado\"+Dtos(Date())+'\problema\'+aFiles[f][1])
            If fErase(cBaseDir+aFiles[f][1]) == -1
                MsgAlert("Error in the file deletion :" + STR(FERROR()),cBaseDir+aFiles[f][1])
            Endif
            Loop
        else
            Conout('Lendo: '+aFiles[f][1])
        Endif

        oNf := oCte:_CTEPROC:_CTE
        oImposto := oNf:_InfCte:_vPrest
        oCarga   := oNf:_InfCte:_InfCteNORM:_InfCarga:_InfQ

        cTransp  := oNf:_InfCte:_EMIT:_XNOME:Text
        cCte     := oNf:_InfCte:_IDE:_NCT:TEXT
        cSerie   := oNf:_InfCte:_IDE:_SERIE:TEXT
        cUfEnv   := oNf:_InfCte:_IDE:_UFENV:TEXT
        cUfFim   := oNf:_InfCte:_IDE:_UFFIM:TEXT
        cMunFim  := oNf:_InfCte:_IDE:_XMUNFIM:TEXT
        nValCte  := Val(oImposto:_VREC:TEXT)
    
        If Type("oNf:_INFCTE:_INFCTENORM:_INFDOC:_INFNFE:_CHAVE:TEXT") == 'C'
            aAdd(aDoc,oNf:_INFCTE:_INFCTENORM:_INFDOC:_INFNFE:_CHAVE:TEXT)
        ElseIf Type("oNf:_INFCTE:_INFCTENORM:_INFDOC:_INFNFE") == "A"
            For i := 1 to Len(oNf:_INFCTE:_INFCTENORM:_INFDOC:_INFNFE)
                aAdd(aDoc,oNf:_INFCTE:_INFCTENORM:_INFDOC:_INFNFE[i]:_CHAVE:TEXT)
            Next i
        Else
            aAdd(aDoc,'')
        EndIf

        nDescon := nTrt := nDesp := nEmex := nPedagio := nTas := nGris := nFreteFM := nFreteFP := nFreteV := nOutros := 0
        nPesAf := nPesBCal := nQtdVol := nPesDecl := nPesCub := nMetros := nVolume := nPOutros := 0

        If ValType(oImposto:_comp) == "O"
             Do Case
                Case Upper(AllTrim(oImposto:_COMP:_XNOME:TEXT)) == "PEDAGIO"
                    nPedagio :=  Val(oImposto:_COMP:_VCOMP:TEXT)
                Case Upper(AllTrim(oImposto:_COMP:_XNOME:TEXT)) == "TAS"
                    nTas  := Val(oImposto:_COMP:_VCOMP:TEXT)
                Case Upper(AllTrim(oImposto:_COMP:_XNOME:TEXT)) == "GRIS"
                    nGris := Val(oImposto:_COMP:_VCOMP:TEXT)
                Case Upper(AllTrim(oImposto:_COMP:_XNOME:TEXT)) == "FRETE PESO (FM)"
                    nFreteFM  := Val(oImposto:_COMP:_VCOMP:TEXT)
                Case Upper(AllTrim(oImposto:_COMP:_XNOME:TEXT)) == "FRETE PESO (FP)" .Or. Upper(AllTrim(oImposto:_COMP[Imp]:_XNOME:TEXT)) == "FRETE PESO"
                    nFreteFP  := Val(oImposto:_COMP:_VCOMP:TEXT)
                Case Upper(AllTrim(oImposto:_COMP:_XNOME:TEXT)) == "FRETE VALOR"
                    nFreteV := Val(oImposto:_COMP:_VCOMP:TEXT)
                Case Upper(AllTrim(oImposto:_COMP:_XNOME:TEXT)) == "EMEX"
                    nEmex := Val(oImposto:_COMP:_VCOMP:TEXT)
                Case Upper(AllTrim(oImposto:_COMP:_XNOME:TEXT)) == "DESCONTO"
                    nDescon := Val(oImposto:_COMP:_VCOMP:TEXT)
                Case Upper(AllTrim(oImposto:_COMP:_XNOME:TEXT)) == "TRT"
                    nTrt := Val(oImposto:_COMP:_VCOMP:TEXT)
                Case Upper(AllTrim(oImposto:_COMP:_XNOME:TEXT)) == "DESPACHO"
                    nDesp := Val(oImposto:_COMP:_VCOMP:TEXT)
                OTHERWISE
                    nOutros := cValImp := oImposto:_COMP[Imp]:_VCOMP:TEXT
                EndCase
        Else
            
            For imp := 1 To Len(oImposto:_comp)
                Do Case
                    Case Upper(AllTrim(oImposto:_COMP[Imp]:_XNOME:TEXT)) == "PEDAGIO"
                        nPedagio :=  Val(oImposto:_COMP[Imp]:_VCOMP:TEXT)
                    Case Upper(AllTrim(oImposto:_COMP[Imp]:_XNOME:TEXT)) == "TAS"
                        nTas  := Val(oImposto:_COMP[Imp]:_VCOMP:TEXT)
                    Case Upper(AllTrim(oImposto:_COMP[Imp]:_XNOME:TEXT)) == "GRIS"
                        nGris := Val(oImposto:_COMP[Imp]:_VCOMP:TEXT)
                    Case Upper(AllTrim(oImposto:_COMP[Imp]:_XNOME:TEXT)) == "FRETE PESO (FM)"
                        nFreteFM  := Val(oImposto:_COMP[Imp]:_VCOMP:TEXT)
                    Case Upper(AllTrim(oImposto:_COMP[Imp]:_XNOME:TEXT)) == "FRETE PESO (FP)" .Or. Upper(AllTrim(oImposto:_COMP[Imp]:_XNOME:TEXT)) == "FRETE PESO"
                        nFreteFP  := Val(oImposto:_COMP[Imp]:_VCOMP:TEXT)
                    Case Upper(AllTrim(oImposto:_COMP[Imp]:_XNOME:TEXT)) == "FRETE VALOR"
                        nFreteV := Val(oImposto:_COMP[Imp]:_VCOMP:TEXT)
                    Case Upper(AllTrim(oImposto:_COMP[Imp]:_XNOME:TEXT)) == "EMEX"
                        nEmex := Val(oImposto:_COMP[Imp]:_VCOMP:TEXT)
                    Case Upper(AllTrim(oImposto:_COMP[Imp]:_XNOME:TEXT)) == "DESCONTO"
                        nDescon := Val(oImposto:_COMP[Imp]:_VCOMP:TEXT)
                    Case Upper(AllTrim(oImposto:_COMP[Imp]:_XNOME:TEXT)) == "TRT"
                        nTrt := Val(oImposto:_COMP[Imp]:_VCOMP:TEXT)
                    Case Upper(AllTrim(oImposto:_COMP[Imp]:_XNOME:TEXT)) == "DESPACHO"
                        nDesp := Val(oImposto:_COMP[Imp]:_VCOMP:TEXT)
                    OTHERWISE
                        nOutros := cValImp := oImposto:_COMP[Imp]:_VCOMP:TEXT
                EndCase
            Next Imp
        EndIf
        For crg := 1 to Len(oCarga)
            
            Do Case 
                Case Upper(AllTrim(oCarga[crg]:_TPMED:TEXT)) == "PESO DECLARADO"
                    nPesDecl := Val(oCarga[crg]:_QCarga:TEXT)
                Case Upper(AllTrim(oCarga[crg]:_TPMED:TEXT)) == "PESO CUBADO"
                    nPesCub := Val(oCarga[crg]:_QCarga:TEXT)
                Case Upper(AllTrim(oCarga[crg]:_TPMED:TEXT)) == "METROS CUBICOS"
                    nMetros := Val(oCarga[crg]:_QCarga:TEXT)
                Case Upper(AllTrim(oCarga[crg]:_TPMED:TEXT)) == "VOLUME" .Or. Upper(AllTrim(oCarga[crg]:_TPMED:TEXT)) == "QTDE DE VOLUMES"
                    nVolume := Val(oCarga[crg]:_QCarga:TEXT)
                Case Upper(AllTrim(oCarga[crg]:_TPMED:TEXT)) == "PESO AFERIDO"
                    nPesAf := Val(oCarga[crg]:_QCarga:TEXT)
                Case Upper(AllTrim(oCarga[crg]:_TPMED:TEXT)) == "PESO BASE DE CALCULO"
                    nPesBCal := Val(oCarga[crg]:_QCarga:TEXT)
                OtherWise
                    nPOutros := oCarga[crg]:_QCarga:TEXT
            EndCase
        Next crg
        For d := 1 To Len(aDoc)
            dbSelectArea('SL1')
            dbSetOrder(2)
            dbSeek(StrZero(Val(SubStr(aDoc[d],23,3)),2)+ Padr(Val(SubStr(aDoc[d],23,3)),3) + StrZero(Val(SubStr(adoc[d],26,9)),6) )
            nDespesa := fDespesa(StrZero(Val(SubStr(aDoc[d],23,3)),2), Padr(Val(SubStr(aDoc[d],23,3)),3) , StrZero(Val(SubStr(adoc[d],26,9)),6))
            dbSelectArea('SA1')
            dbSetOrder(1)
            If dbSeek(xFilial('SA1')+SL1->L1_CLIENTE+SL1->L1_LOJA)
                cCliente := SA1->A1_COD+'/'+SA1->A1_LOJA+' '+SA1->A1_NOME
            Else
                cCliente := '.'
            EndIF
            aAdd(aCte,{cCte,;
                    cSerie,;
                    afiles[f][1],;
                    cTransp,;
                    cUfEnv,;
                    cUfFim,;
                    cMunFim,;
                    Padr(Val(SubStr(aDoc[d],23,3)),3),;
                    StrZero(Val(SubStr(adoc[d],26,9)),6),;
                    nPesDecl,;
                    nPesCub,;
                    nMetros,;
                    nVolume,;
                    nPedagio, ;
                    nTas,;
                    nGris,;
                    nFreteFm,;
                    nFreteFP,;
                    nFreteV,;
                    nOutros,;
                    nPoutros,;
                    nEmex,;
                    nDescon,;
                    nTrt,;
                    nDesp,;
                    StrZero(Val(SubStr(aDoc[d],23,3)),2)+ Padr(Val(SubStr(aDoc[d],23,3)),3) + StrZero(Val(SubStr(adoc[d],26,9)),6),;
                    SL1->L1_NUM,;
                    SL1->L1_VLRLIQ*2,;
                    SL1->L1_URETIRA,;
                    SL1->L1_TPFRET,;
                    nPesAf,;
                    nPesBCal,;
                    nValCte,;
                    SL1->L1_SERIE, SL1->L1_DOC, ;
                    nDespesa,;
                    SL1->L1_UPFRETE,;
                    cCliente;
                } )
        Next d

        __CopyFile(cBaseDir+aFiles[f][1],cBaseDir+"Processado\"+Dtos(Date())+'\'+aFiles[f][1])
        If fErase(cBaseDir+aFiles[f][1]) == -1
            MsgAlert("Error in the file deletion :" + STR(FERROR()),cBaseDir+aFiles[f][1])
        Endif
    Sleep(100)
    Next f
Else
    MsgInfo('Não foram encontrados arquivos para processo...',cBasedir)
EndIf

Return()

Static Function ReportDef()

Local oReport
Local oSection1
Local aOrdem := {}	          
Local cPerg := ''    

oReport := TReport():New("ISCTEXML"+Replace(Time(),':',''),'Mapa de CTES', cPerg, {|oReport| ReportPrint(oReport)},'Mapa CTES' )

oReport:SetLandScape(.T.)

oSection1 := TRSection():New(oReport,'Mapa CTEs',,aOrdem)

//oReport:nDevice     := 6//-- Gera arquivo PDF
oReport:nDevice     := 4//-- Gera arquivo Excel
oReport:nRemoteType := NO_REMOTE
oReport:cFile       := cBaseDir+'report\MAPACTE_'+replace(dToc(Date()),'/','_')+'-'+Replace(Time(),':','')+'.xml'
oReport:SetEnvironment(1)//1-Server e 2-Cliente
oReport:nExcelPrintType := 3
  
TRCell():New(oSection1,"CTE"       , ,'Cte'	           , , 10  ,.F.,)
TRCell():New(oSection1,"SERIE"     , ,'Serie'	       , , 30  ,.F.,)
TRCell():New(oSection1,"XML"       , ,'Xml'            , , 50  ,.F.,)
TRCell():New(oSection1,"TRANSP"    , ,'Transportadora' , , 20  ,.F.,)
TRCell():New(oSection1,"ORIGEM"    , ,'Uf Origem'      , , 05  ,.F.,)
TRCell():New(oSection1,"DESTINO"   , ,'Uf Destino'     , , 30  ,.F.,)
TRCell():New(oSection1,"MUNICIPIO" , ,'Municipio'      , , 15  ,.F.,)
TRCell():New(oSection1,"SERNF"     , ,'Serie Nf'       , , 3  ,.F.,)
TRCell():New(oSection1,"NUMNF"     , ,'Doc. Venda '    , , 15  ,.F.,)

TRCell():New(oSection1,"CLIENTE"     , ,'Cliente'    , , 50  ,.F.,)
TRCell():New(oSection1,"PEDIDO"     , ,'Pedido'    , , 06  ,.F.,)
TRCell():New(oSection1,"SERIE"      , ,'Serie'    , , 03  ,.F.,)
TRCell():New(oSection1,"DOCUMENTO"  , ,'Documento'    , , 06  ,.F.,)
TRCell():New(oSection1,"VALOR"      , ,'Valor'    ,'@E 999,999.99' , 15  ,.F.,)
TRCell():New(oSection1,"COLETA"     , ,'Coleta'   , , 10  ,.F.,)
TRCell():New(oSection1,"TPFRET"     , ,'Tipo Frete' , , 10  ,.F.,)
TRCell():New(oSection1,"PERFRET"     , ,'% Frete' , , 10  ,.F.,)

TRCell():New(oSection1,"PESODECL"  , ,'Peso Declarado' ,'@E 999,999.99' , 15  ,.F.,)
TRCell():New(oSection1,"PESOCUB"   , ,'Peso Cub.'      ,'@E 999,999.99' , 15  ,.F.,)
TRCell():New(oSection1,"PESOAFE"   , ,'Peso Aferido'   ,'@E 999,999.99' , 15  ,.F.,)
TRCell():New(oSection1,"PESOBCA"   , ,'Peso Base Calc.','@E 999,999.99' , 15  ,.F.,)
TRCell():New(oSection1,"MT3"       , ,'Mt3'            ,'@E 999,999.99' , 15  ,.F.,)
TRCell():New(oSection1,"VOLUMES"   , ,'Volumes'        ,'@E 999,999.99' , 15  ,.F.,)

TRCell():New(oSection1,"PEDAGIO"   , ,'Pedágio'        ,'@E 999,999.99' , 15  ,.F.,)
TRCell():New(oSection1,"DESPACHO"  , ,'Despacho'      ,'@E 999,999.99' , 15  ,.F.,)
TRCell():New(oSection1,"TAS"       , ,'Tas'            ,'@E 999,999.99' , 15  ,.F.,)
TRCell():New(oSection1,"TRT"       , ,'Trt'            ,'@E 999,999.99' , 15  ,.F.,)
TRCell():New(oSection1,"GRIS"      , ,'GRIS'           ,'@E 999,999.99' , 10  ,.F.,)
TRCell():New(oSection1,"DESCON"    , ,'Desconto'       ,'@E 999,999.99' , 15  ,.F.,)
TRCell():New(oSection1,"FRETEFM"   , ,'Frete Fm'       ,'@E 999,999.99' , 10  ,.F.,)
TRCell():New(oSection1,"FRETEFP"   , ,'Frete Fp'       ,'@E 999,999.99' , 10  ,.F.,)
TRCell():New(oSection1,"FRETEV"    , ,'Frete Valor'    ,'@E 999,999.99' , 10  ,.F.,)
TRCell():New(oSection1,"EMEX"      , ,'Emex'           ,'@E 999,999.99' , 10  ,.F.,)
TRCell():New(oSection1,"TOTAL"     , ,'Total'          ,'@E 999,999.99' , 10  ,.F.,)
TRCell():New(oSection1,"OutrosA"   , ,'Outros A'       ,'@E 999,999.99' , 10  ,.F.,)
TRCell():New(oSection1,"OUTROSB"   , ,'Outros B'       ,'@E 999,999.99' , 10  ,.F.,)
TRCell():New(oSection1,"DESPESAS"   , ,'Despesas'      ,'@E 999,999.99' , 10  ,.F.,)


return(oReport)

Static Function ReportPrint(oReport)

Local oSection1	:= oReport:Section(1) 
Local nOrdem 	:= oSection1:GetOrder()
Local oBreak
Local aDados    := {}

oSection1:Cell("CTE"       ):SetBlock( { || aDados[1] })
oSection1:Cell("SERIE"     ):SetBlock( { || aDados[2] })
oSection1:Cell("XML"       ):SetBlock( { || aDados[3] })
oSection1:Cell("TRANSP"    ):SetBlock( { || aDados[4] })
oSection1:Cell("ORIGEM"    ):SetBlock( { || aDados[5] })
oSection1:Cell("DESTINO"   ):SetBlock( { || aDados[6] })
oSection1:Cell("MUNICIPIO" ):SetBlock( { || aDados[7] })
oSection1:Cell("SERNF"     ):SetBlock( { || aDados[8] })
oSection1:Cell("NUMNF"     ):SetBlock( { || aDados[9] })

oSection1:Cell("PEDIDO"    ):SetBlock( { || aDados[27]})
oSection1:Cell("VALOR"     ):SetBlock( { || aDados[28]})

oSection1:Cell("SERIE"     ):SetBlock( { || aDados[34]})
oSection1:Cell("DOCUMENTO" ):SetBlock( { || aDados[35]})
oSection1:Cell("DESPESAS" ):SetBlock( { || aDados[36]})

oSection1:Cell("COLETA"    ):SetBlock( { || aDados[29]})
oSection1:Cell("TPFRET"    ):SetBlock( { || aDados[30]})

oSection1:Cell("PESODECL"  ):SetBlock( { || aDados[10]})
oSection1:Cell("PESOCUB"   ):SetBlock( { || aDados[11]})
oSection1:Cell("PESOAFE"   ):SetBlock( { || aDados[31]})
oSection1:Cell("PESOBCA"   ):SetBlock( { || aDados[32]})
oSection1:Cell("MT3"       ):SetBlock( { || aDados[12]})
oSection1:Cell("VOLUMES"   ):SetBlock( { || aDados[13]})

oSection1:Cell("PEDAGIO"   ):SetBlock( { || aDados[14]})
oSection1:Cell("DESPACHO"  ):SetBlock( { || aDados[25]})
oSection1:Cell("TAS"       ):SetBlock( { || aDados[15]})
oSection1:Cell("TRT"       ):SetBlock( { || aDados[24]})
oSection1:Cell("GRIS"      ):SetBlock( { || aDados[16]})
oSection1:Cell("FRETEFM"   ):SetBlock( { || aDados[17]})
oSection1:Cell("FRETEFP"   ):SetBlock( { || aDados[18]})
oSection1:Cell("FRETEV"    ):SetBlock( { || aDados[19]})

oSection1:Cell("EMEX"      ):SetBlock( { || aDados[22]})
oSection1:Cell("TOTAL"     ):SetBlock( { || aDados[33]})
oSection1:Cell("OUTROSA"   ):SetBlock( { || aDados[20]})
oSection1:Cell("OUTROSB"   ):SetBlock( { || aDados[21]})

oSection1:Cell("PERFRET"   ):SetBlock( { || aDados[37]})
oSection1:Cell("CLIENTE"   ):SetBlock( { || aDados[38]})

oSection1:SetHeaderPage(.F.)
oSection1:Init()

For n := 1 To Len(aCte)
    aDados := aCte[n]
    oSection1:PrintLine()	
Next n

oSection1:Finish()
Sleep(500)

//FWMsgRun(, {|| ShellExecute( "Open", oReport:cFile, "", cBaseDir, 1 ) }, "Processando", "Abrindo Mapa CTe")

Return()

Static Function fDespesa(cFilSD2, cSerieSD2, cDocSD2)

Local cAlias := GetNextAlias()
Local cQuery := ""
Local nRet   := 0
        
cQuery := " SELECT SUM(D2_UVLRIT+D2_UVLRIPI) DESPESA "
If Val(cFilSD2)> 90
    cQuery += "FROM SD2020 "
Else
    cQuery += "FROM SD2010 "
EndIf
cquery += " WHERE D2_FILIAL = '" + cFilSD2 + "' AND D2_SERIE ='"+cSerieSD2+"' AND D2_DOC = '"+cDocSD2+"' "
cQuery += " AND D_E_L_E_T_ = ' '
dbUseArea(.T.,"TOPCONN",TcGenQry( ,,cQuery ),cAlias,.T.,.T. )
If !(cAlias)->(Eof())
    nRet := (cAlias)->DESPESA
EndIf
(cAlias)->(DbCloseArea())

Return(nRet)
