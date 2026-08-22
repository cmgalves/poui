#Include 'Protheus.ch'


User Function MT103EXC()

    if existblock("FX_EXCZXF") .and. alltrim(cEspecie) == "CTE"
        U_FX_EXCZXF()
    endif

Return
