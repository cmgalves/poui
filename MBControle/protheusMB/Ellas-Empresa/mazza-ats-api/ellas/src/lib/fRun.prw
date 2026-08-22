#include 'protheus.ch'
user function fRunFunc()

    local aParamBox := {}
    Local aRet := {}

    AADD(aParamBox,{1,"Função a executar",Space(254),"","","","",100,.T.})
    
    If FWIsAdmin() .and. ParamBox(aParamBox,"Executar Função:",@aRet)                   
        & (cValToChar(aRet[1]))
    Endif

return

/*user function afterlogin()

    SetKey( K_SH_F11 , { || u_fRunFunc() } )

return*/
