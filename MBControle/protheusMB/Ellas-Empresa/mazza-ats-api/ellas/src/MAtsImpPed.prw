#include "totvs.ch"
#include "tbiconn.ch"

user function MAtsImpPed(oSay)
    
    local oATSVD    := MazzaAts():New()
    local oPedido   := JSONObject():New()
    local aCabec    := {}
    local aItens    := {}
    local alinha    := {}
    local lRet	    := .T.
    local cJsonPed  := ""
    local cError    := ""
    local i, j, k
    local nTotalPed
    local cCondPagAv  := GetNewPar("MZ_CPAGAV", "D01" )
    local cCondPagPr  := GetNewPar("MZ_CPAGPR", "D14" )
    //local aCabLog   := {"Ped.ATSVD  Ped.TOTVS  Doc.           Cliente"}
    local cSerie    := PadR( AllTrim ( GetNewPar('MZ_SERNFE', "  1") ), TamSX3("F2_SERIE")[1] )
    local aAreaC5   := {}
    local cLog      := ""
    local cProduto  := ""
    local nPrcBonif := 0
    local oDelQueue := {}
    local nRole     := 0

    private aLog      := {}
    private lMsErroAuto     := .F.
    private lAutoErrNoFile  := .T.
    private lMsHelpAuto     := .T.
    private __LOCALDRIVE

    fLogMsg( oSay ,"Captando novos clientes - ATSVD ...")
    u_MAtsImpCli( aLog )

    fLogMsg( oSay ,"Captando pedidos - ATSVD ...")
    //ProcessMessage()

    dbSelectArea("SA4")
    SA4->(DbOrderNickName("NREDUZ")) //A4_FILIAL+A4_NREDUZ 

    dbSelectArea("SB1")
    SB1->(dbSetOrder(1))

    cJsonPed := oATSVD:getOrderQueue()

    //FWJsonDeserialize( cJsonPed, @oPedido )
    oPedido:fromJson(cJsonPed)

    for i:=1 to len(oPedido)
        fLogMsg( oSay ,"Processando fila de pedidos - " + Strzero( oPedido[i]['idQueue'], 4))

        cLog := ""
        
        if oPedido[i]['actionType'] != "I" .OR. oPedido[i]['object']['status'] != 2 
            if oPedido[i]['idQueue'] != GetNewPar("MZ_IDQUEUE", 0)
                loop
            endif
        endif

        if fOrdExists( oPedido[i]['object']['idOrder'] ) 
            oDelQueue := JsonObject():New()
            oDelQueue['idQueue'] := oPedido[i]['idQueue']
            oATSVD:delOrderQueue( FWJsonSerialize(oDelQueue) )
            loop
        endif

        aCabec := {}
        aItens := {}
        nTotalPed := 0

        if ! U_STPosCliente(oPedido[i]['object']['customer']['id'], oPedido[i]['object']['shipping']['address'])
            AAdd( aLog , Strzero(oPedido[i]['object']['idOrder'], TamSX3("C5_NUM")[1]) + Space(5) +;
                         Strzero(oPedido[i]['object']['customer']['id'], TamSX3("A1_COD")[1])+ Space(5) +;
                         "Cliente nao identificado" )
            loop
        endif 

        cCondPag := iif( oPedido[i]['object']['billing'][1]['paymentForm'] != 2, cCondPagAv, cCondPagPr )

        aadd(aCabec,{"C5_TIPO"		, "N"									,Nil})
        aadd(aCabec,{"C5_CLIENTE"	, SA1->A1_COD                   		,Nil})
        aadd(aCabec,{"C5_LOJACLI"	, SA1->A1_LOJA                  		,Nil})
        aadd(aCabec,{"C5_CLIENT"	, SA1->A1_COD                   		,Nil})
        aadd(aCabec,{"C5_LOJAENT"	, SA1->A1_LOJA                  		,Nil})
        aadd(aCabec,{"C5_NOMCLI"	, SA1->A1_NOME							,Nil})
        aadd(aCabec,{"C5_CONDPAG"	, cCondPag                         		,Nil})
        aadd(aCabec,{"C5_ZIDATS"	, oPedido[i]['object']['idOrder']       ,Nil})
        aadd(aCabec,{"C5_ZROLEAT"	, cvaltochar(oPedido[i]['object']['role'])       ,Nil})
        aadd(aCabec,{"C5_INDPRES"	, '0'                            		,Nil})

        aadd(aCabec,{"C5_ZPAYFOR"	,  oPedido[i]['object']['billing'][1]['paymentForm']    ,Nil})
        if oPedido[i]['object']['billing'][1]['paymentBrand'] != Nil
            aadd(aCabec,{"C5_ZPAYBRA"	,  oPedido[i]['object']['billing'][1]['paymentBrand']   ,Nil})
        endif
        aadd(aCabec,{"C5_ZPAYPAR"	,  oPedido[i]['object']['billing'][1]['installments']   ,Nil})
        if oPedido[i]['object']['billing'][1]:hasProperty('paymentTaxes')
            aadd(aCabec,{"C5_ZPAYTAX"	,  oPedido[i]['object']['billing'][1]['paymentTaxes']   ,Nil})
        endif
        if oPedido[i]['object']['billing'][1]:hasProperty('authorizationCode')
            aadd(aCabec,{"C5_ZPAYAUT"	,  oPedido[i]['object']['billing'][1]['authorizationCode']   ,Nil})
        endif
        
        aadd(aCabec,{"C5_ZATSVD"	,  FWJsonSerialize(oPedido[i])   ,Nil})

        SA4->(DbOrderNickName("NREDUZ")) //A4_FILIAL+A4_NREDUZ 
        SA4->(dbGotop())
        if SA4->( dbSeek( xFilial("SA4") + UPPER(oPedido[i]['object']['shipping']['name']) ))
            aadd(aCabec,{"C5_TRANSP"	, SA4->A4_COD                            		,Nil})
        endif
        if oPedido[i]['object']['shipping']['value'] > 0 
            aadd(aCabec,{"C5_TPFRETE"	, 'F' 	,Nil})
            aadd(aCabec,{"C5_FRETE"	    , oPedido[i]['object']['shipping']['value'] 	,Nil})
        endif

        SA4->(dbSetOrder(1))
        /*
        E-commerce, você quer dizer o consumidor final (compra na loja dos revendedores): esta informação você localiza na API 
        de pedidos pelo campo “function” código 1 ou “role” código 8;
        As E-Lovers pelo campo “role” código 1;
        B’Ellas pelo campo “role” códigos 2, 3 e 4;
        L’Ellas pelo campo “role” códigos 5, 6 e 7.

        Receita de vendas E-lover: 01.02.03.001
        Receita de vendas Consumidor: 01.01.03.001
        Receita de venda VD Tradicional( revenda):01.03.03.001
        */

        nRole := oPedido[i]['object']['role']
        aadd(aCabec,{"C5_TIPOCLI"	, iif( nRole == 1 .or. nRole == 8, "F", "R")	, Nil})
        Do Case 
            Case nRole == 1
                aadd(aCabec,{"C5_NATUREZ"	, 'RECRBV003'                     		,Nil})
                cCCusto := "10203001"
            Case nRole >= 2 .and. nRole <= 7
                aadd(aCabec,{"C5_NATUREZ"	, 'RECRBV002'                     		,Nil})
                cCCusto := "10303001"
            OtherWise
                aadd(aCabec,{"C5_NATUREZ"	, 'RECRBV001'                          	,Nil})
                cCCusto := "10103001"
        endCase
        /*
        Consultor > Pessoa Física > C5_TIPOCLI = Revendedor 
        Consumidor Final > Pessoa Física > C5_TIPOCLI = Consumidor Final
        */

        for j:=1 to len(oPedido[i]['object']['items'])        
        
            if len(oPedido[i]['object']['items'][j]['kitComponents']) > 0

                for k:=1 to len(oPedido[i]['object']['items'][j]['kitComponents'])
                    
                    cProduto := oPedido[i]['object']['items'][j]['kitComponents'][k]['skuCode']
                    SB1->(dbGotop())
                    SB1->( dbSeek( xFilial("SB1") + cProduto ) )

                    aLinha := {}
                    aadd(aLinha,{"C6_ITEM"			, StrZero(len(aItens)+1, TamSX3("C6_ITEM")[1])  					        ,Nil})
                    aadd(aLinha,{"C6_PRODUTO"		, oPedido[i]['object']['items'][j]['kitComponents'][k]['skuCode']           ,Nil})
                    aadd(aLinha,{"C6_QTDVEN"		, Round( oPedido[i]['object']['items'][j]['kitComponents'][k]['quantity'], TamSX3("C6_QTDVEN")[2])	,Nil})
                    if oPedido[i]['object']['items'][j]['type'] != 3
                        aadd(aLinha,{"C6_PRCVEN"		, Round( oPedido[i]['object']['items'][j]['kitComponents'][k]['value']   , TamSX3("C6_PRCVEN")[2]) ,Nil})
                    else
                        nPrcBonif := fGetPrcVen( GetNewPar("MZ_TABPREC", "002") ,cProduto )
                        aadd(aLinha,{"C6_PRCVEN"		, nPrcBonif, Nil})
                    endif
                    aadd(aLinha,{"C6_OPER"		, iif( oPedido[i]['object']['items'][j]['type'] != 3, "01", "02")          ,Nil})

                    aadd(aLinha,{"C6_ZVALCAT"		, Round( oPedido[i]['object']['items'][j]['kitComponents'][k]['catalogValue']       , TamSX3("C6_ZVALCAT")[2])           ,Nil})
                    aadd(aLinha,{"C6_ZVALCOM"		, Round( oPedido[i]['object']['items'][j]['kitComponents'][k]['comissionValue']     , TamSX3("C6_ZVALCOM")[2])           ,Nil})
                    aadd(aLinha,{"C6_ZVALCON"		, Round( oPedido[i]['object']['items'][j]['kitComponents'][k]['consultantValue']    , TamSX3("C6_ZVALCON")[2])           ,Nil})
                    aadd(aLinha,{"C6_ZVALDES"		, Round( oPedido[i]['object']['items'][j]['kitComponents'][k]['discountValue']      , TamSX3("C6_ZVALDES")[2])           ,Nil})
                    aadd(aLinha,{"C6_PEDCLI"	    , Alltrim(cValToChar(oPedido[i]['object']['idOrder']))                   ,Nil})
                    aadd(aLinha,{"C6_CCUSTO"	    , cCCusto                   ,Nil})
                
                    aadd( aItens, aLinha)

                next k
            
            else
                cProduto := oPedido[i]['object']['items'][j]['skuCode']
                SB1->(dbGotop())
                SB1->( dbSeek( xFilial("SB1") + cProduto ) )

                aLinha := {}
                aadd(aLinha,{"C6_ITEM"			, StrZero(len(aItens)+1, TamSX3("C6_ITEM")[1])  					                ,Nil})
                //aadd(aLinha,{"C6_LOCAL"		    , "01"                        				                                        ,Nil})
                aadd(aLinha,{"C6_PRODUTO"		, oPedido[i]['object']['items'][j]['skuCode']                                       ,Nil})
                aadd(aLinha,{"C6_QTDVEN"		, Round( oPedido[i]['object']['items'][j]['quantity'], TamSX3("C6_QTDVEN")[2])	    ,Nil})
                if oPedido[i]['object']['items'][j]['type'] != 3
                    aadd(aLinha,{"C6_PRCVEN"		, Round( oPedido[i]['object']['items'][j]['value'], TamSX3("C6_PRCVEN")[2])         ,Nil})
                else
                    nPrcBonif := fGetPrcVen( GetNewPar("MZ_TABPREC", "002") ,cProduto )
                    aadd(aLinha,{"C6_PRCVEN"		, nPrcBonif         ,Nil})
                endif
                aadd(aLinha,{"C6_ZVALCAT"		, Round( oPedido[i]['object']['items'][j]['catalogValue']       , TamSX3("C6_ZVALCAT")[2])           ,Nil})
                aadd(aLinha,{"C6_ZVALCON"		, Round( oPedido[i]['object']['items'][j]['consultantValue']    , TamSX3("C6_ZVALCON")[2])           ,Nil})
                if oPedido[i]['object']['items'][j]['comissionValue'] > 0
                    aadd(aLinha,{"C6_ZVALCOM"		, Round( oPedido[i]['object']['items'][j]['comissionValue']     , TamSX3("C6_ZVALCOM")[2])           ,Nil})
                endif
                if oPedido[i]['object']['items'][j]['discount'] > 0 
                    aadd(aLinha,{"C6_ZVALDES"		, Round( oPedido[i]['object']['items'][j]['discount']      , TamSX3("C6_ZVALDES")[2])           ,Nil})
                endif

                aadd(aLinha,{"C6_OPER"		    , iif( oPedido[i]['object']['items'][j]['type'] != 3, "01", "02")                   ,Nil})
                aadd(aLinha,{"C6_PEDCLI"	    , Alltrim(cValToChar(oPedido[i]['object']['idOrder']))                   ,Nil})
                aadd(aLinha,{"C6_CCUSTO"	    , cCCusto                   ,Nil})

                aadd( aItens, aLinha)   

            endif

        next j
        
        aCabec := FWVetByDic ( aCabec, "SC5", .F. )
        aItens := FWVetByDic ( aItens, "SC6", .T. )
        MSExecAuto( {|x,y,z|  MATA410(x,y,z) }, aCabec, aItens, 3 )
        If lMsErroAuto
            aErro := GetAutoGRLog()
            VarInfo('erro - execauto' , aErro )
            AEVal(aErro, {|u| cError += AllTrim(cValToChar(u)) + ' - ' })
            lRet := .F.
            AAdd( aLog, Replicate("-", 254) )
            AAdd( aLog, "Pedido ATSVD Id: " + Strzero(oPedido[i]['object']['idOrder'], TamSX3("C5_NUM")[1]) + ' *** ERROR *** ')
            AEVal( aErro, {|u| AAdd( aLog, u ) })
        Else
            oDelQueue := JsonObject():New()
            oDelQueue['idQueue'] := oPedido[i]['idQueue']
            oATSVD:delOrderQueue( FWJsonSerialize(oDelQueue) )
            AAdd( aLog, Replicate("-", 254))
            AAdd( aLog, "Pedido ATSVD Id: " + Strzero(SC5->C5_ZIDATS, TamSX3("C5_NUM")[1]) )
            AAdd( aLog, "Pedido TOTVS:    " + SC5->C5_NUM  )
            AAdd( aLog, "Cliente:         " + SA1->A1_COD + "-" + SA1->A1_LOJA + " " + SA1->A1_NOME )

            if GetNewPar("MZ_AUTOFAT", .F.)
                aAreaC5 := SC5->(GetArea())
                SC6->(dbGoTop())
                if SC6->(dbSeek( xFilial("SC6") + SC5->C5_NUM ))
                    while ( SC5->(C5_FILIAL+C5_NUM) == SC6->(C6_FILIAL+C6_NUM) )
                        aArea := { SC5->(GetArea()), SC6->(GetArea()) } 
                        MaLibDoFat(SC6->(RecNo()),SC6->C6_QTDVEN,.F.,.F.,.T.,.T.,.F.,.F.)
                        RestArea(aArea[1])
                        RestArea(aArea[2])
                        SC6->(dbSkip())
                    enddo
                    MaLiberOk({SC5->C5_NUM},.F.)
                else
                    AAdd( aLog, "Erro:             NAO FOI POSSIVEL LIBERAR O PEDIDO"  )
                    loop
                endif

                restArea(aAreaC5)

                oNF := NFSaida():New()
                oNF:SetDocumento( xFilial("SC5"), SC5->C5_NUM, cSerie, SC5->C5_CLIENT, SC5->C5_LOJACLI, dDataBase )
                oNF:GeraNF()
                cLog += PadR(cSerie, tamSX3("F2_SERIE")[1]) + "-" + cValTochar(oNF:GetDocumento())
                cDoc := oNF:GetDocumento()
                AAdd( aLog, "Doc.NF :         " + cSerie + '-' + cDoc )
            endif

            lRet := .T. 
        EndIf
    next i

    FreeObj(oATSVD)
    FreeObj(oPedido)

    //fMakeLog({aLog}, aCabLog,,,OemToAnsi("Integracao - ATSVD"),OemToAnsi("Import. Pedidos ATSVD"),"M","P",,.F.)
    if len(aLog) > 0 
        u_fPrintLog(aLog, 'Importação de pedidos ATSVD - ' + FWTimeStamp(2) )
    endif

