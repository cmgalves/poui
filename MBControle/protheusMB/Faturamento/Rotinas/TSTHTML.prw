User Function TSTHTML()

    Local cJson     := ""
    Local cHtml     := ""
    Local oSerasa   := Nil
    Local cArqTemp  := ""
    Local cCodCli   := ""
    Local cLojaCli  := ""
    Local aArea     := GetArea()
    Local dDtUlt   := CtoD("")
    Local cHrUlt   := ""
    Local lAchou   := .F.


    // Input do cliente
    cCodCli := FWInputBox("Informe o código do cliente (6 dígitos):", "Serasa - Teste", Space(6))

    If Empty(AllTrim(cCodCli))
        MsgAlert("Cliente não informado.", "Serasa - Teste")
        Return
    EndIf

    cCodCli  := PadR(AllTrim(cCodCli), 6)

    cLojaCli := FWInputBox("Informe a loja do cliente (2 dígitos):", "Serasa - Teste", Space(2))

    If Empty(AllTrim(cLojaCli))
        MsgAlert("Loja não informada.", "Serasa - Teste")
        Return
    EndIf

    cLojaCli := PadR(AllTrim(cLojaCli), 2)

    ConOut("Buscando JSON para cliente: " + cCodCli + "/" + cLojaCli)

    // Acessa ZBW diretamente — campo Memo não funciona via TCGenQry
    DbSelectArea("ZBW")
    ZBW->(DbSetOrder(1)) // Índice: ZBW_FILIAL + ZBW_CLIENT + ZBW_LOJA + ...

    // Navega até o cliente e pega o registro mais recente (último)
    // Precisamos varrer para pegar o último por data

    ZBW->(DbGoTop())

    While !ZBW->(Eof())

        If !ZBW->(Deleted()) .And. ;
           AllTrim(ZBW->ZBW_FILIAL)  == xFilial("ZBW") .And. ;
           AllTrim(ZBW->ZBW_CLIENT) == AllTrim(cCodCli) .And. ;
           AllTrim(ZBW->ZBW_LOJA)   == AllTrim(cLojaCli)

            If Empty(dDtUlt) .Or. ZBW->ZBW_DATA > dDtUlt .Or. ;
               (ZBW->ZBW_DATA == dDtUlt .And. ZBW->ZBW_HORA > cHrUlt)

                dDtUlt  := ZBW->ZBW_DATA
                cHrUlt  := ZBW->ZBW_HORA
                cJson   := ZBW->ZBW_JSON
                lAchou  := .T.
            EndIf

        EndIf

        ZBW->(DbSkip())

    EndDo

    RestArea(aArea)

    If !lAchou

        If MsgYesNo("Nenhuma consulta Serasa encontrada para " + ;
                    AllTrim(cCodCli) + "/" + AllTrim(cLojaCli) + "." + CRLF + CRLF + ;
                    "Deseja realizar uma nova consulta agora?", "Serasa - Teste")

            cJson := U_DEVSERFUN(cCodCli, cLojaCli, "", .F.)

            If Empty(cJson)
                MsgAlert("Falha ao obter relatório da API Serasa." + CRLF + ;
                         "Verifique o log do AppServer.", "Serasa - Teste")
                Return
            EndIf
        Else
            Return
        EndIf

    Else
        ConOut("Cliente: " + cCodCli + "/" + cLojaCli)
        ConOut("Data:    " + DToC(dDtUlt))
        ConOut("Hora:    " + cHrUlt)
        ConOut("Tamanho JSON: " + cValToChar(Len(cJson)))
        ConOut("Primeiros 200 chars: " + SubStr(cJson, 1, 200))
    EndIf

    // Valida o JSON
    If !fTstJsonValido(cJson)
        MsgAlert("JSON inválido ou resposta de erro da API." + CRLF + CRLF + ;
                 "Primeiros 100 chars:" + CRLF + SubStr(cJson, 1, 100), ;
                 "JSON Inválido")
        Return
    EndIf

    // Gera HTML
    oSerasa := DevSerasa():New()
    cHtml   := oSerasa:showHTMLPME(cJson)
    FreeObj(oSerasa)

    ConOut("Tamanho HTML gerado: " + cValToChar(Len(cHtml)))

    If Empty(cHtml) .Or. Len(cHtml) < 100
        MsgAlert("HTML gerado está vazio ou muito pequeno.", "Serasa - Teste")
        Return
    EndIf

    // Salva e abre no navegador
    cArqTemp := GetTempPath() + "serasa_" + AllTrim(cCodCli) + "_" + AllTrim(cLojaCli) + ".html"
    MemoWrite(cArqTemp, cHtml)

    If File(cArqTemp)
        ConOut("Arquivo salvo em: " + cArqTemp)
        ShellExecute("open", cArqTemp, "", "", 1)
        MsgInfo("HTML gerado!" + CRLF + "Arquivo: " + cArqTemp, "Serasa - Teste")
    Else
        MsgAlert("Falha ao gravar arquivo temporário.", "Serasa - Teste")
    EndIf

Return

Static Function fTstJsonValido(cJson)

    Local lValido := .F.
    Local oJson   := Nil

    cJson := If(ValType(cJson) == "C", cJson, "")

    If Empty(cJson)
        Return .F.
    EndIf

    If Left(AllTrim(cJson), 1) == "[" .Or. ;
       "[ERROR]" $ cJson              .Or. ;
       '"code":"5' $ cJson            .Or. ;
       '"code":"4' $ cJson

        ConOut("JSON rejeitado - resposta de erro da API")
        ConOut("Conteudo: " + SubStr(cJson, 1, 200))
        Return .F.
    EndIf

    oJson := JsonObject():New()

    If oJson:FromJson(cJson) == Nil
        If oJson:HasProperty("reports") .And. Len(oJson["reports"]) > 0
            lValido := .T.
            ConOut("JSON valido - " + cValToChar(Len(oJson["reports"])) + " report(s)")
        Else
            ConOut("JSON parseado mas sem propriedade 'reports'")
        EndIf
    Else
        ConOut("Falha no parse do JSON")
    EndIf

    FreeObj(oJson)

Return lValido
