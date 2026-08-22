#include 'totvs.ch'
#include "topconn.ch"

User Function MBschd01()
Local cQry      := ''
Local cAlias    := ''
Local cFilSB1   := ''

RpcSetEnv( '01', '01', 'Nata', '147852', 'FAT')

cFilSB1   := fwFilial('SB1')

//cQry    := 'SELECT B2_COD, SUM( B2_QATU - Vendido) SALDO FROM vCOM_QUEIMA202202 GROUP BY B2_COD'
cQry    := 'SELECT * FROM vCOM_VER_CLASS_PRODUTO ORDER BY B1_COD'

cAlias  := GetNextAlias()

Tcquery cQry Alias (cAlias) new

SB1->( DbSetOrder(1))

Do While ! (cAlias)->(Eof())

    SB1->( DbSeek( cFilSB1 + (cAlias)->B1_COD))
/*
    If SB1->B1_MSBLQL = '1'

        RecLock("SB1", .f.)
            SB1->B1_MSBLQL  := '2'
        MsUnlock()

        conout("MBSCHD01 --> Produto " + (cAlias)->B2_COD + ' alterado para ativo')

    Endif
*/
//    If (cAlias)->SALDO <= 0
    
//        If SB1->B1_ZFORLIN <> '1'    //1=Fora de Linha;2=Normal;3=Especial;4=Ponta de Estoque;5=Promocao;6=Lancamento
            RecLock("SB1", .f.)
                SB1->B1_ZFORLIN := '1'
            MsUnlock()
            conout("MBSCHD01 --> Produto " + (cAlias)->B1_COD + ' alterado para fora de linha')            
//        ENDIF
/*
        conout("MBSCHD01 --> Produto " + (cAlias)->B2_COD + ' sem saldo')            

    ELSE

        If SB1->B1_ZFORLIN <> '4'    //1=Fora de Linha;2=Normal;3=Especial;4=Ponta de Estoque;5=Promocao;6=Lancamento
            RecLock("SB1", .f.)
                SB1->B1_ZFORLIN := '4'
            MsUnlock()
            conout("MBSCHD01 --> Produto " + (cAlias)->B2_COD + ' alterado para ponta de estoque')            
        ENDIF

        conout("MBSCHD01 --> Produto " + (cAlias)->B2_COD + ' com Saldo')

    EndIf
*/
    (cAlias)->(DBSKIP())

ENDDO

(cAlias)->(DBCLOSEAREA())

Return .t.
