#Include "Protheus.ch"

User Function MbLogEntr()

Local lRet := .T.
Private cLogEnt := ""
Private cCampo := ReadVar()
Private lDtEnt := .F.
Private lDtFat := .F.
Private cMsg := ""

If cCampo == "M->C5_ZZDTENT"
    lDtEnt := .T.
    cMsg := 'Entrega'
ElseIf cCampo == "M->C5_XDTFATU"
    cMsg := 'Faturamento'
    lDtFat := .T.
EndIf

If !Altera
    Return(.T.)
EndIf

If lDtent
    If SC5->C5_ZZDTENT != M->C5_ZZDTENT
        If MsgYesNo('Confirma Alterar data de '+cMsg+' do pedido '+SC5->C5_NUM+ "?")
            cLogEnt := FWInputBox("Alteração de Data de "+cMsg, cLogEnt)
            If Empty(cLogEnt)
                MsgInfo('Necessário informar motivo de mudança da previsão de '+cMsg)
                Return(.f.)
            EndIf
            RecLock('ZB8',.T.)
            Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
            Replace ZB8->ZB8_NUM With SC5->C5_NUM
            Replace ZB8->ZB8_DATA With Date()
            Replace ZB8->ZB8_RESPON With Trim(UsrFullName())
            Replace ZB8->ZB8_HORA With Time()
            If lDtEnt 
                Replace ZB8->ZB8_DEST With 'DE'
            ElseIf lDtFat
                Replace ZB8->ZB8_DEST With 'DF'
            EndIf
            Replace ZB8->ZB8_ORIGEM With SC5->C5_ZSTATUS
            Replace ZB8->ZB8_MSG With "Entrega [De "+Dtoc(SC5->C5_ZZDTENT)+' Para '+Dtoc(M->C5_ZZDTENT)+'] '+cLogEnt
            MsUnlock('ZB8')
            lRet := .t.
        Else
            Return(.f.)
        EndIf
    EndIf
EndIf

If lDtFat
    If SC5->C5_XDTFATU != M->C5_XDTFATU
        If MsgYesNo('Confirma Alterar data de '+cMsg+' do pedido '+SC5->C5_NUM+ "?")
            cLogEnt := FWInputBox("Alteração de Data de "+cMsg, cLogEnt)
            If Empty(cLogEnt)
                MsgInfo('Necessário informar motivo de mudança da previsão de '+cMsg)
                Return(.f.)
            EndIf
            RecLock('ZB8',.T.)
            Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
            Replace ZB8->ZB8_NUM With SC5->C5_NUM
            Replace ZB8->ZB8_DATA With Date()
            Replace ZB8->ZB8_RESPON With Trim(UsrFullName())
            Replace ZB8->ZB8_HORA With Time()
            If lDtEnt 
                Replace ZB8->ZB8_DEST With 'DE'
            ElseIf lDtFat
                Replace ZB8->ZB8_DEST With 'DF'
            EndIf
            Replace ZB8->ZB8_ORIGEM With SC5->C5_ZSTATUS
            Replace ZB8->ZB8_MSG With "Faturamento [De "+Dtoc(SC5->C5_XDTFATU)+' Para '+Dtoc(M->C5_XDTFATU)+'] '+cLogEnt
            MsUnlock('ZB8')
            lRet := .t.
        Else
            Return(.f.)
        EndIf
    EndIf
EndIf

Return(lRet)
