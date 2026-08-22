#Include 'Protheus.ch'

User Function MT116TOK()

    Local aArea := GetArea()
    Local lRet := .T.

    if FunName() == 'FXREPDFE' .or. FunName() == 'MATA116'
        lRet := U_FXAUDITCTE()
    endif

    RestArea(aArea)

Return lRet
