#INCLUDE 'PROTHEUS.CH'
#INCLUDE 'PARMTYPE.CH'
#INCLUDE 'FWCOMMAND.CH'
#INCLUDE 'FWMVCDEF.CH'

/*/{Protheus.doc} MAtsImpCli
Importacao de clientes da APP Mazza ATS
@type function
@version  1.0
@author Rodrigo Mello
@since 19/03/2021
@param aLogEx, array, param_description
@return return_type, return_description
/*/

User Function MAtsImpCli( aLogEx )

    local i
    local oATSVD    := MazzaAts():New()
    local oJson     := JsonObject():New()
    local oDelQueue := {}
    private aLog    := {}
	private oQueue

	DEFAULT aLogEx := Nil

    if ValType(oATSVD) != "O" ; return ; endif

    if oJson:fromJson( oATSVD:getCustomerQueue()) == Nil
        for i:=1 to len(oJson)
			oQueue := oJson[i]
            if  oQueue:hasProperty('obj') .and. Executa() 

				AAdd( aLog , "Cliente ATSVD Id: " + Strzero(SA1->A1_ZIDATS,6) )
				AAdd( aLog , "Cliente TOTVS   : " + SA1->A1_COD + "-" + SA1->A1_LOJA )
				AAdd( aLog , "CPF/CNPJ:       : " + SA1->A1_CGC )
				AAdd( aLog , "Nome/Raz.Social : " + SA1->A1_NOME  )
				AAdd( aLog , Replicate("-", 254) )

				oDelQueue := { JsonObject():New() }
                oDelQueue[1]['idQueue'] := oJson[i]['idQueue']
                oATSVD:delCustomerQueue(FWJsonSerialize(oDelQueue))
            endif
        next i
    endif

    if !empty(aLog) .and. aLogEx == Nil
        //fMakeLog({aLog},{""},,,OemToAnsi("Integração - ATSD"),OemToAnsi("Clientes"),"M","P",,.F.)
		u_fPrintLog( aLog )
	else
		aLogEx := aLog
    endif

return 


/*/{Protheus.doc} MAtsImpCli
Grava Cadastro de Cliente através de arquivo Json
@type function
@version P12
@author evassaitis
@since 31/01/2021
@return logical, Cliente Incluido
/*/

Static Function Executa()

	local j
	local oAddress
	local oPhone
	Local nBaseCNPJ := 8
	Local cRaizCNPJ
	Local cpfCnpj

	private nOpcAuto
	private cCodCli
	private cLojaCli

	//Clientes
	DBSelectArea("SA1")
	SA1->(DBSetOrder(3))//A1_FILIAL+A1_CGC

	for j:=1 to len(oQueue['obj']['addresses'])
		
		nId := oQueue['obj']['id']
		oAddress := oQueue['obj']['addresses'][j]
		oPhone := oQueue['obj']['phones'][1]

		if PosCliente( nId , oAddress )

			nOpcAuto := MODEL_OPERATION_UPDATE
			cCodCli  := SA1->A1_COD
			cLojaCli := SA1->A1_LOJA

		else
			nOpcAuto := MODEL_OPERATION_INSERT
			cpfCnpj   := xGetJson( "A1_CGC", 'cpfCnpj' )
			cRaizCNPJ := Left( cpfCnpj , nBaseCNPJ )
			SA1->(dbSetOrder(3))
			SA1->(dbGoTop())
			if SA1->( DbSeek( FwxFilial("SA1") + cRaizCNPJ ) )
				cCodCli  := SA1->A1_COD
				cLojaCli := nextLoja( SA1->A1_COD )
			else
				cCodCli  := GetSxeNum("SA1","A1_COD")
				cLojaCli := "01"
			endif

		endif

		lRet := ProcCadCli( oAddress, oPhone, j, aLog)		

	next j

return (lRet)



