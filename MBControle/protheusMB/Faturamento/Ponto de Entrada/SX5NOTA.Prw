#Include "Protheus.ch"

User Function SX5Nota()

Local lRet := .T.

If cEmpAnt =="01"
    
    If ! ( AllTrim(SX5->X5_CHAVE) $ AllTrim(GetNewPar('MB_SERIENF')) )
        lRet := .F.
    EndIf
    
    /*If cFilAnt == "02" .and. AllTrim(SX5->X5_CHAVE) !='001'
        lRet := .F.
    EndIf
    If cFilAnt == "01" .and. AllTrim(SX5->X5_CHAVE ) =='001'
        lRet := .F.
    EndIf*/
EndIf

Return(lRet)
