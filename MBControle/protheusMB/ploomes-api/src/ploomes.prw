#INCLUDE 'PROTHEUS.CH'
#INCLUDE 'PARMTYPE.CH'
#INCLUDE 'FWCOMMAND.CH'
#INCLUDE 'TBICONN.CH'

#DEFINE SLEEP_API 800

/*/{Protheus.doc} Ploomes
    Classe de conexão com API Ploomes CRM
    @author Rodrigo Mello
    @since 10/12/2021
    @version 1.0
    /*/
Function u_Ploomes() ; Return
//------------------------------------------------------------------------------
Class Ploomes
//------------------------------------------------------------------------------
    private data oPloomes
    private data cBaseURL   as String
    private data oRest
    private data cToken    as String
    private data aHeader   as Array
    private data nTimeOut  as Numeric

    public method new() Constructor
    
    //public method getContacts( uData )
    public method getContacts( uData )
    public method postContacts( uData )
    public method patchContacts( uData )
    public method delContacts( uData )
    public method getCitie( uData )
    
    //public method patchContacts( uData )
    //public method delContacts( uData )
    public method getInfoContacts()
    
    private method logError()

EndClass

//----------------------------------------------------------
method new() class Ploomes
//----------------------------------------------------------
	::aHeader := Array(0)
	AAdd( ::aHeader, 'User-Key:' + GetNewPar('MZ_PLOOMES', '0AD27F9E8B54BCD841CEB321D39DE86E3466A27CBE6F7B3477053A7DD1B2A772413B883963AC3BB59B283D67574BB9BD70B7210BE3AD0DAD239428B12E67B515') )
	AAdd( ::aHeader, 'Content-Type: application/json' )
	::cBaseURL  :=  GetNewPar("MZ_URLPLOO", "https://public-api2.ploomes.com")
    ::nTimeOut  := 120

    if cEmpAnt != "01" ; return Nil; endif

return self

//----------------------------------------------------------
method getContacts( uRes, uErr, uHRet ) class Ploomes
//----------------------------------------------------------
    local lRet := .F.
    local cRet := ""
    //local oThrot
    default uRes := ""
    default uErr := ""
    default uHRet := ""

    cRet := HTTPQuote( ::cBaseURL + '/Contacts', 'GET','$filter=Id+eq+'+alltrim(str(SA1->A1_XIDPLOO))+'&$expand=OtherProperties',, ::nTimeOut, ::aHeader, @uHRet )
    if HTTPGetStatus( @uErr ) == 200
        uRes := JsonObject():New()
        uRes:fromJson(cRet)
        lRet := .T.
    else
        uRes := cRet
    endif
    if !lRet ; ::logError("GET - Contacts", cValToChar(cRet) + CRLF +;
                                            cValToChar(uRes) + CRLF +;
                                            cValToChar(uHRet) + CRLF +;
                                            cValToChar(uErr) ) ; endif

return lRet

//----------------------------------------------------------
method getCitie( uRes, uErr, uHRet ) class Ploomes
//----------------------------------------------------------
    local lRet := .F.
    local cRet := ""
    default uRes := ""
    default uErr := ""
    default uHRet := ""

    cRet := HTTPQuote( ::cBaseURL + '/Cities', 'GET',"%24filter=Name%20eq%20'"+alltrim(SA1->A1_MUN)+"'",, ::nTimeOut, ::aHeader, @uHRet )
    if HTTPGetStatus( @uErr ) == 200
        uRes := JsonObject():New()
        uRes:fromJson(cRet)
        lRet := .T.
    else
        uRes := cRet
    endif
    if !lRet ; ::logError("GET - Cities", cValToChar(cRet) + CRLF +;
                                            cValToChar(uRes) + CRLF +;
                                            cValToChar(uHRet) + CRLF +;
                                            cValToChar(uErr) ) ; endif

return lRet

//----------------------------------------------------------
method postContacts( uRes, uErr, uHRet ) class Ploomes
//----------------------------------------------------------
    local lRet := .F.
    local cRet := ""
    //local oThrot
    default uRes := ""
    default uErr := ""
    default uHRet := ""

    cRet := HTTPQuote( ::cBaseURL + '/Contacts', 'POST',, ENCODEUTF8(::getInfoContacts():toJson()), ::nTimeOut, ::aHeader, @uHRet )
    if HTTPGetStatus( @uErr ) == 200
        uRes := JsonObject():New()
        uRes:fromJson(cRet)

        recLock("SA1", .F.)
        SA1->A1_XIDPLOO := uRes['value'][1]['Id']
        SA1->(MsUnlock())
        TCSPExec( "CTRLDELPLOOMES", SA1->(Recno()))
        lRet := .T.

    else
        uRes := cRet
    endif

    if !lRet ; ::logError("POST - Contacts", cValToChar(cRet) + CRLF +;
                                            cValToChar(uRes)  + CRLF +;
                                            cValToChar(uHRet) + CRLF +;
                                            cValToChar(uErr) ) ; endif
    