return lRet


/*Static Function PosVendedor( nId )
    
    local cAlias := GetNextAlias()
    local lRet := .F.
    default nId := 0

    if nId <= 0 ; return lRet; endif

    beginSQL Alias cAlias
        select R_E_C_N_O_ as A3_RECNO
        from %table:SA3%
        where %notdel% and
            A3_ZIDATS = %exp:nId%
    endSQL

    if (cAlias)->(!eof())
        dbSelectArea("SA3")
        SA3->(dbGoto( (cAlias)->A3_RECNO ) )
        lRet := .T.
    endif

    (cAlias)->(dbCloseArea())

return lRet

Static Function PosCondPg( nId )
    
    local cAlias := GetNextAlias()
    local lRet := .F.
    default nId := 0

    if nId <= 0 ; return lRet; endif

    beginSQL Alias cAlias
        select R_E_C_N_O_ as E4_RECNO
        from %table:SE4%
        where %notdel% and
            E4_ZIDATS = %exp:nId%
    endSQL

    if (cAlias)->(!eof())
        dbSelectArea("SE4")
        SE4->(dbGoto( (cAlias)->E4_RECNO ) )
        lRet := .T.
    endif

    (cAlias)->(dbCloseArea())

return lRet
*/


Static Function fGetPrcVen( cTab, cProd )

    local cAlias := GetNextAlias()
    local nRet := 0

    default cTab := ""
    default cProd := ""

    beginSQL Alias cAlias 
		SELECT
			DA1_PRCVEN
		FROM %table:SB1% SB1
			LEFT JOIN	%table:DA1% DA1
		ON	DA1.DA1_FILIAL	= %xFilial:DA1%
			AND DA1.DA1_CODTAB = %exp:cTab%
			AND	DA1.DA1_CODPRO = SB1.B1_COD
			AND DA1.DA1_DATVIG <= %exp:dDataBase%
			AND	NOT EXISTS (
							SELECT
										DA1_02.DA1_FILIAL
							FROM
									%table:DA1% DA1_02
							WHERE
									DA1_02.DA1_FILIAL	= DA1.DA1_FILIAL
							AND		DA1_02.DA1_CODTAB	= DA1.DA1_CODTAB
							AND		DA1_02.DA1_CODPRO	= DA1.DA1_CODPRO
							AND		DA1_02.DA1_DATVIG	> DA1.DA1_DATVIG
							AND		DA1_02.DA1_DATVIG	<= %exp:dDataBase%
							AND		DA1_02.%notdel%)
			AND DA1.%notdel%	
			WHERE
			SB1.%notdel%
   		    AND SB1.B1_FILIAL = %xFilial:SB1%
            AND SB1.B1_COD = %exp:cProd%
    endSQL

    if (cAlias)->(!eof())
        nRet := (cAlias)->DA1_PRCVEN
    endif

    (cAlias)->(dbCloseArea())

return nRet 

Static Function fOrdExists( nId )

    local cAlias := GetNextAlias()
    local lRet := .F.

    beginSQL Alias cAlias
        select R_E_C_N_O_ as C5_RECNO
        from %table:SC5%
        where %notdel%
        and C5_ZIDATS = %exp:nId%
    endSQL

    if (cAlias)->(!eof())
        SC5->( dbGoTo( (cAlias)->C5_RECNO ) )
        lRet := .T.
    endif

    (cAlias)->(dbCloseArea())

return lRet

// /jonathan redua sap b1
static function fLogMsg( oSay , cMsg )
    if !isBlind()
        oSay:cCaption := cMsg
    else
        conout(cMsg)
    endif
return

User Function SchImpPedAts()

    PREPARE ENVIRONMENT EMPRESA '06' FILIAL '01' MODULO 'FAT'
        u_MAtsImpPed()
        u_MAtsUpdStatus()
    RESET ENVIRONMENT
return

