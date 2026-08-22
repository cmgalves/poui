
User function MBPV002(LINTER)

local OFILNUM
local CFILNUM := SC5->C5_NUM
local OGETCLI
local CGETCLI := SC5->C5_CLIENTE+"/"+SC5->C5_LOJACLI+" - "+SC5->C5_ZZNOMFC
local OGETFLAG
local CGETFLAG := SC5->C5_ZSTATUS
local OGETVEND
local CGETVEND :=  rtrim(SC5->C5_VEND1)+"-"+ rtrim(RETFIELD("SA3",1,XFILIAL("SA3")+SC5->C5_VEND1,"A3_NOME"))
local OGETVLR
local CGETVLR :=  alltrim(TRANSFORM(SC5->C5_ZTOTPED,"@E 9,999,999.99"))
local OGROUP1
local OGROUP2
local OMOTIVO
local CMOTIVO := ""
local OSAY1
local OSAY2
local OSAY3
local OSAY4
local OSAY5
local OSAY6
local OVALOR

static ODLG

private OSBUTTON1
private CSEEKPED := SC5->C5_FILIAL+SC5->C5_NUM
private CFLAGX := SC5->C5_ZSTATUS
private _AMOTIVO := {}
private CMAIL := "pedidosmb@pedidos.com.br"
private CMAILREP :=  alltrim(RETFIELD("SA3",1,XFILIAL("SA3")+SC5->C5_VEND1,"A3_EMAIL"))
private OCMBCLASS
private NCMBCLASS := ""
LINTER := iif(LINTER==NIL, .F. ,LINTER)

LCANC := .not. (LINTER)


if !LINTER
    dbselectarea("SX5")
    DBSETORDER(1)
    DBSEEK(XFILIAL("SX5")+"Z9")
    AADD(_AMOTIVO,"Selecione o Motivo...")
    while !SX5->(EOF()) .and. X5_TABELA=="Z9" .and. SX5->X5_FILIAL == xFilial('SX5')
        AADD(_AMOTIVO, alltrim(SX5->X5_DESCRI))
        SX5->(DBSKIP())
    end
Else
    dbselectarea("SX5")
    DBSETORDER(1)
    DBSEEK(XFILIAL("SX5")+"Z7")
    AADD(_AMOTIVO,"Selecione o Motivo...")
    while !SX5->(EOF()) .and. X5_TABELA=="Z7" .and. SX5->X5_FILIAL == xFilial('SX5')
        AADD(_AMOTIVO, alltrim(SX5->X5_DESCRI))
        SX5->(DBSKIP())
    end
endif

ODLG := MSDIALOG():NEW(0,0,330,500,iif(LINTER,"Comunicação Pedido","Cancelamento de Pedido"),,, .F. ,,0,16777215,,, .T. ,,, .F. )

OGROUP1 := TGROUP():NEW(0,0,70,248,"Dados do Pedido",ODLG,0,16777215, .T. ,)
OSAY1 := TSAY():NEW(7,2,{||"Pedido"},ODLG,,, .F. , .F. , .F. , .T. ,0,16777215,43,7, .F. , .F. , .F. , .F. , .F. , .F. )
OFILNUM := TGET():NEW(14,2,{ | U |iif(PCOUNT()==0,CFILNUM,CFILNUM := U)},ODLG,57,10,,,0,16777215,, .F. ,, .T. ,, .F. ,{|| .F. }, .F. , .F. ,, .F. , .F. ,,"cFilNum",,,,)

OVALOR := TSAY():NEW(7,62,{||"Valor"},ODLG,,, .F. , .F. , .F. , .T. ,0,16777215,25,7, .F. , .F. , .F. , .F. , .F. , .F. )
OGETVLR := TGET():NEW(14,61,{ | U |iif(PCOUNT()==0,CGETVLR,CGETVLR := U)},ODLG,60,10,,,0,16777215,, .F. ,, .T. ,, .F. ,{|| .F. }, .F. , .F. ,, .F. , .F. ,,"cGetVlr",,,,)

