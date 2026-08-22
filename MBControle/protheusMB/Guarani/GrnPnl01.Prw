#Include "Protheus.ch"
#Include "Totvs.ch"
#INCLUDE 'FWMVCDEF.CH'

/*/{Protheus.doc} User Function GrnPnl01
)

    @typ()
    @author user
    @since 10/12/2022on version
    @param param_name, param_type, param_descr
    @return return_var, return_type, return_description
    @example

    (examples)
    @see (links_or_references)
    /*/

User Function GrnPnl01()
    
Local oFont1 := TFont():New("Arial",,018,,.F.,,,,,.F.,.F.)
Local oFont2 := TFont():New("Trebuchet MS",,018,,.F.,,,,,.F.,.F.)

Local oGetHost
Local cGetHost := ""
Local oSayHost

Local oGetPort
Local cGetPort := ""
Local oSayPort

Local oGetDir
Local cGetDir := ""
Local oSayDir


Private oGetArq
Private cGetArq := "0"
Private oSayArq
Private oSayLog := ''
Private aFtp := {}

oSize := FWDefSize():New(.T.)
oSize:AddObject("MASTER" ,100,100,.T.,.T.)
oSize:AddObject("TOP" ,020,100,.T.,.T.)
oSize:AddObject("BROWSER" ,070,100,.T.,.T.)
oSize:AddObject("BOTTON" ,010,100,.T.,.T.)
oSize:lLateral := .F.				
oSize:lProp := .T.
oSize:Process()

/*
Logo Totvs : APLOGO.JPG
Logo Totvs2 : FWSKIN_LOGO_TOTVS.PNG
Logo Totvs Black : FWSKIN_LOGO_TOTVS_BLACK.PNG
Icone Alerta :FWSKIN_ALERT_ICO.PNG
Icone Erro : FWSKIN_ERROR_ICO.PNG
Icone OK: FWSKIN_SUCCES_ICO.PNG
Icone Ok Pequeno : FWSKIN_WIZARD_SUCCES_ICO.PNG
*/

cHost := "192.185.211.86"                                      
nPort := 21
cUser := "afv@plasticosmb.online"                         
cPass := "Pl@sticos"        
cDir  := "/guarani/in"                 

FWMsgRun(, {|| aFtp := GrnFtpConn(cHost, nPort, cUser, cPass, cDir) }, "Painel Guarani AFV" , "Validando Conexão FTP / Tabelas Integrador")

cGetHost := chost
cGetPort := AllTrim(Str(nPort))
cGetDir := cDir
cGetArq := AllTrim(Str(Len(aftp[3])))
cLog := "Último Log: "+aFtp[2]+'. Obtido em: '+aFtp[4]

DEFINE MSDIALOG oDlg TITLE OemTOAnsi("Painel Monitoramento - Integração Guarani AFV") PIXEL FROM 0,0 To oSize:aWindSize[3] ,oSize:aWindSize[4] OF oMainWnd

nMilissegundos := 60000 

@ 001, 001 BITMAP oBitmap1 SIZE 133, 034 OF oDlg FILENAME "\afv\logo_afv.png" NOBORDER PIXEL
@ 001, (oSize:aWindSize[4]/2)-130 BITMAP oBitmap1 SIZE 135, 035 OF oDlg FILENAME "FWSKIN_LOGO_TOTVS.PNG" NOBORDER PIXEL

@ 040, 001 GROUP oGrpFTP TO 120, oSize:aWindSize[4]/2  PROMPT "Status FTP"  OF oDlg COLOR 0, 16777215 PIXEL

aItFtp := {}
aAdd(aItFtp,{cHost, cGetPort, cGetDir, cGetArq, aFtp[4], aFtp[2] })

oBrwFTP := FWFormBrowse():New()
oBrwFTP:SetDataArray()
oBrwFtp:SetDescription("Status FTP")
oBrwFTP:SetArray( aItFTP )
oBrwFTP:SetOwner(oGrpFTP)
oBrwFTP:DisableDetails()
oBrwFTP:DisableReport()
oBrwFtp:SetDescription("Status FTP") 
oBrwFtp:AddStatusColumns( { || BrwStatus() }, { || BrwLegend() } )
aCampos := {}