return lRet

//----------------------------------------------------------
method patchContacts( uRes, uErr, uHRet ) class Ploomes
//----------------------------------------------------------
    local lRet := .F.
    local cRet := ""
    //local oThrot
    default uRes := ""
    default uErr := ""
    default uHRet := ""

    cRet := HTTPQuote( ::cBaseURL + '/Contacts('+alltrim(str(SA1->A1_XIDPLOO))+')', 'PATCH',, ENCODEUTF8(::getInfoContacts():toJson()), ::nTimeOut, ::aHeader, @uHRet )
    if HTTPGetStatus( @uErr ) == 200
        uRes := JsonObject():New()
        uRes:fromJson(cRet)
        TCSPExec( "CTRLDELPLOOMES", SA1->(Recno()))
        lRet := .T.
    else
        uRes := cRet
    endif

    if !lRet ; ::logError("PATCH - Contacts", cValToChar(cRet) + CRLF +;
                                            cValToChar(uRes) + CRLF +;
                                            cValToChar(uHRet) + CRLF +;
                                            cValToChar(uErr) ) ; endif
    
return lRet

//----------------------------------------------------------
method delContacts( uRes, uErr, uHRet ) class Ploomes
//----------------------------------------------------------
    local lRet := .F.
    local cRet := ""
    //local oThrot
    default uRes := ""
    default uErr := ""
    default uHRet := ""
    
    default cHeaderRet := ""

    cRet := HTTPQuote( ::cBaseURL + '/Contacts('+alltrim(str(SA1->A1_XIDPLOO))+')', 'DELETE',,, ::nTimeOut, ::aHeader, @uHRet )
    if HTTPGetStatus( @uErr ) == 200
        recLock("SA1", .F.)
        SA1->A1_XIDPLOO := 0
        SA1->(MsUnlock())
        lRet := .T.
    else
        uRes := cRet
    endif

    if !lRet ; ::logError("DEL - Contacts", cValToChar(cRet) + CRLF +;
                                            cValToChar(uRes) + CRLF +;
                                            cValToChar(uHRet) + CRLF +;
                                            cValToChar(uErr) ) ; endif

return lRet