OSAY2 := TSAY():NEW(27,2,{||"Cliente"},ODLG,,, .F. , .F. , .F. , .T. ,0,16777215,25,7, .F. , .F. , .F. , .F. , .F. , .F. )
OGETCLI := TGET():NEW(34,3,{ | U |iif(PCOUNT()==0,CGETCLI,CGETCLI := U)},ODLG,240,10,,,0,16777215,, .F. ,, .T. ,, .F. ,{|| .F. }, .F. , .F. ,, .F. , .F. ,,"cGetCli",,,,)

OSAY3 := TSAY():NEW(7,126,{||"Status"},ODLG,,, .F. , .F. , .F. , .T. ,0,16777215,25,7, .F. , .F. , .F. , .F. , .F. , .F. )
OGETFLAG := TGET():NEW(14,125,{ | U |iif(PCOUNT()==0,CGETFLAG,CGETFLAG := U)},ODLG,23,10,,,0,16777215,, .F. ,, .T. ,, .F. ,{|| .F. }, .F. , .F. ,, .F. , .F. ,,"cGetFlag",,,,)

OSAY4 := TSAY():NEW(47,3,{||"Vendedor"},ODLG,,, .F. , .F. , .F. , .T. ,0,16777215,25,7, .F. , .F. , .F. , .F. , .F. , .F. )
OGETVEND := TGET():NEW(54,3,{ | U |iif(PCOUNT()==0,CGETVEND,CGETVEND := U)},ODLG,240,10,,,0,16777215,, .F. ,, .T. ,, .F. ,{|| .F. }, .F. , .F. ,, .F. , .F. ,,"cGetVend",,,,)

OGROUP2 := TGROUP():NEW(71,1,149,247,iif(LINTER,"Mensagem Comunicação Pedido","Dados do Cancelamento"),ODLG,0,16777215, .T. ,)

OMOTIVO := TMULTIGET():NEW(108,3,{ | U |iif(PCOUNT()==0,CMOTIVO,CMOTIVO := U)},ODLG,241,38,, .F. ,0,16777215,, .T. ,, .F. ,, .F. , .F. , .F. ,{||VLDMTV(CMOTIVO)},, .F. ,,)
OCMBCLASS := TCOMBOBOX():NEW(86,3,{ | U |iif(PCOUNT()==0,NCMBCLASS,NCMBCLASS := U)},_AMOTIVO,142,10,ODLG,,,,0,16777215, .T. ,,, .F. ,, .F. ,,,,"nCmbClass")
OSAY5 := TSAY():NEW(79,4,{||"Classificação"},ODLG,,, .F. , .F. , .F. , .T. ,0,16777215,41,7, .F. , .F. , .F. , .F. , .F. , .F. )
OSAY6 := TSAY():NEW(101,3,{||"Motivo Detalhado"},ODLG,,, .F. , .F. , .F. , .T. ,0,16777215,58,7, .F. , .F. , .F. , .F. , .F. , .F. )

//OSBUTTON1 := SBUTTON():NEW(151,220,1,{||FWMSGRUN(,{||ENVFLAG9( alltrim(CMOTIVO),NCMBCLASS,LINTER)},iif(LINTER,"Comunicação Interna","Cancelamento de pedido"),"Enviando E-Mail"), ODLG:END()},ODLG, .T. ,,)
OSBUTTON1 := SBUTTON():NEW(151,220,1,{||FWMSGRUN(,{||ENVFLAG9( alltrim(CMOTIVO),NCMBCLASS,LINTER)},iif(LINTER,"Comunicação Interna","Cancelamento de pedido"),"Enviando E-Mail")},ODLG, .T. ,,)

ODLG:LESCCLOSE :=  .F. 
//OSBUTTON1:DISABLE()

ODLG:ACTIVATE(ODLG:BLCLICKED,ODLG:BMOVED,ODLG:BPAINTED, .T. ,,,,ODLG:BRCLICKED,)

