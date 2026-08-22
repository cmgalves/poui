#Include "totvs.ch"

User Function Mt120GRV()

aParam := ParamIxb
cMensagem := Space(200)
aInfo := GetUserInfoArray()

If aParam[2] //Inclusão
    cMsg := "Pedido incluído em "+dToc(Date())+ ' '+time()+' por '+fwGetUserName(RetcodUsr())+' no computador '+aInfo[2][2] 
ElseIf aParam[3]//Alteracao
    cMensagem := FWInputBox("Motivo de alteração no pedido de venda ", cMensagem)
    cMsg := "Pedido alterado em "+dToc(Date())+ ' '+time()+' por '+fwGetUserName(RetcodUsr())+' no computador '+aInfo[2][2] + ' Motivo: '+cMensagem
Else
    cMensagem := FWInputBox("Motivo de exclusão do pedido de venda ", cMensagem)
    cMsg := "Pedido excluído em "+dToc(Date())+ ' '+time()+' por '+fwGetUserName(RetcodUsr())+' no computador '+aInfo[2][2] + ' Motivo: '+cMensagem
EndIf

Reclock('ZZJ',.T.)

Replace ZZJ->ZZJ_FILIAL With xFilial('SC7')
Replace ZZJ->ZZJ_PEDIDO With aParam[1]
Replace ZZJ->ZZJ_STATOR With SC7->C7_ZSTATUS
Replace ZZJ->ZZJ_STATDE With SC7->C7_ZSTATUS
Replace ZZJ->ZZJ_USER With RetCodUsr()
Replace ZZJ->ZZJ_DTREG With Date()
Replace ZZJ->ZZJ_HRREG With Time()
Replace ZZJ->ZZJ_OBS With cMsg
Replace ZZJ->ZZJ_ROTINA With FunName()

Msunlock('ZZJ')

Return(.T.)
