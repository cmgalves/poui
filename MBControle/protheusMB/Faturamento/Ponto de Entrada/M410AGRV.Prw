#Include "Protheus.ch"

User Function M410AGRV()

Public lAltPrz := .F.
Public nPrzOrig := 0
Public nPrzNovo := 0

If M->C5_TIPO == "N"
       Processa( {|| U_xCalcLbMc(.T.) }, "Aguarde...", "Analisando Itens do Pedido",.F.)
       lAltPrz := M->C5_CONDPAG != SC5->C5_CONDPAG
       FWMsgRun(, {|| AvlPrazo() }, "Validando Pedido "+SC5->C5_NUM, "Validando Prazo Médio..")
EndIf

Return()


Static Function AvlPrazo()

Local lRet := .T.
Local lPrzCli := 0
cLog := Space(200)

If lAltPrz//M->C5_CONDPAG != SC5->C5_CONDPAG
	
    nPrzOrig := RetField('SE4',1,xFilial('SE4')+SC5->C5_CONDPAG,'E4_XPRZMED')
	nPrzNovo := RetField('SE4',1,xFilial('SE4')+M->C5_CONDPAG,'E4_XPRZMED')
    nPrzCli  := 0

    dbSelectArea("SA1")
    dbSetOrder(1)
    dbSeek(xFilial('SA1')+M->C5_CLIENT+M->C5_LOJACLI)
    cCondCli := SA1->A1_COND
    If !Empty(cCondCli)
        dbSelectArea('SE4')
        dbSetOrder(1)
        If dbSeek(xFilial('SE4')+cCondCli)
            nPrzCli := E4_XPRZMED
        EndIf
        SE4->(dbSeek(xFilial('SE4')+M->C5_CONDPAG))
        If nPrzOrig<nPrzCli
            nPrzOrig := nPrzCli
        EndIf
    EndIf

    lAltPrz := nPrzNovo > nPrzOrig
    
    If nPrzNovo > nPrzOrig
        MsgInfo('Pedido com prazo médio superior ao original. O Pedido será enviado para o Status de liberação Diretoria')

        dbSelectArea('SE4')
        dbSetOrder(1)
        dbSeek(xFilial('SE4')+SC5->C5_CONDPAG)

        _cMsg := "Pedido: "+SC5->C5_NUM+'<br>'
        _cMsg += "Operador: "+FwGetUserName(RetCodUsr())+'<br>'
        _cMsg += "Prazo Original: "+SC5->C5_CONDPAG+' '+AllTrim(SE4->E4_DESCRI)+' Prazo Médio: '+Transform(SE4->E4_XPRZMED,'@E 999')+'<br>'

        dbSelectArea('SE4')
        dbSetOrder(1)
        dbSeek(xFilial('SE4')+M->C5_CONDPAG)
        _cMsg += "Prazo Alterado: "+M->C5_CONDPAG+' '+AllTrim(SE4->E4_DESCRI)+' Prazo Médio: '+Transform(SE4->E4_XPRZMED,'@E 999')+'<br>'
        _cMsg += "Alteração efetuada em "+Dtoc(date())+" às "+Time()+" no computador: "+GetComputerName() 
				
        dbSelectArea('ZB8')
	    RecLock('ZB8',.T.)
	    Replace ZB8->ZB8_FILIAL With xFilial('ZB8')
	    Replace ZB8->ZB8_NUM With SC5->C5_NUM
	    Replace ZB8->ZB8_DATA With Date()
	    Replace ZB8->ZB8_HORA With Time()
	    Replace ZB8->ZB8_RESPONS With FwGetUserName(RetCodUsr())
	    Replace ZB8->ZB8_MSG With Replace(_cMsg,'<br>',' ')
	    Replace ZB8->ZB8_DEST With '90'
	    MsUnlock('ZB8')
        _cMsg +='<br>Motivo: ' +AllTrim( FWInputBox('Motivo de Alteração de Prazo '+SC5->C5_NUM, cLog))

    	U_MBEnvMail("Bloqueio de Pedido: Alteração de Prazo Médio ["+SC5->C5_NUM+"]",'dir02@plasticosmb.com.br','',_cMsg)
    	MsgInfo('<b>Pedido Enviado ao Status 90','Bloqueio de Pedidos MB')
    EndIf
    
EndIf

Return()
