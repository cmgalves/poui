#INCLUDE 'TOTVS.CH'
#INCLUDE 'TOPCONN.CH'

User Function MBGrVerb()

    Local aArea   := FWGetArea()

    Local dDtHoje := Date()
    Local cMesExt := ''

    cMesExt := MesExtenso(dDtHoje) // Pega o Nome do Mês Atual.

    IF MsgYesNo('Deseja Realizar a Geração de Verbas para o Mês de : ' + cMesExt + ' ?', 'Verbas - Plásticos MB')

        FWMsgRun(NIL, { || AtlzaZZ6()},    'Processando...', 'Verificando Transações de Verbas...') // Função Para Atualizar a ZZ6. (Histórico de Transações - Verbas).

        FWMsgRun(NIL, { || AtlzaZZ9()},    'Processando...', 'Gerando Verbas - Gerentes...')        // Função Para Atualizar a ZZ9. (Verbas Geradas - Gerente Representantes).

        FWMsgRun(NIL, { || AtlzaZZ8()},    'Processando...', 'Gerando Verbas - Representantes...')  // Função Para Atualizar a ZZ8. (Verbas Geradas - Representantes).

        FWMsgRun(NIL, { || EstornoZZ6()},  'Processando...', 'Verificando Descontos de Verbas...')  // Função Para Adicionar Registros na ZZ6 e Estornar / Descontar as Verbas Geradas - Representantes e Gerentes.

        FWMsgRun(NIL, { || AtlzaVerbas()}, 'Processando...', 'Atualizando Verbas...')               // Função Para Atualizar Saldos com Base em Transferências de Verbas vindas do Guarani AFV. 

        FWAlertSuccess('Verbas Geradas / Atualizadas com Sucesso.','Verba - Plásticos MB')
    Else
        Final('Saindo da Tela de Geração de Verbas...')
    EndIF
 
    FWRestArea(aArea)

Return()