return 

static function ENVFLAG9(COBS,CTIPO,LINTER)


nOPtMail :=2
dbselectarea("SA3")
DBSETORDER(1)
DBSEEK(XFILIAL("SA3")+SC5->C5_VEND1)

If Empty(cObs) .Or. Len(Alltrim(cObs))<10
    MsgAlert('Motivo deve ser detalhado em texto superior a 10 caracteres')
    return(.F.)
EndIf

If Empty(cTipo) .Or. Upper(SubStr(cTipo,1,18))=="SELECIONE O MOTIVO" 
    MsgAlert('Classificação do motivo deve ser selecionada')
    return(.F.)
EndIf

If !LINTER
    nOPtMail := Aviso("Comunicado Pedido", "Quais E-mails deseja copiar ?", { "Time Interno+RC+Gestor","Time Interno+RC+Gestor+Cliente","Não Enviar" },3)
EndIf

lMail := nOPtMail<3

CMAILVND :=  alltrim(GETNEWPAR("MB_MAILMAP",""))+";"+ alltrim(SA3->A3_EMAIL)
CMAILSUPER := RETFIELD("SA3",1,XFILIAL("SA3")+SA3->A3_SUPER,"A3_EMAIL")
CMAILVND += ";"+CMAILSUPER

dbselectarea("SA1")
DBSETORDER(1)
DBSEEK(XFILIAL("SA1")+SC5->C5_CLIENT+SC5->C5_LOJACLI)

If nOPtMail == 2
    CMAILVND += ";"+AllTrim(SA1->A1_EMAIL)
endIf

If GetEnvServer()=="JP"
    CMAILSUPER :="tic02@plasticos.com.br"
    CMAILVND:= "tic02@plasticos.com.br"
    If MsgYesNo("Confirma ?")
        MsgInfo('Enviado para '+CMAILVND)
        ODLG:END()
        Return(.t.)
    EndIf
EndIf

If lMail

    if LINTER
        CMSG := '<p align="center"><font face="arial" size="5">Comunicação Interna Pedido Guarani</font></p>'
    else 
        CMSG := '<p align="center"><font face="arial" size="5">Cancelamento de Pedido Guarani</font></p>'
    endif

    CMSG += '<img src ="http://plasticosmb.com.br/images/png/logo.png" width="140">'
    CMSG += '<br><table width="100%" height="234" border="0">'
    CMSG += "<tbody>"
    CMSG += "<tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>'+iif(LINTER,"Data Hora Comunicação","Data/Hora Cancelamento")+"</b></font></td>"
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+DTOC(DATE())+" - "+TIME()+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Usuário</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+ rtrim(USRFULLNAME())+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Cliente</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_CLIENT+"/"+SC5->C5_LOJACLI+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Razão Social</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_NOME+"</font></td></tr>"
    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Nome Fantasia</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SA1->A1_NREDUZ+"</font></td></tr>"
    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Pedido Guarani</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_XPEDEMP+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Pedido Totvs</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+SC5->C5_NUM+"</font></td></tr>"

    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Valor</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+TRANSFORM(SC5->C5_ZTOTPED,"@E 999,999,999.99")+"</font></td></tr>"

    if .not. (LINTER)
        CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Motivo do Cancelamento</b></font></td>'
        CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+CTIPO+"</font></td></tr>"
    else
        CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Motivo do Comunicado</b></font></td>'
        CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+CTIPO+"</font></td></tr>"
    endif
    CMSG += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b>Mensagem</b></font></td>'
    CMSG += '<td bgcolor="#F0F0F0" width="508"><font face="arial">'+COBS+"</font></td></tr>"

    CMSG += "</table><br>*Este é um e-mail gerado automaticamente, favor não reponder ao mesmo. Em caso de dúvidas, entre em contato com seu gestor."
    CONOUT("[IMPPEDMB] - "+SC5->C5_NUM+" Enviando email Para :"+CMAILVND)

    U_MBENVMAIL(iif(LINTER,"Comunicação Interna Pedido Guarani [Pedido Totvs ","Cancelamento de Pedido Guarani [Pedido Totvs ")+ alltrim(SC5->C5_NUM)+"][Cliente "+ alltrim(SA1->A1_NREDUZ)+"]",CMAILVND,,CMSG,"", .T. )

