#INCLUDE "PROTHEUS.CH"
#INCLUDE "TOTVS.CH"
#INCLUDE "TOPCONN.CH"

/* {Protheus.doc} CustOP - Programa Desenvolvido Para a Verificação do Custo de PI's da OP.
@author João Pedro Baldasso - @since 17/03/2025 */

User Function MBCustOP()

Local cQuery    := ""              // Variável que Armazenará a Consulta Para Verificação do Apontamento da OP.
Local cAliasQry := GetNextAlias() // Variável que Armazenará à Área que Iremos Trabalhar.
Local cOP       := M->D3_OP      // Varíavel que Armazenará o que o Usuário Digitar no Campo 'Ordem de Produção'.
Local cMsg      := ""           // Varíavel que Armazenará a Mensagem Caso o Erro Exista.
Local lRet      := .T.         // Varíavel que Armazenará se a Transferência da OP Será Realizada ou Não.
Local aArea     := GetArea()

DBSelectArea("SC2") // Selecionando à Área de Trabalho.
DBSetOrder(12)     // Ordenando Pelo Índice da Tabela.

    // Consulta SQL.
    cQuery := "SELECT B2_FILIAL, B2_COD, B2_LOCAL, B2_VATU1 " + CRLF
    cQuery += "FROM " + RetSqlName("SB2") + CRLF
    cQuery += "WHERE B2_FILIAL = '01' " + CRLF
    cQuery += "AND D_E_L_E_T_ <> '*' " + CRLF
    cQuery += "AND B2_LOCAL = '97' " + CRLF
    cQuery += "AND B2_VATU1 <= 0 " + CRLF
    cQuery += "AND B2_COD IN (SELECT G1_COMP FROM SG1010 WHERE G1_FILIAL = '01' AND G1_COD = '" + C2_PRODUTO + "' AND D_E_L_E_T_ <> '*')" + CRLF

    cQuery := ChangeQuery(cQuery) 
        
    DBUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAliasQry,.T.,.T.)
    DBSelectArea(cAliasQry)

    // Adicionando os Componentes em Uma Lista Caso Seja 0 ou Menor.
    While !(cAliasQry)->(Eof())
        cMsg += (cAliasQry)->B2_COD + "        " + AllTrim(Transform((cAliasQry)->B2_VATU1, "@E 999,999,999,999.99" )) + CRLF
        lRet := .F. // Se Houver Registro, Não Poderá Transferir a OP.
        (cAliasQry)->(DBSkip()) // Pula à Cada Registro.
    EndDo // Fechando o Loop While.
    (cAliasQry)->(DBCloseArea()) // Fechando à Área.

    // Se Houver Algum Registro, Exibirá a Mensagem.
    If !Empty(cMsg)//cMsg != ""
        MsgAlert( CRLF + "Os Produtos a seguir estão com o Custo divergente de sua normalidade." ;
        + CRLF + CRLF + cMsg + CRLF + "Essa OP não conseguirá ser transferida até que os Custos sejam normalizados!" ;
        + CRLF ,"Controle de OP MB - Custo Divergente")
    EndIf

RestArea(aArea)

Return(lRet) // Retorna se a Operação de Apontamento da OP Terá a Informação de "Erro" ou Não.
