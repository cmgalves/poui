#Include 'Protheus.ch'

User function A103CLAS()   

Local cAliasSD1 := PARAMIXB[1]

    //Guardiao XML - Seta TES nota de retorno
    if ISINCALLSTACK("U_FXREPDFE")
        U_FXSETTES()
    endif

Return 