Static Function AtlzaZZ6()

    Local aArea     := FWGetArea()
    Local cQuery    := ''
    Local cAliasQry := ''
    Local cTPMovi   := '1'
    Local nAtual    := 0

    cQuery := " SELECT "                                                                                                            + CRLF
    cQuery += "    SC5.C5_FILIAL                  AS FILIAL, "                                                                      + CRLF
    cQuery += "    SC5.C5_NUM                     AS N_PEDIDO, "                                                                    + CRLF
    cQuery += "    SC5.C5_TABELA                  AS TABELA_PRECO, "                                                                + CRLF
    cQuery += "    SC5.C5_CLIENT + SC5.C5_LOJACLI AS CLIENTE, "                                                                     + CRLF
    cQuery += "    SA1.A1_NOME                    AS NOME_CLIENTE, "                                                                + CRLF
    cQuery += "    SC5.C5_VEND1                   AS REPRESENTANTE, "                                                               + CRLF
    cQuery += "    SC5.C5_VEND2                   AS GERENTE_REP, "                                                                 + CRLF
    cQuery += "    SC5.C5_VEND4                   AS GERENTE_MASTER,"                                                               + CRLF
    cQuery += "    SF2.F2_BASEICM                 AS VALOR_PEDIDO, "                                                                + CRLF

    cQuery += "    CASE "                                                                                                           + CRLF
    cQuery += "        WHEN SF2.F2_BASEICM < 2000  THEN 0 "                                                                         + CRLF
    cQuery += "        WHEN SF2.F2_BASEICM < 4000  THEN " + cValToChar(SuperGetMV('MV_XDSCINI',.F.,''))                             + CRLF
    cQuery += "        WHEN SF2.F2_BASEICM < 15000 THEN " + cValToChar(SuperGetMV('MV_XDSCMEI',.F.,''))                             + CRLF
    cQuery += "        ELSE                             " + cValToChar(SuperGetMV('MV_XDSCFIN',.F.,''))                             + CRLF
    cQuery += "    END AS DESC_MAX_PCT, "                                                                                           + CRLF

    cQuery += "    ZB5.ZB5_XDESC AS DESC_REP_PCT, "                                                                                 + CRLF
    cQuery += "    ROUND(SF2.F2_BASEICM * ZB5.ZB5_XDESC / 100, 2) AS VALOR_DESC_R, "                                                + CRLF

    cQuery += "CASE "                                                                                                               + CRLF
    cQuery += "    WHEN ROUND(SF2.F2_BASEICM * ( "                                                                                  + CRLF
    cQuery += "        CASE "                                                                                                       + CRLF
    cQuery += "            WHEN SF2.F2_BASEICM < 2000 THEN 0 "                                                                      + CRLF
    cQuery += "            WHEN SF2.F2_BASEICM < 4000 THEN   " + cValToChar(SuperGetMV('MV_XDSCINI' ,.F.,''))                       + CRLF
    cQuery += "            WHEN SF2.F2_BASEICM < 15000 THEN  " + cValToChar(SuperGetMV('MV_XDSCMEI',.F.,''))                        + CRLF
    cQuery += "            ELSE " + cValToChar(SuperGetMV('MV_XDSCFIN', .F., ''))                                                   + CRLF
    cQuery += "        END "                                                                                                        + CRLF
    cQuery += "    ) / 100, 2) - ROUND(SF2.F2_BASEICM * ZB5.ZB5_XDESC / 100, 2) < 0 THEN 0 "                                        + CRLF
    cQuery += "    ELSE ROUND( ( "                                                                                                  + CRLF
    cQuery += "        ROUND(SF2.F2_BASEICM * ( "                                                                                   + CRLF
    cQuery += "            CASE "                                                                                                   + CRLF
    cQuery += "                WHEN SF2.F2_BASEICM < 2000 THEN 0 "                                                                  + CRLF
    cQuery += "                WHEN SF2.F2_BASEICM < 4000 THEN   " + cValToChar(SuperGetMV('MV_XDSCINI' ,.F.,''))                   + CRLF
    cQuery += "                WHEN SF2.F2_BASEICM < 15000 THEN  " + cValToChar(SuperGetMV('MV_XDSCMEI',.F.,''))                    + CRLF
    cQuery += "                ELSE " + cValToChar(SuperGetMV('MV_XDSCFIN', .F., ''))                                               + CRLF
    cQuery += "            END "                                                                                                    + CRLF
    cQuery += "        ) / 100, 2) - ROUND(SF2.F2_BASEICM * ZB5.ZB5_XDESC / 100, 2) ) / "                                           + CRLF
    cQuery +=  cValToChar(SuperGetMV('MV_XVRBPLA', .F., ''))                                                                        + CRLF
    cQuery += "    , 2) "                                                                                                           + CRLF
    cQuery += "END AS 'VERBA_REST_R', "                                                                                             + CRLF

    cQuery += "    CASE "                                                                                                           + CRLF
    cQuery += "        WHEN SA1.A1_LCFIN <> 0 THEN SA1.A1_LCFIN / 100.0 "                                                           + CRLF 
    cQuery += "        ELSE 0 "                                                                                                     + CRLF
    cQuery +="      END AS MAJORADO_PCT, "                                                                                          + CRLF
    
    cQuery += "CASE "                                                                                                               + CRLF
    cQuery += "    WHEN ( "                                                                                                         + CRLF
    cQuery += "        ( "                                                                                                          + CRLF
    cQuery += "            ROUND(SF2.F2_BASEICM * ( "                                                                               + CRLF
    cQuery += "                CASE "                                                                                               + CRLF
    cQuery += "                    WHEN SF2.F2_BASEICM < 2000 THEN 0 "                                                              + CRLF
    cQuery += "                    WHEN SF2.F2_BASEICM < 4000 THEN   " + cValToChar(SuperGetMV('MV_XDSCINI' ,.F.,'')) + " "         + CRLF
    cQuery += "                    WHEN SF2.F2_BASEICM < 15000 THEN  " + cValToChar(SuperGetMV('MV_XDSCMEI',.F.,'')) + " "          + CRLF
    cQuery += "                    ELSE " + cValToChar(SuperGetMV('MV_XDSCFIN', .F., '')) + " "                                     + CRLF
    cQuery += "                END "                                                                                                + CRLF
    cQuery += "            ) / 100, 2) - ROUND(SF2.F2_BASEICM * ZB5.ZB5_XDESC / 100, 2) "                                           + CRLF
    cQuery += "        ) / " + cValToChar(SuperGetMV('MV_XVRBPLA', .F., '')) + " "                                                  + CRLF
    cQuery += "    ) - (CASE WHEN SA1.A1_LCFIN <> 0 THEN SA1.A1_LCFIN / 100.0 ELSE 0 END * SF2.F2_BASEICM) < 0 THEN 0 "             + CRLF
    cQuery += "    ELSE "                                                                                                           + CRLF
    cQuery += "        ( "                                                                                                          + CRLF
    cQuery += "            ( "                                                                                                      + CRLF
    cQuery += "                ROUND(SF2.F2_BASEICM * ( "                                                                           + CRLF
    cQuery += "                    CASE "                                                                                           + CRLF
    cQuery += "                        WHEN SF2.F2_BASEICM < 2000 THEN 0 "                                                          + CRLF
    cQuery += "                        WHEN SF2.F2_BASEICM < 4000 THEN   " + cValToChar(SuperGetMV('MV_XDSCINI' ,.F.,'')) + " "     + CRLF
    cQuery += "                        WHEN SF2.F2_BASEICM < 15000 THEN  " + cValToChar(SuperGetMV('MV_XDSCMEI',.F.,'')) + " "      + CRLF
    cQuery += "                        ELSE " + cValToChar(SuperGetMV('MV_XDSCFIN', .F., '')) + " "                                 + CRLF
    cQuery += "                    END "                                                                                            + CRLF
    cQuery += "                ) / 100, 2) - ROUND(SF2.F2_BASEICM * ZB5.ZB5_XDESC / 100, 2) "                                       + CRLF
    cQuery += "            ) / " + cValToChar(SuperGetMV('MV_XVRBPLA', .F., '')) + " "                                              + CRLF
    cQuery += "        ) - (CASE WHEN SA1.A1_LCFIN <> 0 THEN SA1.A1_LCFIN / 100.0 ELSE 0 END * SF2.F2_BASEICM) "                    + CRLF
    cQuery += "END AS VERBA_M_REST, "                                                                                               + CRLF

    cQuery += "CASE "                                                                                                               + CRLF
    cQuery += "    WHEN ( "                                                                                                         + CRLF
    cQuery += "        ( "                                                                                                          + CRLF
    cQuery += "            ROUND(SF2.F2_BASEICM * ( "                                                                               + CRLF
    cQuery += "                CASE "                                                                                               + CRLF
    cQuery += "                    WHEN SF2.F2_BASEICM < 2000 THEN 0 "                                                              + CRLF
    cQuery += "                    WHEN SF2.F2_BASEICM < 4000 THEN   " + cValToChar(SuperGetMV('MV_XDSCINI' ,.F.,'')) + " "         + CRLF
    cQuery += "                    WHEN SF2.F2_BASEICM < 15000 THEN  " + cValToChar(SuperGetMV('MV_XDSCMEI',.F.,'')) + " "          + CRLF
    cQuery += "                    ELSE " + cValToChar(SuperGetMV('MV_XDSCFIN',.F.,'')) + " "                                       + CRLF
    cQuery += "                END "                                                                                                + CRLF
    cQuery += "            ) / 100, 2) - ROUND(SF2.F2_BASEICM * ZB5.ZB5_XDESC / 100, 2) "                                           + CRLF
    cQuery += "        ) / " + cValToChar(SuperGetMV('MV_XVRBPLA', .F., '')) + " "                                                  + CRLF
    cQuery += "    ) - (CASE WHEN SA1.A1_LCFIN <> 0 THEN SA1.A1_LCFIN / 100.0 ELSE 0 END * SF2.F2_BASEICM) < 0 THEN 0 "             + CRLF
    cQuery += "    ELSE "                                                                                                           + CRLF
    cQuery += "        ROUND( ( "                                                                                                   + CRLF
    cQuery += "            ( "                                                                                                      + CRLF
    cQuery += "                ROUND(SF2.F2_BASEICM * ( "                                                                           + CRLF
    cQuery += "                    CASE "                                                                                           + CRLF
    cQuery += "                        WHEN SF2.F2_BASEICM < 2000 THEN 0 "                                                          + CRLF
    cQuery += "                        WHEN SF2.F2_BASEICM < 4000 THEN   " + cValToChar(SuperGetMV('MV_XDSCINI' ,.F.,'')) + " "     + CRLF
    cQuery += "                        WHEN SF2.F2_BASEICM < 15000 THEN  " + cValToChar(SuperGetMV('MV_XDSCMEI',.F.,'')) + " "      + CRLF
    cQuery += "                        ELSE " + cValToChar(SuperGetMV('MV_XDSCFIN', .F., '')) + " "                                 + CRLF
    cQuery += "                    END "                                                                                            + CRLF
    cQuery += "                ) / 100, 2) - ROUND(SF2.F2_BASEICM * ZB5.ZB5_XDESC / 100, 2) "                                       + CRLF
    cQuery += "            ) / " + cValToChar(SuperGetMV('MV_XVRBPLA', .F., '')) + " "                                              + CRLF
    cQuery += "         - (CASE WHEN SA1.A1_LCFIN <> 0 THEN SA1.A1_LCFIN / 100.0 ELSE 0 END * SF2.F2_BASEICM) "                     + CRLF
    cQuery += "        ) * " + cValToChar(SuperGetMV('MV_XVRBREP', .F., ''))                                                        + CRLF
    cQuery += "    , 2) "                                                                                                           + CRLF
    cQuery += "END AS VERBAREP_M, "                                                                                                 + CRLF

    cQuery += "CASE "                                                                                                               + CRLF
    cQuery += "    WHEN ( "                                                                                                         + CRLF
    cQuery += "        ( "                                                                                                          + CRLF
    cQuery += "            ROUND(SF2.F2_BASEICM * ( "                                                                               + CRLF
    cQuery += "                CASE "                                                                                               + CRLF
    cQuery += "                    WHEN SF2.F2_BASEICM < 2000 THEN 0 "                                                              + CRLF
    cQuery += "                    WHEN SF2.F2_BASEICM < 4000 THEN   " + cValToChar(SuperGetMV('MV_XDSCINI' ,.F.,'')) + " "         + CRLF
    cQuery += "                    WHEN SF2.F2_BASEICM < 15000 THEN  " + cValToChar(SuperGetMV('MV_XDSCMEI',.F.,'')) + " "          + CRLF
    cQuery += "                    ELSE " + cValToChar(SuperGetMV('MV_XDSCFIN',.F.,'')) + " "                                       + CRLF
    cQuery += "                END "                                                                                                + CRLF
    cQuery += "            ) / 100, 2) - ROUND(SF2.F2_BASEICM * ZB5.ZB5_XDESC / 100, 2) "                                           + CRLF
    cQuery += "        ) / " + cValToChar(SuperGetMV('MV_XVRBPLA', .F., '')) + " "                                                  + CRLF
    cQuery += "    ) - (CASE WHEN SA1.A1_LCFIN <> 0 THEN SA1.A1_LCFIN / 100.0 ELSE 0 END * SF2.F2_BASEICM) < 0 THEN 0 "             + CRLF
    cQuery += "    ELSE "                                                                                                           + CRLF
    cQuery += "        ROUND( ( "                                                                                                   + CRLF
    cQuery += "            ( "                                                                                                      + CRLF
    cQuery += "                ROUND(SF2.F2_BASEICM * ( "                                                                           + CRLF
    cQuery += "                    CASE "                                                                                           + CRLF
    cQuery += "                        WHEN SF2.F2_BASEICM < 2000 THEN 0 "                                                          + CRLF
    cQuery += "                        WHEN SF2.F2_BASEICM < 4000 THEN   " + cValToChar(SuperGetMV('MV_XDSCINI' ,.F.,'')) + " "     + CRLF
    cQuery += "                        WHEN SF2.F2_BASEICM < 15000 THEN  " + cValToChar(SuperGetMV('MV_XDSCMEI',.F.,'')) + " "      + CRLF
    cQuery += "                        ELSE " + cValToChar(SuperGetMV('MV_XDSCFIN', .F., '')) + " "                                 + CRLF
    cQuery += "                    END "                                                                                            + CRLF
    cQuery += "                ) / 100, 2) - ROUND(SF2.F2_BASEICM * ZB5.ZB5_XDESC / 100, 2) "                                       + CRLF
    cQuery += "            ) / " + cValToChar(SuperGetMV('MV_XVRBPLA', .F., '')) + " "                                              + CRLF
    cQuery += "         - (CASE WHEN SA1.A1_LCFIN <> 0 THEN SA1.A1_LCFIN / 100.0 ELSE 0 END * SF2.F2_BASEICM) "                     + CRLF
    cQuery += "        ) * " + cValToChar(SuperGetMV('MV_XVRBGER', .F., ''))                                                        + CRLF
    cQuery += "    , 2) "                                                                                                           + CRLF
    cQuery += "    END AS VERBAREP_G, "                                                                                             + CRLF

    cQuery += "CASE "                                                                                                               + CRLF
    cQuery += "    WHEN ( "                                                                                                         + CRLF
    cQuery += "        ( "                                                                                                          + CRLF
    cQuery += "            ROUND(SF2.F2_BASEICM * ( "                                                                               + CRLF
    cQuery += "                CASE "                                                                                               + CRLF
    cQuery += "                    WHEN SF2.F2_BASEICM < 2000 THEN 0 "                                                              + CRLF
    cQuery += "                    WHEN SF2.F2_BASEICM < 4000 THEN   " + cValToChar(SuperGetMV('MV_XDSCINI' ,.F.,'')) + " "         + CRLF
    cQuery += "                    WHEN SF2.F2_BASEICM < 15000 THEN  " + cValToChar(SuperGetMV('MV_XDSCMEI',.F.,'')) + " "          + CRLF
    cQuery += "                    ELSE " + cValToChar(SuperGetMV('MV_XDSCFIN',.F.,'')) + " "                                       + CRLF
    cQuery += "                END "                                                                                                + CRLF
    cQuery += "            ) / 100, 2) - ROUND(SF2.F2_BASEICM * ZB5.ZB5_XDESC / 100, 2) "                                           + CRLF
    cQuery += "        ) / " + cValToChar(SuperGetMV('MV_XVRBPLA', .F., '')) + " "                                                  + CRLF
    cQuery += "    ) - (CASE WHEN SA1.A1_LCFIN <> 0 THEN SA1.A1_LCFIN / 100.0 ELSE 0 END * SF2.F2_BASEICM) < 0 THEN 0 "             + CRLF
    cQuery += "    ELSE "                                                                                                           + CRLF
    cQuery += "        ROUND( ( "                                                                                                   + CRLF
    cQuery += "            ( "                                                                                                      + CRLF
    cQuery += "                ROUND(SF2.F2_BASEICM * ( "                                                                           + CRLF
    cQuery += "                    CASE "                                                                                           + CRLF
    cQuery += "                        WHEN SF2.F2_BASEICM < 2000 THEN 0 "                                                          + CRLF
    cQuery += "                        WHEN SF2.F2_BASEICM < 4000 THEN   " + cValToChar(SuperGetMV('MV_XDSCINI' ,.F.,'')) + " "     + CRLF
    cQuery += "                        WHEN SF2.F2_BASEICM < 15000 THEN  " + cValToChar(SuperGetMV('MV_XDSCMEI',.F.,'')) + " "      + CRLF
    cQuery += "                        ELSE " + cValToChar(SuperGetMV('MV_XDSCFIN', .F., '')) + " "                                 + CRLF
    cQuery += "                    END "                                                                                            + CRLF
    cQuery += "                ) / 100, 2) - ROUND(SF2.F2_BASEICM * ZB5.ZB5_XDESC / 100, 2) "                                       + CRLF
    cQuery += "            ) / " + cValToChar(SuperGetMV('MV_XVRBPLA', .F., '')) + " "                                              + CRLF
    cQuery += "         - (CASE WHEN SA1.A1_LCFIN <> 0 THEN SA1.A1_LCFIN / 100.0 ELSE 0 END * SF2.F2_BASEICM) "                     + CRLF
    cQuery += "        ) * " + cValToChar(SuperGetMV('MV_XVRBSUP', .F., ''))                                                        + CRLF
    cQuery += "    , 2) "                                                                                                           + CRLF
    cQuery += "    END AS VERBAREP_GERSUPER, "                                                                                      + CRLF

    cQuery += "    SC5.C5_NOTA     AS 'NF_PEDIDO', "                                                                                + CRLF                          
	cQuery += "    SF2.F2_EMISSAO  AS 'DT_FATURAMENTO' "                                                                            + CRLF

    cQuery += " FROM ERPPROD..SC5010 AS SC5 WITH (NOLOCK) "                                                                         + CRLF

    cQuery += "   INNER JOIN ERPPROD..SF2010 AS SF2 ON "                                                                            + CRLF
    cQuery += "    SF2.F2_DOC = SC5.C5_NOTA AND SF2.F2_XPEDIDO = SC5.C5_NUM "                                                       + CRLF
    cQuery += "    AND SF2.F2_CLIENTE = SC5.C5_CLIENTE AND SF2.F2_FILIAL = SC5.C5_FILIAL "                                          + CRLF

    cQuery += "   INNER JOIN ERPPROD..SA1010 AS SA1 ON "                                                                            + CRLF
    cQuery += "    SA1.A1_COD + SA1.A1_LOJA = SC5.C5_CLIENT + SC5.C5_LOJACLI "                                                      + CRLF

    cQuery += "   INNER JOIN ERPPROD..SA3010 AS SA3 ON "                                                                            + CRLF
    cQuery += "   SA3.A3_COD = SA1.A1_VEND "                                                                                        + CRLF

    cQuery += "   INNER JOIN ERPPROD..ZB5010 AS ZB5 ON "                                                                            + CRLF
    cQuery += "   ZB5.ZB5_NUM = SC5.C5_NUM AND ZB5.ZB5_FILIAL = SC5.C5_FILIAL"                                                      + CRLF

    cQuery += "    WHERE SA3.D_E_L_E_T_ = '' AND SA1.D_E_L_E_T_ = '' "                                                              + CRLF
    cQuery += "    AND ZB5.D_E_L_E_T_ = '' "                                                                                        + CRLF
    cQuery += "    AND SC5.D_E_L_E_T_ = '' "                                                                                        + CRLF
    cQuery += "    AND SC5.C5_NOTA <> '' "                                                                                          + CRLF
    cQuery += "    AND SC5.C5_NUM NOT IN ( "                                                                                        + CRLF
    cQuery += "        SELECT ZZ6_NMPED FROM ERPPROD..ZZ6010 ZZ6 WHERE ZZ6.D_E_L_E_T_ = '' "                                        + CRLF
    cQuery += "    ) "                                                                                                              + CRLF
    cQuery += "    AND SF2.D_E_L_E_T_ = '' "                                                                                        + CRLF
    cQuery += "    AND SF2.F2_BASEICM >= 2000 "                                                                                     + CRLF
    cQuery += "    AND SF2.F2_EMISSAO >= '20250801' "                                                                               + CRLF // Data em que Foi Iniciado à Geração de Verbas p/ Vendas Interno.
    cQuery += "    AND ZB5.ZB5_XDESC  >= 0 "                                                                                        + CRLF
    cQuery += "    AND SC5.C5_TABELA LIKE '%001%' "                                                                                 + CRLF
    cQuery += "    AND ( "                                                                                                          + CRLF
    cQuery += "        ROUND(SF2.F2_BASEICM * ( "                                                                                   + CRLF
    cQuery += "            CASE "                                                                                                   + CRLF
    cQuery += "        WHEN SF2.F2_BASEICM < 4000  THEN " + cValToChar(SuperGetMV('MV_XDSCINI' ,.F.,''))                            + CRLF
    cQuery += "        WHEN SF2.F2_BASEICM < 15000 THEN " + cValToChar(SuperGetMV('MV_XDSCMEI',.F.,''))                             + CRLF
    cQuery += "        ELSE                             " + cValToChar(SuperGetMV('MV_XDSCFIN',.F.,''))                             + CRLF
    cQuery += "            END "                                                                                                    + CRLF
    cQuery += "        ) / 100, 2) - ROUND(SF2.F2_BASEICM * ZB5.ZB5_XDESC / 100, 2) > 0 "                                           + CRLF
    cQuery += "        OR ( "                                                                                                       + CRLF
    cQuery += "            (CASE "                                                                                                  + CRLF
    cQuery += "        WHEN SF2.F2_BASEICM < 4000  THEN " + cValToChar(SuperGetMV('MV_XDSCINI' ,.F.,''))                            + CRLF
    cQuery += "        WHEN SF2.F2_BASEICM < 15000 THEN " + cValToChar(SuperGetMV('MV_XDSCMEI',.F.,''))                             + CRLF
    cQuery += "        ELSE                             " + cValToChar(SuperGetMV('MV_XDSCFIN',.F.,''))                             + CRLF
    cQuery += "            END) - ISNULL(SA1.A1_LCFIN, 0) - ZB5.ZB5_XDESC "                                                         + CRLF
    cQuery += "        ) > 0 "                                                                                                      + CRLF
    cQuery += "    ) "                                                                                                              + CRLF

    cQuery += " ORDER BY SC5.C5_VEND1, SC5.C5_NUM " 

    cAliasQry := MpSysOpenQuery(cQuery)

    While !(cAliasQry)->(EoF())

        IF  (cAliasQry)->VERBA_M_REST > 0

            nAtual++

            DBSelectArea('ZZ6')

            Reclock('ZZ6',.T.)
                ZZ6->ZZ6_FILIAL := '01'
                ZZ6->ZZ6_TPMOV  := cTPMovi
                ZZ6->ZZ6_NMPED  := (cAliasQry)->N_PEDIDO
                ZZ6->ZZ6_TBPREC := (cAliasQry)->TABELA_PRECO
                ZZ6->ZZ6_CLIENT := (cAliasQry)->NOME_CLIENTE
                ZZ6->ZZ6_REPRES := (cAliasQry)->REPRESENTANTE
                ZZ6->ZZ6_GERREP := (cAliasQry)->GERENTE_REP
                ZZ6->ZZ6_TOTPED := (cAliasQry)->VALOR_PEDIDO
                ZZ6->ZZ6_DSCRP  := (cAliasQry)->DESC_REP_PCT
                ZZ6->ZZ6_PCMAJ  := (cAliasQry)->MAJORADO_PCT
                ZZ6->ZZ6_VLTOTA := (cAliasQry)->VERBA_M_REST
                ZZ6->ZZ6_VLREP  := (cAliasQry)->VERBAREP_M
                ZZ6->ZZ6_VLGREP := (cAliasQry)->VERBAREP_G
                ZZ6->ZZ6_GERMAS := (cAliasQry)->VERBAREP_GERSUPER
                ZZ6->ZZ6_NFPED  := (cAliasQry)->NF_PEDIDO
                ZZ6->ZZ6_DATA   := StoD((cAliasQry)->DT_FATURAMENTO)
            ZZ6->(MsUnLock())

        EndIF

        (cAliasQry)->(DBSkip())

    EndDo

    (cAliasQry)->(DBCloseArea())

    FWAlertSuccess('Total de Registros de Verbas : ' + AllTrim(Str(nAtual)),'Registros Verbas - Plásticos MB')

    FWRestArea(aArea)

