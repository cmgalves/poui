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
                ::cLastError := "Token não encontrado na resposta"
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
        ::cLastError := "Tabela ZBW não criado na base de dados"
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
        Return "<html><body><h1>Nenhum dado disponível</h1></body></html>"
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
        Return "Nenhum dado disponível"
    EndIf
    
    oJson := JsonObject():New()
    
    If oJson:FromJson(cJsonResp) != Nil
        Return "Erro ao processar JSON"
    EndIf
    
    If !oJson:HasProperty("reports") .Or. Len(oJson["reports"]) == 0
        Return "Relatório não encontrado"
    EndIf
    
    oReport := oJson["reports"][1]
    
    cTxt += Replicate("?", nLargura) + CRLF
    cTxt += CentralizaTexto("RELATÓRIO AVANÇADO PESSOA JURÍDICA", nLargura) + CRLF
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
            cTxt += "Razão Social.............: " + oIdent["companyName"] + CRLF
        EndIf
        
        If oIdent:HasProperty("companyAlias")
            cTxt += "Nome Fantasia............: " + oIdent["companyAlias"] + CRLF
        EndIf
        
        If oIdent:HasProperty("updateDate")
            cTxt += "Data Atualização.........: " + oIdent["updateDate"] + CRLF
        EndIf
        
        If oIdent:HasProperty("partnership")
            cTxt += "Tipo Societário..........: " + oIdent["partnership"] + CRLF
        EndIf
        
        If oIdent:HasProperty("companyRegisterDate")
            cTxt += "Data Registro............: " + oIdent["companyRegisterDate"] + CRLF
        EndIf
        
        If oIdent:HasProperty("numberEmployees")
            cTxt += "Número Funcionários......: " + cValToChar(oIdent["numberEmployees"]) + CRLF
        EndIf
        
        If oIdent:HasProperty("taxOption")
            cTxt += "Regime Tributário........: " + oIdent["taxOption"] + CRLF
        EndIf
        
        If oIdent:HasProperty("economicActivity")
            cTxt += "Atividade Econômica......: " + oIdent["economicActivity"] + CRLF
        EndIf
        
        If oIdent:HasProperty("nireNumber")
            cTxt += "NIRE.....................: " + oIdent["nireNumber"] + CRLF
        EndIf
        
        cTxt += CRLF
        
        If oIdent:HasProperty("address")
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "? ENDEREÇO" + Space(nLargura-11) + "?" + CRLF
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
            cTxt += "?" + CentralizaTexto("? NENHUMA RESTRIÇÃO ENCONTRADA", nLargura-2) + "?" + CRLF
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        Else
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "?" + CentralizaTexto("? TOTAL DE RESTRIÇÕES: " + cValToChar(nTotal), nLargura-2) + "?" + CRLF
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
                    cTxt += "Primeira Ocorrência......: " + oFacts["judgementFilings"]["summary"]["firstOccurrence"] + CRLF
                    cTxt += "Última Ocorrência........: " + oFacts["judgementFilings"]["summary"]["lastOccurrence"] + CRLF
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
                            cTxt += "  Contestado.............: NÃO" + CRLF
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
                cTxt += "? HISTÓRICO DE CONSULTAS ( ÚLTIMOS 12 MESES)" + Space(nLargura-46) + "?" + CRLF
                cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
                cTxt += CRLF
                
                cTxt += PadR("Mês/Ano", 40) + PadL("Quantidade", 20) + CRLF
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
    cTxt += CentralizaTexto("Relatório gerado em: " + DToC(Date()) + "  s " + Time(), nLargura) + CRLF
    cTxt += Replicate("?", nLargura) + CRLF
    
    FreeObj(oJson)

