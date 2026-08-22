User Function MAtsRepQueue( nType ) // 1 - Pedidos 2 - Pessoas/Clientes

    local oATSVD    := MazzaAts():New()
    local oJson     := JsonObject():New()
    local x
    local cMsg

    private aLog := {}
    //default nType := 0

    Do Case 
        Case nType == 1
            cJsonPed := oATSVD:getOrderQueue()
        Case nType == 2
            cJsonPed := oATSVD:getCustomerQueue()
    endCase

    if ( cMsg := oJson:fromJson(cJsonPed)) == Nil

        if nType == 1 
            for x:=1 to len(oJson)
                if oJson[x]['actionType'] != "I" .OR. oJson[x]['object']['status'] != 2
                    loop
                endif

                AAdd( aLog, "")
                AAdd( aLog, Replicate('-', 254))
                AAdd( aLog, "Pedido ATSVD Id: " + Strzero(oJson[x]['object']['idOrder'], 6) + '  -  ' + oJson[x]['object']['orderDate'])
            next x
        endif

        if nType == 2 
            /*for x:=1 to len(oJson)
                if oJson[x]['actionType'] != "I" .OR. oJson[x]['object']['status'] != 2
                    loop
                endif

                AAdd( aLog, "")
                AAdd( aLog, Replicate('-', 254))
                AAdd( aLog, "Pedido ATSVD Id: " + oJson[x]['object']['idOrder'] + '  -  ' + oJson[x]['object']['orderDate'])
            next x*/
        endif

        u_fPrintLog( aLog )
    else 
        Help(,, "API Error",, cMsg)
    endif

return 