Static Function ProcCadCli( oAddress, oPhone, nX, aLog)

	Local lRet      := .T.
	Local aSA1Auto  := {}
	Local aErro 	:= {}
	
    private lMsErroAuto     := .F.
    private lAutoErrNoFile  := .T.
    private lMsHelpAuto     := .T.

	//Default cJson := u_myJson()

	//----------------------------------
	// Dados do Cliente
	//----------------------------------
	aadd(aSA1Auto, {"A1_COD"   , cCodCli                    		 	 , Nil})
	aadd(aSA1Auto, {"A1_LOJA"  , cLojaCli                   			 , Nil})
	aadd(aSA1Auto, {"A1_NOME"  , xGetJson( "A1_NOME"  , 'name' )         , Nil})
	aadd(aSA1Auto, {"A1_NREDUZ", xGetJson( "A1_NREDUZ", 'fantasyName' )  , Nil})
	aadd(aSA1Auto, {"A1_CGC"   , xGetJson( "A1_CGC"   , 'cpfCnpj' )      , Nil})
	aadd(aSA1Auto, {"A1_PFISICA", xGetJson( "A1_PFISICA", 'rgIE' )         , Nil})
	aadd(aSA1Auto, {"A1_PESSOA", xGetJson( "A1_PESSOA", 'type' )         , Nil})
	aadd(aSA1Auto, {"A1_EMAIL" , xGetJson( "A1_EMAIL" , 'personalEmail' ), Nil})
	aadd(aSA1Auto, {"A1_ZIDATS", xGetJson( "A1_ZIDATS", 'id' )		     , Nil})
	//aadd(aSA1Auto, {"A1_CONTATO", 'INTEGRACAO ATS'						 , Nil})

	//function: Função da pessoa: 1. Consumidor Final / 2. Consultor / 3. Colaborador / 4. Força de Vendas / 5. Distribuidor / 6. Franquia. Tipo: Integer
	//  xGetJson( 'function' )  ???
	aadd(aSA1Auto, {"A1_TIPO"  , xGetJson( "A1_TIPO", 'function' ) 		 , Nil}) //qual propriedade correta ?

	//-------------------------------------------------------------------------------//
	// Grupo de endereços da pessoa, permite o envio de mais de um endereço
	// adrress.type: 1. Residencial / 2. Entrega / 3. Fiscal (PJ) / 4. Alternativo
	// Tipo: Integer
	//-------------------------------------------------------------------------------//
	oAddresses := xGetJson( "A1_END", 'addresses' )

	aadd(aSA1Auto, {"A1_CEP"    , xGetJsonArr( "A1_CEP"    , 'zipCode' , oAddresses , nX )                                                  , Nil})
	aadd(aSA1Auto, {"A1_END"    , xGetJsonArr( "A1_END"    , 'street' , oAddresses , nX ) + ', ' + xGetJsonArr( "A1_END",'number' , oAddresses , nX ), Nil})
	aadd(aSA1Auto, {"A1_COMPLEM", xGetJsonArr( "A1_COMPLEM", 'complement' , oAddresses , nX )                                               , Nil})
	aadd(aSA1Auto, {"A1_BAIRRO" , xGetJsonArr( "A1_BAIRRO" , 'district' , oAddresses , nX )                                                 , Nil})
	//aadd(aSA1Auto, {"A1_MUN"    , xGetJsonArr( "A1_MUN"    , 'city' , oAddresses , nX )                                                     , Nil})
	aadd(aSA1Auto, {"A1_COD_MUN", xGetJsonArr( "A1_COD_MUN", 'A1_COD_MUN' , oAddresses , nX )                                               , Nil})
	aadd(aSA1Auto, {"A1_EST"    , xGetJsonArr( "A1_EST"    , 'state' , oAddresses , nX )                                                    , Nil})

	aadd(aSA1Auto, {"A1_CEPC"   , xGetJsonArr( "A1_CEP"    , 'zipCode' , oAddresses , nX )                                                  , Nil})
	aadd(aSA1Auto, {"A1_ENDCOB" , xGetJsonArr( "A1_END"    , 'street' , oAddresses , nX ) + ', ' + xGetJsonArr( "A1_END",'number' , oAddresses , nX ), Nil})
	//aadd(aSA1Auto, {"A1_COMPLEM", xGetJsonArr( "A1_COMPLEM", 'complement' , oAddresses , nX )                                               , Nil})
	aadd(aSA1Auto, {"A1_BAIRROC", xGetJsonArr( "A1_BAIRRO" , 'district' , oAddresses , nX )                                                 , Nil})
	aadd(aSA1Auto, {"A1_MUNC"   , xGetJsonArr( "A1_MUN"    , 'city' , oAddresses , nX )                                                     , Nil})
	aadd(aSA1Auto, {"A1_COD_MUN", xGetJsonArr( "A1_COD_MUN", 'A1_COD_MUN' , oAddresses , nX )                                               , Nil})
	aadd(aSA1Auto, {"A1_ESTC"   , xGetJsonArr( "A1_EST"    , 'state' , oAddresses , nX )                                                    , Nil})
	//aadd(aSA1Auto, {"A1_PAIS"   , xGetJsonArr( "A1_PAIS"   , 'country' , oAddresses , nX )                                                  , Nil})
	//aadd(aSA1Auto, {"A1_CODPAIS", xGetJsonArr( "A1_PAIS"   , 'country' , oAddresses , nX )                                                  , Nil})

	aadd(aSA1Auto, {"A1_CEPE"   , xGetJsonArr( "A1_CEPE"   , 'zipCode' , oAddresses , nX )                                                  , Nil})
	aadd(aSA1Auto, {"A1_ENDENT" , xGetJsonArr( "A1_ENDENT" , 'street' , oAddresses , nX ) + ', ' + xGetJsonArr( "A1_ENDENT", 'number' , oAddresses , nX ), Nil})
	aadd(aSA1Auto, {"A1_COMPENT", xGetJsonArr( "A1_COMPENT", 'complement' , oAddresses , nX )                                               , Nil})
	aadd(aSA1Auto, {"A1_BAIRROE", xGetJsonArr( "A1_BAIRROE", 'district' , oAddresses , nX )                                                 , Nil})
	aadd(aSA1Auto, {"A1_MUNE"   , xGetJsonArr( "A1_MUNE"   , 'city' , oAddresses , nX )                                                     , Nil})
	//aadd(aSA1Auto, {"A1_CODMUNE", xGetJsonArr( "A1_CODMUNE", 'A1_CODMUNE' , oAddresses , nX )                                               , Nil})
	aadd(aSA1Auto, {"A1_ESTE"   , xGetJsonArr( "A1_ESTE"   , 'state' , oAddresses , nX )                                                    , Nil})
	//-------------------------------------------------------------------------------//
	// Grupo de telefones da pessoa, permite o envio de mais de um telefone
	// phone.type: Tipo de telefone: 1. Residencial / 2. Comercial / 3. Celular
	// Tipo: Integer
	//-------------------------------------------------------------------------------//
	oPhone := xGetJson( "", 'phones' )
	if Len( oPhone ) > 0
		aadd(aSA1Auto, {"A1_DDD"    , substr( xGetJsonArr( "A1_TEL", 'number' , oPhone , 1 ),01,02) , Nil})
		aadd(aSA1Auto, {"A1_TEL"    , substr( xGetJsonArr( "A1_TEL", 'number' , oPhone , 1 ),05,10) , Nil})
	endif

	if oQueue['obj']['pessoaFisica'] != Nil
		aadd(aSA1Auto, {"A1_DTNASC"    , ctod(left(oQueue['obj']['pessoaFisica']['birthDate'],10))  , Nil})
	endif

	//-------------------------------------------------------------------------------//
	// Chamada para cadastrar o cliente.
	//-------------------------------------------------------------------------------//
	aSA1Auto := FWVetByDic( aSA1Auto, 'SA1' )//Função ordenar um vetor conforme o dicionário

	AEVal( aSA1Auto, {|u| u[2] := iif( valtype(u[2]) == "C", PadR( u[2], TamSX3(u[1])[1] ), u[2] )  })
	dbSelectArea("CC2")
	CC2->(dbSetOrder(1))
	CC2->(dbGotop())

	MSExecAuto({|a,b,c| CRMA980(a,b,c)}, aSA1Auto, nOpcAuto )
	If lMsErroAuto
		aErro := GetAutoGRLog()
		VarInfo('erro - execauto' , aErro )
		lRet := .F.
		AEVal( aErro, {|u| AAdd( aLog, u ) })
		AAdd( aLog, Replicate("-", 254) )
	Else
		ConfirmSx8()
		Conout("Cliente incluído com sucesso!")
	EndIf