aadd(aCampos, {'aItftp[oBrwFTP:nat,1]'  , 'Host'                                               , 'C', 20, 0, '@!'             , 'HOST'   })
aadd(aCampos, {'aItftp[oBrwFTP:nat,2]'  , 'Porta'                                              , 'C', 10, 0, '@!'             , 'Porta'   })
aadd(aCampos, {'aItftp[oBrwFTP:nat,3]'  , 'Diretório'                                          , 'C', 20, 0, '@!'             , 'DIR'   })
aadd(aCampos, {'aItftp[oBrwFTP:nat,4]'  , 'Arquivos Pendentes'                                 , 'C', 20, 0, '@!'             , 'ARQS'   })
aadd(aCampos, {'aItftp[oBrwFTP:nat,5]'  , 'Ultimo Log'                                         , 'C', 20, 0, '@!'             , 'ULTLOG'   })
aadd(aCampos, {'aItftp[oBrwFTP:nat,6]'  , 'Log'                                                , 'C', 50, 0, '@!'             , 'LOG'   })

For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwFTP
Next nI

oBrwFTP:ACTIVATE()

//@ 048, 005 BITMAP oBitmap1 SIZE 035, 035 OF oGrpFTP FILENAME "\afv\ftp.png" NOBORDER PIXEL
/*@ 044, 060 BITMAP oBitmap1 SIZE 10, 10 OF oGrpFTP FILENAME if(aFtp[1],'BR_VERDE','BR_VERMELHO') NOBORDER PIXEL
@ 044, 040 SAY oSayHost PROMPT "Host" SIZE 025, 007 OF oGrpFTP FONT oFont1 COLORS 0, 16777215 PIXEL
@ 054, 040 MSGET oGetHost VAR cGetHost SIZE 060, 013 OF oGrpFTP WHEN .F. COLORS 0, 16777215 FONT oFont1 PIXEL
@ 044, 105 SAY oSayPort PROMPT "Porta" SIZE 025, 007 OF oGrpFTP FONT oFont1 COLORS 0, 16777215 PIXEL
@ 054, 105 MSGET oGetPort VAR cGetPort SIZE 020, 013 OF oGrpFTP When .f. COLORS 0, 16777215 FONT oFont1 PIXEL
@ 044, 130 SAY oSayDir PROMPT "Diretório" SIZE 045, 007 OF oGrpFTP FONT oFont2 COLORS 0, 16777215 PIXEL
@ 054, 130 MSGET oGetDir VAR cGetDir SIZE 060, 013 OF oGrpFTP  When .F. COLORS 0, 16777215 FONT oFont1  PIXEL
@ 044, 195 SAY oSayArq PROMPT "Arquivos Pendentes" SIZE 095, 007 OF oGrpFTP FONT oFont2 COLORS 0, 16777215 PIXEL
@ 054, 195 MSGET oGetArq VAR cGetArq SIZE 020, 013 OF oGrpFTP When .f. COLORS 0, 16777215 FONT oFont1  PIXEL
@ 110, 005 Say oSayLog Prompt cLog SIZE 250, 007 OF oGrpFTP FONT oFont1 COLORS 0, 16777215 PIXEL*/


//@ 122, 001 GROUP oGrpAFV TO 250, oSize:aWindSize[4]/2  PROMPT "Status Tabelas Integrador"  OF oDlg COLOR 0, 16777215 PIXEL

