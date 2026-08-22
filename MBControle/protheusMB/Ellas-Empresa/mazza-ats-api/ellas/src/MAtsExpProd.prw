#include 'totvs.ch'
#include "tbiconn.ch"

User Function MAtsExpProd(oSay)

    local aArea     := GetArea()
    local oATSVD    := MazzaAts():New()
    local nProd     := 0

    if ValType(oATSVD) != "O" ; return ; endif

    dbSelectArea("SB1")
    SB1->(dbSetOrder(1))
    SET FILTER TO SB1->B1_TIPO == 'ME' .AND. SB1->B1_MSBLQL != '1'
    SB1->(dbGotop())

    While SB1->(!eof())

        fLogMsg( oSay ,"Produto: " + SB1->B1_COD )
        
        if oATSVD:setProduto(SB1->(Recno()))
            RecLock("SB1", .F.)
            SB1->B1_INTEG := '1'
            SB1->(MsUnLock())
            nProd ++

            oATSVD:setEstoque(SB1->(Recno()))

        endif

        SB1->(dbSkip())

    endDo

    SET FILTER TO

    restArea( aArea )

    if !isBlind()
        Aviso("Integ.Produtos ATSVD", "Produtos integrados: " + Strzero(nProd), {"Fechar"})
    endif

return

static function fLogMsg( oSay , cMsg )
    if !isBlind()
        oSay:cCaption := cMsg
    else
        conout(cMsg)
    endif
return

Function u_SchExpProd()

    PREPARE ENVIRONMENT EMPRESA '06' FILIAL '01' MODULO 'FAT'
        u_MAtsExpProd()
    RESET ENVIRONMENT
return

