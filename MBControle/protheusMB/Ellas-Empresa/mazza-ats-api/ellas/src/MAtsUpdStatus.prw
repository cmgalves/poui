#include 'totvs.ch'

User Function MAtsUpdStatus()

    local aArea     := GetArea()
    local cAlias    := GetNextAlias()
    local oATSVD    := MazzaAts():New()
    local oJson     := JsonObject():New()
    local nStatus   := 0

    beginSQL Alias cAlias
        SELECT 
            D.R_E_C_N_O_ as F2_RECNO, 
            F2_XEMBARQ, 
            C5_ZIDATS
        FROM %table:SD2% A
        INNER JOIN %table:SC9% B
            ON  B.%notdel%
            AND A.D2_FILIAL = B.C9_FILIAL
            AND A.D2_SERIE = B.C9_SERIENF
            AND A.D2_DOC = B.C9_NFISCAL
            AND A.D2_CLIENTE = B.C9_CLIENTE
            AND A.D2_LOJA = B.C9_LOJA
        INNER JOIN %table:SC5% C
            ON  C.%notdel%
            AND B.C9_FILIAL = C.C5_FILIAL
            AND B.C9_PEDIDO = C.C5_NUM
            AND B.C9_CLIENTE = C.C5_CLIENT
            AND B.C9_LOJA = C.C5_LOJACLI
            AND C.C5_ZIDATS > 0
        INNER JOIN %table:SF2% D
            ON  D.%notdel%
            AND A.D2_FILIAL = D.F2_FILIAL
            AND A.D2_DOC = D.F2_DOC
            AND A.D2_SERIE = D.F2_SERIE
            AND A.D2_CLIENTE = D.F2_CLIENTE
            AND A.D2_LOJA = D.F2_LOJA
            AND D.F2_HAWB = ''
        WHERE   A.%notdel%
            AND A.D2_FILIAL = %xFilial:SD2%
        GROUP BY
            D.R_E_C_N_O_, 
            D.F2_XEMBARQ, 
            C.C5_ZIDATS
    endSQL

    dbSelectArea("SF2")
    SF2->(dbSetOrder(1))

    while (cAlias)->(!eof())
        SF2->(dbGoTo( (cAlias)->F2_RECNO ))
        Do Case 
            Case empty(SF2->F2_XEMBARQ)
                nStatus := 5
            Case SF2->F2_XEMBARQ == "T"
                nStatus := 6
            Case SF2->F2_XEMBARQ == "R"
                nStatus := 7
        EndCase
        if nStatus > 0
            oJson['idOrder'] := (cAlias)->C5_ZIDATS
            oJson['status'] := nStatus
            if oATSVD:setStatusOrder(oJson)
                recLock("SF2", .F.)
                SF2->F2_HAWB := '0'
                SF2->(msUnLock())
            endif
        endif

        (cAlias)->(dbSkip())
    endDo

    FreeObj(oATSVD)
    FreeObj(oJson)

    RestArea(aArea)

Return
