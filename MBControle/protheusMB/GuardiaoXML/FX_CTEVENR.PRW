#Include 'Protheus.ch'
#Include 'RwMake.ch'
#Include 'TbiConn.ch'
#Include 'Fileio.ch'
#Include 'Totvs.ch'
#Include 'Topconn.ch'
#Include 'Fwbrowse.ch'
#INCLUDE "XMLXFUN.CH"
#INCLUDE 'FWMVCDEF.CH'

/***********************************************************************************
|----------------------------------------------------------------------------------|
|* Programa   | FX_CTEVENR                                      Data | 14/06/2024 *|
|----------------------------------------------------------------------------------|
|* Autor      | Tree Space Evolução em negócios                                   *|
|----------------------------------------------------------------------------------|
|* Utilização | Realiza a gravação da Chave do CTE de Vendae suas chaves          *| 
|* referenciadas na tabela ZXF dos documentos já lançados na SF1                  *|
|----------------------------------------------------------------------------------|
|* Descricao  | Grava chaves CTE de Venda na tabela ZXF                           *|
|*            |                                                                   *|
|----------------------------------------------------------------------------------|
***********************************************************************************/


User Function FX_CTEVENR(aParam,cPar02)

    Local cQry      := ""
    Local cQry1     := ""
    Local cChvnfe   := ""
    Local cnDoc     := ""


    Local cData1    := DToS(Date())
    Local cData2    := DToS(Date()-200)

    Local lGrvChvCte   
    Local cPathPad      
   

    Local nX := 0
    Local nZ := 0
    Local nY := 0
    Local nV := 0
    Local nI := 0
    Local nT := 0
   
    Local aFiles    := {}
    Local aCtes     := {}
    Local aChvs     := {}
    Local aNfes     := {}
    Local anDoc     := {}

    Local lChv := .F.
    Local lDoc := .F.
    Local lAuto		:= ValType(aParam) != "U"
    Local lRetXMLMng

    // API

    Local nTimeOut := 120
	Local aHeadOut := {}
	Local cHeadRet := ""
	Local sPostRet := ""
    Local cUrlAux  := "http://18.219.34.227:8095/api/documento/"
    Local cToken   
    Local aJson := {}
	Local oJson := NIL
    Local lRet
	Local nRetParser := 0
	Local oJHM := .F.

    Private cPrefix	
    Private _cZX1	
	Private _cZXF	

    if lAuto
        If ValType(aParam) == "C"
            aParam := {aParam,cPar02}
        EndIf
    endif

	//If lAuto	

        if lAuto
            RPCSetType(3)
            PREPARE ENVIRONMENT EMPRESA aParam[1] FILIAL aParam[2]
        endif

    
        lGrvChvCte    := SuperGetMV("FXT_CHVCTE",.T.,.F.)
        cPathPad      := SuperGetMV("FXT_PATHPD",.T.,"\XMLNFE_G\") //+ "PROCESSADO\"
        cPrefix	      := SuperGetMV("FXT_PREFIX",.T.,"ZX") 
        cToken        := SuperGetMV("FXT_TOKEN",.T.,"")
        _cZX1	:= cPrefix+"1"
        _cZXF	:= cPrefix+"F"
        if lGrvChvCte

            If Select("TRB") > 0
                TRB->(dbCloseArea())
            Endif
        
            /*cQry += " SELECT SF1.F1_CHVNFE, SF1.F1_FILIAL FROM " + RetSqlName("SF1") + " SF1 "
            cQry += " WHERE NOT EXISTS ( SELECT ZXF.ZXF_CHVCTE FROM " + RetSqlName("ZXF") + " ZXF WHERE ZXF.ZXF_CHVCTE = SF1.F1_CHVNFE AND ZXF.D_E_L_E_T_ = ' ' ) "
            cQry += " AND SF1.D_E_L_E_T_ = ' ' AND ( SF1.F1_DTDIGIT BETWEEN  '"+ cData2 + "' AND '"+ cData1 +"' ) AND SF1.F1_STATUS = 'A' AND SF1.F1_ESPECIE = 'CTE'  "*/

            cQry := " SELECT ZX1.ZX1_CHVNFE, ZX1.ZX1_FILIAL FROM " + RetSqlName("ZX1") + " ZX1 "
            cQry += " WHERE ZX1.D_E_L_E_T_ = ' ' AND ZX1.ZX1_TPXML = '2' AND ZX1.ZX1_EMISSA > '"+dTos((dDatabase - 40))+"' ORDER BY ZX1.ZX1_EMISSA" //AND ( SF1.F1_DTDIGIT BETWEEN  '"+ cData2 + "' AND '"+ cData1 +"' ) AND SF1.F1_STATUS = 'A' AND SF1.F1_ESPECIE = 'CTE'  "

            //cQry := ChangeQuery(cQry)
            dbUseArea(.T., "TOPCONN", TCGenQry(,,cQry), "TRB", .F., .T.)

            conout(cQry)

            while !TRB->(EoF())

                aadd(aCtes, {TRB->ZX1_FILIAL, TRB->ZX1_CHVNFE} )

                TRB->(dbSkip())
            enddo

            conout(">>>> Passei Primeira Query")
            
            for nX := 1 to len(aCtes)

                //aFiles := Directory(cPathPad+aCtes[nX,2]+".XML", "D") // encontra o arquivo no diretório

                nHdl := fOpen(cPathPad+aCtes[nX,2]+".XML",FO_READ+FO_SHARED) // abre o arquivo

                if !(file(cPathPad+aCtes[nX,2]+".XML"))

                    nHdl := fOpen(cPathPad+"PROCESSADO\"+aCtes[nX,2]+".XML",FO_READ+FO_SHARED) // abre o arquivo

                endif

                IF nHdl == -1
                    ConOut("Nao foi possivel abrir o arquivo " + aCtes[nX,2])
                    loop
                EndIf                

                oXML := TXMLManager():New()

                nTamFile := fSeek(nHdl,0,FS_END)
                fSeek(nHdl,0,FS_SET)
                cBuffer := Space(nTamFile)                 // Variavel para criacao da linha do registro para leitura
                nBtLidos := fRead(nHdl,@cBuffer,nTamFile)  // Leitura  do arquivo XML
                fClose(nHdl)

                //Executa o PARSE na string XML
                lRetXMLMng := oXML:Parse( cBuffer ) // Parse para ver a tag principal do XML e validar o tipo do doc.

                If !lRetXMLMng

                    //Se deu algum problema no PARSE, tenta retirar do XML o caracter CHR(10) que pode ser o causador do problema
                    cBuffer := Replace(cBuffer,Chr(10), "")

                    //Tenta fazer o PARSE novamente
                    lRetXMLMng := oXML:Parse( cBuffer )

                EndIf

                //Registra o NAMESPACE do arquivo XML
                If lRetXMLMng

                    aNS := oXML:XPathGetRootNsList()
                        
                    For nT := 1 to len(aNS)
                        
                        If Alltrim(aNS[nT,2]) == "http://www.portalfiscal.inf.br/cte"
                            lRetXMLMng := oXML:XPathRegisterNS( "ns", "http://www.portalfiscal.inf.br/cte" )
                            exit				
                        Else
                            Conout("********* ERRO NAMESPACE *********")
                            Conout(Alltrim(aNS[nT,2]))
                            lRetXMLMng := .F.
                        Endif

                    Next

                    If !lRetXMLMng
                        cMsgAbort := "ERRO ao registrar o NAMESPACE: " + oXML:Error()
                    EndIf

                Else
                    If !Empty( oXML:Error() )
                        cMsgAbort := "ERRO ao executar o método PARSE: " + oXML:Error()
                    ElseIf !Empty( oXML:Warning() )
                        cMsgAbort := "AVISO ao executar o método PARSE: " + oXML:Warning()
                    EndIf
                EndIf

                ConOut(">>>> Encontrado o Arquivo na Processados - " + aCtes[nX,2])

                IF lRetXMLMng

                    oXML := XmlParser(cBuffer,"_","","")
                    aNfes   := {}
                    aChvs   := {}
                    lChv    := .F.
                    cChvnfe := ""

                    _aFilial := FWLoadSM0()

                    if lAuto                    
                        for nI := 1 to len(_aFilial)
                            if aParam[1] = _aFilial[nI,1] .and. aParam[2] = _aFilial[nI,2]
                                cCgcAux := _aFilial[nI,18]
                                exit
                            endif
                        next
                    else
                        for nI := 1 to len(_aFilial)
                            if cEmpAnt = _aFilial[nI,1] .and. cFilAnt = _aFilial[nI,2]
                                cCgcAux := _aFilial[nI,18]
                                exit
                            endif
                        next
                    endif

                    if oXML:_CTEPROC:_CTE:_INFCTE:_IDE:_TPCTE:TEXT == "0"

                        if type("oXML:_CTEPROC:_CTE:_INFCTE:_INFCTENORM:_INFDOC:_INFNFE")<>"U" // se tiver a tag da chave entra

                            ConOut(">>>> Existe Chave no XML")

                            if valtype(oXML:_CTEPROC:_CTE:_INFCTE:_INFCTENORM:_INFDOC:_INFNFE) == "O"

                                cChvnfe := oXML:_CTEPROC:_CTE:_INFCTE:_INFCTENORM:_INFDOC:_INFNFE:_CHAVE:TEXT
                                //ConOut("-------------- Chave única = " + cChvnfe)
                                lChv := .T.

                            elseif valtype(oXML:_CTEPROC:_CTE:_INFCTE:_INFCTENORM:_INFDOC:_INFNFE) == "A"

                                for nY := 1 to len(oXML:_CTEPROC:_CTE:_INFCTE:_INFCTENORM:_INFDOC:_INFNFE)
                                    aadd(aChvs,{oXML:_CTEPROC:_CTE:_INFCTE:_INFCTENORM:_INFDOC:_INFNFE[nY]:_CHAVE:TEXT})
                                    //ConOut("-------------- Chave Múltipla = " + aChvs[nY,1])
                                    lChv := .T.  
                                next

                            endif
                            
                        elseif oXML:_CTEPROC:_CTE:_INFCTE:_REM:_CNPJ:TEXT == cCgcAux // se não, valida se de fato é de venda através do remetente

                            if   type("oXML:_CTEPROC:_CTE:_INFCTE:_INFCTENORM:_INFDOC:_INFOUTROS")<>"U" // se tiver a tag que apresenta os docs entra

                                if valtype(oXML:_CTEPROC:_CTE:_INFCTE:_INFCTENORM:_INFDOC:_INFOUTROS:_NDOC) == "O"

                                    cnDoc := oXML:_CTEPROC:_CTE:_INFCTE:_INFCTENORM:_INFDOC:_INFOUTROS:_NDOC:TEXT
                                    //ConOut("-------------- Documento único = " + cnDoc)
                                    lDoc := .T.

                                elseif valtype(oXML:_CTEPROC:_CTE:_INFCTE:_INFCTENORM:_INFDOC:_INFOUTROS:_NDOC) == "A"

                                    for nY := 1 to len(oXML:_CTEPROC:_CTE:_INFCTE:_INFCTENORM:_INFDOC:_INFOUTROS:_NDOC)
                                        aadd(anDoc,{oXML:_CTEPROC:_CTE:_INFCTE:_INFCTENORM:_INFDOC:_INFOUTROS[nY]:_NDOC:TEXT})
                                        //ConOut("-------------- Documento Múltiplo = " + anDoc[nY,1])
                                        lDoc := .T.  
                                    next

                                endif

                            endif

                        endif

                    endif

                    cEmis := oXML:_CTEPROC:_CTE:_INFCTE:_IDE:_DHEMI:TEXT
                    cEmissa := left(cEmis,10)
                    cData := sToD(left(cEmissa,4) + SUBSTR(cEmissa,6,2) + right(cEmissa,2))

                    nTotNF := val(oXML:_CTEPROC:_CTE:_INFCTE:_VPREST:_vTPrest:TEXT)
                    

                    if lChv

                        cQry1 := ""
        
                        If Select("TRB1") > 0
                            TRB1->(dbCloseArea())
                        Endif
    
                        cQry1 += " SELECT SF2.F2_CHVNFE, SF2.F2_FILIAL FROM " + RetSqlName("SF2") + " SF2 "
                        cQry1 += " WHERE SF2.F2_CHVNFE IN ( "
                            if cChvnfe != ""
                                cQry1 += "'" +  alltrim(cChvnfe) + "'"
                            else
                                for nZ:= 1 to len(aChvs) 
                                    if aChvs[nZ,1] != "" .and. nZ = 1
                                        cQry1 += "'" + alltrim(aChvs[nZ,1])+"'"
                                    elseif	aChvs[nZ,1] != "" .and. nZ > 1
                                        cQry1 += "," + "'" + alltrim(aChvs[nZ,1])+"'"
                                    endif
                                next
                            endif
                        cQry1 += " )  "
                        cQry1 += " AND SF2.D_E_L_E_T_ = ' ' "

                        cQry1 := ChangeQuery(cQry1)
                        dbUseArea(.T., "TOPCONN", TCGenQry(,,cQry1), "TRB1", .F., .T.)

                    elseif lDoc
        
                        If Select("TRB1") > 0
                            TRB1->(dbCloseArea())
                        Endif

                        cQry1 += " SELECT SF2.F2_CHVNFE, SF2.F2_FILIAL FROM " + RetSqlName("SF2") + " SF2 "
                        cQry1 += " WHERE SF2.F2_DOC IN ( "
                        if cnDoc != ""
                            cQry1 += "'" +  alltrim(cnDoc) + "'"
                        else
                            for nZ:= 1 to len(anDoc) 
                                if anDoc[nZ,1] != "" .and. nZ = 1
                                    cQry1 += "'" + alltrim(anDoc[nZ,1])+"'"
                                elseif	anDoc[nZ,1] != "" .and. nZ > 1
                                    cQry1 += "," + "'" + alltrim(anDoc[nZ,1])+"'"
                                endif
                            next
                        endif
                        cQry1 += " )  "
                        cQry1 += " AND SF2.F2_SERIE LIKE '%01' AND SF2.D_E_L_E_T_ = ' ' "

                        cQry1 := ChangeQuery(cQry1)
                        dbUseArea(.T., "TOPCONN", TCGenQry(,,cQry1), "TRB1", .F., .T.)
                    

                    endif
                        
                    if lChv .OR. lDoc

                        while !TRB1->(EoF()) 

                            aadd(aNfes, {TRB1->F2_FILIAL, TRB1->F2_CHVNFE})

                            TRB1->(dbSkip())
                        enddo

                        for nV := 1 to len(aNfes)
                            if !(_cZXF)->(MsSeek(aNfes[nV,1] + aCtes[nX,2] + aNfes[nV,2]))
                                RecLock("ZXF",.T.)
                                    (_cZXF)->&(_cZXF+"_FILIAL") := aNfes[nV,1]
                                    (_cZXF)->&(_cZXF+"_CHVCTE") := aCtes[nX,2]
                                    (_cZXF)->&(_cZXF+"_CHVNFE") := aNfes[nV,2]
                                    (_cZXF)->&(_cZXF+"_EMISSA") := cData
                                    (_cZXF)->&(_cZXF+"_TOTNF") := nTotNF                                    
                                MsUnLock()	
                                ConOut(">>>> Gravado na ZXF " + aCtes[nX,2] )
                            else
                                ConOut(">>>> Já esta gravado na ZXF " + aCtes[nX,2] )
                            endif
                        next

                    endif

                endif

            next

        endif

        RESET ENVIRONMENT
        ConOut(">>>> FINALIZADO PROCESSO ZXF <<<<"  )
    //endif

Return
