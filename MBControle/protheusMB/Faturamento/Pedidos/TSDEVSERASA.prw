#Include "Protheus.ch"
#Include "TopConn.ch"

//-------------------------------------------------------------------
/*/{Protheus.doc} TSDEVSERASA
Programa de exemplo para uso da classe DevSerasa
Demonstra a consulta ao webservice do Serasa

@type        function
@author      Desenvolvedor ADVPL
@since       16/11/2024
@version     1.0

@example
    U_TSDEVSERASA()
/*/
//-------------------------------------------------------------------
User Function TSDEVSERASA()

    Local oSerasa       := Nil
    Local cCnpj         := ""
    Local cCliente      := ""
    Local cLoja         := ""
    Local cRelatorio    := ""
    Local lContinua     := .T.
    
    ConOut(Replicate("=", 80))
    ConOut("[TSDEVSERASA] Iniciando teste de integra��o com Serasa")
    ConOut(Replicate("=", 80))
    
    // Solicita dados do cliente
    cCliente := FWInputBox("Informe o c�digo do cliente:", "")
    
    If Empty(cCliente)
        MsgAlert("C�digo do cliente não informado!", "Aten��o")
        lContinua := .F.
    EndIf
    
    If lContinua
        cLoja := FWInputBox("Informe a loja do cliente:", "")
        
        If Empty(cLoja)
            MsgAlert("Loja n�o informada!", "Aten��o")
            lContinua := .F.
        EndIf
    EndIf
    
    If lContinua
        cCnpj := FWInputBox("Informe o CNPJ (opcional):", "")
    EndIf
    
    If lContinua
        
        // Instancia a classe
        oSerasa := DevSerasa():New()
        
        ConOut("[TSDEVSERASA] Classe instanciada com sucesso")
        
        // Passo 1: Gera o token de autenticação
        ConOut("[TSDEVSERASA] Etapa 1: Gerando token de autenticação...")
        
        If oSerasa:createToken()
            
            ConOut("[TSDEVSERASA] Token gerado com sucesso!")
            ConOut("[TSDEVSERASA] Access Token: " + Left(oSerasa:getAccessToken(), 50) + "...")
            
            // Passo 2: Consulta o relatório
            ConOut("[TSDEVSERASA] Etapa 2: Consultando relatório no Serasa...")
            
            cRelatorio := oSerasa:reportSerasa(cCnpj)
            
            If !Empty(cRelatorio)
                
                ConOut("[TSDEVSERASA] Relatório obtido com sucesso!")
                ConOut("[TSDEVSERASA] Tamanho do JSON: " + cValToChar(Len(cRelatorio)) + " bytes")
                
                // Passo 3: Grava a consulta
                ConOut("[TSDEVSERASA] Etapa 3: Gravando consulta no banco de dados...")
                
                If oSerasa:gravaConsulta(cCliente, cLoja, cRelatorio)
                    
                    ConOut("[TSDEVSERASA] Consulta gravada com sucesso!")
                    
                    MsgInfo("Consulta realizada e gravada com sucesso!" + CRLF + CRLF + ;
                            "Cliente: " + cCliente + "/" + cLoja + CRLF + ;
                            "Data/Hora: " + DToC(Date()) + " " + Time() + CRLF + ;
                            "Tamanho JSON: " + cValToChar(Len(cRelatorio)) + " bytes", ;
                            "Sucesso")
                    
                Else
                    ConOut("[TSDEVSERASA] ERRO ao gravar consulta: " + oSerasa:getLastError())
                    MsgAlert("Erro ao gravar consulta: " + CRLF + oSerasa:getLastError(), "Erro")
                EndIf
                
            Else
                ConOut("[TSDEVSERASA] ERRO ao obter relatório: " + oSerasa:getLastError())
                MsgAlert("Erro ao obter relatório: " + CRLF + oSerasa:getLastError(), "Erro")
            EndIf
            
        Else
            ConOut("[TSDEVSERASA] ERRO ao gerar token: " + oSerasa:getLastError())
            MsgAlert("Erro ao gerar token: " + CRLF + oSerasa:getLastError(), "Erro")
        EndIf
        
    EndIf
    
    ConOut(Replicate("=", 80))
    ConOut("[TSDEVSERASA] Teste finalizado")
    ConOut(Replicate("=", 80))

Return

