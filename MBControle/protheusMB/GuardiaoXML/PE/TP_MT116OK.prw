user Function MT116OK()

    Local ExpL1 := PARAMIXB[1]
    Local lRet := .T.

    if ExpL1
        U_FX_ATUSTAT()
    endif

Return lRet