Return()


// Atualiza os Dados (Incremento) das Verbas dos Representantes.
Static Function AtlzaZZ8()

    Local aArea   := FWGetArea()
    Local cQuery  := ''
    Local cAlias  := 'QRYZZ6'
    Local cRep    := ''
    Local cFilMB  := ''
    Local nTotal  := 0

    cQuery := " SELECT ZZ6_FILIAL, ZZ6_REPRES, SUM(ZZ6_VLREP) AS TOTAL "            + CRLF
    cQuery += "     FROM ERPPROD..ZZ6010 WITH (NOLOCK) "                            + CRLF
    cQuery += " WHERE ZZ6_TPMOV = '1' AND ZZ6_PROCES <> 'S' AND D_E_L_E_T_ = '' "   + CRLF
    cQuery += " GROUP BY ZZ6_FILIAL, ZZ6_REPRES "                                 

    cAlias := MpSysOpenQuery(cQuery)

    While !(cAlias)->(EoF())

        cFilMB := '01'
        cRep   := (cAlias)->ZZ6_REPRES
        nTotal := (cAlias)->TOTAL

        DBSelectArea('ZZ8')
        DBSetOrder(1) // ZZ8_FILIAL + ZZ8_REP

        IF DBSeek(xFilial('ZZ8') + cFilMB + cRep)
            Reclock('ZZ8', .F.)
                ZZ8->ZZ8_SALDO := ZZ8->ZZ8_SALDO + nTotal
            ZZ8->(MsUnlock())
        Else
            Reclock('ZZ8', .T.) 
                ZZ8->ZZ8_FILIAL := cFilMB
                ZZ8->ZZ8_REP    := cRep
                ZZ8->ZZ8_SALDO  := nTotal
            ZZ8->(MsUnlock())
        EndIF

        DBSelectArea('ZZ6')
        DBSetOrder(1)
        
         IF DBSeek(cFilMB + cRep)

            While !EOF() .AND. ZZ6->ZZ6_FILIAL == cFilMB .AND. ZZ6->ZZ6_REPRES == cRep .AND. ZZ6->ZZ6_PROCES <> 'S'

                IF ZZ6->ZZ6_PROCES <> 'S'
                    IF Reclock('ZZ6', .F.)
                        ZZ6->ZZ6_PROCES := 'S'
                        ZZ6->(MsUnLock())
                    EndIF
                EndIF

                ZZ6->(DBSkip())

            EndDo

        EndIF

        (cAlias)->(DBSkip())

    EndDo

    (cAlias)->(DBCloseArea())

    FWRestArea(aArea)

