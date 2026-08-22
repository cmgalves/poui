#INCLUDE 'TOTVS.CH'
#INCLUDE 'TOPCONN.CH'

/* Programa Desenvolvido Para Importação de Informações Adicionais do Cadastro do Cliente. 
	Dev : João Pedro Baldasso. */
User Function MBCliAdi()

    Local aArea := FWGetArea()

    Local cQuery    := ''
    Local cQueryUPD := ''
    Local cAliasQry := ''

    Local cCodCli   := ''
    Local cLojCli   := ''
    Local cNomCli   := ''

    Local cEntPrio  := '' // Cliente Possui Entrega Prioritária?
    Local cExiChap  := '' // Cliente Exige Chapa na Entrega?
    Local cExiAjud  := '' // Cliente Exige Ajudante na Entrega?
    Local cEntAgen  := '' // Cliente Possui Entrega Agendada?
    Local cJanEntr  := '' // Cliente Possui Janela de Entrega?
    Local cDiasEnt  := '' // Dias da Janela de Entrega.
    Local cRespEnt  := '' // Responsável Pela Entrega.
    Local cNumResp  := '' // Número do Responsável Pela Entrega.

    Local cEndPri   := '' // Endereço Principal.
    Local cNumPri   := '' // Número do Endereço Principal.
    Local cCmpPri   := '' // Complemento do Endereço Principal.
    Local cBaiPri   := '' // Bairro do Endereço Principal.
    Local cMunPri   := '' // Município do Endereço Principal.

    Local cEndEnt   := '' // Endereço de Entrega.
    Local cNumEnt   := '' // Número do Endereço de Entrega.
    Local cCmpEnt   := '' // Complemento do Endereço de Entrega.
    Local cBaiEnt   := '' // Bairro do Endereço de Entrega.
    Local cMunEnt   := '' // Município do Endereço de Entrega.
	Local cCepEnt   := '' // CEP do Endereço de Entrega.

	Local cEndCob   := '' // Endereço de Cobrança.
	Local cNumCob   := '' // Número do Endereço de Cobrança.
	Local cCmpCob   := '' // Complemente do Endereço de Cobrança.
	Local cBaiCob   := '' // Bairro do Endereço de Cobrança.
	Local cMunCob   := '' // Munícipio do Endereço de Cobrança.
	Local cCepCob   := '' // CEP do Endereço de Cobrança.

    Local cNmRef1   := '' // Nome da Referência Comercial 1.
    Local cTelRef1  := '' // Telefone da Referência Comercial 1.

    Local cNmRef2   := '' // Nome da Referência Comercial 2.
    Local cTelRef2  := '' // Telefone da Referência Comercial 2.

    Local cNmRef3   := '' // Nome da Referência Comercial 3.
    Local cTelRef3  := '' // Telefone da Referência Comercial 3.


    cQuery := " SELECT TOP 1 WITH TIES                                                                                                  " + CRLF
    cQuery += "    CLIVIEW.CDA_CLIENTE, SA1.A1_NREDUZ AS 'NOME', CLIVIEW.ENTREGA_PRIORITARIA, CLIVIEW.CHAPA_ENTREGA,                    " + CRLF
    cQuery += "    CLIVIEW.AJUDANTE_ENTREGA, CLIVIEW.ENTREGA_AGENDADA, CLIVIEW.JANELA_ENTREGA, CLIVIEW.DIAS_JANELA_ENTREGA,             " + CRLF
    cQuery += "    CLIVIEW.RESPONSAVEL_RECEBIMENTO_ENTREGA, CLIVIEW.CONTATO_RECEBIMENTO_ENTREGA,                                        " + CRLF  

    cQuery += "    CLI.CLI_ENDERECO AS 'ENDPRINCIPAL', CLI.CLI_NUMERO AS 'NUMPRINCIPAL', CLI.CLI_COMPLEMENTO AS 'COMPPRINCIPAL',        " + CRLF 
    cQuery += "    CLI.CLI_BAIRRO AS 'BAIRROPRINCIPAL', CLI.CLI_CODIGOMUNICIPIO AS MUNPRINCIPAL, CLI.CLI_CEP AS 'CEPPRINCIPAL',         " + CRLF

    cQuery += "    CLI.CLI_ENDERECOENTREGA     AS 'ENDENTREGA' , CLI.CLI_NUMEROENTREGA AS 'NUMENTREGA',                                 " + CRLF
    cQuery += "    CLI.CLI_COMPLEMENTOENTREGA  AS 'COMPENTREGA', CLI.CLI_BAIRROENTREGA AS 'BAIRROENTREGA',                              " + CRLF
    cQuery += "    CLI.CLI_CODMUNICIPIOENTREGA AS 'MUNENTREGA' , CLI.CLI_CEPENTREGA    AS 'CEPENTREGA',                 				" + CRLF

	cQuery += "    CLI.CLI_ENDERECOCOBRANCA	    AS 'ENDCOBRANCA' , CLI.CLI_NUMEROCOBRANCA AS 'NUMCOBRANCA',                             " + CRLF
	cQuery += "    CLI.CLI_COMPLEMENTOCOBRANCA  AS 'COMPCOBRANCA', CLI.CLI_BAIRROCOBRANCA AS 'BAIRROCOBRANCA',                          " + CRLF
	cQuery += "    CLI.CLI_CODMUNICIPIOCOBRANCA AS 'MUNCOBRANCA' , CLI.CLI_CEPCOBRANCA    AS 'CEPCOBRANCA',                             " + CRLF

	cQuery += "    CLI.CLI_NOMEREFERENCIA1 AS 'NOMEREF1', CLI.CLI_FONEREFERENCIA1 AS 'FONEREF1',                                        " + CRLF
	cQuery += "    CLI.CLI_NOMEREFERENCIA2 AS 'NOMEREF2', CLI.CLI_FONEREFERENCIA2 AS 'FONEREF2',                                        " + CRLF
	cQuery += "    CLI.CLI_NOMEREFERENCIA3 AS 'NOMEREF3', CLI.CLI_FONEREFERENCIA3 AS 'FONEREF3',                                        " + CRLF
	
	cQuery += "    ADC.CTA_PROCESSADO                                                      												" + CRLF

    cQuery += "    FROM dbo.VW_CLIENTES_ADICIONAIS_EXPANDIDO CLIVIEW                                                                    " + CRLF

    cQuery += "    INNER JOIN AND_CLIENTES_ADICIONAIS ADC ON ADC.CDA_CLIENTE = CLIVIEW.CDA_CLIENTE                                      " + CRLF
    cQuery += "    INNER JOIN SA1010 SA1 ON SA1.A1_COD + SA1.A1_LOJA = CLIVIEW.CDA_CLIENTE                                              " + CRLF
    cQuery += "    INNER JOIN AND_CLIENTES CLI ON REPLACE(REPLACE(REPLACE(CLI.CLI_CGCCPF, '.', ''), '/', ''), '-', '') = SA1.A1_CGC     " + CRLF

    cQuery += "    WHERE SA1.D_E_L_E_T_ = '' AND SA1.A1_XCLIS_N IN ('S','R')                                                            " + CRLF
    cQuery += "    AND   CTA_PROCESSADO <> '1'                                                                                          " + CRLF
    cQuery += "    AND   CLI.CLI_IMPORTADO <> 'S'                                                                                       " + CRLF

    cQuery += "   ORDER BY ROW_NUMBER() OVER (PARTITION BY CLIVIEW.CDA_CLIENTE ORDER BY (SELECT NULL))                                  " 

    cAliasQry := MpSysOpenQuery(cQuery)

    While !(cAliasQry)->(EoF())

        cCodCli  := SubStr((cAliasQry)->CDA_CLIENTE, 1, 6)                    
        cLojCli  := SubStr((cAliasQry)->CDA_CLIENTE, 7, 2)                    
        cNomCli  := Upper(AllTrim((cAliasQry)->NOME))                            
        cEntPrio := Upper(AllTrim((cAliasQry)->ENTREGA_PRIORITARIA))              
        cExiChap := Upper(AllTrim((cAliasQry)->CHAPA_ENTREGA))                    
        cExiAjud := Upper(AllTrim((cAliasQry)->AJUDANTE_ENTREGA))                 
        cEntAgen := Upper(AllTrim((cAliasQry)->ENTREGA_AGENDADA))                
        cJanEntr := Upper(AllTrim((cAliasQry)->JANELA_ENTREGA))                  
        cDiasEnt := Upper(AllTrim((cAliasQry)->DIAS_JANELA_ENTREGA))              
        cRespEnt := Upper(AllTrim((cAliasQry)->RESPONSAVEL_RECEBIMENTO_ENTREGA))  
        cNumResp := Upper(AllTrim((cAliasQry)->CONTATO_RECEBIMENTO_ENTREGA))      

        cEndEnt  := Upper(AllTrim((cAliasQry)->ENDENTREGA))                 
        cNumEnt  := Upper(AllTrim((cAliasQry)->NUMENTREGA))               
        cCmpEnt  := Upper(AllTrim((cAliasQry)->COMPENTREGA))        
        cBaiEnt  := Upper(AllTrim((cAliasQry)->BAIRROENTREGA))               
        cMunEnt  := (cAliasQry)->MUNENTREGA
		cCepEnt  := Upper(AllTrim(((cAliasQry)->CEPENTREGA)))

		cEndCob  := Upper(AllTrim((cAliasQry)->ENDCOBRANCA)) 
		cNumCob  := Upper(AllTrim((cAliasQry)->NUMCOBRANCA)) 
		cCmpCob  := Upper(AllTrim((cAliasQry)->COMPCOBRANCA)) 
		cBaiCob  := Upper(AllTrim((cAliasQry)->BAIRROCOBRANCA)) 
		cMunCob  := (cAliasQry)->MUNCOBRANCA
		cCepCob  := Upper(AllTrim((cAliasQry)->CEPCOBRANCA)) 

        cEndPri  := Upper(AllTrim((cAliasQry)->ENDPRINCIPAL))              
        cNumPri  := Upper(AllTrim((cAliasQry)->NUMPRINCIPAL))            
        cCmpPri  := Upper(AllTrim((cAliasQry)->COMPPRINCIPAL))
        cBaiPri  := Upper(AllTrim((cAliasQry)->BAIRROPRINCIPAL))              
        cMunPri  := (cAliasQry)->MUNPRINCIPAL  

        cNmRef1  := Upper(AllTrim((cAliasQry)->NOMEREF1)) 
        cTelRef1 := Upper(AllTrim((cAliasQry)->FONEREF1))    

        cNmRef2  := Upper(AllTrim((cAliasQry)->NOMEREF2)) 
        cTelRef2 := Upper(AllTrim((cAliasQry)->FONEREF2))  

        cNmRef3  := Upper(AllTrim((cAliasQry)->NOMEREF3)) 
        cTelRef3 := Upper(AllTrim((cAliasQry)->FONEREF3))   
         

        DBSelectArea('ZZO')
        ZZO->(DBSetOrder(1)) // ZZO_FILIAL + ZZO_COD

        IF ZZO->(MSSeek(xFilial('ZZO') + cCodCli + cLojCli))
            Reclock('ZZO',.F.)

			IF cValToChar(Len(cCodCli)) > '8'
				(cAliasQry)->(DBSkip())
			Else
				ZZO->ZZO_COD    := cCodCli
				ZZO->ZZO_LOJA   := cLojCli
				ZZO->ZZO_DESC   := cNomCli
				ZZO->ZZO_ENTPRI := cEntPrio
				ZZO->ZZO_CHAPA  := cExiChap
				ZZO->ZZO_AJUDAN := cExiAjud
				ZZO->ZZO_ENTAGE := cEntAgen 
				ZZO->ZZO_JANENT := cJanEntr
				ZZO->ZZO_DIASJA := cDiasEnt
				ZZO->ZZO_RESPEN := cRespEnt
				ZZO->ZZO_CNTRES := cNumResp

                ZZO->ZZO_NMREF1 := cNmRef1
                ZZO->ZZO_TELRF1 := cTelRef1	
                ZZO->ZZO_NMREF2 := cNmRef2
                ZZO->ZZO_TLREF2 := cTelRef2	
                ZZO->ZZO_NMREF3 := cNmRef3
                ZZO->ZZO_TLREF3 := cTelRef3	
			EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->ENDENTREGA))) .OR. Upper(AllTrim((cAliasQry)->ENDENTREGA)) == 'O MESMO'
                cEndEnt := Upper(AllTrim((cAliasQry)->ENDPRINCIPAL))
                ZZO->ZZO_ENDENT := cEndEnt
            Else
                ZZO->ZZO_ENDENT := cEndEnt
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->NUMENTREGA))) .OR. Upper(AllTrim((cAliasQry)->NUMENTREGA)) == 'O MESMO'
                cNumEnt := Upper(AllTrim((cAliasQry)->NUMPRINCIPAL))
                ZZO->ZZO_NUMEND := cNumEnt
            Else
                ZZO->ZZO_NUMEND := cNumEnt
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->COMPENTREGA))) .OR. Upper(AllTrim((cAliasQry)->COMPENTREGA)) == 'O MESMO'
                cCmpEnt := Upper(AllTrim((cAliasQry)->COMPPRINCIPAL))
                ZZO->ZZO_CMPENT := cCmpEnt
            Else
                ZZO->ZZO_CMPENT := cCmpEnt
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->BAIRROENTREGA))) .OR. Upper(AllTrim((cAliasQry)->BAIRROENTREGA)) == 'O MESMO'
                cBaiEnt := Upper(AllTrim((cAliasQry)->BAIRROPRINCIPAL))  
                ZZO->ZZO_BAIENT := cBaiEnt
            Else    
                ZZO->ZZO_BAIENT := cBaiEnt
            EndIF

            IF Empty((cAliasQry)->MUNENTREGA) .OR. (cAliasQry)->MUNENTREGA == 0
                cMunEnt := (cAliasQry)->MUNPRINCIPAL 
                ZZO->ZZO_MUNENT := cValToChar(cMunEnt)
            Else
                ZZO->ZZO_MUNENT := cValToChar(cMunEnt)
            EndIF

			IF Empty(Upper(AllTrim((cAliasQry)->CEPENTREGA))) .OR. Upper(AllTrim((cAliasQry)->CEPENTREGA)) == 'O MESMO'
                cCepEnt := Upper(AllTrim((cAliasQry)->CEPENTREGA))  
                ZZO->ZZO_CEPENT := cCepEnt
            Else    
                ZZO->ZZO_CEPENT := Upper(AllTrim((cAliasQry)->CEPENTREGA))
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->ENDCOBRANCA))) .OR. Upper(AllTrim((cAliasQry)->ENDCOBRANCA)) == 'O MESMO'
                cEndCob := Upper(AllTrim((cAliasQry)->ENDPRINCIPAL))
                ZZO->ZZO_ENDCOB := cEndCob
            Else
                ZZO->ZZO_ENDCOB := cEndCob
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->NUMCOBRANCA))) .OR. Upper(AllTrim((cAliasQry)->NUMCOBRANCA)) == 'O MESMO'
                cNumCob := Upper(AllTrim((cAliasQry)->NUMPRINCIPAL))
                ZZO->ZZO_NUMCOB := cNumCob
            Else
                ZZO->ZZO_NUMCOB := cNumCob
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->COMPCOBRANCA))) .OR. Upper(AllTrim((cAliasQry)->COMPCOBRANCA)) == 'O MESMO'
                cCmpCob := Upper(AllTrim((cAliasQry)->COMPPRINCIPAL))
                ZZO->ZZO_CMPCOB := cCmpCob
            Else
                ZZO->ZZO_CMPCOB := cCmpCob
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->BAIRROCOBRANCA))) .OR. Upper(AllTrim((cAliasQry)->BAIRROCOBRANCA)) == 'O MESMO'
                cBaiCob := Upper(AllTrim((cAliasQry)->BAIRROPRINCIPAL))  
                ZZO->ZZO_BAICOB := cBaiCob
            Else    
                ZZO->ZZO_BAICOB := cBaiCob
            EndIF

            IF Empty((cAliasQry)->MUNCOBRANCA) .OR. (cAliasQry)->MUNCOBRANCA == 0
                cMunCob := (cAliasQry)->MUNPRINCIPAL 
                ZZO->ZZO_MUNCOB := cValToChar(cMunCob)
            Else
                ZZO->ZZO_MUNCOB := cValToChar(cMunCob)
            EndIF

			IF Empty(Upper(AllTrim((cAliasQry)->CEPCOBRANCA))) .OR. Upper(AllTrim((cAliasQry)->CEPCOBRANCA)) == 'O MESMO'
                cCepCob := Upper(AllTrim((cAliasQry)->CEPCOBRANCA))  
                ZZO->ZZO_CEPCOB := cCepCob
            Else    
                ZZO->ZZO_CEPCOB := Upper(AllTrim((cAliasQry)->CEPCOBRANCA))
            EndIF

            ZZO->(MsUnLock())
        Else
            Reclock('ZZO',.T.)

				IF cValToChar(Len(cCodCli)) > '8'
					(cAliasQry)->(DBSkip())
				Else
					ZZO->ZZO_COD    := cCodCli
					ZZO->ZZO_LOJA   := cLojCli
					ZZO->ZZO_DESC   := cNomCli
					ZZO->ZZO_ENTPRI := cEntPrio
					ZZO->ZZO_CHAPA  := cExiChap
					ZZO->ZZO_AJUDAN := cExiAjud
					ZZO->ZZO_ENTAGE := cEntAgen 
					ZZO->ZZO_JANENT := cJanEntr
					ZZO->ZZO_DIASJA := cDiasEnt
					ZZO->ZZO_RESPEN := cRespEnt
					ZZO->ZZO_CNTRES := cNumResp	

                    ZZO->ZZO_NMREF1 := cNmRef1
                    ZZO->ZZO_TLREF1 := cTelRef1	
                    ZZO->ZZO_NMREF2 := cNmRef2
                    ZZO->ZZO_TLREF2 := cTelRef2	
                    ZZO->ZZO_NMREF3 := cNmRef3
                    ZZO->ZZO_TLREF3 := cTelRef3	
				EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->ENDENTREGA))) .OR. Upper(AllTrim((cAliasQry)->ENDENTREGA)) == 'O MESMO'
                cEndEnt := Upper(AllTrim((cAliasQry)->ENDPRINCIPAL))
                ZZO->ZZO_ENDENT := cEndEnt
            Else
                ZZO->ZZO_ENDENT := cEndEnt
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->NUMENTREGA))) .OR. Upper(AllTrim((cAliasQry)->NUMENTREGA)) == 'O MESMO'
                cNumEnt := Upper(AllTrim((cAliasQry)->NUMPRINCIPAL))
                ZZO->ZZO_NUMEND := cNumEnt
            Else
                ZZO->ZZO_NUMEND := cNumEnt
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->COMPENTREGA))) .OR. Upper(AllTrim((cAliasQry)->COMPENTREGA)) == 'O MESMO'
                cCmpEnt := Upper(AllTrim((cAliasQry)->COMPPRINCIPAL))
                ZZO->ZZO_CMPENT := cCmpEnt
            Else
                ZZO->ZZO_CMPENT := cCmpEnt
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->BAIRROENTREGA))) .OR. Upper(AllTrim((cAliasQry)->BAIRROENTREGA)) == 'O MESMO'
                cBaiEnt := Upper(AllTrim((cAliasQry)->BAIRROPRINCIPAL))  
                ZZO->ZZO_BAIENT := cBaiEnt
            Else    
                ZZO->ZZO_BAIENT := cBaiEnt
            EndIF

			IF Empty(Upper(AllTrim((cAliasQry)->CEPENTREGA))) .OR. Upper(AllTrim((cAliasQry)->CEPENTREGA)) == 'O MESMO'
                cCepEnt := Upper(AllTrim((cAliasQry)->CEPENTREGA))  
                ZZO->ZZO_CEPENT := cCepEnt
            Else    
                ZZO->ZZO_CEPENT := Upper(AllTrim((cAliasQry)->CEPENTREGA))
            EndIF

            IF Empty((cAliasQry)->MUNENTREGA) .OR. (cAliasQry)->MUNENTREGA == 0
                cMunEnt := (cAliasQry)->MUNPRINCIPAL 
                ZZO->ZZO_MUNENT := cValToChar(cMunEnt)
            Else
                ZZO->ZZO_MUNENT := cValToChar(cMunEnt)
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->ENDCOBRANCA))) .OR. Upper(AllTrim((cAliasQry)->ENDCOBRANCA)) == 'O MESMO'
                cEndCob := Upper(AllTrim((cAliasQry)->ENDPRINCIPAL))
                ZZO->ZZO_ENDCOB := cEndCob
            Else
                ZZO->ZZO_ENDCOB := cEndCob
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->NUMCOBRANCA))) .OR. Upper(AllTrim((cAliasQry)->NUMCOBRANCA)) == 'O MESMO'
                cNumCob := Upper(AllTrim((cAliasQry)->NUMPRINCIPAL))
                ZZO->ZZO_NUMCOB := cNumCob
            Else
                ZZO->ZZO_NUMCOB := cNumCob
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->COMPCOBRANCA))) .OR. Upper(AllTrim((cAliasQry)->COMPCOBRANCA)) == 'O MESMO'
                cCmpCob := Upper(AllTrim((cAliasQry)->COMPPRINCIPAL))
                ZZO->ZZO_CMPCOB := cCmpCob
            Else
                ZZO->ZZO_CMPCOB := cCmpCob
            EndIF

            IF Empty(Upper(AllTrim((cAliasQry)->BAIRROCOBRANCA))) .OR. Upper(AllTrim((cAliasQry)->BAIRROCOBRANCA)) == 'O MESMO'
                cBaiCob := Upper(AllTrim((cAliasQry)->BAIRROPRINCIPAL))  
                ZZO->ZZO_BAICOB := cBaiCob
            Else    
                ZZO->ZZO_BAICOB := cBaiCob
            EndIF

            IF Empty((cAliasQry)->MUNCOBRANCA) .OR. (cAliasQry)->MUNCOBRANCA == 0
                cMunCob := (cAliasQry)->MUNPRINCIPAL 
                ZZO->ZZO_MUNCOB := cValToChar(cMunCob)
            Else
                ZZO->ZZO_MUNCOB := cValToChar(cMunCob)
            EndIF

			IF Empty(Upper(AllTrim((cAliasQry)->CEPCOBRANCA))) .OR. Upper(AllTrim((cAliasQry)->CEPCOBRANCA)) == 'O MESMO'
                cCepCob := Upper(AllTrim((cAliasQry)->CEPCOBRANCA))  
                ZZO->ZZO_CEPCOB := cCepCob
            Else    
                ZZO->ZZO_CEPCOB := Upper(AllTrim((cAliasQry)->CEPCOBRANCA))
            EndIF

            ZZO->(MsUnLock())
        EndIF

        cQueryUPD := " UPDATE AND_CLIENTES_ADICIONAIS SET CTA_PROCESSADO = '1' WHERE CDA_CLIENTE = '" + cCodCli + cLojCli + "' "

        TcSqlExec(cQueryUPD)

		ConOut('[MBCliAdi] - Dados do Cliente ' + cCodCli + cLojCli + ' Inseridos / Atualizados com Sucesso.')

        (cAliasQry)->(DBSkip())

    EndDo

    (cAliasQry)->(DBCloseArea())

    FWRestArea(aArea)

Return()