Return( lRet )


/*/{Protheus.doc} xGetJson
Tratamento para evitar nil no retorno do Json
@type function
@version P12
@author evassaitis
@since 28/01/2021
/*/
Static Function xGetJson( cField, cVarJson )

	Local xValor := ""

	If !( oQueue['obj'][cVarJson] == Nil )
		xValor := oQueue['obj'][cVarJson]
	EndIf

	//----------------------------------------//
	//Regras conforme manual MAZAATS          //
	//5.3 Cadastro de Pessoas (Clientes)      //
	//----------------------------------------//
	If cVarJson == 'cpfCnpj'
		xValor := StrTran( StrTran( StrTran( xValor,'.','' ) , '-' , '' ), '/', '')

	ElseIf cVarJson == 'rgIE'
		xValor := StrTran( StrTran( StrTran( xValor,'.','' ) , '-' , '' ), '/', '')
		
	ElseIf cVarJson == 'type'//type: Tipo de cadastro 1 para pessoa física, 2 para pessoa jurídica. Tipo: Integer (obrigatório)
		xValor := Iif( xValor == 1 , 'F', 'J' )
	
	ElseIf cVarJson == 'gender'//pessoaFisica.gender: Sexo da pessoa: 1. Masculino / 2. Feminino. Tipo: Integer
		xValor := Iif( xValor == 1 , 'M', 'F' )

	ElseIf cVarJson == 'function'//function: Função da pessoa: 1. Consumidor Final / 2. Consultor / 3. Colaborador / 4. Força de Vendas / 5. Distribuidor / 6. Franquia. Tipo: Integer
		xValor := IIf( !empty(xValor) .and. xValor == 2, 'R', 'F')

	EndIf

	//Padrao Protheus - Maiusculo e sem acentos
	xValor := ConvTxt(xValor, cField)

