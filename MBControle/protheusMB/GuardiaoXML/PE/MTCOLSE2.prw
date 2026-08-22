#Include 'Protheus.ch'

User Function MTCOLSE2()

    Local aColsE2 := PARAMIXB[1] //aCols de duplicatas
    Local nOpc    := PARAMIXB[2] //0-Tela de visualização / 1-Inclusão ou Classificação

    if (funname() == 'FXREPDFE' .or. funname() == 'MATA103') .and. ALLTRIM(CESPECIE)='SPED' .and. (inclui .or. altera) .and. nOpc == 1 .and. cTipo != "D" .and. ZX1->ZX1_PAGATU != "S"
        aColsE2 := U_FXPARSE2(aColsE2)    
    endif

    if IsInCallStack("ProcCTeLT") .AND. Type("_dCteDtLt") == "D" .AND. len(aColsE2) == 1 .and. !Empty(_dCteDtLt)
        aColsE2[1,2] := _dCteDtLt
    endif
    
Return aColsE2