Return cTxt
Method showHTMLPME(cJsonResp) Class DevSerasa

    // ?? Todas as variaveis declaradas no topo ??????????????????????
    Local cHtml      := ""
    Local oJson      := Nil
    Local oReport    := Nil
    Local oIdent     := Nil
    Local oQSA       := Nil
    Local oNeg       := Nil
    Local oFacts     := Nil
    Local oScore     := Nil
    Local oScores    := Nil
    Local oOpt       := Nil
    Local oPay       := Nil
    Local oPH        := Nil
    Local oPS        := Nil
    Local oPT        := Nil
    Local oPartRel   := Nil
    Local oEvolComm  := Nil
    Local oBizRef    := Nil
    Local oMainSup   := Nil
    Local oAddr      := Nil
    Local oPhone     := Nil
    Local oCD        := Nil
    Local oSR        := Nil
    Local oPart      := Nil
    Local oP         := Nil
    Local aDir       := Nil
    Local oD         := Nil
    Local oInq       := Nil
    Local oJS        := Nil
    Local oJF        := Nil
    Local oH         := Nil
    Local oNot       := Nil
    Local oPef       := Nil
    Local oCob       := Nil
    Local oBk        := Nil
    Local oIR        := Nil
    Local oPA        := Nil
    Local oTQ        := Nil
    Local oMon       := Nil
    Local oPer       := Nil
    Local oRS        := Nil
    Local oESumT     := Nil
    Local oEC        := Nil
    Local oBR        := Nil
    Local oMS        := Nil
    Local oAD        := Nil
    Local oRPi       := Nil
    Local aPart      := {}
    Local aPart2     := {}
    Local aJud       := {}
    Local aBkr       := {}
    Local aNot       := {}
    Local aPefD      := {}
    Local aCobD      := {}
    Local aHist      := {}
    Local aRP        := {}
    Local aECS       := {}
    Local aBR_L      := {}
    Local aMS_L      := {}
    Local aMonths    := {}
    Local nI         := 0
    Local nJ         := 0
    Local nTotal     := 0
    Local nSc        := 0
    Local nLim       := 0
    Local nMaxNot    := 0
    Local nMaxP      := 0
    Local nMaxC      := 0
    Local nMaxInq    := 0
    Local nMaxOc     := 1
    Local nMaxEC     := 0
    Local nMax4      := 0
    Local nOc        := 0
    Local nPct       := 0
    Local nQPefin    := 0
    Local nQRefin    := 0
    Local nQCob      := 0
    Local nQChq      := 0
    Local nQProt     := 0
    Local nVPefin    := 0
    Local nVRefin    := 0
    Local nVCob      := 0
    Local nVChq      := 0
    Local nVProt     := 0
    Local lRestr     := .F.
    Local lRestrD    := .F.
    Local cStat      := ""
    Local cRingColor := ""
    Local cCidade    := ""
    Local cLocN      := ""
    Local cLocC      := ""
    Local cLocB      := ""
    Local cLocJ      := ""
    Local cCont      := ""
    Local cDtH       := ""
    Local cUF        := ""
    Local cStP       := ""
    Local cBdgP      := ""
    Local cPctCap    := ""
    Local cRng       := ""
    Local cPct2      := ""

    Default cJsonResp := ""

    If Empty(cJsonResp)
        Return "<html><body>Nenhum dado disponivel</body></html>"
    EndIf

    oJson := JsonObject():New()

    If oJson:FromJson(cJsonResp) != Nil
        Return "<html><body>Erro ao processar JSON</body></html>"
    EndIf

    If !oJson:HasProperty("reports") .Or. Len(oJson["reports"]) == 0
        Return "<html><body>Relatorio nao encontrado</body></html>"
    EndIf

    oReport := oJson["reports"][1]

    // ?? CSS ????????????????????????????????????????????????????????
    cHtml := '<!DOCTYPE html><html lang="pt-BR"><head><meta charset="UTF-8">'
    cHtml += '<meta name="viewport" content="width=device-width,initial-scale=1">'
    cHtml += '<title>Relatorio Serasa PME</title>'
    cHtml += '<link href="https://fonts.googleapis.com/css2?family=Syne:wght@400;600;700;800&family=DM+Sans:wght@300;400;500&display=swap" rel="stylesheet">'
    cHtml += '<style>'
    cHtml += ':root{'
    cHtml += '--bg:#0d0f14;--surface:#151820;--surface2:#1c2030;--border:#252b3b;'
    cHtml += '--accent:#4f8ef7;--accent2:#36d9a8;--warn:#f5a623;--danger:#e05252;'
    cHtml += '--text:#e8ecf4;--muted:#7a84a0;--label:#4a5270;'
    cHtml += '--font-head:"Syne",sans-serif;--font-body:"DM Sans",sans-serif;}'
    cHtml += '*{box-sizing:border-box;margin:0;padding:0}'
    cHtml += 'body{background:var(--bg);color:var(--text);font-family:var(--font-body);font-size:14px;line-height:1.6;}'
    cHtml += '.wrap{max-width:960px;margin:0 auto;padding:24px 20px}'
    cHtml += '.hero{background:linear-gradient(135deg,#111827 0%,#1a2540 100%);border:1px solid var(--border);border-radius:16px;padding:28px 32px;margin-bottom:24px;position:relative;overflow:hidden}'
    cHtml += '.hero-tag{font-size:11px;letter-spacing:2px;text-transform:uppercase;color:var(--accent);font-weight:600;margin-bottom:8px}'
    cHtml += '.hero-name{font-family:var(--font-head);font-size:26px;font-weight:800;color:#fff;line-height:1.2;margin-bottom:4px}'
    cHtml += '.hero-alias{font-size:14px;color:var(--muted);margin-bottom:16px}'
    cHtml += '.hero-meta{display:flex;flex-wrap:wrap;gap:20px}'
    cHtml += '.hero-item{display:flex;flex-direction:column}'
    cHtml += '.hero-item .lbl{font-size:11px;color:var(--label);text-transform:uppercase;letter-spacing:1px}'
    cHtml += '.hero-item .val{font-size:13px;color:var(--text);font-weight:500}'
    cHtml += '.section{background:var(--surface);border:1px solid var(--border);border-radius:12px;padding:20px 24px;margin-bottom:16px}'
    cHtml += '.section-title{font-size:11px;font-weight:700;letter-spacing:2px;text-transform:uppercase;color:var(--accent);margin-bottom:16px;display:flex;align-items:center;gap:8px}'
    cHtml += '.section-title::before{content:"";display:block;width:3px;height:14px;background:var(--accent);border-radius:2px}'
    cHtml += '.grid2{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px}'
    cHtml += '.grid3{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:12px}'
    cHtml += '.grid4{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:10px}'
    cHtml += '.kv{display:flex;flex-direction:column;background:var(--surface2);border-radius:8px;padding:10px 12px}'
    cHtml += '.kv .k{font-size:11px;color:var(--muted);margin-bottom:2px}'
    cHtml += '.kv .v{font-size:13px;color:var(--text);font-weight:500;word-break:break-word}'
    cHtml += '.stat-card{background:var(--surface2);border-radius:10px;padding:14px 16px;text-align:center}'
    cHtml += '.stat-card .n{font-size:26px;font-weight:800;line-height:1}'
    cHtml += '.stat-card .lb{font-size:11px;color:var(--muted);margin-top:4px}'
    cHtml += '.score-ring{width:110px;height:110px;border-radius:50%;display:flex;flex-direction:column;align-items:center;justify-content:center;border:3px solid var(--accent);background:var(--surface2);flex-shrink:0}'
    cHtml += '.score-ring .sn{font-size:32px;font-weight:800}'
    cHtml += '.score-ring .sm{font-size:10px;color:var(--muted)}'
    cHtml += '.score-wrap{display:flex;align-items:center;gap:20px;flex-wrap:wrap}'
    cHtml += '.score-info{flex:1;min-width:180px}'
    cHtml += '.score-info .msg{font-size:13px;color:var(--text);margin-bottom:6px}'
    cHtml += '.score-info .rate{font-size:12px;color:var(--muted)}'
    cHtml += '.lim-card{background:rgba(54,217,168,0.08);border:1px solid rgba(54,217,168,0.2);border-radius:10px;padding:14px 18px;text-align:center}'
    cHtml += '.lim-card .ln{font-size:20px;font-weight:800;color:var(--accent2)}'
    cHtml += '.lim-card .ll{font-size:11px;color:var(--muted);margin-bottom:4px}'
    cHtml += 'table{width:100%;border-collapse:collapse;font-size:12px}'
    cHtml += 'th{font-size:10px;font-weight:600;letter-spacing:1px;text-transform:uppercase;color:var(--muted);padding:7px 10px;border-bottom:1px solid var(--border);text-align:left}'
    cHtml += 'td{padding:8px 10px;border-bottom:1px solid var(--border);color:var(--text);vertical-align:top}'
    cHtml += 'tr:last-child td{border-bottom:none}'
    cHtml += 'tr:hover td{background:rgba(255,255,255,0.02)}'
    cHtml += '.badge{display:inline-block;padding:2px 8px;border-radius:4px;font-size:10px;font-weight:600}'
    cHtml += '.b-ok{background:rgba(54,217,168,0.15);color:#36d9a8}'
    cHtml += '.b-warn{background:rgba(245,166,35,0.15);color:#f5a623}'
    cHtml += '.b-danger{background:rgba(224,82,82,0.15);color:#e05252}'
    cHtml += '.b-info{background:rgba(79,142,247,0.15);color:#4f8ef7}'
    cHtml += '.pcard{background:var(--surface2);border-radius:10px;padding:14px 16px;margin-bottom:8px}'
    cHtml += '.pname{font-size:13px;font-weight:500;color:var(--text);margin-bottom:8px;display:flex;align-items:center;flex-wrap:wrap;gap:6px}'
    cHtml += '.pdata{display:flex;flex-wrap:wrap;gap:8px}'
    cHtml += '.pdata .kv{min-width:110px}'
    cHtml += '.alert-ok{background:rgba(54,217,168,0.08);border:1px solid rgba(54,217,168,0.2);border-radius:8px;padding:10px 14px;color:#36d9a8;font-size:12px;margin-bottom:12px}'
    cHtml += '.alert-danger{background:rgba(224,82,82,0.08);border:1px solid rgba(224,82,82,0.2);border-radius:8px;padding:10px 14px;color:#e05252;font-size:12px;margin-bottom:12px}'
    cHtml += '.sub-label{font-size:10px;font-weight:600;letter-spacing:1.5px;text-transform:uppercase;color:var(--muted);margin:12px 0 8px}'
    cHtml += '.bar-wrap{display:flex;gap:4px;align-items:flex-end;height:72px;margin-top:8px}'
    cHtml += '.bar-col{flex:1;display:flex;flex-direction:column;align-items:center;gap:3px}'
    cHtml += '.bar-col .bv{font-size:9px;color:var(--muted)}'
    cHtml += '.bar-col .bf{width:100%;background:var(--accent);border-radius:3px 3px 0 0;min-height:3px}'
    cHtml += '.bar-col .bm{font-size:9px;color:var(--label)}'
    cHtml += '.pont-row{display:flex;align-items:center;gap:10px;margin-bottom:7px}'
    cHtml += '.pont-row .pl{font-size:11px;color:var(--muted);width:96px;flex-shrink:0}'
    cHtml += '.pont-row .pt{flex:1;height:6px;background:var(--surface2);border-radius:3px;overflow:hidden}'
    cHtml += '.pont-row .pf{height:100%;border-radius:3px}'
    cHtml += '.pont-row .pv{font-size:11px;font-weight:500;width:80px;flex-shrink:0;text-align:right}'
    cHtml += '.divider{height:1px;background:var(--border);margin:12px 0}'
    cHtml += '.footer{text-align:center;font-size:11px;color:var(--label);padding:20px 0 0;border-top:1px solid var(--border);margin-top:8px}'
    cHtml += '</style></head><body><div class="wrap">'

    // ?? HERO ???????????????????????????????????????????????????????
    If oReport:HasProperty("identificationReport")
        oIdent := oReport["identificationReport"]

        cHtml += '<div class="hero">'
        cHtml += '<div class="hero-tag">Relatório Serasa - Plásticos MB</div>'

        If oIdent:HasProperty("companyName")
            cHtml += '<div class="hero-name">' + oIdent["companyName"] + '</div>'
        EndIf
        If oIdent:HasProperty("companyAlias") .And. !Empty(oIdent["companyAlias"])
            cHtml += '<div class="hero-alias">' + oIdent["companyAlias"] + '</div>'
        EndIf
        If oIdent:HasProperty("statusCodeDescription")
            cStat := Upper(AllTrim(oIdent["statusCodeDescription"]))
            If "ATIVA" $ cStat
                cHtml += '<span class="badge b-ok" style="margin-bottom:14px;display:inline-block">' + oIdent["statusCodeDescription"] + '</span>'
            Else
                cHtml += '<span class="badge b-danger" style="margin-bottom:14px;display:inline-block">' + oIdent["statusCodeDescription"] + '</span>'
            EndIf
        EndIf

        cHtml += '<div class="hero-meta">'
        If oIdent:HasProperty("documentNumber")
            cHtml += '<div class="hero-item"><span class="lbl">CNPJ</span><span class="val">' + oIdent["documentNumber"] + '</span></div>'
        EndIf
        If oIdent:HasProperty("companyFoundation") .And. !Empty(oIdent["companyFoundation"])
            cHtml += '<div class="hero-item"><span class="lbl">Fundacao</span><span class="val">' + oIdent["companyFoundation"] + '</span></div>'
        EndIf
        If oIdent:HasProperty("taxOption") .And. !Empty(oIdent["taxOption"])
            cHtml += '<div class="hero-item"><span class="lbl">Regime Tributario</span><span class="val">' + oIdent["taxOption"] + '</span></div>'
        EndIf
        If oIdent:HasProperty("partnership") .And. !Empty(oIdent["partnership"])
            cHtml += '<div class="hero-item"><span class="lbl">Tipo Societario</span><span class="val">' + oIdent["partnership"] + '</span></div>'
        EndIf
        If oIdent:HasProperty("economicActivity") .And. !Empty(oIdent["economicActivity"])
            cHtml += '<div class="hero-item"><span class="lbl">Atividade</span><span class="val">' + oIdent["economicActivity"] + '</span></div>'
        EndIf
        If oIdent:HasProperty("updateDate")
            cHtml += '<div class="hero-item"><span class="lbl">Atualizacao</span><span class="val">' + oIdent["updateDate"] + '</span></div>'
        EndIf
        cHtml += '</div></div>'

        // Endereco
        cHtml += '<div class="section"><div class="section-title">Endereco e Contato</div><div class="grid3">'
        If oIdent:HasProperty("address")
            oAddr := oIdent["address"]
            If oAddr:HasProperty("addressLine")
                cHtml += '<div class="kv"><div class="k">Logradouro</div><div class="v">' + oAddr["addressLine"] + '</div></div>'
            EndIf
            If oAddr:HasProperty("district") .And. !Empty(oAddr["district"])
                cHtml += '<div class="kv"><div class="k">Bairro</div><div class="v">' + oAddr["district"] + '</div></div>'
            EndIf
            cCidade := ""
            If oAddr:HasProperty("city")
                cCidade := oAddr["city"]
                If oAddr:HasProperty("state")
                    cCidade += " / " + oAddr["state"]
                EndIf
                cHtml += '<div class="kv"><div class="k">Cidade / UF</div><div class="v">' + cCidade + '</div></div>'
            EndIf
            If oAddr:HasProperty("zipCode")
                cHtml += '<div class="kv"><div class="k">CEP</div><div class="v">' + oAddr["zipCode"] + '</div></div>'
            EndIf
        EndIf
        If oIdent:HasProperty("phone")
            oPhone := oIdent["phone"]
            If oPhone:HasProperty("areaCode") .And. oPhone:HasProperty("phoneNumber")
                cHtml += '<div class="kv"><div class="k">Telefone</div><div class="v">(' + oPhone["areaCode"] + ') ' + oPhone["phoneNumber"] + '</div></div>'
            EndIf
        EndIf
        If oIdent:HasProperty("stateRegistration") .And. !Empty(oIdent["stateRegistration"])
            cHtml += '<div class="kv"><div class="k">Insc. Estadual</div><div class="v">' + oIdent["stateRegistration"] + '</div></div>'
        EndIf
        If oIdent:HasProperty("cnae") .And. !Empty(oIdent["cnae"])
            cHtml += '<div class="kv"><div class="k">CNAE</div><div class="v">' + oIdent["cnae"] + '</div></div>'
        EndIf
        cHtml += '</div></div>'
    EndIf

    // ?? SCORE ??????????????????????????????????????????????????????
    cHtml += '<div class="section"><div class="section-title">Score e Limite de Credito</div>'
    cHtml += '<div class="score-wrap">'
    If oReport:HasProperty("score")
        oScore := oReport["score"]
        nSc := 0
        If ValType(oScore["score"]) == "N"
            nSc := oScore["score"]
        Else
            nSc := Val(cValToChar(oScore["score"]))
        EndIf
        cRingColor := "#e05252"
        If nSc >= 700
            cRingColor := "#36d9a8"
        ElseIf nSc >= 400
            cRingColor := "#f5a623"
        EndIf
        cHtml += '<div class="score-ring" style="border-color:' + cRingColor + '">'
        cHtml += '<span class="sn" style="color:' + cRingColor + '">' + cValToChar(nSc) + '</span>'
        cHtml += '<span class="sm">Score</span></div>'
        cHtml += '<div class="score-info">'
        If oScore:HasProperty("scoreModel")
            cHtml += '<div style="font-size:10px;color:var(--muted);margin-bottom:4px">Modelo: ' + oScore["scoreModel"] + '</div>'
        EndIf
        If oScore:HasProperty("message")
            cHtml += '<div class="msg">' + oScore["message"] + '</div>'
        EndIf
        If oScore:HasProperty("defaultRate")
            cHtml += '<div class="rate">Taxa de inadimplencia: ' + oScore["defaultRate"] + '</div>'
        EndIf
        cHtml += '</div>'
    EndIf
    If oReport:HasProperty("scores")
        oScores := oReport["scores"]
        If oScores:HasProperty("scoreResponse") .And. Len(oScores["scoreResponse"]) > 0
            oSR := oScores["scoreResponse"][1]
            nLim := 0
            If ValType(oSR["score"]) == "N"
                nLim := oSR["score"]
            Else
                nLim := Val(cValToChar(oSR["score"]))
            EndIf
            cHtml += '<div class="lim-card">'
            cHtml += '<div class="ll">Limite Sugerido (HLC1)</div>'
            cHtml += '<div class="ln">R$ ' + Transform(nLim, "@E 999,999,999") + '</div>'
            cHtml += '</div>'
        EndIf
    EndIf
    cHtml += '</div></div>'

    // ?? QSA ????????????????????????????????????????????????????????
    If oReport:HasProperty("QSAReport")
        oQSA := oReport["QSAReport"]
        cHtml += '<div class="section"><div class="section-title">Quadro Societario (QSA)</div>'

        If oQSA:HasProperty("companyData")
            oCD := oQSA["companyData"]
            cHtml += '<div class="grid4" style="margin-bottom:14px">'
            If oCD:HasProperty("socialCapitalValue")
                cHtml += '<div class="stat-card"><div class="n" style="font-size:16px">R$ ' + Transform(oCD["socialCapitalValue"], "@E 999,999,999") + '</div><div class="lb">Capital Social</div></div>'
            EndIf
            If oCD:HasProperty("accomplishedValue")
                cHtml += '<div class="stat-card"><div class="n" style="font-size:16px">R$ ' + Transform(oCD["accomplishedValue"], "@E 999,999,999") + '</div><div class="lb">Capital Realizado</div></div>'
            EndIf
            If oCD:HasProperty("controlType") .And. !Empty(oCD["controlType"])
                cHtml += '<div class="stat-card"><div class="n" style="font-size:13px">' + oCD["controlType"] + '</div><div class="lb">Tipo Controle</div></div>'
            EndIf
            If oCD:HasProperty("nature") .And. !Empty(oCD["nature"])
                cHtml += '<div class="stat-card"><div class="n" style="font-size:13px">' + oCD["nature"] + '</div><div class="lb">Natureza</div></div>'
            EndIf
            cHtml += '</div>'
        EndIf

        If oQSA:HasProperty("partnerCompleteReport") .And. oQSA["partnerCompleteReport"]:HasProperty("partnersList")
            aPart := oQSA["partnerCompleteReport"]["partnersList"]
            If Len(aPart) > 0
                cHtml += '<div class="sub-label">Socios</div>'
                For nI := 1 To Len(aPart)
                    oP := aPart[nI]
                    lRestr := .F.
                    If oP:HasProperty("restrictionSign")
                        lRestr := oP["restrictionSign"]
                    EndIf
                    cHtml += '<div class="pcard"><div class="pname">' + oP["name"]
                    If lRestr
                        cHtml += ' <span class="badge b-danger">Com Restricao</span>'
                    Else
                        cHtml += ' <span class="badge b-ok">Sem Restricao</span>'
                    EndIf
                    cHtml += '</div><div class="pdata">'
                    cHtml += '<div class="kv"><div class="k">CPF/CNPJ</div><div class="v">' + oP["documentId"] + '</div></div>'
                    If oP:HasProperty("sinceDate") .And. !Empty(oP["sinceDate"])
                        cHtml += '<div class="kv"><div class="k">Desde</div><div class="v">' + oP["sinceDate"] + '</div></div>'
                    EndIf
                    If oP:HasProperty("capitalTotalValue")
                        cHtml += '<div class="kv"><div class="k">Participacao</div><div class="v">' + cValToChar(oP["capitalTotalValue"]) + '%</div></div>'
                    EndIf
                    cHtml += '</div></div>'
                Next nI
            EndIf
        EndIf

        If oQSA:HasProperty("directorCompleteReport") .And. oQSA["directorCompleteReport"]:HasProperty("directorsList")
            aDir := oQSA["directorCompleteReport"]["directorsList"]
            If Len(aDir) > 0
                cHtml += '<div class="sub-label">Diretores e Administradores</div>'
                For nI := 1 To Len(aDir)
                    oD := aDir[nI]
                    lRestrD := .F.
                    If oD:HasProperty("restrictionSign")
                        lRestrD := oD["restrictionSign"]
                    EndIf
                    cHtml += '<div class="pcard"><div class="pname">' + oD["name"]
                    If oD:HasProperty("role") .And. !Empty(oD["role"])
                        cHtml += ' <span style="font-size:11px;color:var(--muted);font-weight:400">(' + oD["role"] + ')</span>'
                    EndIf
                    If lRestrD
                        cHtml += ' <span class="badge b-danger">Com Restricao</span>'
                    Else
                        cHtml += ' <span class="badge b-ok">Sem Restricao</span>'
                    EndIf
                    cHtml += '</div><div class="pdata">'
                    cHtml += '<div class="kv"><div class="k">CPF/CNPJ</div><div class="v">' + oD["documentId"] + '</div></div>'
                    If oD:HasProperty("sinceDate") .And. !Empty(oD["sinceDate"])
                        cHtml += '<div class="kv"><div class="k">Desde</div><div class="v">' + oD["sinceDate"] + '</div></div>'
                    EndIf
                    cHtml += '</div></div>'
                Next nI
            EndIf
        EndIf
        cHtml += '</div>'
    EndIf

    // ?? DADOS NEGATIVOS ????????????????????????????????????????????
    If oReport:HasProperty("negativeData")
        oNeg := oReport["negativeData"]
        nQPefin := 0
        nVPefin := 0
        nQRefin := 0
        nVRefin := 0
        nQCob   := 0
        nVCob   := 0
        nQChq   := 0
        nVChq   := 0
        nQProt  := 0
        nVProt  := 0

        If oNeg:HasProperty("pefin") .And. oNeg["pefin"]:HasProperty("summary")
            nQPefin := oNeg["pefin"]["summary"]["count"]
            nVPefin := oNeg["pefin"]["summary"]["balance"]
        EndIf
        If oNeg:HasProperty("refin") .And. oNeg["refin"]:HasProperty("summary")
            nQRefin := oNeg["refin"]["summary"]["count"]
            nVRefin := oNeg["refin"]["summary"]["balance"]
        EndIf
        If oNeg:HasProperty("collectionRecords") .And. oNeg["collectionRecords"]:HasProperty("summary")
            nQCob := oNeg["collectionRecords"]["summary"]["count"]
            nVCob := oNeg["collectionRecords"]["summary"]["balance"]
        EndIf
        If oNeg:HasProperty("check") .And. oNeg["check"]:HasProperty("summary")
            nQChq := oNeg["check"]["summary"]["count"]
            nVChq := oNeg["check"]["summary"]["balance"]
        EndIf
        If oNeg:HasProperty("notary") .And. oNeg["notary"]:HasProperty("summary")
            nQProt := oNeg["notary"]["summary"]["count"]
            nVProt := oNeg["notary"]["summary"]["balance"]
        EndIf
        nTotal := nQPefin + nQRefin + nQCob + nQChq + nQProt

        cHtml += '<div class="section"><div class="section-title">Restricoes e Dados Negativos</div>'
        If nTotal == 0
            cHtml += '<div class="alert-ok">Nenhuma restricao encontrada para esta empresa.</div>'
        Else
            cHtml += '<div class="alert-danger">Total de restricoes ativas: ' + cValToChar(nTotal) + '</div>'
        EndIf

        cHtml += '<div class="grid4">'
        cHtml += '<div class="stat-card"><div class="n" style="color:' + IIf(nQPefin>0,"#e05252","#36d9a8") + '">' + cValToChar(nQPefin) + '</div><div class="lb">PEFIN</div>'
        If nVPefin > 0
            cHtml += '<div style="font-size:11px;color:var(--muted)">R$ ' + Transform(nVPefin,"@E 999,999,999.99") + '</div>'
        EndIf
        cHtml += '</div>'
        cHtml += '<div class="stat-card"><div class="n" style="color:' + IIf(nQRefin>0,"#e05252","#36d9a8") + '">' + cValToChar(nQRefin) + '</div><div class="lb">REFIN</div>'
        If nVRefin > 0
            cHtml += '<div style="font-size:11px;color:var(--muted)">R$ ' + Transform(nVRefin,"@E 999,999,999.99") + '</div>'
        EndIf
        cHtml += '</div>'
        cHtml += '<div class="stat-card"><div class="n" style="color:' + IIf(nQProt>0,"#e05252","#36d9a8") + '">' + cValToChar(nQProt) + '</div><div class="lb">Protestos</div>'
        If nVProt > 0
            cHtml += '<div style="font-size:11px;color:var(--muted)">R$ ' + Transform(nVProt,"@E 999,999,999.99") + '</div>'
        EndIf
        cHtml += '</div>'
        cHtml += '<div class="stat-card"><div class="n" style="color:' + IIf(nQChq>0,"#e05252","#36d9a8") + '">' + cValToChar(nQChq) + '</div><div class="lb">Cheques</div>'
        If nVChq > 0
            cHtml += '<div style="font-size:11px;color:var(--muted)">R$ ' + Transform(nVChq,"@E 999,999,999.99") + '</div>'
        EndIf
        cHtml += '</div></div>'

        // Protestos detalhados
        If nQProt > 0 .And. oNeg:HasProperty("notary") .And. oNeg["notary"]:HasProperty("notaryResponse")
            aNot := oNeg["notary"]["notaryResponse"]
            nMaxNot := Min(Len(aNot), 5)
            cHtml += '<div style="margin-top:14px"><div class="sub-label" style="color:var(--warn)">Protestos — Total R$ ' + Transform(nVProt,"@E 999,999,999.99") + '</div>'
            cHtml += '<table><tr><th>Data</th><th>Natureza</th><th>Valor</th><th>Cidade/UF</th></tr>'
            For nI := 1 To nMaxNot
                oNot := aNot[nI]
                cLocN := "-"
                If oNot:HasProperty("city")
                    cLocN := oNot["city"]
                    If oNot:HasProperty("federalUnit")
                        cLocN += "/" + oNot["federalUnit"]
                    EndIf
                EndIf
                cHtml += '<tr>'
                cHtml += '<td>' + IIf(oNot:HasProperty("occurrenceDate"), oNot["occurrenceDate"], "-") + '</td>'
                cHtml += '<td>' + IIf(oNot:HasProperty("legalNature"), oNot["legalNature"], "-") + '</td>'
                cHtml += '<td>R$ ' + IIf(oNot:HasProperty("amount"), Transform(oNot["amount"],"@E 999,999,999.99"), "-") + '</td>'
                cHtml += '<td>' + cLocN + '</td></tr>'
            Next nI
            cHtml += '</table></div>'
        EndIf

        // PEFIN detalhado
        If nQPefin > 0 .And. oNeg:HasProperty("pefin") .And. oNeg["pefin"]:HasProperty("pefinResponse")
            aPefD := oNeg["pefin"]["pefinResponse"]
            nMaxP := Min(Len(aPefD), 5)
            cHtml += '<div style="margin-top:14px"><div class="sub-label" style="color:var(--danger)">PEFIN — detalhamento</div>'
            cHtml += '<table><tr><th>Data</th><th>Natureza</th><th>Credor</th><th>Valor</th></tr>'
            For nI := 1 To nMaxP
                oPef := aPefD[nI]
                cHtml += '<tr>'
                cHtml += '<td>' + IIf(oPef:HasProperty("occurrenceDate"), oPef["occurrenceDate"], "-") + '</td>'
                cHtml += '<td>' + IIf(oPef:HasProperty("legalNature"), oPef["legalNature"], "-") + '</td>'
                cHtml += '<td>' + IIf(oPef:HasProperty("creditorName"), oPef["creditorName"], "-") + '</td>'
                cHtml += '<td>R$ ' + IIf(oPef:HasProperty("amount"), Transform(oPef["amount"],"@E 999,999,999.99"), "-") + '</td>'
                cHtml += '</tr>'
            Next nI
            cHtml += '</table></div>'
        EndIf

        // Dividas vencidas detalhado
        If nQCob > 0 .And. oNeg:HasProperty("collectionRecords") .And. oNeg["collectionRecords"]:HasProperty("collectionRecordsResponse")
            aCobD := oNeg["collectionRecords"]["collectionRecordsResponse"]
            nMaxC := Min(Len(aCobD), 5)
            cHtml += '<div style="margin-top:14px"><div class="sub-label" style="color:var(--danger)">Dividas Vencidas — detalhamento</div>'
            cHtml += '<table><tr><th>Data</th><th>Natureza</th><th>Credor</th><th>Valor</th><th>Cidade/UF</th></tr>'
            For nI := 1 To nMaxC
                oCob := aCobD[nI]
                cLocC := "-"
                If oCob:HasProperty("city")
                    cLocC := oCob["city"]
                    If oCob:HasProperty("federalUnit")
                        cLocC += "/" + oCob["federalUnit"]
                    EndIf
                EndIf
                cHtml += '<tr>'
                cHtml += '<td>' + IIf(oCob:HasProperty("occurrenceDate"), oCob["occurrenceDate"], "-") + '</td>'
                cHtml += '<td>' + IIf(oCob:HasProperty("legalNature"), oCob["legalNature"], "-") + '</td>'
                cHtml += '<td>' + IIf(oCob:HasProperty("creditorName"), oCob["creditorName"], "-") + '</td>'
                cHtml += '<td>R$ ' + IIf(oCob:HasProperty("amount"), Transform(oCob["amount"],"@E 999,999,999.99"), "-") + '</td>'
                cHtml += '<td>' + cLocC + '</td></tr>'
            Next nI
            cHtml += '</table></div>'
        EndIf
        cHtml += '</div>'
    EndIf

    // ?? FACTS ??????????????????????????????????????????????????????
    If oReport:HasProperty("facts")
        oFacts := oReport["facts"]

        // Falencias
        If oFacts:HasProperty("bankrupts") .And. oFacts["bankrupts"]:HasProperty("bankruptsResponse")
            aBkr := oFacts["bankrupts"]["bankruptsResponse"]
            If Len(aBkr) > 0
                cHtml += '<div class="section"><div class="section-title" style="color:var(--danger)">Falencias e Recuperacoes Judiciais</div>'
                cHtml += '<table><tr><th>Data</th><th>Tipo</th><th>Origem</th><th>Cidade/UF</th></tr>'
                For nI := 1 To Len(aBkr)
                    oBk := aBkr[nI]
                    cLocB := "-"
                    If oBk:HasProperty("city")
                        cLocB := oBk["city"]
                        If oBk:HasProperty("state")
                            cLocB += "/" + oBk["state"]
                        EndIf
                    EndIf
                    cHtml += '<tr>'
                    cHtml += '<td>' + IIf(oBk:HasProperty("eventDate"), oBk["eventDate"], "-") + '</td>'
                    cHtml += '<td>' + IIf(oBk:HasProperty("eventType"), oBk["eventType"], "-") + '</td>'
                    cHtml += '<td>' + IIf(oBk:HasProperty("origin"), oBk["origin"], "-") + '</td>'
                    cHtml += '<td>' + cLocB + '</td></tr>'
                Next nI
                cHtml += '</table></div>'
            EndIf
        EndIf

        // Acoes judiciais
        If oFacts:HasProperty("judgementFilings") .And. oFacts["judgementFilings"]:HasProperty("judgementFilingsResponse")
            aJud := oFacts["judgementFilings"]["judgementFilingsResponse"]
            If Len(aJud) > 0
                cHtml += '<div class="section"><div class="section-title">Acoes Judiciais</div>'
                If oFacts["judgementFilings"]:HasProperty("summary")
                    oJS := oFacts["judgementFilings"]["summary"]
                    cHtml += '<div class="grid3" style="margin-bottom:14px">'
                    cHtml += '<div class="stat-card"><div class="n">' + cValToChar(oJS["count"]) + '</div><div class="lb">Total</div></div>'
                    cHtml += '<div class="stat-card"><div class="n" style="font-size:14px">R$ ' + Transform(oJS["balance"],"@E 999,999,999.99") + '</div><div class="lb">Valor total</div></div>'
                    cHtml += '<div class="kv"><div class="k">1a ocorrencia</div><div class="v">' + oJS["firstOccurrence"] + '</div></div>'
                    cHtml += '</div>'
                EndIf
                cHtml += '<table><tr><th>Data</th><th>Natureza</th><th>Valor</th><th>Cidade/UF</th><th>Contestado</th></tr>'
                For nI := 1 To Len(aJud)
                    oJF := aJud[nI]
                    cLocJ := "-"
                    If oJF:HasProperty("city")
                        cLocJ := oJF["city"]
                        If oJF:HasProperty("state")
                            cLocJ += "/" + oJF["state"]
                        EndIf
                    EndIf
                    cCont := "-"
                    If oJF:HasProperty("dispute") .And. oJF["dispute"]:HasProperty("disputeIndicativeFlag")
                        cCont := IIf(oJF["dispute"]["disputeIndicativeFlag"], '<span class="badge b-warn">Sim</span>', '<span class="badge b-ok">Nao</span>')
                    EndIf
                    cHtml += '<tr>'
                    cHtml += '<td>' + IIf(oJF:HasProperty("occurrenceDate"), oJF["occurrenceDate"], "-") + '</td>'
                    cHtml += '<td>' + IIf(oJF:HasProperty("legalNature"), oJF["legalNature"], "-") + '</td>'
                    cHtml += '<td>R$ ' + IIf(oJF:HasProperty("amount"), Transform(oJF["amount"],"@E 999,999,999.99"), "-") + '</td>'
                    cHtml += '<td>' + cLocJ + '</td><td>' + cCont + '</td></tr>'
                Next nI
                cHtml += '</table></div>'
            EndIf
        EndIf

        // Consultas
        If oFacts:HasProperty("inquiryCompanyResponse")
            oInq := oFacts["inquiryCompanyResponse"]
            cHtml += '<div class="section"><div class="section-title">Consultas ao CNPJ</div>'
            If oInq:HasProperty("results") .And. Len(oInq["results"]) > 0
                nMaxInq := Min(Len(oInq["results"]), 8)
                cHtml += '<table style="margin-bottom:16px"><tr><th>Data</th><th>Empresa</th><th>CNPJ</th></tr>'
                For nI := 1 To nMaxInq
                    oIR := oInq["results"][nI]
                    cHtml += '<tr>'
                    cHtml += '<td>' + IIf(oIR:HasProperty("occurrenceDate"), oIR["occurrenceDate"], "-") + '</td>'
                    cHtml += '<td>' + IIf(oIR:HasProperty("companyName"), oIR["companyName"], "-") + '</td>'
                    cHtml += '<td style="font-size:11px;color:var(--muted)">' + IIf(oIR:HasProperty("companyDocumentId"), oIR["companyDocumentId"], "-") + '</td>'
                    cHtml += '</tr>'
                Next nI
                cHtml += '</table>'
            EndIf
            If oInq:HasProperty("quantity") .And. oInq["quantity"]:HasProperty("historical")
                aHist := oInq["quantity"]["historical"]
                nMaxOc := 1
                For nI := 1 To Len(aHist)
                    If aHist[nI]["occurrences"] > nMaxOc
                        nMaxOc := aHist[nI]["occurrences"]
                    EndIf
                Next nI
                cHtml += '<div class="sub-label">Historico mensal de consultas</div>'
                cHtml += '<div class="bar-wrap">'
                For nI := 1 To Len(aHist)
                    oH := aHist[nI]
                    nOc  := oH["occurrences"]
                    nPct := Int((nOc / nMaxOc) * 60)
                    If nPct < 3
                        nPct := 3
                    EndIf
                    cDtH := SubStr(oH["inquiryDate"], 1, 7)
                    cHtml += '<div class="bar-col">'
                    cHtml += '<div class="bv">' + cValToChar(nOc) + '</div>'
                    cHtml += '<div class="bf" style="height:' + cValToChar(nPct) + 'px;opacity:' + IIf(nOc==0,"0.2","0.85") + '"></div>'
                    cHtml += '<div class="bm">' + SubStr(cDtH,6,2) + '/' + SubStr(cDtH,3,2) + '</div>'
                    cHtml += '</div>'
                Next nI
                cHtml += '</div>'
            EndIf
            cHtml += '</div>'
        EndIf
    EndIf

    // ?? OPTIONAL FEATURES ??????????????????????????????????????????
    If oJson:HasProperty("optionalFeatures")
        oOpt := oJson["optionalFeatures"]

        // Participacoes
        If oOpt:HasProperty("companyParticipationsReport") .And. oOpt["companyParticipationsReport"]:HasProperty("participateds")
            aPart2 := oOpt["companyParticipationsReport"]["participateds"]
            If Len(aPart2) > 0
                cHtml += '<div class="section"><div class="section-title">Participacoes em Outras Empresas</div>'
                cHtml += '<table><tr><th>CNPJ</th><th>Empresa</th><th>UF</th><th>Status</th><th>% Capital</th></tr>'
                For nI := 1 To Len(aPart2)
                    oPA := aPart2[nI]
                    cUF := "-"
                    If oPA:HasProperty("address") .And. oPA["address"]:HasProperty("state")
                        cUF := oPA["address"]["state"]
                    EndIf
                    cStP  := IIf(oPA:HasProperty("statusCompany"), oPA["statusCompany"], "-")
                    cBdgP := IIf(Upper(cStP)=="ATIVA", '<span class="badge b-ok">'+cStP+'</span>', '<span class="badge b-danger">'+cStP+'</span>')
                    cPctCap := "-"
                    If oPA:HasProperty("resume") .And. oPA["resume"]:HasProperty("participationPercentageCapitalTotal")
                        cPctCap := cValToChar(oPA["resume"]["participationPercentageCapitalTotal"]) + "%"
                    EndIf
                    cHtml += '<tr>'
                    cHtml += '<td style="font-size:11px;color:var(--muted)">' + IIf(oPA:HasProperty("participatedDocumentId"), oPA["participatedDocumentId"], "-") + '</td>'
                    cHtml += '<td>' + IIf(oPA:HasProperty("participatedName"), oPA["participatedName"], "-") + '</td>'
                    cHtml += '<td>' + cUF + '</td><td>' + cBdgP + '</td><td>' + cPctCap + '</td></tr>'
                Next nI
                cHtml += '</table></div>'
            EndIf
        EndIf

        // Historico pagamento
        If oOpt:HasProperty("advancedCommercialPaymentHistory")
            oPay := oOpt["advancedCommercialPaymentHistory"]
            If oPay:HasProperty("paymentHistory")
                oPH := oPay["paymentHistory"]
                cHtml += '<div class="section"><div class="section-title">Historico de Pagamento Comercial</div>'

                If oPH:HasProperty("titlesQuantity") .And. Len(oPH["titlesQuantity"]) > 0
                    nMax4 := Min(Len(oPH["titlesQuantity"]), 6)
                    cHtml += '<div class="grid4" style="margin-bottom:14px">'
                    For nI := 1 To nMax4
                        oTQ := oPH["titlesQuantity"][nI]
                        If oTQ["name"] == "PONTUAL"
                            cHtml += '<div class="stat-card" style="border:1px solid rgba(54,217,168,0.2)">'
                            cHtml += '<div class="n" style="font-size:20px;color:var(--accent2)">' + oTQ["percentage"] + '</div>'
                        Else
                            cHtml += '<div class="stat-card"><div class="n" style="font-size:20px">' + oTQ["percentage"] + '</div>'
                        EndIf
                        cHtml += '<div class="lb">' + oTQ["name"] + '</div></div>'
                    Next nI
                    cHtml += '</div>'
                EndIf

                If oPH:HasProperty("summary") .And. oPH["summary"]:HasProperty("punctual")
                    oPS := oPH["summary"]
                    oPT := oPS["punctual"]
                    cHtml += '<div class="grid3" style="margin-bottom:12px">'
                    If oPT:HasProperty("totalValueFrom")
                        cHtml += '<div class="kv"><div class="k">Total compras</div><div class="v">R$ ' + Transform(oPT["totalValueFrom"],"@E 999,999,999") + ' a R$ ' + Transform(oPT["totalValueTo"],"@E 999,999,999") + '</div></div>'
                    EndIf
                    If oPT:HasProperty("averageValueRangeFrom")
                        cHtml += '<div class="kv"><div class="k">Media por compra</div><div class="v">R$ ' + Transform(oPT["averageValueRangeFrom"],"@E 999,999,999") + ' a R$ ' + Transform(oPT["averageValueRangeTo"],"@E 999,999,999") + '</div></div>'
                    EndIf
                    If oPT:HasProperty("averagePaymentDelayPeriodRangeFrom")
                        cHtml += '<div class="kv"><div class="k">Atraso medio</div><div class="v">' + cValToChar(oPT["averagePaymentDelayPeriodRangeFrom"]) + ' a ' + cValToChar(oPT["averagePaymentDelayPeriodRangeTo"]) + ' dias</div></div>'
                    EndIf
                    cHtml += '</div>'
                EndIf

                If oPH:HasProperty("monthDetail") .And. oPH["monthDetail"]:HasProperty("months")
                    aMonths := oPH["monthDetail"]["months"]
                    If Len(aMonths) > 0
                        cHtml += '<div class="sub-label">Detalhe por mes</div>'
                        cHtml += '<table><tr><th>Mes</th><th>Pontual</th><th>8-15d</th><th>16-30d</th><th>31-60d</th><th>+60d</th></tr>'
                        For nI := 1 To Len(aMonths)
                            oMon := aMonths[nI]
                            cHtml += '<tr><td>' + oMon["month"] + '</td>'
                            If oMon:HasProperty("periodList") .And. Len(oMon["periodList"]) >= 5
                                For nJ := 1 To 5
                                    oPer := oMon["periodList"][nJ]
                                    cRng  := IIf(oPer:HasProperty("range"), oPer["range"], "-")
                                    cPct2 := IIf(oPer:HasProperty("percentage"), oPer["percentage"], "0%")
                                    If nJ == 1
                                        cHtml += '<td><span class="badge b-ok">' + cRng + '</span></td>'
                                    ElseIf nJ >= 3
                                        cHtml += '<td><span class="badge b-warn">' + cRng + '</span></td>'
                                    Else
                                        cHtml += '<td>' + cRng + '</td>'
                                    EndIf
                                Next nJ
                            EndIf
                            cHtml += '</tr>'
                        Next nI
                        cHtml += '</table>'
                    EndIf
                EndIf
                cHtml += '</div>'
            EndIf
        EndIf
    EndIf

    // ?? RELACIONAMENTO FORNECEDORES ????????????????????????????????
    If oReport:HasProperty("relationshipsSuppliersPeriods")
        oPartRel := oReport["relationshipsSuppliersPeriods"]
        If oPartRel:HasProperty("relationshipsSuppliersPeriodList") .And. Len(oPartRel["relationshipsSuppliersPeriodList"]) > 0
            aRP := oPartRel["relationshipsSuppliersPeriodList"]
            cHtml += '<div class="section"><div class="section-title">Relacionamento com Fornecedores</div>'
            If oPartRel:HasProperty("summary")
                oRS := oPartRel["summary"]
                cHtml += '<div class="grid4" style="margin-bottom:12px">'
                If oRS:HasProperty("sourcesTotal")
                    cHtml += '<div class="stat-card"><div class="n">' + cValToChar(oRS["sourcesTotal"]) + '</div><div class="lb">Total fontes</div></div>'
                EndIf
                If oRS:HasProperty("paymentHistorySources")
                    cHtml += '<div class="stat-card"><div class="n">' + cValToChar(oRS["paymentHistorySources"]) + '</div><div class="lb">Hist. pagamento</div></div>'
                EndIf
                cHtml += '</div>'
            EndIf
            cHtml += '<table><tr><th>Periodo</th><th>Qtd. Fornecedores</th></tr>'
            For nI := 1 To Len(aRP)
                oRPi := aRP[nI]
                cHtml += '<tr><td>' + oRPi["relationshipPeriodDescription"] + '</td>'
                cHtml += '<td>' + cValToChar(oRPi["relationshipSourceQuantity"]) + '</td></tr>'
            Next nI
            cHtml += '</table></div>'
        EndIf
    EndIf

    // ?? EVOLUCAO DE COMPROMISSOS ???????????????????????????????????
    If oReport:HasProperty("evolutionCommitmentsSuppliers")
        oEvolComm := oReport["evolutionCommitmentsSuppliers"]
        If oEvolComm:HasProperty("evolutionCommitmentsSuppliersList") .And. Len(oEvolComm["evolutionCommitmentsSuppliersList"]) > 0
            aECS := oEvolComm["evolutionCommitmentsSuppliersList"]
            nMaxEC := Min(Len(aECS), 12)
            cHtml += '<div class="section"><div class="section-title">Evolucao de Compromissos</div>'
            If oEvolComm:HasProperty("summary") .And. oEvolComm["summary"]:HasProperty("total")
                oESumT := oEvolComm["summary"]["total"]
                If oESumT:HasProperty("upcomingValueFrom")
                    cHtml += '<div class="kv" style="margin-bottom:12px"><div class="k">Vencimentos proximos</div><div class="v">R$ ' + Transform(oESumT["upcomingValueFrom"],"@E 999,999,999") + ' a R$ ' + Transform(oESumT["upcomingValueTo"],"@E 999,999,999") + '</div></div>'
                EndIf
            EndIf
            cHtml += '<table><tr><th>Ano/Mes</th><th>Faixa vencimento</th><th>Total mes</th></tr>'
            For nI := 1 To nMaxEC
                oEC := aECS[nI]
                cHtml += '<tr><td>' + cValToChar(oEC["yearCommitment"]) + "/" + cValToChar(oEC["monthCommitment"]) + '</td>'
                cHtml += '<td>' + IIf(oEC:HasProperty("trackDescriptionToExpire"), oEC["trackDescriptionToExpire"], "-") + '</td>'
                cHtml += '<td>' + IIf(oEC:HasProperty("totalMonthRangeDescription"), oEC["totalMonthRangeDescription"], "-") + '</td></tr>'
            Next nI
            cHtml += '</table></div>'
        EndIf
    EndIf

    // ?? PRINCIPAIS FORNECEDORES ????????????????????????????????????
    If oReport:HasProperty("mainSuppliers")
        oMainSup := oReport["mainSuppliers"]
        If oMainSup:HasProperty("mainSuppliersList") .And. Len(oMainSup["mainSuppliersList"]) > 0
            aMS_L := oMainSup["mainSuppliersList"]
            cHtml += '<div class="section"><div class="section-title">Principais Fornecedores</div><div class="grid2">'
            For nI := 1 To Len(aMS_L)
                oMS := aMS_L[nI]
                cHtml += '<div class="kv">'
                cHtml += '<div class="k">CNPJ ' + IIf(oMS:HasProperty("supplierDocument"), oMS["supplierDocument"], "") + '</div>'
                cHtml += '<div class="v">' + IIf(oMS:HasProperty("supplierName"), oMS["supplierName"], "") + '</div>'
                cHtml += '</div>'
            Next nI
            cHtml += '</div></div>'
        EndIf
    EndIf

    // ?? REFERENCIAS COMERCIAIS ?????????????????????????????????????
    If oReport:HasProperty("businessReferences")
        oBizRef := oReport["businessReferences"]
        If oBizRef:HasProperty("businessReferencesList") .And. Len(oBizRef["businessReferencesList"]) > 0
            aBR_L := oBizRef["businessReferencesList"]
            cHtml += '<div class="section"><div class="section-title">Referencias Comerciais</div>'
            cHtml += '<table><tr><th>Descricao</th><th>Periodo</th><th>Faixa de valor</th></tr>'
            For nI := 1 To Len(aBR_L)
                oBR := aBR_L[nI]
                cHtml += '<tr>'
                cHtml += '<td>' + IIf(oBR:HasProperty("businessDescription"), oBR["businessDescription"], "-") + '</td>'
                cHtml += '<td>' + IIf(oBR:HasProperty("monthPotentialDate"), oBR["monthPotentialDate"], "-") + "/" + IIf(oBR:HasProperty("yearPotentialDate"), cValToChar(oBR["yearPotentialDate"]), "-") + '</td>'
                cHtml += '<td>' + IIf(oBR:HasProperty("potentialValueRangeDescription"), oBR["potentialValueRangeDescription"], "-") + '</td>'
                cHtml += '</tr>'
            Next nI
            cHtml += '</table></div>'
        EndIf
    EndIf

    // ?? RODAPE ?????????????????????????????????????????????????????
    cHtml += '<div class="footer">Relatorio gerado em ' + DToC(Date()) + ' as ' + Time() + ' · Serasa Experian</div>'
    cHtml += '</div></body></html>'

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
        Return "Nenhum dado disponível"
    EndIf
    
    oJson := JsonObject():New()
    
    If oJson:FromJson(cJsonResp) != Nil
        Return "Erro ao processar JSON"
    EndIf
    
    If !oJson:HasProperty("reports") .Or. Len(oJson["reports"]) == 0
        Return "Relatório não encontrado"
    EndIf
    
    oReport := oJson["reports"][1]
    
    cTxt += Replicate("?", nLargura) + CRLF
    cTxt += CentralizaTexto("RELATÓRIO AVANÇADO PME", nLargura) + CRLF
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
            cTxt += "Razão Social.............: " + oIdent["companyName"] + CRLF
        EndIf
        
        If oIdent:HasProperty("companyAlias")
            cTxt += "Nome Fantasia............: " + oIdent["companyAlias"] + CRLF
        EndIf
        
        If oIdent:HasProperty("updateDate")
            cTxt += "Data Atualização.........: " + oIdent["updateDate"] + CRLF
        EndIf
        
        If oIdent:HasProperty("partnership")
            cTxt += "Tipo Societário..........: " + oIdent["partnership"] + CRLF
        EndIf
        
        If oIdent:HasProperty("companyRegisterDate")
            cTxt += "Data Registro............: " + oIdent["companyRegisterDate"] + CRLF
        EndIf
        
        If oIdent:HasProperty("numberEmployees")
            cTxt += "Número Funcionários......: " + cValToChar(oIdent["numberEmployees"]) + CRLF
        EndIf
        
        If oIdent:HasProperty("taxOption")
            cTxt += "Regime Tributário........: " + oIdent["taxOption"] + CRLF
        EndIf
        
        If oIdent:HasProperty("economicActivity")
            cTxt += "Atividade Econômica......: " + oIdent["economicActivity"] + CRLF
        EndIf
        
        If oIdent:HasProperty("nireNumber")
            cTxt += "NIRE.....................: " + oIdent["nireNumber"] + CRLF
        EndIf
        
        cTxt += CRLF
        
        If oIdent:HasProperty("address")
            cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
            cTxt += "? ENDEREÇO" + Space(nLargura-11) + "?" + CRLF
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
        oScore := oReport["score"]
        
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += "?" + CentralizaTexto("SCORE DE CRÉDITO", nLargura-2) + "?" + CRLF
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
            cTxt += "Taxa Inadimplência.......: " + oScore["defaultRate"] + CRLF
        EndIf
        
        If oScore:HasProperty("message")
            cTxt += "Mensagem.................: " + oScore["message"] + CRLF
        EndIf
        
        cTxt += CRLF
    EndIf
    
    If oReport:HasProperty("QSAReport")
        oQSA := oReport["QSAReport"]
        
        cTxt += "?" + Replicate("?", nLargura-2) + "?" + CRLF
        cTxt += "?" + CentralizaTexto("QUADRO SOCIETÁRIO E ADMINISTRATIVO", nLargura-2) + "?" + CRLF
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
                cTxt += "Data Atualização.........: " + oQSA["companyData"]["informationUpdateDate"] + CRLF
            EndIf
            
            If oQSA["companyData"]:HasProperty("countryOrigin")
                cTxt += "País de Origem...........: " + oQSA["companyData"]["countryOrigin"] + CRLF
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
                cTxt += "? SÓCIOS" + Space(nLargura-9) + "?" + CRLF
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
                        cTxt += "  Participação Total.....: " + cValToChar(oQSA["partnerCompleteReport"]["partnersList"][nI]["capitalTotalValue"]) + "%" + CRLF
                    EndIf
                    
                    If oQSA["partnerCompleteReport"]["partnersList"][nI]:HasProperty("capitalVoterValue")
                        cTxt += "  Participação Votante...: " + cValToChar(oQSA["partnerCompleteReport"]["partnersList"][nI]["capitalVoterValue"]) + "%" + CRLF
                    EndIf
                    
                    If oQSA["partnerCompleteReport"]["partnersList"][nI]:HasProperty("restrictionSign")
                        If oQSA["partnerCompleteReport"]["partnersList"][nI]["restrictionSign"]
                            cTxt += "  Restriçãoo..............: SIM" + CRLF
                        Else
                            cTxt += "  Restriçãoo..............: NÃO" + CRLF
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
                            cTxt += "  Restrição..............: SIM" + CRLF
                        Else
                            cTxt += "  Restrição..............: NÃO" + CRLF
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
                    cTxt += "Primeira Ocorrência......: " + oFacts["judgementFilings"]["summary"]["firstOccurrence"] + CRLF
                    cTxt += "Última Ocorrência........: " + oFacts["judgementFilings"]["summary"]["lastOccurrence"] + CRLF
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
                            cTxt += "  Contestado.............: NÃO" + CRLF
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
    cTxt += CentralizaTexto("Relatório gerado em: " + DToC(Date()) + "  s " + Time(), nLargura) + CRLF
    cTxt += Replicate("?", nLargura) + CRLF
    
    FreeObj(oJson)