Return()

// Atualiza os Dados (Incremento) das Verbas dos Gerentes.
Static Function AtlzaZZ9()

    Local aArea   := FWGetArea()
    Local cQuery  := ''
    Local cAlias  := 'QRYZZ9'
    Local cGerRep := ''
    Local cFilMB  := ''
    Local nTotal  := 0

    cQuery := " SELECT ZZ6_FILIAL, ZZ6_GERREP, SUM(ZZ6_VLGREP) AS TOTAL "          + CRLF
    cQuery += "     FROM ERPPROD..ZZ6010 WITH (NOLOCK) "                           + CRLF
    cQuery += " WHERE ZZ6_TPMOV = '1' AND ZZ6_PROCES <> 'S' AND D_E_L_E_T_ = '' "  + CRLF
    cQuery += "     AND (ZZ6_GERREP IS NOT NULL AND ZZ6_GERREP <> '') "            + CRLF
    cQuery += " GROUP BY ZZ6_FILIAL, ZZ6_GERREP "

    cAlias := MpSysOpenQuery(cQuery)

    While !(cAlias)->(EoF())

        cFilMB  := '01'
        cGerRep := (cAlias)->ZZ6_GERREP
        nTotal  := (cAlias)->TOTAL

        DBSelectArea('ZZ9')
        DBSetOrder(1) // ZZ9_FILIAL + ZZ9_GERREP

        IF DBSeek(xFilial('ZZ9') + cFilMB + cGerRep)
            Reclock('ZZ9', .F.)
                ZZ9->ZZ9_SALDO := ZZ9->ZZ9_SALDO + nTotal
            ZZ9->(MsUnlock())
        Else
            Reclock('ZZ9', .T.)
                ZZ9->ZZ9_FILIAL := cFilMB
                ZZ9->ZZ9_GERREP := cGerRep
                ZZ9->ZZ9_SALDO  := nTotal
            ZZ9->(MsUnlock())

        EndIF

        (cAlias)->(DBSkip())

    EndDo

    (cAlias)->(DBCloseArea())

    FWRestArea(aArea)

