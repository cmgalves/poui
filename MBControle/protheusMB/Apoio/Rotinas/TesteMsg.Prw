#Include "Protheus.ch"

User Function TstXMsg()
    
    AutoGrLog("Houve uma falha - ID #01!")
    AutoGrLog("As tabelas não estavam posicionadas no momento do processamento da rotina.")
    AutoGrLog("Contate o administrador")
    aInfo := GETAUTOGRLOG()
    MostraErro()

Return()
