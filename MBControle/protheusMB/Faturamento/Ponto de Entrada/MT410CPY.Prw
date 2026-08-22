#include "Protheus.ch"

User Function MT410CPY()
    
cMsg := "Copia do pedido "+SC5->C5_NUM+' feita em '+dtoc(date())+ ' as '+Time()+' pelo operador '+Trim(UsrFullName())+" no computador "+GetComputerName()

RecLock('ZB8',.T.)
Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
Replace ZB8->ZB8_NUM With M->C5_NUM
Replace ZB8->ZB8_DATA With Date()
Replace ZB8->ZB8_RESPON With Trim(UsrFullName())
Replace ZB8->ZB8_HORA With Time()
Replace ZB8->ZB8_MSG With cMsg
Replace ZB8->ZB8_DEST With '20'
MsUnlock('ZB8')

M->C5_ZSTATUS := "20"
	
Return()