Return()


// Atualiza os Dados (Descontos) - NCC das Verbas dos Representantes + Gerentes.
Static Function EstornoZZ6()

    Local aArea     := FWGetArea()
    Local cQuery    := ''
    Local cAliasQry := ''
    Local cTPMovi   := '3'  // Desconto Por Parte de NCC.
    Local cChaveRep := ''
    Local cChaveGer := ''
    Local cFilMB    := ''
    Local nAtual    := 0

    cQuery := " SELECT "                                                                                                                                + CRLF
    cQuery += "    E3_FILIAL AS FILIAL, "                                                                                                               + CRLF
    cQuery += "    SC5.C5_NUM AS N_PEDIDO, "                                                                                                            + CRLF
    cQuery += "    SC5.C5_TABELA AS TABELA_PRECO, "                                                                                                     + CRLF
    cQuery += "    ISNULL((SELECT TOP 1 A1_COD + ' (' + A1_LOJA + ') - ' + A1_NOME  "                                                                   + CRLF
    cQuery += "           FROM ERPPROD..SA1010 SA1  "                                                                                                   + CRLF
    cQuery += "           WHERE A1_FILIAL = ''  "                                                                                                       + CRLF
    cQuery += "             AND A1_COD + A1_LOJA = SE3.E3_CODCLI + SE3.E3_LOJA  "                                                                       + CRLF
    cQuery += "             AND SA1.D_E_L_E_T_ = ''), '') AS NOME_CLIENTE, "                                                                            + CRLF
    cQuery += "    RTRIM(E3_VEND) + ' - ' + RTRIM(Rep.A3_NOME) AS REPRESENTANTE, "                                                                      + CRLF
    cQuery += "    RTRIM(Rep.A3_SUPER) + ' - ' + RTRIM(Ger.A3_NOME) AS GERENTE_REP, "                                                                   + CRLF
    cQuery += "    Rep.A3_COD AS CODREP, Rep.A3_LOJA AS LOJAREP, "                                                                                      + CRLF
    cQuery += "    Rep.A3_SUPER AS CODGER, "                                                                                                            + CRLF
    cQuery += "    SF2.F2_BASEICM AS VALOR_PEDIDO, "                                                                                                    + CRLF
    cQuery += "    E3_EMISSAO AS DT_FATURAMENTO, "                                                                                                      + CRLF
    cQuery += "    E3_NUM AS NF_PEDIDO, "                                                                                                               + CRLF
    cQuery += "    E3_TIPO AS TIPO, "                                                                                                                   + CRLF
    cQuery += "    E3_COMIS AS DESC_TOTAL, "                                                                                                            + CRLF
    cQuery += "    CASE WHEN ISNULL(RTRIM(Rep.A3_SUPER), '') <> '' THEN E3_COMIS * 0.8 ELSE E3_COMIS END AS DESCREP_VERBA, "                            + CRLF
    cQuery += "    CASE WHEN ISNULL(RTRIM(Rep.A3_SUPER), '') <> '' THEN E3_COMIS * 0.2 ELSE 0 END AS DESCGER_VERBA "                                    + CRLF
    cQuery += " FROM ERPPROD..SE3010 SE3 WITH (NOLOCK) "                                                                                                + CRLF
    cQuery += " JOIN ERPPROD..SA3010 Rep WITH (NOLOCK) ON Rep.A3_COD = SE3.E3_VEND AND Rep.D_E_L_E_T_ = '' "                                            + CRLF
    cQuery += " LEFT JOIN ERPPROD..SA3010 Ger WITH (NOLOCK) ON Ger.A3_COD = Rep.A3_SUPER AND Ger.D_E_L_E_T_ = '' "                                      + CRLF
    cQuery += " INNER JOIN ERPPROD..SF2010 SF2 WITH (NOLOCK) ON SF2.F2_XPEDIDO = SE3.E3_PEDIDO AND SF2.D_E_L_E_T_ = '' "                                + CRLF
    cQuery += " JOIN ERPPROD..SC5010 SC5 WITH (NOLOCK) ON SC5.C5_NOTA = SE3.E3_NUM AND SC5.D_E_L_E_T_ = '' "                                            + CRLF
    cQuery += " WHERE E3_FILIAL IN ('01','02') "                                                                                                        + CRLF
    cQuery += "   AND E3_TIPO = 'NCC' "                                                                                                                 + CRLF
    cQuery += "   AND E3_EMISSAO >= '20250801' "                                                                                                        + CRLF
    cQuery += "   AND SC5.C5_TABELA LIKE '%001%' "                                                                                                      + CRLF
    cQuery += "   AND EXISTS (SELECT 1 FROM ERPPROD..ZZ6010 ZZ6 WHERE ZZ6.D_E_L_E_T_ = '' AND ZZ6.ZZ6_TPMOV = '1' AND ZZ6.ZZ6_NMPED = SC5.C5_NUM) "     + CRLF
    cQuery += "   AND NOT EXISTS (SELECT 1 FROM ERPPROD..ZZ6010 ZZ6 WHERE ZZ6.D_E_L_E_T_ = '' AND ZZ6.ZZ6_TPMOV = '3' AND ZZ6.ZZ6_NMPED = SC5.C5_NUM) " + CRLF
    cQuery += " ORDER BY REPRESENTANTE, NF_PEDIDO "

    cAliasQry := MpSysOpenQuery(cQuery)

    While !(cAliasQry)->(EoF())

        // Grava na ZZ6 Como Estorno.
        DBSelectArea('ZZ6')
        Reclock('ZZ6', .T.)
            ZZ6->ZZ6_FILIAL  := '01'
            ZZ6->ZZ6_TPMOV   := cTPMovi
            ZZ6->ZZ6_NMPED   := (cAliasQry)->N_PEDIDO
            ZZ6->ZZ6_TBPREC  := (cAliasQry)->TABELA_PRECO
            ZZ6->ZZ6_CLIENT  := (cAliasQry)->NOME_CLIENTE
            ZZ6->ZZ6_REPRES  := (cAliasQry)->REPRESENTANTE
            ZZ6->ZZ6_GERREP  := (cAliasQry)->GERENTE_REP
            ZZ6->ZZ6_MASGER  := (cAliasQry)->GERENTE_MASTER
            ZZ6->ZZ6_TOTPED  := (cAliasQry)->VALOR_PEDIDO
            ZZ6->ZZ6_DSCRP   := 0
            ZZ6->ZZ6_PCMAJ   := 0
            ZZ6->ZZ6_VLTOTA  := (cAliasQry)->DESC_TOTAL
            ZZ6->ZZ6_VLREP   := (cAliasQry)->DESCREP_VERBA
            ZZ6->ZZ6_VLGREP  := (cAliasQry)->DESCGER_VERBA
            ZZ6->ZZ6_GERMAS := (cAliasQry)->VERBAREP_GERSUPER
            ZZ6->ZZ6_OBS     := 'DESCONTO NCC EM RELACAO AO PEDIDO DE VENDA - ' + (cAliasQry)->N_PEDIDO
            ZZ6->ZZ6_NFPED   := (cAliasQry)->NF_PEDIDO
            ZZ6->ZZ6_DATA    := StoD((cAliasQry)->DT_FATURAMENTO)
            ZZ6->ZZ6_PROCESS := 'S' // MARCA COMO PROCESSADO
        ZZ6->(MsUnLock())

        // Atualiza ZZ8 (Representante).
        IF (cAliasQry)->DESCREP_VERBA > 0

            DBSelectArea('ZZ8')
            DBSetOrder(1) // ZZ8_FILIAL + ZZ8_REP

            cFilMB    := '01'
            cChaveRep := ZZ6->ZZ6_REPRES

            IF DBSeek(xFilial('ZZ8') + cFilMB + cChaveRep)
                Reclock('ZZ8', .F.)
                ZZ8->ZZ8_SALDO := ZZ8->ZZ8_SALDO - (cAliasQry)->DESCREP_VERBA
                ZZ8->(MsUnLock())
            EndIF

        EndIF

        // Atualiza ZZ9 (Gerente), se Existir...
        IF !Empty((cAliasQry)->CODGER) .And. (cAliasQry)->DESCGER_VERBA > 0

            DBSelectArea('ZZ9')
            DBSetOrder(1) // ZZ9_FILIAL + ZZ9_GERREP

            cFilMB    := '01'
            cChaveGer := ZZ6->ZZ6_GERREP

            IF DbSeek(xFilial('ZZ9') + cFilMB + cChaveGer)
                Reclock('ZZ9', .F.)
                ZZ9->ZZ9_SALDO := ZZ9->ZZ9_SALDO - (cAliasQry)->DESCGER_VERBA
                ZZ9->(MsUnLock())
            EndIF
        EndIF

        nAtual++

        (cAliasQry)->(DBSkip())

    EndDo

    (cAliasQry)->(DBCloseArea())

    FWRestArea(aArea)