//@ 130, 005 BITMAP oBitmap1 SIZE 035, 035 OF oDlg FILENAME "\afv\db_afv.png" NOBORDER PIXEL
/*
aDias := {'Domingo','Segunda-Feira','Terça-Feira','Quarta-Feira','Quint-Feira','Sexta-Feira','Sabado'}
dData := Date()
cQueryAfv := " SELECT (SELECT COUNT(*) PENDENTE FROM AND_HISTPEDCAB WHERE HPC_IMPORTADO IS NULL)FILA, "+Chr(13)+Chr(10)

cQueryAFV += " count(*) FROM AND_HISTPEDCAB WHERE Replace(HPC_DATAENVIO,'-','') > '"+dtos(Date()-8)+"' "
cAliasAFV := GetNextAlias()
dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQueryAFV),cAliasAFV,.T.,.T.)
If !(cAliasAFV)->(Eof())
    nFila := (cAliasAFV)->FILA
EndIf
*/
/*
aItens := {{0,0,0,0,0,0,0,0,0,0,0,0,0,0,}}
oBrwAFV := FWFormBrowse():New()
oBrwAFV:SetDataArray()
oBrwAFV:SetArray( aItens )
oBrwAFV:SetOwner(oGrpAFV)
oBrwafv:DisableDetails()
oBrwafv:DisableReport()
oBrwAfv:SetDescription("Tabelas Integrador")

aCampos := {}

aadd(aCampos, {'aItens[oBrwAFV:nat,1]'  , 'Fila'                                               , 'N', 07, 0, '@E 999,999'             , 'FILA'   })
dData := Date()

For d := 1 To 8
    cCampo := dtoc(dData)
    aadd(aCampos, {'aItens[oBrwAfv:nat,'+AllTrim(Str(d+1))+']'  , cCampo                                               , 'N', 07, 0, '@E 999,999'             , cCampo   })
    dData--
Next 

For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwAFV
Next nI
//oBrwAFV:ACTIVATE()

//@ 252, 001 GROUP oGrpTotvs TO 450, oSize:aWindSize[4]/2  PROMPT "Status Tabelas Intermediárias Totvs"  OF oDlg COLOR 0, 16777215 PIXEL

aItens := {{0,0,0,0,0,0,0,0,0,0,0,0,0,0,}}
oBrwTotvs := FWFormBrowse():New()
oBrwTotvs:SetDataArray()
oBrwTotvs:SetArray( aItens )
oBrwTotvs:SetOwner(oGrpTotvs)
oBrwTotvs:DisableDetails()
oBrwTotvs:DisableReport()
aCampos := {}
aadd(aCampos, {'aItens[oBrwtotvs:nat,1]'  , 'Fila'                                               , 'N', 07, 0, '@E 999,999'             , 'FILA'   })
dData := Date()
For d := 1 To 8
    cCampo := dtoc(dData)
    aadd(aCampos, {'aItens[oBrwtotvs:nat,'+AllTrim(Str(d+1))+']'  , cCampo                                               , 'N', 07, 0, '@E 999,999'             , cCampo   })
    dData--
Next 
For nI := 1 To Len( aCampos )
    ADD COLUMN oColumn DATA &( '{ || ' + aCampos[nI][1] + ' }' ) Title aCampos[nI][2]  Size aCampos[ni][4] Align aCampos[ni][5] Type aCampos[ni][3] PICTURE aCampos[nI][6] Of oBrwTotvs
Next nI

//oBrwTotvs:ACTIVATE()
//oTimer := TTimer():New(nMilissegundos, {|| UpdInfo() }, oDlg )
//oTimer:Activate()
*/

ACTIVATE MSDIALOG oDlg CENTERED

Return()

Static Function UpdInfo()

/*aFtp := GrnFtpConn(cHost, nPort, cUser, cPass, cDir)
Conout('Atualizando FTP....')
cGetArq := AllTrim(Str(Len(aftp[3])))
Conout(cGetArq+' Arquivos....')
cLog := "Último Log: "+aFtp[2]+'. Obtido em: '+aFtp[4]
Conout(cLog)
Conout('Atualizando Tela...')
oGetArq:refresh()
oSayLog:Refresh()
oGrpFtp:Refresh()
oDlg:Refresh()*/

Return()

/*/{PrGrnFtpConn
cHost, cPort, cDirdescription)
    @type  Static Function
    @author user
    @since 11/12/2022
    @version version
    @param param_name, param_type, param_descr
    @return return_var, return_type, return_description
    @example
    (examples)
    @see (links_or_references)
/*/
Static Function GrnFtpConn(cHost, nPort, cUser, cPass, cDir)

Local aFiles := {}
Local oFTPHandle
Local lConn := .F.
Local cMsg := ""
Local cMaxDt := ''
Local cMindt := ''
Local cMaxHr := ''
Local cMinHr := ''


oFTPHandle := tFtpClient():New()
oFTPHandle:bFirewallMode := .T.
nRet := oFTPHandle:FTPConnect(cHost, nPort, cUser, cPass)

sRet := oFTPHandle:GetLastResponse()
Conout( sRet )
   
If nRet != 0
    Conout( "Falha ao conectar" )
    cmsg := "Falha ao conectar"
else
    lConn := .T.
    nRet := oFTPHandle:ChDir(cDir)
    varinfo("Chdir ret",nRet)
    sRet := oFTPHandle:GetLastResponse()
    Conout(sRet)
    cMSg := sRet

    /*oFTPHandle:GetCurDir(sRet)
    sRet := oFTPHandle:GetLastResponse()
    Conout(sRet)
    cMsg := sRet*/

    aFiles := oFTPHandle:Directory("*.pts")
    varinfo("Directory ret",nRet)
    sRet := oFTPHandle:GetLastResponse()
    Conout(sRet)
    cMsg := sRet
EndIf

cLast := ''    

Return({lConn, cMsg, aFiles, dtoc(date())+' - '+time()  })

Static Function BrwStatus()
Return If(aftp[1],"BR_VERDE","BR_VERMELHO")

//----------------------------------------------------------
Static Function BrwLegend()
Local oLegend := FWLegend():New()

oLegend:Add("","BR_VERDE" , "VERDE" ) 
oLegend:Add("","BR_VERMELHO", "VERMELHO" ) 
oLegend:Activate()
oLegend:View()
oLegend:DeActivate()

Return