//----------------------------------------------------------
method getInfoContacts() class Ploomes
//----------------------------------------------------------
    local oRet := JsonObject():New()
    local oCitie := JsonObject():New()
    //local nDescSit  := ""
    local aDescX5 
    local nOwnerId := 0

    oRet['LegalName']       := alltrim(SA1->A1_NOME)
    oRet['Name']            := alltrim(SA1->A1_NREDUZ)
    oRet['CNPJ']            := alltrim(SA1->A1_CGC)
    oRet['Register']        := alltrim(SA1->A1_CGC)
    oRet['TypeId']          := 0
    oRet['Email']           := alltrim(SA1->A1_EMAIL)
    oRet['ZipCode']         := alltrim(SA1->A1_CEP)
    oRet['Neighborhood']    := alltrim(SA1->A1_BAIRRO)
    oRet['StreetAddressLine2']    := alltrim(SA1->A1_COMPLEM)
    
    oRet['StreetAddress']   := ''
    if (::getCitie(@oCitie)) .and. len(oCitie['value']) > 0
        oRet['CityId'] := oCitie['value'][1]['Id']
    else
        oRet['StreetAddress']   := alltrim(SA1->A1_MUN) + '/'
        oRet['StreetAddress']   += alltrim(SA1->A1_EST) + ' - '       
    endif
    oRet['StreetAddress']   += alltrim(SA1->A1_END)

    oRet['Phones'] := {}
    Aadd( oRet['Phones'] , JsonObject():New())
    oRet['Phones'][1]['PhoneNumber'] := '('+ SA1->A1_DDD +') '+ alltrim(SA1->A1_TEL)
    Aadd( oRet['Phones'] , JsonObject():New())
    oRet['Phones'][2]['PhoneNumber'] := '('+ SA1->A1_DDD +') '+ alltrim(SA1->A1_FAX)
    Aadd( oRet['Phones'] , JsonObject():New())
    oRet['Phones'][3]['PhoneNumber'] := '('+ SA1->A1_DDD +') '+ alltrim(SA1->A1_ZZTEL2)

    oRet['OtherProperties'] := {}
    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][1]['FieldKey'] := 'contact_C897ABE5-F672-4C78-AAAB-52EA67DF9249' //CNPJ - Importação
    oRet['OtherProperties'][1]['StringValue'] := alltrim(SA1->A1_CGC)

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][2]['FieldKey'] := 'contact_807E35D8-C95A-4341-B68C-9734786852D5' //Insc Estadual
    oRet['OtherProperties'][2]['StringValue'] := iif( empty(SA1->A1_INSCR), 'VAZIO', alltrim(SA1->A1_INSCR))

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][3]['FieldKey'] := 'contact_F914FBC1-B5CA-4AB1-A0E4-BFA3DEEF2439' //VALOR ÚLT. PEDIDO
    oRet['OtherProperties'][3]['StringValue'] := iif( SA1->A1_XVLPEDU>0, Transform( SA1->A1_XVLPEDU, PesqPict( "SA1", "A1_XVLPEDU" )),'')

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][4]['FieldKey'] := 'contact_BD0354E1-31C1-4CE8-BFEF-D6F2C6BBF36F' //DATA ÚLT. PEDIDO
    oRet['OtherProperties'][4]['StringValue'] := iif(!empty(SA1->A1_XULTPED), DtoC(SA1->A1_XULTPED),"")

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][5]['FieldKey'] := 'contact_49B79406-9F64-4DF2-8188-CF8D2421D012' //Nome Fantasia
    oRet['OtherProperties'][5]['StringValue'] := alltrim(SA1->A1_NREDUZ)

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][6]['FieldKey'] := 'contact_ADE2FC7B-B561-4A98-BC2F-C342B54B47CC' //MOTIVO DO BLOQUEIO
    oRet['OtherProperties'][6]['StringValue'] := "SEM BLOQUEIO"

    if !empty(SA1->A1_ZBLQMOT)
        aDescX5 := FWGetSX5( 'ZX', SA1->A1_ZBLQMOT )
        if aDescX5 != Nil .and. len(aDescX5) > 0
            oRet['OtherProperties'][6]['StringValue'] := alltrim(aDescX5[1][4])
        endif
    endif

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][7]['FieldKey'] := 'contact_87627A5A-23B6-495A-9235-603E376B6361' //Clube de Compras
    oRet['OtherProperties'][7]['StringValue'] := iif( !empty(SA1->A1_ZZCLCOM), alltrim(UPPER(Posicione("ZZE", 1, xFilial("ZZE") + SA1->A1_ZZCLCOM, "ZZE_NOME"))),"")

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][8]['FieldKey'] := 'contact_CA2B6594-7255-4651-8A1C-54DE8C96E0AB' //Data da Última Atualização do Protheus
    oRet['OtherProperties'][8]['StringValue'] := FwTimeStamp(2)

    /*
    Do Case
        Case alltrim(SA1->A1_XSITCLI) == "ATIVO"
            nDescSit := 20938
        Case alltrim(SA1->A1_XSITCLI) == "BLOQUEADO"
            nDescSit := 20936
        Case alltrim(SA1->A1_XSITCLI) == "INATIVO"
            nDescSit := 20937
        Case alltrim(SA1->A1_XSITCLI) == "LEAD"
            nDescSit := 20976
        Case alltrim(SA1->A1_XSITCLI) == "SEMI-INATIVO"
            nDescSit := 20977
        Otherwise
            nDescSit := 20938
    EndCase

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][9]['FieldKey'] := 'contact_83856388-BB4D-4E24-8D7D-BF7B98F6FB6A'
    oRet['OtherProperties'][9]['StringValue'] := nDescSit
    */
    
    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][09]['FieldKey'] := 'contact_7FCFC583-5C97-4335-92E0-A7455DBAEA28' //STATUS CLIENTE
    oRet['OtherProperties'][09]['StringValue'] := alltrim(SA1->A1_XSITCLI)
    
    // perfil de venda
    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][10]['FieldKey'] := 'contact_5B0D33B7-036D-480A-ACF5-28758A806334' //PERFIL DE VENDA
    oRet['OtherProperties'][10]['StringValue'] := alltrim(UPPER(Posicione("PAC", 1, xFilial("PAC") + "28" + SA1->A1_ZZPERFI, "PAC_TXT01")))

    //contact_4409F57B-0769-4A78-B3CD-0EA74A48594C --     //RELAÇÃO / CANAL DE VENDAS

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][11]['FieldKey'] := 'contact_A392ECC2-34D3-4E0C-8DEB-B6AD4BAE0F1C' //CÓDIGO CLIENTE
    oRet['OtherProperties'][11]['StringValue'] := alltrim(SA1->A1_COD + '-' + SA1->A1_LOJA)

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][12]['FieldKey'] := 'contact_AA474131-F30E-4A7A-A6F3-E5C042EF8A6A' //E-mail DANFE
    oRet['OtherProperties'][12]['StringValue'] := alltrim(SA1->A1_EMAIL)

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][13]['FieldKey'] := 'contact_3A723E76-83CC-4E41-B6E2-A2E62A91E490' //Tel DANFE
    oRet['OtherProperties'][13]['StringValue'] := alltrim(SA1->A1_DDD + '-' + SA1->A1_TEL)
    
    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][14]['FieldKey'] := 'contact_D39A679C-E3A1-4CCD-B2B2-699BDF8CD396' //Contato Comprador
    oRet['OtherProperties'][14]['StringValue'] := alltrim(SA1->A1_ZZMSN)

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][15]['FieldKey'] := 'contact_EBD89373-389F-416C-A587-6F27915FBCE8' //Tel Comprador
    oRet['OtherProperties'][15]['StringValue'] := alltrim(SA1->A1_FAX)
    
    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][16]['FieldKey'] := 'contact_969C7D3C-E277-42D8-906F-898A2F08222F' //E-mail Comprador
    oRet['OtherProperties'][16]['StringValue'] := alltrim(SA1->A1_ZZEMAIL)

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][17]['FieldKey'] := 'contact_3D21209E-655B-4176-B60C-95B72E95D9BA' //Contato Logística
    oRet['OtherProperties'][17]['StringValue'] := alltrim(SA1->A1_ZZSKYPE)

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][18]['FieldKey'] := 'contact_7E8F3D1D-DF84-4100-A0E5-0EB5F26EB062' //Tel Logística
    oRet['OtherProperties'][18]['StringValue'] := alltrim(SA1->A1_ZZIDNEX)

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][19]['FieldKey'] := 'contact_82C8D05D-194D-4440-B592-258691F0C74C' //Contato Financeiro  
    oRet['OtherProperties'][19]['StringValue'] := alltrim(SA1->A1_HPAGE)

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][20]['FieldKey'] := 'contact_7129A590-9F28-4ED6-B2B9-3EC4B7783DC9' //E-mail Financeiro
    oRet['OtherProperties'][20]['StringValue'] := alltrim(SA1->A1_ZZMAIL2)

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][21]['FieldKey'] := 'contact_FAC3A34B-6F82-4ECE-B606-9E7F92146BEE' //Contato Principal
    oRet['OtherProperties'][21]['StringValue'] := alltrim(SA1->A1_CONTATO)

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][22]['FieldKey'] := 'contact_4E5CC55D-40F3-4106-A698-CCA588463D01' //RCA CADASTRADO NO CLIENTE"
    oRet['OtherProperties'][22]['StringValue'] := AllTrim(iif(!empty(SA1->A1_VEND), Posicione("SA3",1,xFilial("SA3")+SA1->A1_VEND, "A3_NOME"), "VAZIO"))

    if !empty(SA1->A1_VEND) 
        nOwnerId := Posicione("SA3",1,xFilial("SA3")+SA1->A1_VEND, "A3_ZIDPLOO")
        if nOwnerId > 0
            oRet['OwnerId'] := nOwnerId
        endif
    endif

    Aadd( oRet['OtherProperties'] , JsonObject():New())
    oRet['OtherProperties'][23]['FieldKey'] := 'contact_70572C33-AD18-499C-8946-3036498D9493' //Grupo de cliente
    oRet['OtherProperties'][23]['StringValue'] := AllTrim(iif(!empty(SA1->A1_GRPVEN), Posicione("ACY",1,xFilial("ACY")+SA1->A1_GRPVEN, "ACY_DESCRI"), "VAZIO"))

