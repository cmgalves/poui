#include "totvs.ch"

// Criado por Delatorre em 23/03/2022

User Function A010TOK()
Local lExecuta := .T.// Validações do usuário para inclusão ou alteração do produto

// Valida se PA tem unidade de medida DIPI e fator de conversão DIPI

If M->B1_TIPO = 'PA'

    If Empty( M->B5_UMDIPI) .or. M->B5_CONVDIP = 0
        Alert("PA sem unidade de medida DIPI e/ou sem fator de conversão DIPI no complemento do Produto")
        lExecuta    := .f.
    EndIf

EndIf

Return (lExecuta)