Return cTxt

Method showTxtMod2(cJsonResp) Class DevSerasa

    local cTxt   := ""
    local oJson := nil 
    Local nI := 0
    Local nX

    If Empty(cJsonResp)
        Return "Nenhum dado disponível"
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
    cTxt+=oScore["message"] + CRLF//"Probabilidade de  Inadimplência: {defaultRate}"
    oScores :=oReports["scores"]
    cTxt+="Limite de Crédito: "+ cValToChar(oScores["scoreResponse"][1]["score"]) + CRLF //{scores > scoreResponse > score} scoreModel: HLC1"
    oQSAReport := oReports["QSAReport"]
    cTxt+="Valor de Capital:"+cValToChar(oQSAReport["companyData"]["socialCapitalValue"]) + CRLF // {socialCapitalValue}"
    cTxt+="Alteração Contratual:"+oQSAReport["companyData"]["informationUpdateDate"] + CRLF//{data de alteração}
    //oOptionalFeatures := oReports["optionalFeatures"]["scores"]["scoreResponse"]
    cTxt+="Histórico de pagamento:" + CRLF//+ cValToChar(oOptionalFeatures["score"])// {scoreResponse > score} scoreModel: HIP2	"

    cTxt+="==============================================================="+ CRLF
    cTxt+="Sócios:"+ CRLF
   
    For nI := 1 To Len(oQSAReport["partnerCompleteReport"]["partnersList"])
        oPartner := oQSAReport["partnerCompleteReport"]["partnersList"][nI]
       cTxt+="Nome: "+oPartner["name"]+" | CPF: "+oPartner["documentId"]+" | Data de Entrada: "+ iif(oPartner:HasProperty("sinceDate") ,oPartner["sinceDate"],"")+" "+CRLF
    next nI
    
    oNegativeData := oReports["negativeData"] 

    cTxt+="Refin: "+cValToChar(oNegativeData["refin"]["summary"]["count"])+" | Pefin: "+cValToChar(oNegativeData["pefin"]["summary"]["count"])+ "| Div. Vencidas: "+cValToChar(oNegativeData["collectionRecords"]["summary"]["count"])+" | Fal ncia: 0 "+ CRLF
    cTxt+="A  es Judiciais:  | Protestos: "+cValToChar(oNegativeData["notary"]["summary"]["count"])+" | Cheques: "+cValToChar(oNegativeData["check"]["summary"]["count"])+" | Recheque: 0"+ CRLF

    cTxt+=" Consultas  Ultimos 12 meses:"
    oFacts := oReports["facts"]
    For nx := 1 To Len(oFacts["inquiryCompanyResponse"]["quantity"]["historical"])
        cTxt+= cValToChar(oFacts["inquiryCompanyResponse"]["quantity"]["historical"][nx]["occurrences"]) +" - "+ oFacts["inquiryCompanyResponse"]["quantity"]["historical"][nx]["inquiryDate"]+ CRLF
    next nx

    cTxt+="==============================================================="+ CRLF
    cTxt+="Resumo: (O que tiver dívidas aparece abaixo)"+ CRLF

    cTxt+="Refin: "+cValToChar(oNegativeData["refin"]["summary"]["balance"]) + CRLF
    cTxt+="Pefin:"  +cValToChar(oNegativeData["pefin"]["summary"]["balance"])+ CRLF
    cTxt+="Dívidas vencidas:"+cValToChar(oNegativeData["collectionRecords"]["summary"]["balance"])+ CRLF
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
    cRelatorio += "RELATÓRIO AVANÇADO PME SERASA EXPERIAN" + CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += "= DADOS DA EMPRESA =" + CRLF
    cRelatorio += Replicate("=", 80) + CRLF

    If ValType(oIdent) == "J"
        cRelatorio += "CNPJ.....................: " + oIdent:GetJsonText("documentNumber") + CRLF
        cRelatorio += "Razãoo Social............: " + oIdent:GetJsonText("companyName") + CRLF
        cRelatorio += "Nome Fantasia............: " + oIdent:GetJsonText("companyAlias") + CRLF
        cRelatorio += "Data Atualização.........: " + oIdent:GetJsonText("updateDate") + CRLF
        cRelatorio += "Tipo Societário..........: " + oIdent:GetJsonText("partnership") + CRLF
        cRelatorio += "Regime Tributário........: " + AllTrim(oIdent:GetJsonText("taxOption")) + CRLF
        cRelatorio += "Atividade Econômica......: " + oIdent:GetJsonText("economicActivity") + CRLF
        cRelatorio += "NIRE.....................: " + oIdent:GetJsonText("nireNumber") + CRLF
    EndIf

    cRelatorio += CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += "= SCORE E LIMITE DE CRÉDITO =" + CRLF
    cRelatorio += Replicate("=", 80) + CRLF

    If oReport:HasProperty("score")
        oScoreObj := oReport:GetJsonObject("score")
        nScore := 0

        If ValType(oScoreObj) == "J"
            nScore := Val(oScoreObj:GetJsonText("score"))
        EndIf

        cRelatorio += "Score......................: " + StrZero(nScore, 3) + CRLF
    Else
        cRelatorio += "Score......................: 000" + CRLF
    Endif

    If oReport:HasProperty("scores")
        oScores := oReport:GetJsonObject("scores")
        oScoreResp := Nil
        nLimite := 0

        If ValType(oScores) == "J" .And. oScores:HasProperty("scoreResponse")
             aScoreResp := oScores:GetJsonObject("scoreResponse")
            If ValType(aScoreResp) == "A" .And. Len(aScoreResp) > 0
                oScoreResp := aScoreResp[1]
                If oScoreResp:GetJsonText("scoreModel") == "HLC1"
                    nLimite := Val(oScoreResp:GetJsonText("score"))
                EndIf
            EndIf
        EndIf

        
        cRelatorio += "Limite Sugerido.: R$" + Transform(nLimite, "@E 999,999,999.99") + CRLF
    Else
        
        cRelatorio += "Limite Sugerido.: R$ 00000,00" + CRLF
    EndIf

    If ValType(oQSA) == "J" .And. oQSA:HasProperty("companyData")
         oCompData := oQSA:GetJsonObject("companyData")
        cRelatorio += "Capital Social......: R$ " + Transform(val(oCompData:GetJsonText("socialCapitalValue")), "@E 999,999,999.99") + CRLF
    Else
        cRelatorio += "Capital Social......: nda" + CRLF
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
    cRelatorio += "= QUADRO SOCIETÁRIO E ADMINISTRATIVO =" + CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += "= SÓCIOS =" + CRLF
    cRelatorio += Replicate("=", 80) + CRLF

    If ValType(oQSA) == "J" .And. oQSA:HasProperty("partnerCompleteReport")
         oPartner := oQSA:GetJsonObject("partnerCompleteReport")
        If ValType(oPartner) == "J" .And. oPartner:HasProperty("partnersList")
             aPartners := oPartner:GetJsonObject("partnersList")
            If ValType(aPartners) == "A"
                For nX := 1 To Len(aPartners)
                     oSocio := aPartners[nX]
                    cRelatorio += CRLF
                    cRelatorio += "Sócio #" + AllTrim(Str(nX)) + CRLF
                    cRelatorio += Replicate("=", 80) + CRLF
                    cRelatorio += "Nome...................: " + oSocio:GetJsonText("name") + CRLF
                    cRelatorio += "CPF....................: " + oSocio:GetJsonText("documentId") + CRLF
                    cRelatorio += "Desde..................: " + oSocio:GetJsonText("sinceDate") + CRLF
                    cRelatorio += "Participação Total.....: " + AllTrim(Transform(oSocio:GetJsonText("capitalTotalValue"), "@E 999.99")) + "%" + CRLF
                    cRelatorio += "Participação Votante...: " + AllTrim(Transform(oSocio:GetJsonText("capitalVoterValue"), "@E 999.99")) + "%" + CRLF
                    cRelatorio += "Restrição..............: " + IIf(oSocio:GetJsonText("restrictionSign") == "true", "SIM", "NÃO") + CRLF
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
                    cRelatorio += "Restrição..............: " + IIf(oDir:GetJsonText("restrictionSign") == "true", "SIM", "NÃO") + CRLF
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
                    cRelatorio += "MODALIDADE: " + oOcc:GetJsonText("modality")
                    cRelatorio += "VALOR: " + Transform(Val(oOcc:GetJsonText("value")), "@E 999,999.99")
                    cRelatorio += "ORIGEM: " + oOcc:GetJsonText("source") + CRLF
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
                    cRelatorio += "MODALIDADE: " + oOcc:GetJsonText("modality")
                    cRelatorio += "VALOR: " + Transform(Val(oOcc:GetJsonText("value")), "@E 999,999.99")
                    cRelatorio += "ORIGEM: " + oOcc:GetJsonText("source") + CRLF
                Next nX
            EndIf
        EndIf
        
        cRelatorio += CRLF
        cRelatorio += "Registros de Cobrança:" + CRLF
        
         oCollect := oNegative:GetJsonObject("collectionRecords")
        If ValType(oCollect) == "J" .And. oCollect:HasProperty("occurrences")
             aOccurr := oCollect:GetJsonObject("occurrences")
            If ValType(aOccurr) == "A"
                 nMax := Min(Len(aOccurr), 2)
                For nX := 1 To nMax
                     oOcc := aOccurr[nX]
                    cRelatorio += "DATA: " + oOcc:GetJsonText("date")
                    cRelatorio += "MODALIDADE: " + oOcc:GetJsonText("modality")
                    cRelatorio += "VALOR: " + Transform(Val(oOcc:GetJsonText("value")), "@E 999,999.99")
                    cRelatorio += "ORIGEM: " + oOcc:GetJsonText("source") + CRLF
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
                    cRelatorio += "MODALIDADE: " + oOcc:GetJsonText("modality")
                    cRelatorio += "VALOR: " + Transform(Val(oOcc:GetJsonText("value")), "@E 999,999.99")
                    cRelatorio += "ORIGEM: " + oOcc:GetJsonText("source") + CRLF
                Next nX
            EndIf
        EndIf
        
        cRelatorio += CRLF
        cRelatorio += "Protestos:" + CRLF
        cRelatorio += "Falência:" + CRLF
    EndIf

    cRelatorio += CRLF
    cRelatorio += Replicate("=", 80) + CRLF
    cRelatorio += "Relatório gerado em: " + DtoC(Date()) + "  s " + Time() + CRLF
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
