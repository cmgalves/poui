#Include "Protheus.ch"
#Include "RestFul.ch"
#Include "TopConn.ch"

//-------------------------------------------------------------------
/*/{Protheus.doc} DevSerasa
Classe para integração com webservice do Serasa Experian

@type        class
@author      Desenvolvedor ADVPL
@since       16/11/2024
@version     1.0

@obs         Requisitos:
             - FwRest (Framework)
             - Tabela ZBW010 criada no dicionário
/*/
//-------------------------------------------------------------------
Class DevSerasa

    Private  data cUrlBase
    Private  data cUrlToken
    Private  data cUrlReport
    Private  data cUser
    Private  data cPassword
    Private  data cAccessToken
    Private  data cTokenType
    Private  data nExpiresIn
    Private  data lTokenValid
    Private  data cLastError
    Private  data oRest
    public data lHom 

    Public Method New() Constructor
    Public Method createToken()
    Public Method reportSerasa(cCnpj)
    Public Method gravaConsulta(cCliente, cLoja, cJsonResp)
    Public Method showHtml(cJsonResp)
    Public Method showTxt(cJsonResp)
    Public Method showHTMLPME(cJsonResp)
    Public Method showTxtPME(cJsonResp)
    public Method showTxtMod2(cJsonResp)
    public method consultaF8(cJsonResp)
    
    // Getters
    Public Method getAccessToken()
    Public Method getTokenType()
    Public Method getExpiresIn()
    Public Method getLastError()
    Public Method isTokenValid()

End Class

//-------------------------------------------------------------------
/*/{Protheus.doc} New
Construtor da classe DevSerasa
Inicializa as propriedades e configurações da integração

@type        method
@author      Desenvolvedor ADVPL
@since       16/11/2024
@version     1.0

@return      object, Instância da classe DevSerasa
/*/
//-------------------------------------------------------------------
Method New() Class DevSerasa
    
    ::cUrlBase      := getNewPar("ZZ_URLSER", "https://uat-api.serasaexperian.com.br")//"https://uat-api.serasaexperian.com.br"
    ::cUrlToken     := ::cUrlBase + "/security/iam/v1/client-identities/login"
    ::cUrlReport    := ::cUrlBase + "/credit-services/business-information-report/v1/reports"
    ::cUser         := getNewPar("ZZ_USERSER","685ef1c922257636aa050a05")
    ::cPassword     := getNewPar("ZZ_PWDSER","ff56691fsNx3uf-3ccb-44b5-abea-6b48fbec8863")
    ::cAccessToken  := ""
    ::cTokenType    := ""
    ::nExpiresIn    := 0
    ::lTokenValid   := .F.
    ::cLastError    := ""
    ::lHom          :=  iif(getNewPar("ZZ_HOMSER","S") == "S", .T., .F.)
    
    
   

Return Self

//-------------------------------------------------------------------
/*/{Protheus.doc} createToken
Realiza autenticação no webservice do Serasa e obtém o token de acesso

@type        method
@author      Desenvolvedor ADVPL
@since       16/11/2024
@version     1.0

@return      logical, .T. se token foi gerado com sucesso, .F. caso contrário

@example
    oSerasa := DevSerasa():New()
    If oSerasa:createToken()
        ConOut("Token gerado com sucesso!")
    Else
        ConOut("Erro: " + oSerasa:getLastError())
    EndIf
/*/
//-------------------------------------------------------------------
Method createToken() Class DevSerasa

    Local lRet          := .F.
    Local cResponse     := ""
    Local oJsonResp     := Nil
    Local cAuth         := ""
    Local aHeader       := {}
    Local cHeadRet := ""

    
    ConOut("[DevSerasa] Iniciando geração de token...")
    

    
    // Monta autenticação Basic Auth (Base64)
    cAuth := "Basic " + Encode64(::cUser + ":" + ::cPassword)
    
 
    
    // Adiciona headers customizados
    AAdd(aHeader, 'User-Agent: Mozilla/4.0 (compatible; Protheus ' + GetBuild() + ')' )
    aAdd(aHeader, "Authorization: " + cAuth)
    aAdd(aHeader, "Content-Type: application/json")
    cUrl  := ::cUrlToken
        
    cResponse :=  HttpPost(  ::cUrlToken                      , "", ""   , nil,  aHeader, @cHeadRet )
    nLastStatus := HttpGetStatus(@::cLastError)
    if  !cValToChar(nLastStatus)  $  "200|201"
        ::cLastError := 'HTTP ERROR ('+cValToChar(nLastStatus)+') : '+ ::cLastError
        ::lTokenValid := .F.
        ConOut("[DevSerasa] ERRO: " + ::cLastError)
    
    else 
        ConOut("[DevSerasa] Response recebido:")
        ConOut(cResponse)
        
        // Parse do JSON de resposta
        oJsonResp := JsonObject():New()
        
        If oJsonResp:FromJson(cResponse) == Nil
            
            // Valida se retornou accessToken
            If oJsonResp:HasProperty("accessToken") .And. !Empty(oJsonResp["accessToken"])
                
                ::cAccessToken  := oJsonResp["accessToken"]
                ::cTokenType    := oJsonResp["tokenType"]
                ::nExpiresIn    := Val(oJsonResp["expiresIn"])
                ::lTokenValid   := .T.
                lRet            := .T.
                
                ConOut("[DevSerasa] Token gerado com sucesso!")
                ConOut("[DevSerasa] Token Type: " + ::cTokenType)
                ConOut("[DevSerasa] Expires In: " + cValToChar(::nExpiresIn))
                
            Else
                ::cLastError := "Token n o encontrado na resposta"
                ::lTokenValid := .F.
                ConOut("[DevSerasa] ERRO: " + ::cLastError)
            EndIf
            
        Else
            ::cLastError := "Erro ao fazer parse do JSON: " + oJsonResp:GetJsonText()
            ::lTokenValid := .F.
            ConOut("[DevSerasa] ERRO: " + ::cLastError)
        EndIf
        
    
    endIf
 
    
    FreeObj(oJsonResp)

Return lRet

//-------------------------------------------------------------------
/*/{Protheus.doc} reportSerasa
Consulta relatório avançado PJ no Serasa

@type        method
@author      Desenvolvedor ADVPL
@since       16/11/2024
@version     1.0

@param       cCnpj, character, CNPJ da empresa a ser consultada (opcional)

@return      character, JSON com o relatório retornado pelo Serasa

@example
    oSerasa := DevSerasa():New()
    If oSerasa:createToken()
        cRelatorio := oSerasa:reportSerasa("12345678000190")
        If !Empty(cRelatorio)
            ConOut("Relatório obtido com sucesso!")
        EndIf
    EndIf
/*/
//-------------------------------------------------------------------
Method reportSerasa(cCnpj) Class DevSerasa

    Local cResponse     := ""
    Local cUrlRequest   := ""
    Local aHeader       := {}
    Local cHeadRet      := ""
    
    Default cCnpj := ""
    
    ConOut("[DevSerasa] Iniciando consulta de relatório...")
    
    // Valida se o token está válido
    If !::lTokenValid .Or. Empty(::cAccessToken)
        ::cLastError := "Token inválido ou não gerado. Execute createToken() primeiro."
        ConOut("[DevSerasa] ERRO: " + ::cLastError)
        Return ""
    EndIf
    
    // Monta URL com parâmetros
    cUrlRequest := ::cUrlReport + "?"
    cUrlRequest += "optionalFeatures=HISTORICO_PAGAMENTO_COMERCIAL_AVANCADO_PJ,PARTICIPACOES"
    cUrlRequest += "&reportName=RELATORIO_AVANCADO_PJ_PME"   //&optionalFeatures=PONTUALIDADE_PAGAMENTO")
    cUrlRequest += "&reportParameters=eyAgICAgInJlcG9ydFBhcmFtZXRlcnMiOiBbICAgICAgICAgeyAgICAgICAgICAgICAibmFtZSI6ICJTQ09SRSIsICAgICAgICAgICAgICJ2YWx1ZSI6ICJIUEpNIiAgICAgICAgIH0gICAgIF0gfQ"
    
    
    ConOut("[DevSerasa] URL: " + cUrlRequest)
    
   
    // Se informou CNPJ, adiciona como parâmetro
    aAdd(aHeader, "User-Agent: PROTHEUS")
    aAdd(aHeader, "Authorization: " + ::cTokenType + " " + ::cAccessToken)
    aAdd(aHeader, "Content-Type: application/json")
    aAdd(aHeader, "Accept: */*")
    If !Empty(cCnpj)
        aAdd(aHeader, "X-Document-id:" + cCnpj)
    EndIf

   cResponse :=  HttpGet(  cUrlRequest   , nil, nil,  aHeader, @cHeadRet )
   nLastStatus := HttpGetStatus(@::cLastError)
    if  !cValToChar(nLastStatus)  $  "200|201"
        ::cLastError := 'HTTP ERROR ('+cValToChar(nLastStatus)+') : '+ ::cLastError
        ::lTokenValid := .F.
        ConOut("[DevSerasa] ERRO: " + ::cLastError)
    else 
        ConOut("[DevSerasa] Relatório obtido com sucesso!")
        ConOut("[DevSerasa] HTTP Code: " + cValToChar(nLastStatus))
         If Len(cResponse) > 1000
            ConOut("[DevSerasa] Response (primeiros 1000 chars): " + SubStr(cResponse, 1, 1000) + "...")
        Else
            ConOut("[DevSerasa] Response: " + cResponse)
        EndIf

    endIf    
    

Return cResponse

//-------------------------------------------------------------------
/*/{Protheus.doc} gravaConsulta
Grava a consulta realizada na tabela ZBW010

@type        method
@author      Desenvolvedor ADVPL
@since       16/11/2024
@version     1.0

@param       cCliente, character, Código do cliente
@param       cLoja, character, Código da loja
@param       cJsonResp, character, JSON retornado pelo método reportSerasa

@return      logical, .T. se gravou com sucesso, .F. caso contrário

@obs         Tabela ZBW010 deve conter os seguintes campos:
             - ZBW_CLIENT (C)
             - ZBW_LOJA   (C)
             - ZBW_DATA   (D)
             - ZBW_HORA   (C)
             - ZBW_JSON   (M)

@example
    oSerasa := DevSerasa():New()
    If oSerasa:createToken()
        cRelatorio := oSerasa:reportSerasa("12345678000190")
        If !Empty(cRelatorio)
            oSerasa:gravaConsulta("000001", "01", cRelatorio)
        EndIf
    EndIf
/*/
//-------------------------------------------------------------------
Method gravaConsulta(cCliente, cLoja, cJsonResp) Class DevSerasa

    Local lRet      := .F.
    Local aArea     := GetArea()
    
    Default cCliente    := ""
    Default cLoja       := ""
    Default cJsonResp   := ""
    
    ConOut("[DevSerasa] Iniciando gravação da consulta...")
    
    // Valida parâmetros obrigatórios
    If Empty(cCliente)
        ::cLastError := "Código do cliente não informado"
        ConOut("[DevSerasa] ERRO: " + ::cLastError)
        RestArea(aArea)
        Return .F.
    EndIf
    
    If Empty(cLoja)
        ::cLastError := "Código da loja não informado"
        ConOut("[DevSerasa] ERRO: " + ::cLastError)
        RestArea(aArea)
        Return .F.
    EndIf
    
    If Empty(cJsonResp)
        ::cLastError := "JSON de resposta não informado"
        ConOut("[DevSerasa] ERRO: " + ::cLastError)
        RestArea(aArea)
        Return .F.
    EndIf

    if Empty(FwSX2Util():GetX2Name( "ZBW" ) )
        ::cLastError := "Tabela ZBW n o criado na base de dados"
        ConOut("[DevSerasa] ERRO: " + ::cLastError)
        RestArea(aArea)
        Return .F.

    endIf
    
    // Abre tabela ZBW
    DbSelectArea("ZBW")
    ZBW->(DbSetOrder(1)) // Assumindo índice 1: ZBW_FILIAL+ZBW_CLIENT+ZBW_LOJA+DTOS(ZBW_DATA)+ZBW_HORA
    
    // Inicia transação
    Begin Transaction
    
        // Trava e adiciona novo registro
        ZBW->(RecLock("ZBW", .T.))
        
        ZBW->ZBW_FILIAL := xFilial("ZBW")
        ZBW->ZBW_CLIENT := PadR(cCliente, TamSX3("ZBW_CLIENT")[1])
        ZBW->ZBW_LOJA   := PadR(cLoja, TamSX3("ZBW_LOJA")[1])
        ZBW->ZBW_DATA   := Date()
        ZBW->ZBW_HORA   := Time()
        ZBW->ZBW_JSON   := cJsonResp
        
         ZBW->(MsUnlock())
        
        lRet := .T.
        
        ConOut("[DevSerasa] Consulta gravada com sucesso!")
        ConOut("[DevSerasa] Cliente: " + cCliente + "/" + cLoja)
        ConOut("[DevSerasa] Data/Hora: " + DToC(Date()) + " " + Time())
        ConOut("[DevSerasa] Tamanho JSON: " + cValToChar(Len(cJsonResp)) + " bytes")
        
    End Transaction
    
    RestArea(aArea)

Return lRet

