#include 'totvs.ch'

User Function MAtsUpdEst(oSay)

    local aArea     := GetArea()
    local oATSVD    := MazzaAts():New()
    local nProd     := 0


    if ValType(oATSVD) != "O" ; return ; endif

    dbSelectArea("SB1")
    SB1->(dbSetOrder(1))
    SET FILTER TO SB1->B1_TIPO == 'ME' .AND. SB1->B1_MSBLQL != '1' //.AND. alltrim(SB1->B1_COD) == '0010030'
    SB1->(dbGotop())

    While SB1->(!eof())

        oSay:cCaption :=  "Produto: " + SB1->B1_COD 
        ProcessMessage()
        
        oATSVD:setEstoque(SB1->(Recno()))
        nProd++

        SB1->(dbSkip())

    endDo

    SET FILTER TO

    restArea( aArea )

    Aviso("Integ.Produtos ATSVD", "Estoque de produtos atualizados: " + Strzero(nProd), {"Fechar"})

return