EndIf

if LINTER
    RECLOCK("ZB8", .T. )
    ZB8->ZB8_FILIAL := XFILIAL("ZB8")
    ZB8->ZB8_NUM := OMSNEWCRD:ACOLS[OMSNEWCRD:NAT][_NPOSPED]
    ZB8->ZB8_DATA := DATE()
    ZB8->ZB8_RESPON := FWGETUSERNAME(RETCODUSR())
    ZB8->ZB8_HORA := TIME()
    ZB8->ZB8_MSG := "Comunicado por e-mail: "+COBS
    MSUNLOCK("ZB8")
    OMSNEWCRD:ACOLS[OMSNEWCRD:NAT][ len(OMSNEWCRD:AHEADER)+1] :=  .T. 
else 
    cNumPed := If(FunName()=="MBGRN001", ZB5->ZB5_NUM, OMSNEWCRD:ACOLS[OMSNEWCRD:NAT][_NPOSPED] )
    
    RECLOCK("ZB8", .T. )
    ZB8->ZB8_FILIAL := XFILIAL("ZB8")
    ZB8->ZB8_NUM := cNumPed
    ZB8->ZB8_DATA := DATE()
    ZB8->ZB8_RESPON := FWGETUSERNAME(RETCODUSR())
    ZB8->ZB8_HORA := TIME()
    ZB8->ZB8_DEST := "99"
    ZB8->ZB8_MSG := "[Cancelamento]["+CTIPO+"]["+COBS+"]"
    MSUNLOCK("ZB8")
    RECLOCK("SC5", .F. )
    SC5->C5_ZZOBEXP := "[Cancelamento]["+FWGETUSERNAME(RETCODUSR())+"]["+CTIPO+"]["+COBS+"]"
    MSUNLOCK("SC5")
    If !FunName()=="MBGRN001"
        OMSNEWCRD:ACOLS[OMSNEWCRD:NAT][ len(OMSNEWCRD:AHEADER)+1] :=  .T. 
    EndIf
endif

ODLG:END()

return()

static function VLDMTV(CMTV)

local LRET :=  .T. 
Local nPosSel :=  OCMBCLASS:NAT

Return(.T.)

If nPosSel == 0
    Return(.T.)
EndIf

if  len(CMTV)>250
    iif(FINDFUNCTION("APMsgInfo"),APMSGINFO("Motivo de Cancelamento muito extenso !",),MSGINFO("Motivo de Cancelamento muito extenso !",))
    LRET :=  .F. 
elseif  len(CMTV)<5 .and. OCMBCLASS:NAT<>1
    iif(FINDFUNCTION("APMsgInfo"),APMSGINFO("Favor descrever o motivo do cancelamento!",),MSGINFO("Favor descrever o motivo do cancelamento!",))
    LRET :=  .F. 
endif

if OCMBCLASS:NAT==1 .and. LCANC
    iif(FINDFUNCTION("APMsgInfo"),APMSGINFO("Favor selecionar o motivo de cancelamento de acordo com a ocorrência.","Controle MB"),MSGINFO("Favor selecionar o motivo de cancelamento de acordo com a ocorrência.","Controle MB"))
    return  .F. 
endif

if LRET
    OSBUTTON1:ENABLE()
endif

return LRET

function U_TSTCANPED()

MSGRUN("Preparando Ambiente","Politicas MB",{||RPCSETENV("01","01",,,,,{})})
dbselectarea("SC5")
DBSETORDER(1)
DBSEEK(XFILIAL("SC5")+"169273")
U_MBPV002( .F. )

return 