Method showHtml(cJsonResp) Class DevSerasa

    Local cHtml := ""
    Local oJson := Nil
    Local oReport := Nil
    Local oIdent := Nil
    Local oNeg := Nil
    Local oFacts := Nil
    Local nI := 0
    Local nTotal := 0
    
    Default cJsonResp := ""
    
    If Empty(cJsonResp)
        Return "<html><body><h1>Nenhum dado dispon vel</h1></body></html>"
    EndIf
    
    oJson := JsonObject():New()
    
    If oJson:FromJson(cJsonResp) != Nil
        Return "<html><body><h1>Erro ao processar JSON</h1></body></html>"
    EndIf
    
    If !oJson:HasProperty("reports") .Or. Len(oJson["reports"]) == 0
        Return "<html><body><h1>Relat rio n o encontrado</h1></body></html>"
    EndIf
    
    oReport := oJson["reports"][1]
    
    cHtml := '<!DOCTYPE html>'
    cHtml += '<html>'
    cHtml += '<head>'
    cHtml += '<meta charset="UTF-8">'
    cHtml += '<title>Relat rio Serasa</title>'
    cHtml += '<style>'
    cHtml += 'body { font-family: Arial, sans-serif; margin: 20px; background-color: #f5f5f5; }'
    cHtml += '.container { max-width: 1200px; margin: 0 auto; background-color: white; padding: 20px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }'
    cHtml += 'h1 { color: #003366; border-bottom: 3px solid #003366; padding-bottom: 10px; }'
    cHtml += 'h2 { color: #0066cc; margin-top: 30px; border-left: 4px solid #0066cc; padding-left: 10px; }'
    cHtml += 'h3 { color: #333; margin-top: 20px; }'
    cHtml += '.info-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 10px; margin: 15px 0; }'
    cHtml += '.info-item { padding: 8px; background-color: #f9f9f9; border-left: 3px solid #0066cc; }'
    cHtml += '.info-label { font-weight: bold; color: #333; }'
    cHtml += '.info-value { color: #666; }'
    cHtml += 'table { width: 100%; border-collapse: collapse; margin: 15px 0; }'
    cHtml += 'th { background-color: #003366; color: white; padding: 12px; text-align: left; }'
    cHtml += 'td { padding: 10px; border-bottom: 1px solid #ddd; }'
    cHtml += 'tr:hover { background-color: #f5f5f5; }'
    cHtml += '.summary-box { background-color: #e6f2ff; padding: 15px; margin: 15px 0; border-radius: 5px; border-left: 5px solid #0066cc; }'
    cHtml += '.alert { background-color: #fff3cd; padding: 15px; margin: 15px 0; border-radius: 5px; border-left: 5px solid #ffc107; }'
    cHtml += '.success { background-color: #d4edda; padding: 15px; margin: 15px 0; border-radius: 5px; border-left: 5px solid #28a745; }'
    cHtml += '.badge { display: inline-block; padding: 5px 10px; border-radius: 3px; font-size: 12px; font-weight: bold; }'
    cHtml += '.badge-danger { background-color: #dc3545; color: white; }'
    cHtml += '.badge-success { background-color: #28a745; color: white; }'
    cHtml += '.badge-warning { background-color: #ffc107; color: #000; }'
    cHtml += '</style>'
    cHtml += '</head>'
    cHtml += '<body>'
    cHtml += '<div class="container">'
    
    cHtml += '<h1>Relat rio Avan ado Pessoa Jur dica - Serasa Experian</h1>'
    
    If oReport:HasProperty("identificationReport")
        oIdent := oReport["identificationReport"]
        
        cHtml += '<h2>Dados da Empresa</h2>'
        cHtml += '<div class="info-grid">'
        
        If oIdent:HasProperty("documentNumber")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">CNPJ:</div>'
            cHtml += '<div class="info-value">' + oIdent["documentNumber"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("companyName")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Raz o Social:</div>'
            cHtml += '<div class="info-value">' + oIdent["companyName"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("companyAlias")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Nome Fantasia:</div>'
            cHtml += '<div class="info-value">' + oIdent["companyAlias"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("updateDate")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Data Atualiza  o:</div>'
            cHtml += '<div class="info-value">' + oIdent["updateDate"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("partnership")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Tipo Societ rio:</div>'
            cHtml += '<div class="info-value">' + oIdent["partnership"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("companyRegisterDate")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Data Registro:</div>'
            cHtml += '<div class="info-value">' + oIdent["companyRegisterDate"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("numberEmployees")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">N mero Funcion rios:</div>'
            cHtml += '<div class="info-value">' + cValToChar(oIdent["numberEmployees"]) + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("taxOption")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Regime Tribut rio:</div>'
            cHtml += '<div class="info-value">' + oIdent["taxOption"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("economicActivity")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Atividade Econ mica:</div>'
            cHtml += '<div class="info-value">' + oIdent["economicActivity"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("nireNumber")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">NIRE:</div>'
            cHtml += '<div class="info-value">' + oIdent["nireNumber"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        cHtml += '</div>'
        
        If oIdent:HasProperty("address")
            cHtml += '<h3>Endere o</h3>'
            cHtml += '<div class="info-grid">'
            
            If oIdent["address"]:HasProperty("addressLine")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Logradouro:</div>'
                cHtml += '<div class="info-value">' + oIdent["address"]["addressLine"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oIdent["address"]:HasProperty("district")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Bairro:</div>'
                cHtml += '<div class="info-value">' + oIdent["address"]["district"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oIdent["address"]:HasProperty("city")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Cidade:</div>'
                cHtml += '<div class="info-value">' + oIdent["address"]["city"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oIdent["address"]:HasProperty("state")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">UF:</div>'
                cHtml += '<div class="info-value">' + oIdent["address"]["state"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oIdent["address"]:HasProperty("zipCode")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">CEP:</div>'
                cHtml += '<div class="info-value">' + oIdent["address"]["zipCode"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("phone")
            cHtml += '<h3>Contato</h3>'
            cHtml += '<div class="info-grid">'
            
            If oIdent["phone"]:HasProperty("areaCode") .And. oIdent["phone"]:HasProperty("phoneNumber")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Telefone:</div>'
                cHtml += '<div class="info-value">(' + oIdent["phone"]["areaCode"] + ') ' + oIdent["phone"]["phoneNumber"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oIdent:HasProperty("companyUrl")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Website:</div>'
                cHtml += '<div class="info-value">' + oIdent["companyUrl"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("predecessorList") .And. Len(oIdent["predecessorList"]) > 0
            cHtml += '<h3>Empresas Antecessoras</h3>'
            cHtml += '<table>'
            cHtml += '<tr><th>Nome</th><th>Data</th></tr>'
            
            For nI := 1 To Len(oIdent["predecessorList"])
                cHtml += '<tr>'
                cHtml += '<td>' + oIdent["predecessorList"][nI]["predecessorName"] + '</td>'
                cHtml += '<td>' + oIdent["predecessorList"][nI]["predecessorDate"] + '</td>'
                cHtml += '</tr>'
            Next nI
            
            cHtml += '</table>'
        EndIf
    EndIf
    
    If oReport:HasProperty("negativeData")
        oNeg := oReport["negativeData"]
        
        cHtml += '<h2>Dados Negativos</h2>'
        
        nTotal := 0
        If oNeg:HasProperty("pefin") .And. oNeg["pefin"]:HasProperty("summary")
            nTotal += oNeg["pefin"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("refin") .And. oNeg["refin"]:HasProperty("summary")
            nTotal += oNeg["refin"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("collectionRecords") .And. oNeg["collectionRecords"]:HasProperty("summary")
            nTotal += oNeg["collectionRecords"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("check") .And. oNeg["check"]:HasProperty("summary")
            nTotal += oNeg["check"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("notary") .And. oNeg["notary"]:HasProperty("summary")
            nTotal += oNeg["notary"]["summary"]["count"]
        EndIf
        
        If nTotal == 0
            cHtml += '<div class="success">'
            cHtml += '<strong>? Nenhuma restri  o encontrada</strong>'
            cHtml += '</div>'
        Else
            cHtml += '<div class="alert">'
            cHtml += '<strong>? Total de Restri  es: ' + cValToChar(nTotal) + '</strong>'
            cHtml += '</div>'
        EndIf
        
        cHtml += '<table>'
        cHtml += '<tr><th>Tipo</th><th>Quantidade</th><th>Valor Total</th></tr>'
        
        If oNeg:HasProperty("pefin") .And. oNeg["pefin"]:HasProperty("summary")
            cHtml += '<tr>'
            cHtml += '<td>PEFIN</td>'
            cHtml += '<td>' + cValToChar(oNeg["pefin"]["summary"]["count"]) + '</td>'
            cHtml += '<td>R$ ' + Transform(oNeg["pefin"]["summary"]["balance"], "@E 999,999,999.99") + '</td>'
            cHtml += '</tr>'
        EndIf
        
        If oNeg:HasProperty("refin") .And. oNeg["refin"]:HasProperty("summary")
            cHtml += '<tr>'
            cHtml += '<td>REFIN</td>'
            cHtml += '<td>' + cValToChar(oNeg["refin"]["summary"]["count"]) + '</td>'
            cHtml += '<td>R$ ' + Transform(oNeg["refin"]["summary"]["balance"], "@E 999,999,999.99") + '</td>'
            cHtml += '</tr>'
        EndIf
        
        If oNeg:HasProperty("collectionRecords") .And. oNeg["collectionRecords"]:HasProperty("summary")
            cHtml += '<tr>'
            cHtml += '<td>Registros de Cobran a</td>'
            cHtml += '<td>' + cValToChar(oNeg["collectionRecords"]["summary"]["count"]) + '</td>'
            cHtml += '<td>R$ ' + Transform(oNeg["collectionRecords"]["summary"]["balance"], "@E 999,999,999.99") + '</td>'
            cHtml += '</tr>'
        EndIf
        
        If oNeg:HasProperty("check") .And. oNeg["check"]:HasProperty("summary")
            cHtml += '<tr>'
            cHtml += '<td>Cheques</td>'
            cHtml += '<td>' + cValToChar(oNeg["check"]["summary"]["count"]) + '</td>'
            cHtml += '<td>R$ ' + Transform(oNeg["check"]["summary"]["balance"], "@E 999,999,999.99") + '</td>'
            cHtml += '</tr>'
        EndIf
        
        If oNeg:HasProperty("notary") .And. oNeg["notary"]:HasProperty("summary")
            cHtml += '<tr>'
            cHtml += '<td>Protestos</td>'
            cHtml += '<td>' + cValToChar(oNeg["notary"]["summary"]["count"]) + '</td>'
            cHtml += '<td>R$ ' + Transform(oNeg["notary"]["summary"]["balance"], "@E 999,999,999.99") + '</td>'
            cHtml += '</tr>'
        EndIf
        
        cHtml += '</table>'
    EndIf
    
    If oReport:HasProperty("facts")
        oFacts := oReport["facts"]
        
        If oFacts:HasProperty("judgementFilings") .And. oFacts["judgementFilings"]:HasProperty("judgementFilingsResponse")
            If Len(oFacts["judgementFilings"]["judgementFilingsResponse"]) > 0
                cHtml += '<h2>Processos Judiciais</h2>'
                
                If oFacts["judgementFilings"]:HasProperty("summary")
                    cHtml += '<div class="summary-box">'
                    cHtml += '<strong>Resumo:</strong><br>'
                    cHtml += 'Quantidade: ' + cValToChar(oFacts["judgementFilings"]["summary"]["count"]) + '<br>'
                    cHtml += 'Valor Total: R$ ' + Transform(oFacts["judgementFilings"]["summary"]["balance"], "@E 999,999,999.99") + '<br>'
                    cHtml += 'Primeira Ocorr ncia: ' + oFacts["judgementFilings"]["summary"]["firstOccurrence"] + '<br>'
                    cHtml += ' ltima Ocorr ncia: ' + oFacts["judgementFilings"]["summary"]["lastOccurrence"]
                    cHtml += '</div>'
                EndIf
                
                cHtml += '<table>'
                cHtml += '<tr><th>Data</th><th>Natureza</th><th>Valor</th><th>Cidade/UF</th><th>Contestado</th></tr>'
                
                For nI := 1 To Len(oFacts["judgementFilings"]["judgementFilingsResponse"])
                    cHtml += '<tr>'
                    cHtml += '<td>' + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["occurrenceDate"] + '</td>'
                    cHtml += '<td>' + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["legalNature"] + '</td>'
                    cHtml += '<td>R$ ' + Transform(oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["amount"], "@E 999,999,999.99") + '</td>'
                    
                    If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]:HasProperty("city")
                        cHtml += '<td>' + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["city"]
                        If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]:HasProperty("state")
                            cHtml += '/' + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["state"]
                        EndIf
                        cHtml += '</td>'
                    Else
                        cHtml += '<td>-</td>'
                    EndIf
                    
                    If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]:HasProperty("dispute")
                        If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["dispute"]["disputeIndicativeFlag"]
                            cHtml += '<td><span class="badge badge-warning">Sim</span></td>'
                        Else
                            cHtml += '<td><span class="badge badge-success">N o</span></td>'
                        EndIf
                    Else
                        cHtml += '<td>-</td>'
                    EndIf
                    
                    cHtml += '</tr>'
                Next nI
                
                cHtml += '</table>'
            EndIf
        EndIf
        
        If oFacts:HasProperty("inquiryCompanyResponse") .And. oFacts["inquiryCompanyResponse"]:HasProperty("results")
            If Len(oFacts["inquiryCompanyResponse"]["results"]) > 0
                cHtml += '<h2>Consultas Recentes</h2>'
                
                cHtml += '<table>'
                cHtml += '<tr><th>Data</th><th>Empresa</th><th>CNPJ</th><th>Nome Fantasia</th></tr>'
                
                For nI := 1 To Len(oFacts["inquiryCompanyResponse"]["results"])
                    cHtml += '<tr>'
                    cHtml += '<td>' + oFacts["inquiryCompanyResponse"]["results"][nI]["occurrenceDate"] + '</td>'
                    
                    If oFacts["inquiryCompanyResponse"]["results"][nI]:HasProperty("companyName")
                        cHtml += '<td>' + oFacts["inquiryCompanyResponse"]["results"][nI]["companyName"] + '</td>'
                    Else
                        cHtml += '<td>-</td>'
                    EndIf
                    
                    If oFacts["inquiryCompanyResponse"]["results"][nI]:HasProperty("companyDocumentId")
                        cHtml += '<td>' + oFacts["inquiryCompanyResponse"]["results"][nI]["companyDocumentId"] + '</td>'
                    Else
                        cHtml += '<td>-</td>'
                    EndIf
                    
                    If oFacts["inquiryCompanyResponse"]["results"][nI]:HasProperty("companyAlias")
                        cHtml += '<td>' + oFacts["inquiryCompanyResponse"]["results"][nI]["companyAlias"] + '</td>'
                    Else
                        cHtml += '<td>-</td>'
                    EndIf
                    
                    cHtml += '</tr>'
                Next nI
                
                cHtml += '</table>'
            EndIf
            
            If oFacts["inquiryCompanyResponse"]:HasProperty("quantity") .And. oFacts["inquiryCompanyResponse"]["quantity"]:HasProperty("historical")
                cHtml += '<h3>Hist rico de Consultas ( ltimos 12 Meses)</h3>'
                cHtml += '<table>'
                cHtml += '<tr><th>M s/Ano</th><th>Quantidade</th></tr>'
                
                For nI := 1 To Len(oFacts["inquiryCompanyResponse"]["quantity"]["historical"])
                    If oFacts["inquiryCompanyResponse"]["quantity"]["historical"][nI]["occurrences"] > 0
                        cHtml += '<tr>'
                        cHtml += '<td>' + oFacts["inquiryCompanyResponse"]["quantity"]["historical"][nI]["inquiryDate"] + '</td>'
                        cHtml += '<td>' + cValToChar(oFacts["inquiryCompanyResponse"]["quantity"]["historical"][nI]["occurrences"]) + '</td>'
                        cHtml += '</tr>'
                    EndIf
                Next nI
                
                cHtml += '</table>'
            EndIf
        EndIf
    EndIf
    
    cHtml += '<div style="margin-top: 30px; padding: 15px; background-color: #f0f0f0; border-radius: 5px; text-align: center;">'
    cHtml += '<small>Relat rio gerado em: ' + DToC(Date()) + '  s ' + Time() + '</small>'
    cHtml += '</div>'
    
    cHtml += '</div>'
    cHtml += '</body>'
    cHtml += '</html>'
    
    FreeObj(oJson)

Return cHtml


//-------------------------------------------------------------------
/*/{Protheus.doc} getAccessToken
Retorna o token de acesso obtido

@type        method
@author      Desenvolvedor ADVPL
@since       16/11/2024
@version     1.0

@return      character, Token de acesso
/*/
//-------------------------------------------------------------------
Method getAccessToken() Class DevSerasa
Return ::cAccessToken

//-------------------------------------------------------------------
/*/{Protheus.doc} getTokenType
Retorna o tipo do token

@type        method
@author      Desenvolvedor ADVPL
@since       16/11/2024
@version     1.0

@return      character, Tipo do token (ex: "Bearer")
/*/
//-------------------------------------------------------------------
Method getTokenType() Class DevSerasa
Return ::cTokenType

//-------------------------------------------------------------------
/*/{Protheus.doc} getExpiresIn
Retorna o timestamp de expiração do token

@type        method
@author      Desenvolvedor ADVPL
@since       16/11/2024
@version     1.0

@return      numeric, Timestamp de expiração
/*/
//-------------------------------------------------------------------
Method getExpiresIn() Class DevSerasa
Return ::nExpiresIn

//-------------------------------------------------------------------
/*/{Protheus.doc} getLastError
Retorna o último erro ocorrido

@type        method
@author      Desenvolvedor ADVPL
@since       16/11/2024
@version     1.0

@return      character, Descrição do último erro
/*/
//-------------------------------------------------------------------
Method getLastError() Class DevSerasa
Return ::cLastError

//-------------------------------------------------------------------
/*/{Protheus.doc} isTokenValid
Verifica se o token é válido

@type        method
@author      Desenvolvedor ADVPL
@since       16/11/2024
@version     1.0

@return      logical, .T. se o token é válido, .F. caso contrário
/*/
//-------------------------------------------------------------------
Method isTokenValid() Class DevSerasa
Return ::lTokenValid


Method showTxt(cJsonResp) Class DevSerasa

    Local cTxt := ""
    Local oJson := Nil
    Local oReport := Nil
    Local oIdent := Nil
    Local oNeg := Nil
    Local oFacts := Nil
    Local nI := 0
    Local nTotal := 0
    Local nLargura := 80
    
    Default cJsonResp := ""
    
    If Empty(cJsonResp)
        Return "Nenhum dado dispon vel"
    EndIf
    
    oJson := JsonObject():New()
    
    If oJson:FromJson(cJsonResp) != Nil
        Return "Erro ao processar JSON"
    EndIf
    
    If !oJson:HasProperty("reports") .Or. Len(oJson["reports"]) == 0
        Return "Relat rio n o encontrado"
    EndIf
    
    oReport := oJson["reports"][1]
    
    cTxt += Replicate("?", nLargura) + CRLF
    cTxt += CentralizaTexto("RELAT RIO AVAN ADO PESSOA JUR DICA", nLargura) + CRLF
    cTxt += CentralizaTexto("SERASA EXPERIAN", nLargura) + CRLF
    cTxt += Replicate("?", nLargura) + CRLF
    cTxt += CRLF
    
    If oReport:HasProperty("identificationReport")
        oIdent := oReport["identificationReport"]
        
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += "?" + CentralizaTexto("DADOS DA EMPRESA", nLargura-2) + "?" + CRLF
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += CRLF
        
        If oIdent:HasProperty("documentNumber")
            cTxt += "CNPJ.....................: " + oIdent["documentNumber"] + CRLF
        EndIf
        
        If oIdent:HasProperty("companyName")
            cTxt += "Raz o Social.............: " + oIdent["companyName"] + CRLF
        EndIf
        
        If oIdent:HasProperty("companyAlias")
            cTxt += "Nome Fantasia............: " + oIdent["companyAlias"] + CRLF
        EndIf
        
        If oIdent:HasProperty("updateDate")
            cTxt += "Data Atualiza  o.........: " + oIdent["updateDate"] + CRLF
        EndIf
        
        If oIdent:HasProperty("partnership")
            cTxt += "Tipo Societ rio..........: " + oIdent["partnership"] + CRLF
        EndIf
        
        If oIdent:HasProperty("companyRegisterDate")
            cTxt += "Data Registro............: " + oIdent["companyRegisterDate"] + CRLF
        EndIf
        
        If oIdent:HasProperty("numberEmployees")
            cTxt += "N mero Funcion rios......: " + cValToChar(oIdent["numberEmployees"]) + CRLF
        EndIf
        
        If oIdent:HasProperty("taxOption")
            cTxt += "Regime Tribut rio........: " + oIdent["taxOption"] + CRLF
        EndIf
        
        If oIdent:HasProperty("economicActivity")
            cTxt += "Atividade Econ mica......: " + oIdent["economicActivity"] + CRLF
        EndIf
        
        If oIdent:HasProperty("nireNumber")
            cTxt += "NIRE.....................: " + oIdent["nireNumber"] + CRLF
        EndIf
        
        cTxt += CRLF
        
        If oIdent:HasProperty("address")
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "? ENDERE O" + Space(nLargura-11) + "?" + CRLF
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += CRLF
            
            If oIdent["address"]:HasProperty("addressLine")
                cTxt += "Logradouro...............: " + oIdent["address"]["addressLine"] + CRLF
            EndIf
            
            If oIdent["address"]:HasProperty("district")
                cTxt += "Bairro...................: " + oIdent["address"]["district"] + CRLF
            EndIf
            
            If oIdent["address"]:HasProperty("city")
                cTxt += "Cidade...................: " + oIdent["address"]["city"] + CRLF
            EndIf
            
            If oIdent["address"]:HasProperty("state")
                cTxt += "UF.......................: " + oIdent["address"]["state"] + CRLF
            EndIf
            
            If oIdent["address"]:HasProperty("zipCode")
                cTxt += "CEP......................: " + oIdent["address"]["zipCode"] + CRLF
            EndIf
            
            cTxt += CRLF
        EndIf
        
        If oIdent:HasProperty("phone")
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "? CONTATO" + Space(nLargura-10) + "?" + CRLF
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += CRLF
            
            If oIdent["phone"]:HasProperty("areaCode") .And. oIdent["phone"]:HasProperty("phoneNumber")
                cTxt += "Telefone.................: (" + oIdent["phone"]["areaCode"] + ") " + oIdent["phone"]["phoneNumber"] + CRLF
            EndIf
            
            If oIdent:HasProperty("companyUrl")
                cTxt += "Website..................: " + oIdent["companyUrl"] + CRLF
            EndIf
            
            cTxt += CRLF
        EndIf
        
        If oIdent:HasProperty("predecessorList") .And. Len(oIdent["predecessorList"]) > 0
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "? EMPRESAS ANTECESSORAS" + Space(nLargura-24) + "?" + CRLF
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += CRLF
            
            For nI := 1 To Len(oIdent["predecessorList"])
                cTxt += PadR("Nome: " + oIdent["predecessorList"][nI]["predecessorName"], 50)
                cTxt += " Data: " + oIdent["predecessorList"][nI]["predecessorDate"] + CRLF
            Next nI
            
            cTxt += CRLF
        EndIf
    EndIf
    
    If oReport:HasProperty("negativeData")
        oNeg := oReport["negativeData"]
        
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += "?" + CentralizaTexto("DADOS NEGATIVOS", nLargura-2) + "?" + CRLF
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += CRLF
        
        nTotal := 0
        If oNeg:HasProperty("pefin") .And. oNeg["pefin"]:HasProperty("summary")
            nTotal += oNeg["pefin"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("refin") .And. oNeg["refin"]:HasProperty("summary")
            nTotal += oNeg["refin"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("collectionRecords") .And. oNeg["collectionRecords"]:HasProperty("summary")
            nTotal += oNeg["collectionRecords"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("check") .And. oNeg["check"]:HasProperty("summary")
            nTotal += oNeg["check"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("notary") .And. oNeg["notary"]:HasProperty("summary")
            nTotal += oNeg["notary"]["summary"]["count"]
        EndIf
        
        If nTotal == 0
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "?" + CentralizaTexto("? NENHUMA RESTRI  O ENCONTRADA", nLargura-2) + "?" + CRLF
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        Else
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "?" + CentralizaTexto("? TOTAL DE RESTRI  ES: " + cValToChar(nTotal), nLargura-2) + "?" + CRLF
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        EndIf
        
        cTxt += CRLF
        cTxt += PadR("Tipo", 30) + PadL("Quantidade", 15) + PadL("Valor Total", 20) + CRLF
        cTxt += Replicate("?", nLargura) + CRLF
        
        If oNeg:HasProperty("pefin") .And. oNeg["pefin"]:HasProperty("summary")
            cTxt += PadR("PEFIN", 30)
            cTxt += PadL(cValToChar(oNeg["pefin"]["summary"]["count"]), 15)
            cTxt += PadL("R$ " + Transform(oNeg["pefin"]["summary"]["balance"], "@E 999,999,999.99"), 20) + CRLF
        EndIf
        
        If oNeg:HasProperty("refin") .And. oNeg["refin"]:HasProperty("summary")
            cTxt += PadR("REFIN", 30)
            cTxt += PadL(cValToChar(oNeg["refin"]["summary"]["count"]), 15)
            cTxt += PadL("R$ " + Transform(oNeg["refin"]["summary"]["balance"], "@E 999,999,999.99"), 20) + CRLF
        EndIf
        
        If oNeg:HasProperty("collectionRecords") .And. oNeg["collectionRecords"]:HasProperty("summary")
            cTxt += PadR("Registros de Cobran a", 30)
            cTxt += PadL(cValToChar(oNeg["collectionRecords"]["summary"]["count"]), 15)
            cTxt += PadL("R$ " + Transform(oNeg["collectionRecords"]["summary"]["balance"], "@E 999,999,999.99"), 20) + CRLF
        EndIf
        
        If oNeg:HasProperty("check") .And. oNeg["check"]:HasProperty("summary")
            cTxt += PadR("Cheques", 30)
            cTxt += PadL(cValToChar(oNeg["check"]["summary"]["count"]), 15)
            cTxt += PadL("R$ " + Transform(oNeg["check"]["summary"]["balance"], "@E 999,999,999.99"), 20) + CRLF
        EndIf
        
        If oNeg:HasProperty("notary") .And. oNeg["notary"]:HasProperty("summary")
            cTxt += PadR("Protestos", 30)
            cTxt += PadL(cValToChar(oNeg["notary"]["summary"]["count"]), 15)
            cTxt += PadL("R$ " + Transform(oNeg["notary"]["summary"]["balance"], "@E 999,999,999.99"), 20) + CRLF
        EndIf
        
        cTxt += CRLF
    EndIf
    
    If oReport:HasProperty("facts")
        oFacts := oReport["facts"]
        
        If oFacts:HasProperty("judgementFilings") .And. oFacts["judgementFilings"]:HasProperty("judgementFilingsResponse")
            If Len(oFacts["judgementFilings"]["judgementFilingsResponse"]) > 0
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += "?" + CentralizaTexto("PROCESSOS JUDICIAIS", nLargura-2) + "?" + CRLF
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += CRLF
                
                If oFacts["judgementFilings"]:HasProperty("summary")
                    cTxt += "RESUMO" + CRLF
                    cTxt += Replicate("?", nLargura) + CRLF
                    cTxt += "Quantidade...............: " + cValToChar(oFacts["judgementFilings"]["summary"]["count"]) + CRLF
                    cTxt += "Valor Total..............: R$ " + Transform(oFacts["judgementFilings"]["summary"]["balance"], "@E 999,999,999.99") + CRLF
                    cTxt += "Primeira Ocorr ncia......: " + oFacts["judgementFilings"]["summary"]["firstOccurrence"] + CRLF
                    cTxt += " ltima Ocorr ncia........: " + oFacts["judgementFilings"]["summary"]["lastOccurrence"] + CRLF
                    cTxt += CRLF
                EndIf
                
                cTxt += "DETALHAMENTO" + CRLF
                cTxt += Replicate("?", nLargura) + CRLF
                
                For nI := 1 To Len(oFacts["judgementFilings"]["judgementFilingsResponse"])
                    cTxt += "Processo #" + cValToChar(nI) + CRLF
                    cTxt += "  Data...................: " + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["occurrenceDate"] + CRLF
                    cTxt += "  Natureza...............: " + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["legalNature"] + CRLF
                    cTxt += "  Valor..................: R$ " + Transform(oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["amount"], "@E 999,999,999.99") + CRLF
                    
                    If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]:HasProperty("city")
                        cTxt += "  Cidade.................: " + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["city"]
                        If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]:HasProperty("state")
                            cTxt += "/" + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["state"]
                        EndIf
                        cTxt += CRLF
                    EndIf
                    
                    If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]:HasProperty("dispute")
                        If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["dispute"]["disputeIndicativeFlag"]
                            cTxt += "  Contestado.............: SIM" + CRLF
                        Else
                            cTxt += "  Contestado.............: N O" + CRLF
                        EndIf
                    EndIf
                    
                    cTxt += CRLF
                Next nI
            EndIf
        EndIf
        
        If oFacts:HasProperty("inquiryCompanyResponse") .And. oFacts["inquiryCompanyResponse"]:HasProperty("results")
            If Len(oFacts["inquiryCompanyResponse"]["results"]) > 0
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += "?" + CentralizaTexto("CONSULTAS RECENTES", nLargura-2) + "?" + CRLF
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += CRLF
                
                For nI := 1 To Len(oFacts["inquiryCompanyResponse"]["results"])
                    cTxt += "Consulta #" + cValToChar(nI) + CRLF
                    cTxt += "  Data...................: " + oFacts["inquiryCompanyResponse"]["results"][nI]["occurrenceDate"] + CRLF
                    
                    If oFacts["inquiryCompanyResponse"]["results"][nI]:HasProperty("companyName")
                        cTxt += "  Empresa................: " + oFacts["inquiryCompanyResponse"]["results"][nI]["companyName"] + CRLF
                    EndIf
                    
                    If oFacts["inquiryCompanyResponse"]["results"][nI]:HasProperty("companyDocumentId")
                        cTxt += "  CNPJ...................: " + oFacts["inquiryCompanyResponse"]["results"][nI]["companyDocumentId"] + CRLF
                    EndIf
                    
                    If oFacts["inquiryCompanyResponse"]["results"][nI]:HasProperty("companyAlias")
                        cTxt += "  Nome Fantasia..........: " + oFacts["inquiryCompanyResponse"]["results"][nI]["companyAlias"] + CRLF
                    EndIf
                    
                    cTxt += CRLF
                Next nI
            EndIf
            
            If oFacts["inquiryCompanyResponse"]:HasProperty("quantity") .And. oFacts["inquiryCompanyResponse"]["quantity"]:HasProperty("historical")
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += "? HIST RICO DE CONSULTAS ( LTIMOS 12 MESES)" + Space(nLargura-46) + "?" + CRLF
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += CRLF
                
                cTxt += PadR("M s/Ano", 40) + PadL("Quantidade", 20) + CRLF
                cTxt += Replicate("?", nLargura) + CRLF
                
                For nI := 1 To Len(oFacts["inquiryCompanyResponse"]["quantity"]["historical"])
                    If oFacts["inquiryCompanyResponse"]["quantity"]["historical"][nI]["occurrences"] > 0
                        cTxt += PadR(oFacts["inquiryCompanyResponse"]["quantity"]["historical"][nI]["inquiryDate"], 40)
                        cTxt += PadL(cValToChar(oFacts["inquiryCompanyResponse"]["quantity"]["historical"][nI]["occurrences"]), 20) + CRLF
                    EndIf
                Next nI
                
                cTxt += CRLF
            EndIf
        EndIf
    EndIf
    
    cTxt += Replicate("?", nLargura) + CRLF
    cTxt += CentralizaTexto("Relat rio gerado em: " + DToC(Date()) + "  s " + Time(), nLargura) + CRLF
    cTxt += Replicate("?", nLargura) + CRLF
    
    FreeObj(oJson)

Return cTxt


Method showHTMLPME(cJsonResp) Class DevSerasa

    Local cHtml := ""
    Local oJson := Nil
    Local oReport := Nil
    Local oIdent := Nil
    Local oQSA := Nil
    Local oNeg := Nil
    Local oFacts := Nil
    Local oScore := Nil
    Local nI := 0
    Local nTotal := 0
    
    Default cJsonResp := ""
    
    If Empty(cJsonResp)
        Return "<html><body><h1>Nenhum dado dispon vel</h1></body></html>"
    EndIf
    
    oJson := JsonObject():New()
    
    If oJson:FromJson(cJsonResp) != Nil
        Return "<html><body><h1>Erro ao processar JSON</h1></body></html>"
    EndIf
    
    If !oJson:HasProperty("reports") .Or. Len(oJson["reports"]) == 0
        Return "<html><body><h1>Relat rio n o encontrado</h1></body></html>"
    EndIf
    
    oReport := oJson["reports"][1]
    
    cHtml := '<!DOCTYPE html>'
    cHtml += '<html>'
    cHtml += '<head>'
    cHtml += '<meta charset="UTF-8">'
    cHtml += '<title>Relat rio Serasa PME</title>'
    cHtml += '<style>'
    cHtml += 'body { font-family: Arial, sans-serif; margin: 20px; background-color: #f5f5f5; }'
    cHtml += '.container { max-width: 1200px; margin: 0 auto; background-color: white; padding: 20px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }'
    cHtml += 'h1 { color: #003366; border-bottom: 3px solid #003366; padding-bottom: 10px; }'
    cHtml += 'h2 { color: #0066cc; margin-top: 30px; border-left: 4px solid #0066cc; padding-left: 10px; }'
    cHtml += 'h3 { color: #333; margin-top: 20px; }'
    cHtml += '.info-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 10px; margin: 15px 0; }'
    cHtml += '.info-item { padding: 8px; background-color: #f9f9f9; border-left: 3px solid #0066cc; }'
    cHtml += '.info-label { font-weight: bold; color: #333; }'
    cHtml += '.info-value { color: #666; }'
    cHtml += 'table { width: 100%; border-collapse: collapse; margin: 15px 0; }'
    cHtml += 'th { background-color: #003366; color: white; padding: 12px; text-align: left; }'
    cHtml += 'td { padding: 10px; border-bottom: 1px solid #ddd; }'
    cHtml += 'tr:hover { background-color: #f5f5f5; }'
    cHtml += '.summary-box { background-color: #e6f2ff; padding: 15px; margin: 15px 0; border-radius: 5px; border-left: 5px solid #0066cc; }'
    cHtml += '.alert { background-color: #fff3cd; padding: 15px; margin: 15px 0; border-radius: 5px; border-left: 5px solid #ffc107; }'
    cHtml += '.success { background-color: #d4edda; padding: 15px; margin: 15px 0; border-radius: 5px; border-left: 5px solid #28a745; }'
    cHtml += '.score-box { background-color: #e8f4f8; padding: 20px; margin: 15px 0; border-radius: 5px; border: 2px solid #0066cc; text-align: center; }'
    cHtml += '.score-value { font-size: 48px; font-weight: bold; color: #003366; }'
    cHtml += '.score-label { font-size: 14px; color: #666; margin-top: 5px; }'
    cHtml += '.badge { display: inline-block; padding: 5px 10px; border-radius: 3px; font-size: 12px; font-weight: bold; }'
    cHtml += '.badge-danger { background-color: #dc3545; color: white; }'
    cHtml += '.badge-success { background-color: #28a745; color: white; }'
    cHtml += '.badge-warning { background-color: #ffc107; color: #000; }'
    cHtml += '.partner-card { background-color: #f9f9f9; padding: 15px; margin: 10px 0; border-radius: 5px; border-left: 4px solid #0066cc; }'
    cHtml += '</style>'
    cHtml += '</head>'
    cHtml += '<body>'
    cHtml += '<div class="container">'
    
    cHtml += '<h1>Relat rio Avan ado PME - Serasa Experian</h1>'
    
    If oReport:HasProperty("identificationReport")
        oIdent := oReport["identificationReport"]
        
        cHtml += '<h2>Dados da Empresa</h2>'
        cHtml += '<div class="info-grid">'
        
        If oIdent:HasProperty("documentNumber")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">CNPJ:</div>'
            cHtml += '<div class="info-value">' + oIdent["documentNumber"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("companyName")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Raz o Social:</div>'
            cHtml += '<div class="info-value">' + oIdent["companyName"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("companyAlias")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Nome Fantasia:</div>'
            cHtml += '<div class="info-value">' + oIdent["companyAlias"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("updateDate")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Data Atualiza  o:</div>'
            cHtml += '<div class="info-value">' + oIdent["updateDate"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("partnership")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Tipo Societ rio:</div>'
            cHtml += '<div class="info-value">' + oIdent["partnership"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("companyRegisterDate")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Data Registro:</div>'
            cHtml += '<div class="info-value">' + oIdent["companyRegisterDate"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("numberEmployees")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">N mero Funcion rios:</div>'
            cHtml += '<div class="info-value">' + cValToChar(oIdent["numberEmployees"]) + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("taxOption")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Regime Tribut rio:</div>'
            cHtml += '<div class="info-value">' + oIdent["taxOption"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("economicActivity")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">Atividade Econ mica:</div>'
            cHtml += '<div class="info-value">' + oIdent["economicActivity"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("nireNumber")
            cHtml += '<div class="info-item">'
            cHtml += '<div class="info-label">NIRE:</div>'
            cHtml += '<div class="info-value">' + oIdent["nireNumber"] + '</div>'
            cHtml += '</div>'
        EndIf
        
        cHtml += '</div>'
        
        If oIdent:HasProperty("address")
            cHtml += '<h3>Endere o</h3>'
            cHtml += '<div class="info-grid">'
            
            If oIdent["address"]:HasProperty("addressLine")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Logradouro:</div>'
                cHtml += '<div class="info-value">' + oIdent["address"]["addressLine"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oIdent["address"]:HasProperty("district")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Bairro:</div>'
                cHtml += '<div class="info-value">' + oIdent["address"]["district"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oIdent["address"]:HasProperty("city")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Cidade:</div>'
                cHtml += '<div class="info-value">' + oIdent["address"]["city"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oIdent["address"]:HasProperty("state")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">UF:</div>'
                cHtml += '<div class="info-value">' + oIdent["address"]["state"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oIdent["address"]:HasProperty("zipCode")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">CEP:</div>'
                cHtml += '<div class="info-value">' + oIdent["address"]["zipCode"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            cHtml += '</div>'
        EndIf
        
        If oIdent:HasProperty("phone")
            cHtml += '<h3>Contato</h3>'
            cHtml += '<div class="info-grid">'
            
            If oIdent["phone"]:HasProperty("areaCode") .And. oIdent["phone"]:HasProperty("phoneNumber")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Telefone:</div>'
                cHtml += '<div class="info-value">(' + oIdent["phone"]["areaCode"] + ') ' + oIdent["phone"]["phoneNumber"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oIdent:HasProperty("companyUrl")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Website:</div>'
                cHtml += '<div class="info-value">' + oIdent["companyUrl"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            cHtml += '</div>'
        EndIf
    EndIf
    
    If oReport:HasProperty("score")
        oScore := oReport["score"]
        
        cHtml += '<h2>Score de Cr dito</h2>'
        
        cHtml += '<div class="score-box">'
        
        If oScore:HasProperty("score")
            cHtml += '<div class="score-value">' + cValToChar(oScore["score"]) + '</div>'
        EndIf
        
        If oScore:HasProperty("scoreModel")
            cHtml += '<div class="score-label">Modelo: ' + oScore["scoreModel"] + '</div>'
        EndIf
        
        If oScore:HasProperty("message")
            cHtml += '<div class="score-label" style="margin-top: 15px; font-size: 16px; color: #333;">' + oScore["message"] + '</div>'
        EndIf
        
        If oScore:HasProperty("defaultRate")
            cHtml += '<div class="score-label">Taxa de Inadimpl ncia: ' + oScore["defaultRate"] + '</div>'
        EndIf
        
        cHtml += '</div>'
    EndIf
    
    If oReport:HasProperty("QSAReport")
        oQSA := oReport["QSAReport"]
        
        cHtml += '<h2>Quadro Societ rio e Administrativo</h2>'
        
        If oQSA:HasProperty("companyData")
            cHtml += '<h3>Dados da Empresa</h3>'
            cHtml += '<div class="info-grid">'
            
            If oQSA["companyData"]:HasProperty("socialCapitalValue")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Capital Social:</div>'
                cHtml += '<div class="info-value">R$ ' + Transform(oQSA["companyData"]["socialCapitalValue"], "@E 999,999,999.99") + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oQSA["companyData"]:HasProperty("accomplishedValue")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Capital Realizado:</div>'
                cHtml += '<div class="info-value">R$ ' + Transform(oQSA["companyData"]["accomplishedValue"], "@E 999,999,999.99") + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oQSA["companyData"]:HasProperty("informationUpdateDate")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Data Atualiza  o:</div>'
                cHtml += '<div class="info-value">' + oQSA["companyData"]["informationUpdateDate"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oQSA["companyData"]:HasProperty("countryOrigin")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Pa s de Origem:</div>'
                cHtml += '<div class="info-value">' + oQSA["companyData"]["countryOrigin"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oQSA["companyData"]:HasProperty("controlType")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Tipo de Controle:</div>'
                cHtml += '<div class="info-value">' + oQSA["companyData"]["controlType"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            If oQSA["companyData"]:HasProperty("nature")
                cHtml += '<div class="info-item">'
                cHtml += '<div class="info-label">Natureza:</div>'
                cHtml += '<div class="info-value">' + oQSA["companyData"]["nature"] + '</div>'
                cHtml += '</div>'
            EndIf
            
            cHtml += '</div>'
        EndIf
        
        If oQSA:HasProperty("partnerCompleteReport") .And. oQSA["partnerCompleteReport"]:HasProperty("partnersList")
            If Len(oQSA["partnerCompleteReport"]["partnersList"]) > 0
                cHtml += '<h3>S cios</h3>'
                
                For nI := 1 To Len(oQSA["partnerCompleteReport"]["partnersList"])
                    cHtml += '<div class="partner-card">'
                    cHtml += '<strong>' + oQSA["partnerCompleteReport"]["partnersList"][nI]["name"] + '</strong>'
                    
                    If oQSA["partnerCompleteReport"]["partnersList"][nI]:HasProperty("restrictionSign")
                        If oQSA["partnerCompleteReport"]["partnersList"][nI]["restrictionSign"]
                            cHtml += ' <span class="badge badge-danger">Com Restri  o</span>'
                        Else
                            cHtml += ' <span class="badge badge-success">Sem Restri  o</span>'
                        EndIf
                    EndIf
                    
                    cHtml += '<table style="margin-top: 10px;">'
                    cHtml += '<tr><td style="width: 30%; border: none;"><strong>CPF:</strong></td><td style="border: none;">' + oQSA["partnerCompleteReport"]["partnersList"][nI]["documentId"] + '</td></tr>'
                    
                    If oQSA["partnerCompleteReport"]["partnersList"][nI]:HasProperty("sinceDate")
                        cHtml += '<tr><td style="border: none;"><strong>Desde:</strong></td><td style="border: none;">' + oQSA["partnerCompleteReport"]["partnersList"][nI]["sinceDate"] + '</td></tr>'
                    EndIf
                    
                    If oQSA["partnerCompleteReport"]["partnersList"][nI]:HasProperty("nationality")
                        cHtml += '<tr><td style="border: none;"><strong>Nacionalidade:</strong></td><td style="border: none;">' + oQSA["partnerCompleteReport"]["partnersList"][nI]["nationality"] + '</td></tr>'
                    EndIf
                    
                    If oQSA["partnerCompleteReport"]["partnersList"][nI]:HasProperty("capitalTotalValue")
                        cHtml += '<tr><td style="border: none;"><strong>Participa  o Total:</strong></td><td style="border: none;">' + cValToChar(oQSA["partnerCompleteReport"]["partnersList"][nI]["capitalTotalValue"]) + '%</td></tr>'
                    EndIf
                    
                    If oQSA["partnerCompleteReport"]["partnersList"][nI]:HasProperty("capitalVoterValue")
                        cHtml += '<tr><td style="border: none;"><strong>Participa  o Votante:</strong></td><td style="border: none;">' + cValToChar(oQSA["partnerCompleteReport"]["partnersList"][nI]["capitalVoterValue"]) + '%</td></tr>'
                    EndIf
                    
                    cHtml += '</table>'
                    cHtml += '</div>'
                Next nI
            EndIf
        EndIf
        
        If oQSA:HasProperty("directorCompleteReport") .And. oQSA["directorCompleteReport"]:HasProperty("directorsList")
            If Len(oQSA["directorCompleteReport"]["directorsList"]) > 0
                cHtml += '<h3>Diretores e Administradores</h3>'
                
                For nI := 1 To Len(oQSA["directorCompleteReport"]["directorsList"])
                    cHtml += '<div class="partner-card">'
                    cHtml += '<strong>' + oQSA["directorCompleteReport"]["directorsList"][nI]["name"] + '</strong>'
                    
                    If oQSA["directorCompleteReport"]["directorsList"][nI]:HasProperty("restrictionSign")
                        If oQSA["directorCompleteReport"]["directorsList"][nI]["restrictionSign"]
                            cHtml += ' <span class="badge badge-danger">Com Restri  o</span>'
                        Else
                            cHtml += ' <span class="badge badge-success">Sem Restri  o</span>'
                        EndIf
                    EndIf
                    
                    cHtml += '<table style="margin-top: 10px;">'
                    cHtml += '<tr><td style="width: 30%; border: none;"><strong>CPF:</strong></td><td style="border: none;">' + oQSA["directorCompleteReport"]["directorsList"][nI]["documentId"] + '</td></tr>'
                    
                    If oQSA["directorCompleteReport"]["directorsList"][nI]:HasProperty("role")
                        cHtml += '<tr><td style="border: none;"><strong>Cargo:</strong></td><td style="border: none;">' + oQSA["directorCompleteReport"]["directorsList"][nI]["role"] + '</td></tr>'
                    EndIf
                    
                    If oQSA["directorCompleteReport"]["directorsList"][nI]:HasProperty("sinceDate")
                        cHtml += '<tr><td style="border: none;"><strong>Desde:</strong></td><td style="border: none;">' + oQSA["directorCompleteReport"]["directorsList"][nI]["sinceDate"] + '</td></tr>'
                    EndIf
                    
                    If oQSA["directorCompleteReport"]["directorsList"][nI]:HasProperty("nationality")
                        cHtml += '<tr><td style="border: none;"><strong>Nacionalidade:</strong></td><td style="border: none;">' + oQSA["directorCompleteReport"]["directorsList"][nI]["nationality"] + '</td></tr>'
                    EndIf
                    
                    If oQSA["directorCompleteReport"]["directorsList"][nI]:HasProperty("maritalStatus")
                        cHtml += '<tr><td style="border: none;"><strong>Estado Civil:</strong></td><td style="border: none;">' + oQSA["directorCompleteReport"]["directorsList"][nI]["maritalStatus"] + '</td></tr>'
                    EndIf
                    
                    cHtml += '</table>'
                    cHtml += '</div>'
                Next nI
            EndIf
        EndIf
    EndIf
    
    If oReport:HasProperty("negativeData")
        oNeg := oReport["negativeData"]
        
        cHtml += '<h2>Dados Negativos</h2>'
        
        nTotal := 0
        If oNeg:HasProperty("pefin") .And. oNeg["pefin"]:HasProperty("summary")
            nTotal += oNeg["pefin"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("refin") .And. oNeg["refin"]:HasProperty("summary")
            nTotal += oNeg["refin"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("collectionRecords") .And. oNeg["collectionRecords"]:HasProperty("summary")
            nTotal += oNeg["collectionRecords"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("check") .And. oNeg["check"]:HasProperty("summary")
            nTotal += oNeg["check"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("notary") .And. oNeg["notary"]:HasProperty("summary")
            nTotal += oNeg["notary"]["summary"]["count"]
        EndIf
        
        If nTotal == 0
            cHtml += '<div class="success">'
            cHtml += '<strong>? Nenhuma restri  o encontrada</strong>'
            cHtml += '</div>'
        Else
            cHtml += '<div class="alert">'
            cHtml += '<strong>? Total de Restri  es: ' + cValToChar(nTotal) + '</strong>'
            cHtml += '</div>'
        EndIf
        
        cHtml += '<table>'
        cHtml += '<tr><th>Tipo</th><th>Quantidade</th><th>Valor Total</th></tr>'
        
        If oNeg:HasProperty("pefin") .And. oNeg["pefin"]:HasProperty("summary")
            cHtml += '<tr>'
            cHtml += '<td>PEFIN</td>'
            cHtml += '<td>' + cValToChar(oNeg["pefin"]["summary"]["count"]) + '</td>'
            cHtml += '<td>R$ ' + Transform(oNeg["pefin"]["summary"]["balance"], "@E 999,999,999.99") + '</td>'
            cHtml += '</tr>'
        EndIf
        
        If oNeg:HasProperty("refin") .And. oNeg["refin"]:HasProperty("summary")
            cHtml += '<tr>'
            cHtml += '<td>REFIN</td>'
            cHtml += '<td>' + cValToChar(oNeg["refin"]["summary"]["count"]) + '</td>'
            cHtml += '<td>R$ ' + Transform(oNeg["refin"]["summary"]["balance"], "@E 999,999,999.99") + '</td>'
            cHtml += '</tr>'
        EndIf
        
        If oNeg:HasProperty("collectionRecords") .And. oNeg["collectionRecords"]:HasProperty("summary")
            cHtml += '<tr>'
            cHtml += '<td>Registros de Cobran a</td>'
            cHtml += '<td>' + cValToChar(oNeg["collectionRecords"]["summary"]["count"]) + '</td>'
            cHtml += '<td>R$ ' + Transform(oNeg["collectionRecords"]["summary"]["balance"], "@E 999,999,999.99") + '</td>'
            cHtml += '</tr>'
        EndIf
        
        If oNeg:HasProperty("check") .And. oNeg["check"]:HasProperty("summary")
            cHtml += '<tr>'
            cHtml += '<td>Cheques</td>'
            cHtml += '<td>' + cValToChar(oNeg["check"]["summary"]["count"]) + '</td>'
            cHtml += '<td>R$ ' + Transform(oNeg["check"]["summary"]["balance"], "@E 999,999,999.99") + '</td>'
            cHtml += '</tr>'
        EndIf
        
        If oNeg:HasProperty("notary") .And. oNeg["notary"]:HasProperty("summary")
            cHtml += '<tr>'
            cHtml += '<td>Protestos</td>'
            cHtml += '<td>' + cValToChar(oNeg["notary"]["summary"]["count"]) + '</td>'
            cHtml += '<td>R$ ' + Transform(oNeg["notary"]["summary"]["balance"], "@E 999,999,999.99") + '</td>'
            cHtml += '</tr>'
        EndIf
        
        cHtml += '</table>'
    EndIf
    
    If oReport:HasProperty("facts")
        oFacts := oReport["facts"]
        
        If oFacts:HasProperty("judgementFilings") .And. oFacts["judgementFilings"]:HasProperty("judgementFilingsResponse")
            If Len(oFacts["judgementFilings"]["judgementFilingsResponse"]) > 0
                cHtml += '<h2>Processos Judiciais</h2>'
                
                If oFacts["judgementFilings"]:HasProperty("summary")
                    cHtml += '<div class="summary-box">'
                    cHtml += '<strong>Resumo:</strong><br>'
                    cHtml += 'Quantidade: ' + cValToChar(oFacts["judgementFilings"]["summary"]["count"]) + '<br>'
                    cHtml += 'Valor Total: R$ ' + Transform(oFacts["judgementFilings"]["summary"]["balance"], "@E 999,999,999.99") + '<br>'
                    cHtml += 'Primeira Ocorr ncia: ' + oFacts["judgementFilings"]["summary"]["firstOccurrence"] + '<br>'
                    cHtml += ' ltima Ocorr ncia: ' + oFacts["judgementFilings"]["summary"]["lastOccurrence"]
                    cHtml += '</div>'
                EndIf
                
                cHtml += '<table>'
                cHtml += '<tr><th>Data</th><th>Natureza</th><th>Valor</th><th>Cidade/UF</th><th>Contestado</th></tr>'
                
                For nI := 1 To Len(oFacts["judgementFilings"]["judgementFilingsResponse"])
                    cHtml += '<tr>'
                    cHtml += '<td>' + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["occurrenceDate"] + '</td>'
                    cHtml += '<td>' + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["legalNature"] + '</td>'
                    cHtml += '<td>R$ ' + Transform(oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["amount"], "@E 999,999,999.99") + '</td>'
                    
                    If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]:HasProperty("city")
                        cHtml += '<td>' + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["city"]
                        If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]:HasProperty("state")
                            cHtml += '/' + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["state"]
                        EndIf
                        cHtml += '</td>'
                    Else
                        cHtml += '<td>-</td>'
                    EndIf
                    
                    If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]:HasProperty("dispute")
                        If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["dispute"]["disputeIndicativeFlag"]
                            cHtml += '<td><span class="badge badge-warning">Sim</span></td>'
                        Else
                            cHtml += '<td><span class="badge badge-success">N o</span></td>'
                        EndIf
                    Else
                        cHtml += '<td>-</td>'
                    EndIf
                    
                    cHtml += '</tr>'
                Next nI
                
                cHtml += '</table>'
            EndIf
        EndIf
        
        If oFacts:HasProperty("inquiryCompanyResponse") .And. oFacts["inquiryCompanyResponse"]:HasProperty("results")
            If Len(oFacts["inquiryCompanyResponse"]["results"]) > 0
                cHtml += '<h2>Consultas Recentes</h2>'
                
                cHtml += '<table>'
                cHtml += '<tr><th>Data</th><th>Empresa</th><th>CNPJ</th><th>Nome Fantasia</th></tr>'
                
                For nI := 1 To Len(oFacts["inquiryCompanyResponse"]["results"])
                    cHtml += '<tr>'
                    cHtml += '<td>' + oFacts["inquiryCompanyResponse"]["results"][nI]["occurrenceDate"] + '</td>'
                    
                    If oFacts["inquiryCompanyResponse"]["results"][nI]:HasProperty("companyName")
                        cHtml += '<td>' + oFacts["inquiryCompanyResponse"]["results"][nI]["companyName"] + '</td>'
                    Else
                        cHtml += '<td>-</td>'
                    EndIf
                    
                    If oFacts["inquiryCompanyResponse"]["results"][nI]:HasProperty("companyDocumentId")
                        cHtml += '<td>' + oFacts["inquiryCompanyResponse"]["results"][nI]["companyDocumentId"] + '</td>'
                    Else
                        cHtml += '<td>-</td>'
                    EndIf
                    
                    If oFacts["inquiryCompanyResponse"]["results"][nI]:HasProperty("companyAlias")
                        cHtml += '<td>' + oFacts["inquiryCompanyResponse"]["results"][nI]["companyAlias"] + '</td>'
                    Else
                        cHtml += '<td>-</td>'
                    EndIf
                    
                    cHtml += '</tr>'
                Next nI
                
                cHtml += '</table>'
            EndIf
        EndIf
    EndIf
    
    cHtml += '<div style="margin-top: 30px; padding: 15px; background-color: #f0f0f0; border-radius: 5px; text-align: center;">'
    cHtml += '<small>Relat rio gerado em: ' + DToC(Date()) + '  s ' + Time() + '</small>'
    cHtml += '</div>'
    
    cHtml += '</div>'
    cHtml += '</body>'
    cHtml += '</html>'
    
    FreeObj(oJson)

Return cHtml

Method showTxtPME(cJsonResp) Class DevSerasa

    Local cTxt := ""
    Local oJson := Nil
    Local oReport := Nil
    Local oIdent := Nil
    Local oQSA := Nil
    Local oNeg := Nil
    Local oFacts := Nil
    Local oScore := Nil
    Local nI := 0
    Local nTotal := 0
    Local nLargura := 80
    
    Default cJsonResp := ""
    
    If Empty(cJsonResp)
        Return "Nenhum dado dispon vel"
    EndIf
    
    oJson := JsonObject():New()
    
    If oJson:FromJson(cJsonResp) != Nil
        Return "Erro ao processar JSON"
    EndIf
    
    If !oJson:HasProperty("reports") .Or. Len(oJson["reports"]) == 0
        Return "Relat rio n o encontrado"
    EndIf
    
    oReport := oJson["reports"][1]
    
    cTxt += Replicate("?", nLargura) + CRLF
    cTxt += CentralizaTexto("RELAT RIO AVAN ADO PME", nLargura) + CRLF
    cTxt += CentralizaTexto("SERASA EXPERIAN", nLargura) + CRLF
    cTxt += Replicate("?", nLargura) + CRLF
    cTxt += CRLF
    
    If oReport:HasProperty("identificationReport")
        oIdent := oReport["identificationReport"]
        
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += "?" + CentralizaTexto("DADOS DA EMPRESA", nLargura-2) + "?" + CRLF
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += CRLF
        
        If oIdent:HasProperty("documentNumber")
            cTxt += "CNPJ.....................: " + oIdent["documentNumber"] + CRLF
        EndIf
        
        If oIdent:HasProperty("companyName")
            cTxt += "Raz o Social.............: " + oIdent["companyName"] + CRLF
        EndIf
        
        If oIdent:HasProperty("companyAlias")
            cTxt += "Nome Fantasia............: " + oIdent["companyAlias"] + CRLF
        EndIf
        
        If oIdent:HasProperty("updateDate")
            cTxt += "Data Atualiza  o.........: " + oIdent["updateDate"] + CRLF
        EndIf
        
        If oIdent:HasProperty("partnership")
            cTxt += "Tipo Societ rio..........: " + oIdent["partnership"] + CRLF
        EndIf
        
        If oIdent:HasProperty("companyRegisterDate")
            cTxt += "Data Registro............: " + oIdent["companyRegisterDate"] + CRLF
        EndIf
        
        If oIdent:HasProperty("numberEmployees")
            cTxt += "N mero Funcion rios......: " + cValToChar(oIdent["numberEmployees"]) + CRLF
        EndIf
        
        If oIdent:HasProperty("taxOption")
            cTxt += "Regime Tribut rio........: " + oIdent["taxOption"] + CRLF
        EndIf
        
        If oIdent:HasProperty("economicActivity")
            cTxt += "Atividade Econ mica......: " + oIdent["economicActivity"] + CRLF
        EndIf
        
        If oIdent:HasProperty("nireNumber")
            cTxt += "NIRE.....................: " + oIdent["nireNumber"] + CRLF
        EndIf
        
        cTxt += CRLF
        
        If oIdent:HasProperty("address")
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "? ENDERE O" + Space(nLargura-11) + "?" + CRLF
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += CRLF
            
            If oIdent["address"]:HasProperty("addressLine")
                cTxt += "Logradouro...............: " + oIdent["address"]["addressLine"] + CRLF
            EndIf
            
            If oIdent["address"]:HasProperty("district")
                cTxt += "Bairro...................: " + oIdent["address"]["district"] + CRLF
            EndIf
            
            If oIdent["address"]:HasProperty("city")
                cTxt += "Cidade...................: " + oIdent["address"]["city"] + CRLF
            EndIf
            
            If oIdent["address"]:HasProperty("state")
                cTxt += "UF.......................: " + oIdent["address"]["state"] + CRLF
            EndIf
            
            If oIdent["address"]:HasProperty("zipCode")
                cTxt += "CEP......................: " + oIdent["address"]["zipCode"] + CRLF
            EndIf
            
            cTxt += CRLF
        EndIf
        
        If oIdent:HasProperty("phone")
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "? CONTATO" + Space(nLargura-10) + "?" + CRLF
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += CRLF
            
            If oIdent["phone"]:HasProperty("areaCode") .And. oIdent["phone"]:HasProperty("phoneNumber")
                cTxt += "Telefone.................: (" + oIdent["phone"]["areaCode"] + ") " + oIdent["phone"]["phoneNumber"] + CRLF
            EndIf
            
            If oIdent:HasProperty("companyUrl")
                cTxt += "Website..................: " + oIdent["companyUrl"] + CRLF
            EndIf
            
            cTxt += CRLF
        EndIf
    EndIf
    
    If oReport:HasProperty("score")
        oScore := oReport["score"][]
        
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += "?" + CentralizaTexto("SCORE DE CR DITO", nLargura-2) + "?" + CRLF
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += CRLF
        
        If oScore:HasProperty("score")
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "?" + CentralizaTexto("SCORE: " + cValToChar(oScore["score"]), nLargura-2) + "?" + CRLF
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += CRLF
        EndIf
        
        If oScore:HasProperty("scoreModel")
            cTxt += "Modelo...................: " + oScore["scoreModel"] + CRLF
        EndIf
        
        If oScore:HasProperty("defaultRate")
            cTxt += "Taxa Inadimpl ncia.......: " + oScore["defaultRate"] + CRLF
        EndIf
        
        If oScore:HasProperty("message")
            cTxt += "Mensagem.................: " + oScore["message"] + CRLF
        EndIf
        
        cTxt += CRLF
    EndIf
    
    If oReport:HasProperty("QSAReport")
        oQSA := oReport["QSAReport"]
        
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += "?" + CentralizaTexto("QUADRO SOCIET RIO E ADMINISTRATIVO", nLargura-2) + "?" + CRLF
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += CRLF
        
        If oQSA:HasProperty("companyData")
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "? DADOS DA EMPRESA" + Space(nLargura-19) + "?" + CRLF
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += CRLF
            
            If oQSA["companyData"]:HasProperty("socialCapitalValue")
                cTxt += "Capital Social...........: R$ " + Transform(oQSA["companyData"]["socialCapitalValue"], "@E 999,999,999.99") + CRLF
            EndIf
            
            If oQSA["companyData"]:HasProperty("accomplishedValue")
                cTxt += "Capital Realizado........: R$ " + Transform(oQSA["companyData"]["accomplishedValue"], "@E 999,999,999.99") + CRLF
            EndIf
            
            If oQSA["companyData"]:HasProperty("informationUpdateDate")
                cTxt += "Data Atualiza  o.........: " + oQSA["companyData"]["informationUpdateDate"] + CRLF
            EndIf
            
            If oQSA["companyData"]:HasProperty("countryOrigin")
                cTxt += "Pa s de Origem...........: " + oQSA["companyData"]["countryOrigin"] + CRLF
            EndIf
            
            If oQSA["companyData"]:HasProperty("controlType")
                cTxt += "Tipo de Controle.........: " + oQSA["companyData"]["controlType"] + CRLF
            EndIf
            
            If oQSA["companyData"]:HasProperty("nature")
                cTxt += "Natureza.................: " + oQSA["companyData"]["nature"] + CRLF
            EndIf
            
            cTxt += CRLF
        EndIf
        
        If oQSA:HasProperty("partnerCompleteReport") .And. oQSA["partnerCompleteReport"]:HasProperty("partnersList")
            If Len(oQSA["partnerCompleteReport"]["partnersList"]) > 0
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += "? S CIOS" + Space(nLargura-9) + "?" + CRLF
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += CRLF
                
                For nI := 1 To Len(oQSA["partnerCompleteReport"]["partnersList"])
                    cTxt += "S cio #" + cValToChar(nI) + CRLF
                    cTxt += Replicate("?", nLargura) + CRLF
                    cTxt += "  Nome...................: " + oQSA["partnerCompleteReport"]["partnersList"][nI]["name"] + CRLF
                    cTxt += "  CPF....................: " + oQSA["partnerCompleteReport"]["partnersList"][nI]["documentId"] + CRLF
                    
                    If oQSA["partnerCompleteReport"]["partnersList"][nI]:HasProperty("sinceDate")
                        cTxt += "  Desde..................: " + oQSA["partnerCompleteReport"]["partnersList"][nI]["sinceDate"] + CRLF
                    EndIf
                    
                    If oQSA["partnerCompleteReport"]["partnersList"][nI]:HasProperty("nationality")
                        cTxt += "  Nacionalidade..........: " + oQSA["partnerCompleteReport"]["partnersList"][nI]["nationality"] + CRLF
                    EndIf
                    
                    If oQSA["partnerCompleteReport"]["partnersList"][nI]:HasProperty("capitalTotalValue")
                        cTxt += "  Participa  o Total.....: " + cValToChar(oQSA["partnerCompleteReport"]["partnersList"][nI]["capitalTotalValue"]) + "%" + CRLF
                    EndIf
                    
                    If oQSA["partnerCompleteReport"]["partnersList"][nI]:HasProperty("capitalVoterValue")
                        cTxt += "  Participa  o Votante...: " + cValToChar(oQSA["partnerCompleteReport"]["partnersList"][nI]["capitalVoterValue"]) + "%" + CRLF
                    EndIf
                    
                    If oQSA["partnerCompleteReport"]["partnersList"][nI]:HasProperty("restrictionSign")
                        If oQSA["partnerCompleteReport"]["partnersList"][nI]["restrictionSign"]
                            cTxt += "  Restri  o..............: SIM" + CRLF
                        Else
                            cTxt += "  Restri  o..............: N O" + CRLF
                        EndIf
                    EndIf
                    
                    cTxt += CRLF
                Next nI
            EndIf
        EndIf
        
        If oQSA:HasProperty("directorCompleteReport") .And. oQSA["directorCompleteReport"]:HasProperty("directorsList")
            If Len(oQSA["directorCompleteReport"]["directorsList"]) > 0
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += "? DIRETORES E ADMINISTRADORES" + Space(nLargura-30) + "?" + CRLF
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += CRLF
                
                For nI := 1 To Len(oQSA["directorCompleteReport"]["directorsList"])
                    cTxt += "Diretor #" + cValToChar(nI) + CRLF
                    cTxt += Replicate("?", nLargura) + CRLF
                    cTxt += "  Nome...................: " + oQSA["directorCompleteReport"]["directorsList"][nI]["name"] + CRLF
                    cTxt += "  CPF....................: " + oQSA["directorCompleteReport"]["directorsList"][nI]["documentId"] + CRLF
                    
                    If oQSA["directorCompleteReport"]["directorsList"][nI]:HasProperty("role")
                        cTxt += "  Cargo..................: " + oQSA["directorCompleteReport"]["directorsList"][nI]["role"] + CRLF
                    EndIf
                    
                    If oQSA["directorCompleteReport"]["directorsList"][nI]:HasProperty("sinceDate")
                        cTxt += "  Desde..................: " + oQSA["directorCompleteReport"]["directorsList"][nI]["sinceDate"] + CRLF
                    EndIf
                    
                    If oQSA["directorCompleteReport"]["directorsList"][nI]:HasProperty("nationality")
                        cTxt += "  Nacionalidade..........: " + oQSA["directorCompleteReport"]["directorsList"][nI]["nationality"] + CRLF
                    EndIf
                    
                    If oQSA["directorCompleteReport"]["directorsList"][nI]:HasProperty("maritalStatus")
                        cTxt += "  Estado Civil...........: " + oQSA["directorCompleteReport"]["directorsList"][nI]["maritalStatus"] + CRLF
                    EndIf
                    
                    If oQSA["directorCompleteReport"]["directorsList"][nI]:HasProperty("restrictionSign")
                        If oQSA["directorCompleteReport"]["directorsList"][nI]["restrictionSign"]
                            cTxt += "  Restri  o..............: SIM" + CRLF
                        Else
                            cTxt += "  Restri  o..............: N O" + CRLF
                        EndIf
                    EndIf
                    
                    cTxt += CRLF
                Next nI
            EndIf
        EndIf
    EndIf
    
    If oReport:HasProperty("negativeData")
        oNeg := oReport["negativeData"]
        
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += "?" + CentralizaTexto("DADOS NEGATIVOS", nLargura-2) + "?" + CRLF
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += CRLF
        
        nTotal := 0
        If oNeg:HasProperty("pefin") .And. oNeg["pefin"]:HasProperty("summary")
            nTotal += oNeg["pefin"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("refin") .And. oNeg["refin"]:HasProperty("summary")
            nTotal += oNeg["refin"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("collectionRecords") .And. oNeg["collectionRecords"]:HasProperty("summary")
            nTotal += oNeg["collectionRecords"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("check") .And. oNeg["check"]:HasProperty("summary")
            nTotal += oNeg["check"]["summary"]["count"]
        EndIf
        If oNeg:HasProperty("notary") .And. oNeg["notary"]:HasProperty("summary")
            nTotal += oNeg["notary"]["summary"]["count"]
        EndIf
        
        If nTotal == 0
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "?" + CentralizaTexto("? NENHUMA RESTRI  O ENCONTRADA", nLargura-2) + "?" + CRLF
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        Else
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "?" + CentralizaTexto("? TOTAL DE RESTRI  ES: " + cValToChar(nTotal), nLargura-2) + "?" + CRLF
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        EndIf
        
        cTxt += CRLF
        cTxt += PadR("Tipo", 30) + PadL("Quantidade", 15) + PadL("Valor Total", 20) + CRLF
        cTxt += Replicate("?", nLargura) + CRLF
        
        If oNeg:HasProperty("pefin") .And. oNeg["pefin"]:HasProperty("summary")
            cTxt += PadR("PEFIN", 30)
            cTxt += PadL(cValToChar(oNeg["pefin"]["summary"]["count"]), 15)
            cTxt += PadL("R$ " + Transform(oNeg["pefin"]["summary"]["balance"], "@E 999,999,999.99"), 20) + CRLF
        EndIf
        
        If oNeg:HasProperty("refin") .And. oNeg["refin"]:HasProperty("summary")
            cTxt += PadR("REFIN", 30)
            cTxt += PadL(cValToChar(oNeg["refin"]["summary"]["count"]), 15)
            cTxt += PadL("R$ " + Transform(oNeg["refin"]["summary"]["balance"], "@E 999,999,999.99"), 20) + CRLF
        EndIf
        
        If oNeg:HasProperty("collectionRecords") .And. oNeg["collectionRecords"]:HasProperty("summary")
            cTxt += PadR("Registros de Cobran a", 30)
            cTxt += PadL(cValToChar(oNeg["collectionRecords"]["summary"]["count"]), 15)
            cTxt += PadL("R$ " + Transform(oNeg["collectionRecords"]["summary"]["balance"], "@E 999,999,999.99"), 20) + CRLF
        EndIf
        
        If oNeg:HasProperty("check") .And. oNeg["check"]:HasProperty("summary")
            cTxt += PadR("Cheques", 30)
            cTxt += PadL(cValToChar(oNeg["check"]["summary"]["count"]), 15)
            cTxt += PadL("R$ " + Transform(oNeg["check"]["summary"]["balance"], "@E 999,999,999.99"), 20) + CRLF
        EndIf
        
        If oNeg:HasProperty("notary") .And. oNeg["notary"]:HasProperty("summary")
            cTxt += PadR("Protestos", 30)
            cTxt += PadL(cValToChar(oNeg["notary"]["summary"]["count"]), 15)
            cTxt += PadL("R$ " + Transform(oNeg["notary"]["summary"]["balance"], "@E 999,999,999.99"), 20) + CRLF
        EndIf
        
        cTxt += CRLF
    EndIf
    
    If oReport:HasProperty("facts")
        oFacts := oReport["facts"]
        
        If oFacts:HasProperty("judgementFilings") .And. oFacts["judgementFilings"]:HasProperty("judgementFilingsResponse")
            If Len(oFacts["judgementFilings"]["judgementFilingsResponse"]) > 0
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += "?" + CentralizaTexto("PROCESSOS JUDICIAIS", nLargura-2) + "?" + CRLF
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += CRLF
                
                If oFacts["judgementFilings"]:HasProperty("summary")
                    cTxt += "RESUMO" + CRLF
                    cTxt += Replicate("?", nLargura) + CRLF
                    cTxt += "Quantidade...............: " + cValToChar(oFacts["judgementFilings"]["summary"]["count"]) + CRLF
                    cTxt += "Valor Total..............: R$ " + Transform(oFacts["judgementFilings"]["summary"]["balance"], "@E 999,999,999.99") + CRLF
                    cTxt += "Primeira Ocorr ncia......: " + oFacts["judgementFilings"]["summary"]["firstOccurrence"] + CRLF
                    cTxt += " ltima Ocorr ncia........: " + oFacts["judgementFilings"]["summary"]["lastOccurrence"] + CRLF
                    cTxt += CRLF
                EndIf
                
                cTxt += "DETALHAMENTO" + CRLF
                cTxt += Replicate("?", nLargura) + CRLF
                
                For nI := 1 To Len(oFacts["judgementFilings"]["judgementFilingsResponse"])
                    cTxt += "Processo #" + cValToChar(nI) + CRLF
                    cTxt += "  Data...................: " + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["occurrenceDate"] + CRLF
                    cTxt += "  Natureza...............: " + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["legalNature"] + CRLF
                    cTxt += "  Valor..................: R$ " + Transform(oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["amount"], "@E 999,999,999.99") + CRLF
                    
                    If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]:HasProperty("city")
                        cTxt += "  Cidade.................: " + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["city"]
                        If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]:HasProperty("state")
                            cTxt += "/" + oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["state"]
                        EndIf
                        cTxt += CRLF
                    EndIf
                    
                    If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]:HasProperty("dispute")
                        If oFacts["judgementFilings"]["judgementFilingsResponse"][nI]["dispute"]["disputeIndicativeFlag"]
                            cTxt += "  Contestado.............: SIM" + CRLF
                        Else
                            cTxt += "  Contestado.............: N O" + CRLF
                        EndIf
                    EndIf
                    
                    cTxt += CRLF
                Next nI
            EndIf
        EndIf
        
        If oFacts:HasProperty("inquiryCompanyResponse") .And. oFacts["inquiryCompanyResponse"]:HasProperty("results")
            If Len(oFacts["inquiryCompanyResponse"]["results"]) > 0
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += "?" + CentralizaTexto("CONSULTAS RECENTES", nLargura-2) + "?" + CRLF
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += CRLF
                
                For nI := 1 To Len(oFacts["inquiryCompanyResponse"]["results"])
                    cTxt += "Consulta #" + cValToChar(nI) + CRLF
                    cTxt += "  Data...................: " + oFacts["inquiryCompanyResponse"]["results"][nI]["occurrenceDate"] + CRLF
                    
                    If oFacts["inquiryCompanyResponse"]["results"][nI]:HasProperty("companyName")
                        cTxt += "  Empresa................: " + oFacts["inquiryCompanyResponse"]["results"][nI]["companyName"] + CRLF
                    EndIf
                    
                    If oFacts["inquiryCompanyResponse"]["results"][nI]:HasProperty("companyDocumentId")
                        cTxt += "  CNPJ...................: " + oFacts["inquiryCompanyResponse"]["results"][nI]["companyDocumentId"] + CRLF
                    EndIf
                    
                    If oFacts["inquiryCompanyResponse"]["results"][nI]:HasProperty("companyAlias")
                        cTxt += "  Nome Fantasia..........: " + oFacts["inquiryCompanyResponse"]["results"][nI]["companyAlias"] + CRLF
                    EndIf
                    
                    cTxt += CRLF
                Next nI
            EndIf
        EndIf
    EndIf
    
    cTxt += Replicate("?", nLargura) + CRLF
    cTxt += CentralizaTexto("Relat rio gerado em: " + DToC(Date()) + "  s " + Time(), nLargura) + CRLF
    cTxt += Replicate("?", nLargura) + CRLF
    
    FreeObj(oJson)

Return cTxt

Method showTxtMod2(cJsonResp) Class DevSerasa

    local cTxt   := ""
    local oJson := nil 
    If Empty(cJsonResp)
        Return "Nenhum dado dispon vel"
    EndIf
    
    oJson := JsonObject():New()
    
    If oJson:FromJson(cJsonResp) != Nil
        Return "Erro ao processar JSON"
    EndIf

    cTxt+="================================================================"+ CRLF
    cTxt+="Consulta Serasa:"+ CRLF

    cTxt+="Data consulta: "+dtoc(Date())+" Hora consulta: "+Time()+ CRLF
    oReports := oJson["reports"][1]
    cTxt+="Data da Funda  o:"+ CRLF
    oScore := oReports["score"]
    cTxt+="Score: "+cValToChar(oScore["score"]) + CRLF
    cTxt+=oScore["message"] + CRLF//"Probabilidade de  Inadimpl ncia: {defaultRate}"
    oScores :=oReports["scores"]
    cTxt+="Limite de Cr dito: "+ cValToChar(oScores["scoreResponse"][1]["score"]) + CRLF //{scores > scoreResponse > score} scoreModel: HLC1"
    oQSAReport := oReports["QSAReport"]
    cTxt+="Valor de Capital:"+cValToChar(oQSAReport["companyData"]["socialCapitalValue"]) + CRLF // {socialCapitalValue}"
    cTxt+="Altera  o Contratual:"+oQSAReport["companyData"]["informationUpdateDate"] + CRLF//{data de altera  o}
    //oOptionalFeatures := oReports["optionalFeatures"]["scores"]["scoreResponse"]
    cTxt+="Hist rico de pagamento:" + CRLF//+ cValToChar(oOptionalFeatures["score"])// {scoreResponse > score} scoreModel: HIP2	"

    cTxt+="==============================================================="+ CRLF
    cTxt+="S cios:"+ CRLF
    For nI := 1 To Len(oQSAReport["partnerCompleteReport"]["partnersList"])
        oPartner := oQSAReport["partnerCompleteReport"]["partnersList"][nI]
       cTxt+="Nome: "+oPartner["name"]+" | CPF: "+oPartner["documentId"]+" | Data de Entrada: "+ iif(oPartner:HasProperty("sinceDate") ,oPartner["sinceDate"],"")+" "+CRLF
    next nI
    
    oNegativeData := oReports["negativeData"] 

    cTxt+="Refin: "+cValToChar(oNegativeData["refin"]["summary"]["count"])+" | Pefin: "+cValToChar(oNegativeData["pefin"]["summary"]["count"])+ "| Div. Vencidas: "+cValToChar(oNegativeData["collectionRecords"]["summary"]["count"])+" | Fal ncia: 0 "+ CRLF
    cTxt+="A  es Judiciais:  | Protestos: "+cValToChar(oNegativeData["notary"]["summary"]["count"])+" | Cheques: "+cValToChar(oNegativeData["check"]["summary"]["count"])+" | Recheque: 0"+ CRLF

    cTxt+=" Consultas  ltimos 12 meses:"
    oFacts := oReports["facts"]
    For nx := 1 To Len(oFacts["inquiryCompanyResponse"]["quantity"]["historical"])
        cTxt+= cValToChar(oFacts["inquiryCompanyResponse"]["quantity"]["historical"][nx]["occurrences"]) +" - "+ oFacts["inquiryCompanyResponse"]["quantity"]["historical"][nx]["inquiryDate"]+ CRLF
    next nx

    cTxt+="==============================================================="+ CRLF
    cTxt+="Resumo: (O que tiver d vidas aparece abaixo)"+ CRLF

    cTxt+="Pefin: "+cValToChar(oNegativeData["refin"]["summary"]["balance"]) + CRLF
    cTxt+="Refin:"  +cValToChar(oNegativeData["pefin"]["summary"]["balance"])+ CRLF
    cTxt+="D vidas vencidas:"+cValToChar(oNegativeData["collectionRecords"]["summary"]["balance"])+ CRLF
    cTxt+="Protestos:"+cValToChar(oNegativeData["notary"]["summary"]["balance"])+ CRLF
    cTxt+="Cheques:"+cValToChar(oNegativeData["check"]["summary"]["balance"])+ CRLF

return cTxt



method  consultaF8(cJsonResp) Class DevSerasa
    Local cRelatorio := ""
    Local oReports   := nil
    Local oReport    := Nil
    Local oIdent     := Nil
    Local oQSA       := Nil
    Local oNegative  := Nil
    Local oInquiry   := Nil
    Local oQuantity  := Nil
    Local aConsultas := {}
    Local nX, nY

    oJson := JsonObject():New()
    
    If oJson:FromJson(cJsonResp) != Nil
        Return "Erro ao processar JSON"
    EndIf
    oReports   := oJson:GetJsonObject("reports")

    If ValType(oReports) == "A" .And. Len(oReports) > 0
        oReport := oReports[1]
    Else
        Return ""
    EndIf

    oIdent    := oReport:GetJsonObject("identificationReport")
    oQSA      := oReport:GetJsonObject("QSAReport")
    oNegative := oReport:GetJsonObject("negativeData")

    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += "RELAT RIO AVAN ADO PME SERASA EXPERIAN" + CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += "= DADOS DA EMPRESA =" + CRLF
    cRelatorio += Replicate("=", 80) + CRLF

    If ValType(oIdent) == "J"
        cRelatorio += "CNPJ.....................: " + oIdent:GetJsonText("documentNumber") + CRLF
        cRelatorio += "Raz o Social.............: " + oIdent:GetJsonText("companyName") + CRLF
        cRelatorio += "Nome Fantasia............: " + oIdent:GetJsonText("companyAlias") + CRLF
        cRelatorio += "Data Atualiza  o.........: " + oIdent:GetJsonText("updateDate") + CRLF
        cRelatorio += "Tipo Societ rio..........: " + oIdent:GetJsonText("partnership") + CRLF
        cRelatorio += "Regime Tribut rio........: " + AllTrim(oIdent:GetJsonText("taxOption")) + CRLF
        cRelatorio += "Atividade Econ mica......: " + oIdent:GetJsonText("economicActivity") + CRLF
        cRelatorio += "NIRE.....................: " + oIdent:GetJsonText("nireNumber") + CRLF
    EndIf

    cRelatorio += CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += "= SCORE E LIMITE DE CR DITO =" + CRLF
    cRelatorio += Replicate("=", 80) + CRLF

    If oReport:HasProperty("scores")
         oScores := oReport:GetJsonObject("scores")
         oScoreResp := Nil
         nScore := 0
         nLimite := 0

        If ValType(oScores) == "J" .And. oScores:HasProperty("scoreResponse")
             aScoreResp := oScores:GetJsonObject("scoreResponse")
            If ValType(aScoreResp) == "A" .And. Len(aScoreResp) > 0
                oScoreResp := aScoreResp[1]
                If oScoreResp:GetJsonText("scoreModel") == "HLC1"
                    nScore := oScoreResp:GetJsonText("score")
                    nLimite := Val(nScore)
                EndIf
            EndIf
        EndIf

        cRelatorio += "Score......................: " + AllTrim(nScore) + CRLF
        cRelatorio += "Limite Sugerido.: R$ " + Transform(nLimite, "@E 999,999,999.99") + CRLF
    Else
        cRelatorio += "Score......................: 000" + CRLF
        cRelatorio += "Limite Sugerido.: R$ 00000,00" + CRLF
    EndIf

    If ValType(oQSA) == "J" .And. oQSA:HasProperty("companyData")
         oCompData := oQSA:GetJsonObject("companyData")
        cRelatorio += "Capital Social......: R$ " + Transform(val(oCompData:GetJsonText("socialCapitalValue")), "@E 999,999,999.99") + CRLF
    Else
        cRelatorio += "Capital Social......: nda + CRLF
    EndIf
    optionalFeatures := oJson["optionalFeatures"]
    If optionalFeatures:HasProperty("advancedCommercialPaymentHistory")
        oPont := optionalFeatures
        cPontualidade := "nda"
        
        If ValType(oPont) == "J" .And. oPont:HasProperty("advancedCommercialPaymentHistory")
             oAdvPay := oPont:GetJsonObject("advancedCommercialPaymentHistory")
            If ValType(oAdvPay) == "J" .And. oAdvPay:HasProperty("paymentHistory")
                 oPayHist := oAdvPay:GetJsonObject("paymentHistory")
                If ValType(oPayHist) == "J" .And. oPayHist:HasProperty("titlesQuantity")
                     aTitles := oPayHist:GetJsonObject("titlesQuantity")
                    If ValType(aTitles) == "A" .And. Len(aTitles) > 0
                         oTitle := aTitles[1]
                        If oTitle:GetJsonText("name") == "PONTUAL"
                             cPerc := oTitle:GetJsonText("percentage")
                            cPontualidade := Left(cPerc, At("%", cPerc))
                        EndIf
                    EndIf
                EndIf
            EndIf
        EndIf
        
        cRelatorio += "Pontualidade.......: " + cPontualidade + CRLF
    Else
        cRelatorio += "Pontualidade.......: nda" + CRLF
    EndIf

    cRelatorio += CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += "= QUADRO SOCIET RIO E ADMINISTRATIVO =" + CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += "= S CIOS =" + CRLF
    cRelatorio += Replicate("=", 80) + CRLF

    If ValType(oQSA) == "J" .And. oQSA:HasProperty("partnerCompleteReport")
         oPartner := oQSA:GetJsonObject("partnerCompleteReport")
        If ValType(oPartner) == "J" .And. oPartner:HasProperty("partnersList")
             aPartners := oPartner:GetJsonObject("partnersList")
            If ValType(aPartners) == "A"
                For nX := 1 To Len(aPartners)
                     oSocio := aPartners[nX]
                    cRelatorio += CRLF
                    cRelatorio += "S cio #" + AllTrim(Str(nX)) + CRLF
                    cRelatorio += Replicate("=", 80) + CRLF
                    cRelatorio += "Nome...................: " + oSocio:GetJsonText("name") + CRLF
                    cRelatorio += "CPF....................: " + oSocio:GetJsonText("documentId") + CRLF
                    cRelatorio += "Desde..................: " + oSocio:GetJsonText("sinceDate") + CRLF
                    cRelatorio += "Participa  o Total.....: " + AllTrim(Transform(oSocio:GetJsonText("capitalTotalValue"), "@E 999.99")) + "%" + CRLF
                    cRelatorio += "Participa  o Votante...: " + AllTrim(Transform(oSocio:GetJsonText("capitalVoterValue"), "@E 999.99")) + "%" + CRLF
                    cRelatorio += "Restri  o..............: " + IIf(oSocio:GetJsonText("restrictionSign") == "true", "SIM", "N O") + CRLF
                Next nX
            EndIf
        EndIf
    EndIf

    cRelatorio += CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += "= DIRETORES E ADMINISTRADORES =" + CRLF
    cRelatorio += Replicate("=", 80) + CRLF

    If ValType(oQSA) == "J" .And. oQSA:HasProperty("directorCompleteReport")
         oDirector := oQSA:GetJsonObject("directorCompleteReport")
        If ValType(oDirector) == "J" .And. oDirector:HasProperty("directorsList")
             aDirectors := oDirector:GetJsonObject("directorsList")
            If ValType(aDirectors) == "A"
                For nX := 1 To Len(aDirectors)
                     oDir := aDirectors[nX]
                    cRelatorio += CRLF
                    cRelatorio += "Diretor #" + AllTrim(Str(nX)) + CRLF
                    cRelatorio += Replicate("=", 80) + CRLF
                    cRelatorio += "Nome...................: " + oDir:GetJsonText("name") + CRLF
                    cRelatorio += "CPF....................: " + oDir:GetJsonText("documentId") + CRLF
                    cRelatorio += "Cargo..................: " + oDir:GetJsonText("role") + CRLF
                    cRelatorio += "Restri  o..............: " + IIf(oDir:GetJsonText("restrictionSign") == "true", "SIM", "N O") + CRLF
                Next nX
            EndIf
        EndIf
    EndIf

    cRelatorio += CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += "= CONSULTAS =" + CRLF
    cRelatorio += Replicate("=", 80) + CRLF

    If oReport:HasProperty("facts")
         oFacts := oReport:GetJsonObject("facts")
        If ValType(oFacts) == "J" .And. oFacts:HasProperty("inquiryCompanyResponse")
            oInquiry := oFacts:GetJsonObject("inquiryCompanyResponse")
            If ValType(oInquiry) == "J" .And. oInquiry:HasProperty("quantity")
                oQuantity := oInquiry:GetJsonObject("quantity")
                If ValType(oQuantity) == "J" .And. oQuantity:HasProperty("historical")
                     aHistorical := oQuantity:GetJsonObject("historical")
                     cLinha := ""
                     aMeses := {"JAN", "FEV", "MAR", "ABR", "MAI", "JUN", "JUL", "AGO", "SET", "OUT", "NOV", "DEZ"}
                    
                    If ValType(aHistorical) == "A"
                        For nX := 1 To Len(aHistorical)
                             oHist := aHistorical[nX]
                             cData := oHist:GetJsonText("inquiryDate")
                             cMes := SubStr(cData, 6, 2)
                             nOccur := Val(oHist:GetJsonText("occurrences"))
                            
                            AAdd(aConsultas, {Val(cMes), nOccur})
                        Next nX
                        
                        For nY := 1 To 12
                             nPos := AScan(aConsultas, {|x| x[1] == nY})
                            If nY > 1
                                cLinha += " | "
                            endif    
                            
                            cLinha += aMeses[nY] + ": " + AllTrim(Str(IIf(nPos > 0, aConsultas[nPos][2], 0)))
                        Next nY
                        
                        cRelatorio += cLinha + CRLF
                    EndIf
                EndIf
            EndIf
        EndIf
    EndIf

    cRelatorio += CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += "= DADOS NEGATIVOS =" + CRLF
    cRelatorio += Replicate("=", 80) + CRLF

    If ValType(oNegative) == "J"
         oPefin := oNegative:GetJsonObject("pefin")
         nQtdPefin := 0
         nValPefin := 0
        
        If ValType(oPefin) == "J" .And. oPefin:HasProperty("summary")
             oSummary := oPefin:GetJsonObject("summary")
            nQtdPefin := Val(oSummary:GetJsonText("count"))
            nValPefin := Val(oSummary:GetJsonText("balance"))
        EndIf
        
        cRelatorio += "PEFIN: " + AllTrim(Str(nQtdPefin)) + " (quantidade total) | R$ " + Transform(nValPefin, "@E 999,999.99") + " (valor total)" + CRLF

        If oPefin:HasProperty("occurrences")
             aOccurr := oPefin:GetJsonObject("occurrences")
            If ValType(aOccurr) == "A"
                 nMax := Min(Len(aOccurr), 5)
                For nX := 1 To nMax
                     oOcc := aOccurr[nX]
                    cRelatorio += "DATA: " + oOcc:GetJsonText("date")
                    cRelatorio += " MODALIDADE: " + oOcc:GetJsonText("modality")
                    cRelatorio += " VALOR: " + Transform(Val(oOcc:GetJsonText("value")), "@E 999,999.99")
                    cRelatorio += " ORIGEM: " + oOcc:GetJsonText("source") + CRLF
                Next nX
            EndIf
        EndIf
        
        cRelatorio += CRLF
        cRelatorio += "REFIN:" + CRLF
        
         oRefin := oNegative:GetJsonObject("refin")
        If ValType(oRefin) == "J" .And. oRefin:HasProperty("occurrences")
             aOccurr := oRefin:GetJsonObject("occurrences")
            If ValType(aOccurr) == "A"
                 nMax := Min(Len(aOccurr), 2)
                For nX := 1 To nMax
                     oOcc := aOccurr[nX]
                    cRelatorio += "DATA: " + oOcc:GetJsonText("date")
                    cRelatorio += " MODALIDADE: " + oOcc:GetJsonText("modality")
                    cRelatorio += " VALOR: " + Transform(Val(oOcc:GetJsonText("value")), "@E 999,999.99")
                    cRelatorio += " ORIGEM: " + oOcc:GetJsonText("source") + CRLF
                Next nX
            EndIf
        EndIf
        
        cRelatorio += CRLF
        cRelatorio += "Registros de Cobran a:" + CRLF
        
         oCollect := oNegative:GetJsonObject("collectionRecords")
        If ValType(oCollect) == "J" .And. oCollect:HasProperty("occurrences")
             aOccurr := oCollect:GetJsonObject("occurrences")
            If ValType(aOccurr) == "A"
                 nMax := Min(Len(aOccurr), 2)
                For nX := 1 To nMax
                     oOcc := aOccurr[nX]
                    cRelatorio += "DATA: " + oOcc:GetJsonText("date")
                    cRelatorio += " MODALIDADE: " + oOcc:GetJsonText("modality")
                    cRelatorio += " VALOR: " + Transform(Val(oOcc:GetJsonText("value")), "@E 999,999.99")
                    cRelatorio += " ORIGEM: " + oOcc:GetJsonText("source") + CRLF
                Next nX
            EndIf
        EndIf
        
        cRelatorio += CRLF
        cRelatorio += "Cheques:" + CRLF
        
         oCheck := oNegative:GetJsonObject("check")
        If ValType(oCheck) == "J" .And. oCheck:HasProperty("occurrences")
             aOccurr := oCheck:GetJsonObject("occurrences")
            If ValType(aOccurr) == "A"
                 nMax := Min(Len(aOccurr), 2)
                For nX := 1 To nMax
                     oOcc := aOccurr[nX]
                    cRelatorio += "DATA: " + oOcc:GetJsonText("date")
                    cRelatorio += " MODALIDADE: " + oOcc:GetJsonText("modality")
                    cRelatorio += " VALOR: " + Transform(Val(oOcc:GetJsonText("value")), "@E 999,999.99")
                    cRelatorio += " ORIGEM: " + oOcc:GetJsonText("source") + CRLF
                Next nX
            EndIf
        EndIf
        
        cRelatorio += CRLF
        cRelatorio += "Protestos:" + CRLF
        cRelatorio += "Fal ncia:" + CRLF
    EndIf

    cRelatorio += CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += "Relat rio gerado em: " + DtoC(Date()) + "  s " + Time() + CRLF
    cRelatorio += Replicate("=", 80) + CRLF

Return cRelatorio




Static Function CentralizaTexto(cTexto, nLargura)
    Local nEspacos := (nLargura - Len(cTexto)) / 2
    Local cRetorno := ""
    
    If nEspacos > 0
        cRetorno := Space(nEspacos) + cTexto + Space(nLargura - Len(cTexto) - nEspacos)
    Else
        cRetorno := cTexto
    EndIf
    
Return cRetorno

