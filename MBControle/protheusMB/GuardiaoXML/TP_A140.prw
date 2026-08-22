User Function A140Exc()

Local LRet := .T.

    if existblock("FX_ATUSTAT")
     U_FX_ATUSTAT()
    endif

    if existblock("FX_EXCZXF") .and.  alltrim(cEspecie) == "CTE"
        U_FX_EXCZXF()
    endif

Return Lret