Return( xValor )

/*/{Protheus.doc} xGetJson
Tratamento para Json com SubItens evitar nil no retorno do Json
@type function
@version P12
@author evassaitis
@since 31/01/2021
/*/
Static Function xGetJsonArr( cField, cVarJson, aObj, nX )

	Local xValor := ""
	Local cState
	Local cMunicipio

	//Pais
	DBSelectArea('SYA')
	SYA->(DBSetOrder(2))//YA_FILIAL+YA_DESCR
	//Municipio
	DBSelectArea('CC2')
	CC2->(DBSetOrder(4))//CC2_FILIAL+CC2_EST+CC2_MUN

	If !( aObj[nX, cVarJson]  == Nil )
		xValor := aObj[nX, cVarJson]
	EndIf

	//----------------------------------------//
	// Conversao de Informacoes               //
	//----------------------------------------//
	If cVarJson == 'country' // Retorna codigo do Pais

		If SYA->( DbSeek( xFilial("SYA") + Upper( xValor ) ) )
			xValor := SYA->YA_CODGI
		Else
			xValor := Space( GetSx3Cache("A1_PAIS","X3_TAMANHO") )
		EndIf

	ElseIf cVarJson $ 'A1_COD_MUN|A1_CODMUNE' //Retorna codigo do municipio

		cState     := iIf( !( aObj[nX, 'state' ] == Nil ) , Upper( aObj[nX, 'state' ] ) , '' )
		cMunicipio := iIf( !( aObj[nX, 'city' ] == Nil ) ,  Upper( NoAcento( aObj[nX, 'city' ] ) ) , '' )

		If CC2->( DbSeek( xFilial("CC2") + cState + cMunicipio ) )
			xValor := CC2->CC2_CODMUN
		Else
			xValor := Space( GetSx3Cache("A1_COD_MUN","X3_TAMANHO") )
		EndIf

	EndIf

	//Padrao Protheus - Maiusculo e sem acentos
	xValor := ConvTxt( xValor, cField )

Return( xValor )

Static Function PosCliente( nId , oShip)
    
    local cAlias := GetNextAlias()
    local lRet := .F.
    local cCep := ""  
    local cEnd := "" 
    local cNum := "" 
    local cUf  := ""

    default nId := 0

    if nId <= 0 ; return lRet; endif

    cCep := ConvTxt( oShip['zipCode'], "A1_CEP")
    cEnd := "%'%" + ConvTxt( oShip['street'], "A1_END") + "%'%"
    cNum := "%'%" + ConvTxt( oShip['number'], "A1_END") + "%'%"
    cUf  := ConvTxt( oShip['state'], "A1_EST" )

    beginSQL Alias cAlias
        select R_E_C_N_O_ as A1_RECNO
        from %table:SA1%
        where %notdel% and
            A1_ZIDATS = %exp:nId%
        and A1_EST = %exp:cUF%
        and A1_CEP = %exp:cCep%
        and UPPER(A1_END) like UPPER(%exp:cEnd%)
        and UPPER(A1_END) like UPPER(%exp:cNum%)
    endSQL

    if (cAlias)->(!eof())
        //dbSelectArea("SA1")
        SA1->(dbGoto( (cAlias)->A1_RECNO ) )
        lRet := .T.
    endif

    (cAlias)->(dbCloseArea())