return oRet 

//----------------------------------------------------------
method logError( cDesc, cMessage ) class Ploomes
//----------------------------------------------------------

    default cDesc       := "API Ploomes || TOTVS"
    default cMessage    := "[mensagem nao informada]"

    if !isblind()
        FWAlertWarning(cMessage, cDesc)
    else
        varinfo( cDesc, cMessage )
    endif

return

Function u_fTstPloomes()
    private oPloomes 
    private oReq
    private oRes
    private oErr
    private cDesc := "" 

    PREPARE ENVIRONMENT EMPRESA '01' FILIAL '01'
        
        dbSelectArea("SA1")
        SA1->(dbSetOrder(1))
        SA1->(dbSeek(xFilial("SA1") + "02312501"))

        oPloomes := Ploomes():New()
        oPloomes:postContacts(@oRes, @oErr)
        oPloomes:getContacts(@oRes, @oErr)
        oPloomes:patchContacts(@oRes, @oErr)
        oPloomes:delContacts(@oRes, @oErr)

    RESET ENVIRONMENT

	//FreeObj(oCorreios)
	//FreeObj(oRes)

return

function u_UpdA1Ploomes( lEnd )

    local oRes
    local oErr
    local oPloomes  := Ploomes():New()
    local cAlias    := GetNextAlias()

    default lEnd := .F.
    
    Set(_SET_DATEFORMAT, 'dd/mm/yyyy')
    
    dbSelectArea("SA1")

    beginSQL Alias cAlias
        select A1_RECNO
        from CTRLUPDPLOOMES
            inner join %table:SA1% A1
            on A1.%notdel%
            and A1_RECNO = A1.R_E_C_N_O_
        group by A1_RECNO
        order by A1_RECNO
    endSQL

    do while (cAlias)->(!eof())
        SA1->(dbGoTo( (cAlias)->A1_RECNO ))
        if SA1->A1_PESSOA == "J" .AND. SA1->A1_XCLIS_N == "S"
            if SA1->A1_XIDPLOO == 0
                oPloomes:postContacts(@oRes, @oErr)
            else
                oPloomes:patchContacts(@oRes, @oErr)
            endif
            sleep(SLEEP_API)
        else
            TCSPExec( "CTRLDELPLOOMES", SA1->(Recno()))
        endif
       (cAlias)->(dbSkip())
    end do

    (cAlias)->(dbCloseArea())

    FreeObj(oRes)
    FreeObj(oErr)
    FreeObj(oPloomes)
    
