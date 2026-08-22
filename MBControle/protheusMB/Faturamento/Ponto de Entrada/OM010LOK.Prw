#Include "Protheus.ch"

User Function OM010TOK()

Local lRet := .t.
Local oModel := PARAMIXB[1]
Local oGridTab := oModel:GetModel("DA1DETAIL")

If ! RetCodUsr() $ GetNewPar("MB_USRTABP",'')
    //MsgAlert(RetCodUsr(),'Você não possui acesso para alteração de tabela de preços.')
    lRet := .f.
    Help('',1,"Controle de acesso MB",,"Perfil sem acesso a alteração/inclusão/exclusão em tabelas de preço ("+RetCodUsr()+")", 3, 0)   
EndIf


Return(lRet)
