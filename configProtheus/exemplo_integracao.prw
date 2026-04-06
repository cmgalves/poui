#include "protheus.ch"
#include "restful.ch"

/*
Exemplo de integração da aplicação Angular com Protheus
Autor: Sistema Config Protheus
Data: 2024
*/

/*
Função para abrir a aplicação de configuração de tabelas
Pode ser chamada como um item de menu ou função customizada
*/
User Function ABRIRCONFIG()
	Local cUrl := "http://localhost:4200"
	Local cToken := ""
	Local aHeader := {}

	// Obter o token da sessão atual
	cToken := GetFWToken()

	// Opção 1: Passar token via URL (mais simples)
	If !Empty(cToken)
		cUrl += "/dashboard?token=" + EncodeBase64(cToken)
	Else
		// Se não tiver token, ir para login
		cUrl += "/login"
	EndIf

	// Log para debug
	ConOut("Abrindo Config Protheus: " + cUrl)

	// Abrir no navegador padrão
	ShellExecute(cUrl, , , 1)

Return Nil

/*
Função auxiliar para obter o token do Protheus
Adapt conforme sua implementação
*/
Static Function GetFWToken()
	Local cToken := ""

	// Método 1: Se usar TOTVS.Framework
	Try
		cToken := FWGetToken()
	Catch oError
		ConOut("Erro ao obter FWGetToken: " + oError:Description)
	EndTry

	// Método 2: Se usar SessionId
	If Empty(cToken)
		cToken := GetSessionId()
	EndIf

	// Método 3: Gerar um token customizado
	If Empty(cToken)
		cToken := GenerateCustomToken()
	EndIf

Return cToken

/*
Gera um token customizado baseado na sessão atual do usuário
*/
Static Function GenerateCustomToken()
	Local cToken := ""
	Local cUser := GetUser()
	Local cDate := DToC(Date())
	Local cTime := Time()
	Local cPayload := ""

	// Montar payload (simplificado)
	cPayload := cUser + "|" + cDate + "|" + cTime

	// Codificar em Base64
	cToken := EncodeBase64(cPayload)

Return cToken

/*
Função para logout/fechar a aplicação
*/
User Function FECHARCONFIG()
	// Limpar sessão ou token se necessário
	ConOut("Config Protheus fechado")
Return Nil

/*
Função REST que pode ser chamada pelo frontend para validar token
Exemplo: POST /api/validateToken
*/
User Function ValidateToken()
	Local cToken := GetHeader("Authorization")
	Local lValid := .F.

	If !Empty(cToken)
		// Remove "Bearer " do começo
		cToken := SubStr(cToken, 8)

		// Validar o token
		lValid := IsValidToken(cToken)
	EndIf

	// Retornar resposta
	SetRestResponse("200")
	SetRestResponse(cValToJson({"valid" => lValid}))

Return Nil

/*
Função para validar o token
*/
Static Function IsValidToken(cToken As Character) As Logical
	Local lValid := .F.

	Try
		// Decodificar e validar o token
		Local cPayload := DecodeBase64(cToken)

		// Se conseguiu decodificar, é válido
		lValid := !Empty(cPayload)

	Catch oError
		ConOut("Erro ao validar token: " + oError:Description)
		lValid := .F.
	EndTry

Return lValid

/*
EXEMPLO DE USO NO MENU DO PROTHEUS:

User Function MENUCONFIG()
    Local oDlg
    Local oMenu
    
    DEFINE MSDIALOG oDlg TITLE "Menu de Configuração"
        // Seu código de menu aqui
        // Ao clicar em um item:
        ABRIRCONFIG()
    ACTIVATE MSDIALOG oDlg CENTERED
    
Return Nil
*/