//-------------------------------------------------------------------
/*/{Protheus.doc} DEVSERASAUTO
Função automatizada para consulta Serasa
Pode ser utilizada em rotinas automáticas

@type        function
@author      Desenvolvedor ADVPL
@since       16/11/2024
@version     1.0

@param       cCliente, character, Código do cliente
@param       cLoja, character, Código da loja
@param       cCnpj, character, CNPJ para consulta (opcional)

@return      logical, .T. se consulta foi realizada com sucesso, .F. caso contrário

@example
    U_DEVSERASAUTO("000001", "01", "12345678000190")
/*/
//-------------------------------------------------------------------
User Function DEVSERFUN(cCliente, cLoja, cCnpj,lShowHtml)

    Local oSerasa       := Nil
    Local cRelatorio    := ""
    Local lRet          := .F.
    Local cRptOutPut := ""
    
    Default cCliente    := ""
    Default cLoja       := ""
    Default cCnpj       := ""
    Default lShowHtml   := .F.

    
    // Valida par�metros
    If Empty(cCliente) .Or. Empty(cLoja)
        ConOut("[DEVSERASAUTO] ERRO: Cliente/Loja n�o informados")
        Return .F.
    EndIf
    
    ConOut("[DEVSERASAUTO] Iniciando consulta autom�tica...")
    ConOut("[DEVSERASAUTO] Cliente: " + cCliente + "/" + cLoja)
    
    // Instancia a classe
    oSerasa := DevSerasa():New()
    if oSerasa:lHom == .f.
        dbSelectArea("SA1")
        SA1->(dbSetOrder(1))
        if SA1->(dbSeek(xFilial("SA1")+cCliente+cLoja))
            cCnpj := SA1->A1_CGC
        else 
            alert("Cliente n�o encontrado")
            return ""
        endIf
    else 
      cCnpj :="00000028000129"
    endIf
    
    // Gera token
    If oSerasa:createToken()
        
        // Consulta relat�rio
        cRelatorio := oSerasa:reportSerasa(cCnpj)
        if "[ERROR][AUTHORIZATION-PROCESS]" $ cRelatorio
            alert( cRelatorio )
            return 
        endif 
        If !Empty(cRelatorio)
            
            // Grava consulta
            If oSerasa:gravaConsulta(cCliente, cLoja, cRelatorio)
                lRet := .T.
                ConOut("[DEVSERASAUTO] Consulta realizada e gravada com sucesso!")
            Else
                ConOut("[DEVSERASAUTO] ERRO ao gravar: " + oSerasa:getLastError())
            EndIf
            if lShowHtml
                cRptOutPut := oSerasa:showHTMLPME(cRelatorio)
            else 
                cRptOutPut := oSerasa:showTxtPME(cRelatorio)
                //cRptOutPut := oSerasa:showTxtMod2(cRelatorio)
            endif
            ConOut("[DEVSERASAUTO] Report Html: " +cRptOutPut)

            
        Else
            ConOut("[DEVSERASAUTO] ERRO ao consultar: " + oSerasa:getLastError())
        EndIf
        
    Else
        ConOut("[DEVSERASAUTO] ERRO ao gerar token: " + oSerasa:getLastError())
    EndIf
    
    ConOut("[DEVSERASAUTO] Resultado: " + IIf(lRet, "SUCESSO", "ERRO"))

Return cRptOutPut

//-------------------------------------------------------------------
/*/{Protheus.doc} DEVSERASAVIEW
Visualiza consultas Serasa gravadas na ZBW

@type        function
@author      Desenvolvedor ADVPL
@since       16/11/2024
@version     1.0

@example
    U_DEVSERASAVIEW()
/*/
//-------------------------------------------------------------------
User Function VIEWDEVSERASA()

    Local aArea         := GetArea()
    Local cQuery        := ""
    Local cAlias        := GetNextAlias()
    
    // Monta query para buscar últimas consultas
    cQuery := " SELECT ZBW_CLIENT, ZBW_LOJA, ZBW_DATA, ZBW_HORA, "
    cQuery += "        LEN(ZBW_JSON) AS TAMANHO "
    cQuery += " FROM " + RetSqlName("ZBW") + " ZBW "
    cQuery += " WHERE ZBW.D_E_L_E_T_ = ' ' "
    cQuery += " ORDER BY ZBW_DATA DESC, ZBW_HORA DESC "
    
    cQuery := ChangeQuery(cQuery)
    
    DbUseArea(.T., "TOPCONN", TCGenQry(,, cQuery), cAlias, .F., .T.)
    
    If (cAlias)->(!Eof())
        
        ConOut(Replicate("=", 100))
        ConOut("�LTIMAS CONSULTAS SERASA")
        ConOut(Replicate("=", 100))
        ConOut(PadR("Cliente", 10) + " " + ;
               PadR("Loja", 8) + " " + ;
               PadR("Data", 12) + " " + ;
               PadR("Hora", 10) + " " + ;
               PadR("Tamanho JSON", 15))
        ConOut(Replicate("-", 100))
        
        While (cAlias)->(!Eof())
            
            ConOut(PadR((cAlias)->ZBW_CLIENT, 10) + " " + ;
                   PadR((cAlias)->ZBW_LOJA, 8) + " " + ;
                   PadR(DToC(SToD((cAlias)->ZBW_DATA)), 12) + " " + ;
                   PadR((cAlias)->ZBW_HORA, 10) + " " + ;
                   PadR(cValToChar((cAlias)->TAMANHO) + " bytes", 15))
            
            (cAlias)->(DbSkip())
            
        EndDo
        
        ConOut(Replicate("=", 100))
        
    Else
        ConOut("[DEVSERASAVIEW] Nenhuma consulta encontrada")
    EndIf
    
    (cAlias)->(DbCloseArea())
    RestArea(aArea)

Return


user function tstSRSA()

rpcClearEnv()
rpcSetType(3)
rpcSetEnv("01", "0102")
 U_DEVSERFUN("000001", "01", "00000028000129")

 
return 