Return()

Static Function AtlzaVerbas()

    Local aArea     := FWGetArea()
    Local cQuery    := ''
    Local cAliasQry := ''
    Local cOrig     := ''
    Local cDest     := ''
    Local cFilMB    := ''
    Local nValor    := 0
    Local cUpdate   := ''

    // Consulta os Movimentos Ainda Não Processados.
    cQuery := " SELECT MOV_SEQUENCIAL, MOV_FILIAL, MOV_CODREPORIGEM AS COD_ORIGEM, "                 + CRLF
    cQuery += "  MOV_CODREPDESTINO AS COD_DESTINO, MOV_VALOR, ISNULL(PROCESSADO, '') AS PROCESSADO " + CRLF
    cQuery += "     FROM ERPPROD..AND_MOVIMENTACAOVERBA "                                            + CRLF
    cQuery += "     WHERE ISNULL(PROCESSADO, '') <> 'S' "

    cAliasQry := MpSysOpenQuery(cQuery)

    IF Empty(cAliasQry)
        Return
    EndIF

    DBSelectArea(cAliasQry)
    DbGoTop()

    While !EoF()

        // Por segurança, Pula Registros Já Processados...
        IF AllTrim(FIELD->PROCESSADO) == 'S'
            DBSkip()
            Loop
        EndIF

        cFilMB := '01'
        cOrig  := AllTrim(FIELD->COD_ORIGEM)
        cDest  := AllTrim(FIELD->COD_DESTINO)
        nValor := Val(Str(FIELD->MOV_VALOR))

        // Atualiza Saldo Origem na ZZ8 e ZZ9 (Desconta)
        DBSelectArea('ZZ8')
        DBSetOrder(1)
        IF DBSeek(xFilial('ZZ8') + cFilMB + cOrig)
            IF RecLock('ZZ8', .F.)
                ZZ8->ZZ8_SALDO -= nValor
                MsUnlock()
            EndIF
        EndIF

        DBSelectArea('ZZ9')
        DBSetOrder(1)
        IF DBSeek(xFilial('ZZ9') + cFilMB + cOrig)
            IF RecLock('ZZ9', .F.)
                ZZ9->ZZ9_SALDO -= nValor
                MsUnlock()
            EndIF
        EndIF

        // Atualiza Saldo na ZZ8 e ZZ9 (Acrescenta)
        DBSelectArea('ZZ8')
        DBSetOrder(1)
        IF DBSeek(xFilial('ZZ8') + cFilMB + cDest)
            IF RecLock('ZZ8', .F.)
                ZZ8->ZZ8_SALDO += nValor
                MsUnlock()
            EndIF
        EndIF

        DBSelectArea('ZZ9')
        DBSetOrder(1)
        IF DBSeek(xFilial('ZZ9') + cFilMB + cDest)
            IF RecLock('ZZ9', .F.)
                ZZ9->ZZ9_SALDO += nValor
                MsUnlock()
            EndIF
        EndIF

        // Volta Para a Consulta Para Marcar Como Processado.
        DBSelectArea(cAliasQry)

        cUpdate := " UPDATE ERPPROD..AND_MOVIMENTACAOVERBA "  + CRLF
        cUpdate += "    SET PROCESSADO = 'S' "                + CRLF
        cUpdate += "    WHERE MOV_SEQUENCIAL = " + AllTrim(Str(FIELD->MOV_SEQUENCIAL))

        TcSqlExec(cUpdate)

        DBSkip()
    EndDo

    (cAliasQry)->(DBCloseArea())

    FWRestArea(aArea)

Return()

// VERIFICAR A CRIAÇÃO DE UMA NOVA TABELA COM OS SALDOS DOS GERENTES MASTER. (zz7)


