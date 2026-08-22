#INCLUDE "TOTVS.CH"
#INCLUDE "RWMAKE.CH"
#INCLUDE "TBICONN.CH"
/*=======================================================================================\
| Programa:     | fSendMail                                         | Data: 01/10/2020   |
|========================================================================================|
| Cliente:      | Ellas                                                                  |
|========================================================================================|
| Resp.Cliente: |                                                                        |
|========================================================================================|
| Uso:          | Funcao generica para envio de email                                    |
|               |                                                                        |
|========================================================================================|
| Autor:        | Rodrigo Mello [rodrigo@flek.solutions]                                 |
|========================================================================================|
| Retorno:      |                                                                        |
|========================================================================================|
| Alteracoes:   |                                                                        |
|               |                                                                        |
\=======================================================================================*/

/*
MV_RELSERV   Nome do servidor de envio de e-mail (SMTP) utilizado no envio
MV_RELACNT	 Conta a ser utilizada no envio
MV_RELPSW	 Senha da conta de e-mail utilizada no envio
MV_RELAUTH	 Servidor de e-mail necessita de autenticação
MV_RELTLS	 Utilizar ou não conexão segura TLS
MV_RELSSL	 Utilizar ou não conexão segura SSl
MV_RELAUSR	 Conta a ser utilizada para autenticação SMTP
MV_RELAPSW	 Senha da conta de e-mail para autenticação SMTP
*/
//-----------------------------------------------------------------------------
User Function fSendMail(cFrom,cTo,cCc,cBcc,cSubject,cBody,aAttach,aAccount,aSmtp)
//-----------------------------------------------------------------------------
  Local oMail, oMessage
  Local nErro          
  Local i
  Local cFileAtt
  DEFAULT cFrom    := GetMV('MV_RELFROM')
  DEFAULT cTo      := ''
  DEFAULT cCc      := ''
  DEFAULT cBcc     := '' 
  DEFAULT cSubject := ''
  DEFAULT cBody    := ''
  DEFAULT aAttach  := {}    
  DEFAULT aAccount := { GetMV('MV_RELACNT') , GetMV('MV_RELPSW') }
  DEFAULT aSmtp    := StrTokArr (AllTrim(GetMV('MV_RELSERV')) , ":" )
              
  oMail := tMailManager():New()
  oMail:SetUseSSL( GetMV('MV_RELSSL') )
  oMail:SetUseTLS( GetMV('MV_RELTLS') )
   
  oMail:Init( '', aSmtp[1], aAccount[1], aAccount[2],0,Val(aSmtp[2]))   
  conout( 'Conectando do SMTP' )
  nErro := oMail:SmtpConnect()   
  
  If nErro <> 0
    conout( "ERROR:" + oMail:GetErrorString( nErro ) )
    oMail:SMTPDisconnect()
    return .F.
  Endif

  nErro := oMail:SetSMTPTimeout( 120 )
  If nErro <> 0
    conout( "ERROR:" + oMail:GetErrorString( nErro ) )
    oMail:SMTPDisconnect()
    return .F.
  Endif

  If GetMV('MV_RELAUTH')
	  nErro := oMail:SmtpAuth( aAccount[1] , aAccount[2] )
  EndIf                                                          
  
  If nErro <> 0
    conout( "ERROR:" + oMail:GetErrorString( nErro ) )
    oMail:SMTPDisconnect()
    return .F.
  Endif
  oMessage := tMailMessage():New()
  oMessage:Clear()     
  oMessage:cFrom                  := cFrom
  oMessage:cTo                    := cTo
  oMessage:cCc                    := cCc
  oMessage:cBcc                   := cBcc
  oMessage:cSubject               := cSubject
  oMessage:cBody                  := cBody

  If ValType(aAttach) <> "A"
    cFileAtt := cValToChar(aAttach)
    aAttach := {}
    AAdd(aAttach , cFileAtt)
  EndIf

  for i:=1 to Len(aAttach)
    If !Empty(aAttach[i])
      If oMessage:AttachFile( aAttach[i] ) < 0
          ConOut("Erro ao atachar o arquivo - " + aAttach[i])
          Return .F.
      Else
        _cNome   := ''
        _cExtArq := ''
    
        SplitPath(aAttach[i],,,@_cNome,@_cExtArq )
    
        oMessage:AddAtthTag('Content-Disposition: attachment; filename='+_cNome+_cExtArq)
        ConOut("Attach successful")
      EndIf
    EndIf
  next i
  
  nErro := oMessage:Send( oMail )
  
  If nErro <> 0
    conout( "ERROR:" + oMail:GetErrorString( nErro ) )
    oMail:SMTPDisconnect()
    Return .F.
  Endif
  conout( 'Desconectando do SMTP' )
  oMail:SMTPDisconnect()
  
Return .T.
