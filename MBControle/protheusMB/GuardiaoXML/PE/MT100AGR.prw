#Include 'Protheus.ch'

User Function MT100AGR()

    if (FunName() == 'FXREPDFE' .or. FunName() == 'MATA103') .and. upper(alltrim(cEspecie)) == 'SPED' .and. (INCLUI .or. ALTERA) .and. CFORMUL == 'N'
        cCGCEmit := FBUSCACPO("SA2", 1 , xfilial("SA2") + SF1->F1_FORNECE + SF1->F1_LOJA, "A2_CGC")
		cIEEmit := FBUSCACPO("SA2", 1 , xfilial("SA2") + SF1->F1_FORNECE + SF1->F1_LOJA, "A2_INSCR")
		cNomeEmit := FBUSCACPO("SA2", 1 , xfilial("SA2") + SF1->F1_FORNECE + SF1->F1_LOJA, "A2_NOME")
        U_FXMANIFE(1,F1_CHVNFE,cSerie,cNFiscal,dDEmissao,dDEmissao, SF1->F1_VALBRUT, cNomeEmit,cCGCEmit,cIEEmit, .F.,"210200","")
    endif

Return