return lRet

Static Function NextLoja( cCodCli )

	local cAlias := GetNextAlias()
	local cRet 	 := "01"

	BeginSQL Alias cAlias 
		select max(A1_LOJA) as A1_LOJA
		from %table:SA1%
		where %notdel%
		and A1_COD = %exp:cCodCli%
	endSQL

	if (cAlias)->(!eof())
		cRet := Soma1( (cAlias)->A1_LOJA )
	endif

	(cAlias)->(dbCloseArea())

return cRet 

static function ConvTxt( cText, cField )
	default cText := ""
	If ValType( cText ) == "C"
		cText := Upper( NoAcento( cText ) )
		cText := PadR( cText, TamSX3( cField ) [1] )
		cText := AllTrim( cText )
		while at("'", cText) > 0
			cText := StrTran(cText,"'", " ")
		enddo
	EndIf
return cText 

Function u_BacaSA1()
local aCli := {}

AAdd( aCli, { 21 , '41685402860' })
AAdd( aCli, { 113, '36886574892' })
AAdd( aCli, { 219, '40211125881' })
AAdd( aCli, { 220, '41667914863' })
AAdd( aCli, { 221, '09791235856' })
AAdd( aCli, { 222, '32514870860' })
AAdd( aCli, { 223, '25761818809' })
AAdd( aCli, { 224, '41999017870' })
AAdd( aCli, { 225, '28866651850' })
AAdd( aCli, { 226, '29679722821' })
AAdd( aCli, { 227, '41075376840' })
AAdd( aCli, { 228, '25447281830' })
AAdd( aCli, { 229, '08154204479' })
AAdd( aCli, { 230, '29661839859' })
AAdd( aCli, { 231, '08214730856' })
AAdd( aCli, { 232, '25205414820' })
AAdd( aCli, { 233, '11935708830' })
AAdd( aCli, { 234, '31838083740' })
AAdd( aCli, { 235, '15750232883' })
AAdd( aCli, { 236, '95099514553' })
AAdd( aCli, { 237, '40921970803' })
AAdd( aCli, { 238, '08111506821' })
AAdd( aCli, { 239, '11801184801' })
AAdd( aCli, { 240, '78958741791' })
AAdd( aCli, { 241, '31206423803' })
AAdd( aCli, { 242, '09667095860' })
AAdd( aCli, { 243, '09372197629' })
AAdd( aCli, { 244, '80532063872' })
AAdd( aCli, { 245, '84214112920' })
AAdd( aCli, { 246, '38720068867' })
AAdd( aCli, { 247, '05214123663' })
AAdd( aCli, { 248, '25144439896' })
AAdd( aCli, { 249, '05698907994' })
AAdd( aCli, { 250, '63053039834' })
AAdd( aCli, { 251, '42073229816' })
AAdd( aCli, { 252, '34467251804' })
AAdd( aCli, { 253, '36719975838' })
AAdd( aCli, { 254, '95707379487' })
AAdd( aCli, { 255, '01817600885' })
AAdd( aCli, { 256, '41734162880' })
AAdd( aCli, { 257, '41391782801' })
AAdd( aCli, { 258, '43251265890' })
AAdd( aCli, { 259, '17387649820' })
AAdd( aCli, { 260, '38775941821' })
AAdd( aCli, { 261, '28293445882' })
AAdd( aCli, { 262, '03620858543' })

dbSelectArea("SA1")
SA1->(dbSetOrder(1))
SA1->(dbGoTop())

While SA1->(!eof())
	if AScan( aCli, {|u| u[1] == SA1->A1_ZIDATS .and. u[2] == alltrim(SA1->A1_CGC) }) <= 0
		reclock("SA1", .F.)
		SA1->(dbDelete())
		SA1->(msUnLock())
	endif
	SA1->(dbSkip())
enddo

return

User Function STPosCliente(uPar1,uPar2)

RETURN(PosCliente(uPar1,uPar2))