return

function u_UpdA1All( lEnd )

    local oRes
    local oErr
    local oPloomes  := Ploomes():New()

    default lEnd := .F.
    
    Set(_SET_DATEFORMAT, 'dd/mm/yyyy')
    
    dbSelectArea("SA1")
    SA1->(dbSetOrder(1))
    SA1->(dbGoTop())
    SET FILTER TO SA1->A1_MSBLQL != "1" .AND. SA1->A1_PESSOA == "J" .AND. SA1->A1_XCLIS_N == "S"//.AND. !empty(SA1->A1_MSEXP) 
    //SET FILTER TO SA1->A1_PESSOA == "J" .AND. SA1->A1_XCLIS_N == "S" .AND. SA1->A1_COD >= "021376"
    
    do while SA1->(!eof()) .or. !lEnd

        oProcess:IncRegua1(SA1->A1_COD + '-' + SA1->A1_LOJA + ' | ' + SA1->A1_NREDUZ )
        if SA1->A1_MSBLQL != "1" .AND. SA1->A1_XCLIS_N == "S"
            oProcess:IncRegua2(SA1->A1_COD + '-' + SA1->A1_LOJA + ' | ' + SA1->A1_NREDUZ )
            oPloomes := Ploomes():New()
            if SA1->A1_XIDPLOO == 0
                oPloomes:postContacts(@oRes, @oErr)
            else
                oPloomes:patchContacts(@oRes, @oErr)
            endif

        endif

        SA1->(dbSkip())

        FreeObj(oRes)
        FreeObj(oErr)
        oRes := Nil
        oErr := Nil

        sleep(SLEEP_API)
    end do

    SET FILTER TO
    
return

Function u_SchA1Ploomes()

    PREPARE ENVIRONMENT EMPRESA '01' FILIAL '01' MODULO 'FAT'

        u_UpdA1Ploomes()

    RESET ENVIRONMENT

return


Function u_ProcA1Ploomes()

    public oProcess

    PREPARE ENVIRONMENT EMPRESA '01' FILIAL '01' MODULO 'FAT'

        oProcess := MsNewProcess():New( { |lEnd| u_UpdA1All( @lEnd) }, "TOTVS || CRM Ploomes", "Aguarde, atualizando clientes ..." + FWTimeStamp(2), .T. )
        oProcess:Activate()

    RESET ENVIRONMENT

    FreeObj(oProcess)
    oProcess := NIL

return
