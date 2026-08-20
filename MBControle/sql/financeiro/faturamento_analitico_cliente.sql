-- ====================================================================================
-- Consulta: Faturamento Analítico do Cliente Nota por Nota (Protheus)
-- Descrição: Retorna o faturamento nota por nota de forma analítica, apresentando:
--            - Dados da Nota Fiscal de Saída (SF2/SA1)
--            - Títulos Financeiros no Contas a Receber (SE1)
--            - Situação dos títulos (Em Aberto / Baixados)
--            - Valores recebidos (baixas financeiras), Acréscimos (juros/multas) e 
--              Decréscimos (descontos/abatimentos) via SE5
--            - Compensações financeiras (CMP/CP) e Devoluções de Venda vinculadas (SD1)
-- Compatibilidade: Microsoft SQL Server (Banco de dados do Protheus)
-- Observação: Substituir o sufixo "010" pelo código correspondente da sua empresa/filial.
-- ====================================================================================
SELECT
    -- 1. Dados da Nota Fiscal de Saída
    SF2.F2_FILIAL AS FILIAL_NF,
    SF2.F2_DOC AS NUM_NF,
    SF2.F2_SERIE AS SERIE_NF,
    SF2.F2_CLIENTE AS COD_CLIENTE,
    SF2.F2_LOJA AS LOJA_CLIENTE,
    RTRIM(SA1.A1_NOME) AS NOME_CLIENTE,
    -- Converte a data do formato AAAAMMDD para o formato legível DD/MM/AAAA
    CASE
        WHEN ISDATE(SF2.F2_EMISSAO) = 1 THEN CONVERT(VARCHAR, CAST(SF2.F2_EMISSAO AS DATE), 103)
        ELSE SF2.F2_EMISSAO
    END AS EMISSAO_NF,
    SF2.F2_VALBRUT AS VL_BRUTO_NF,
    SF2.F2_VALMERC AS VL_MERC_NF,
    -- 2. Dados do Título Financeiro (Contas a Receber)
    ISNULL(SE1.E1_PREFIXO, '') AS PREFIXO_TIT,
    ISNULL(SE1.E1_NUM, '') AS NUM_TIT,
    ISNULL(SE1.E1_PARCELA, '') AS PARCELA_TIT,
    ISNULL(SE1.E1_TIPO, '') AS TIPO_TIT,
    CASE
        WHEN SE1.E1_EMISSAO IS NOT NULL
        AND ISDATE(SE1.E1_EMISSAO) = 1 THEN CONVERT(VARCHAR, CAST(SE1.E1_EMISSAO AS DATE), 103)
        ELSE ISNULL(SE1.E1_EMISSAO, '')
    END AS EMISSAO_TIT,
    CASE
        WHEN SE1.E1_VENCTO IS NOT NULL
        AND ISDATE(SE1.E1_VENCTO) = 1 THEN CONVERT(VARCHAR, CAST(SE1.E1_VENCTO AS DATE), 103)
        ELSE ISNULL(SE1.E1_VENCTO, '')
    END AS VENCTO_ORIG_TIT,
    CASE
        WHEN SE1.E1_VENCREA IS NOT NULL
        AND ISDATE(SE1.E1_VENCREA) = 1 THEN CONVERT(VARCHAR, CAST(SE1.E1_VENCREA AS DATE), 103)
        ELSE ISNULL(SE1.E1_VENCREA, '')
    END AS VENCTO_REAL_TIT,
    ISNULL(SE1.E1_VALOR, 0) AS VL_ORIGINAL_TIT,
    ISNULL(SE1.E1_SALDO, 0) AS SALDO_ABERTO_TIT,
    -- Situação do Título
    CASE
        WHEN SE1.E1_NUM IS NULL THEN 'SEM FINANCEIRO'
        WHEN SE1.E1_SALDO = 0 THEN 'BAIXADO'
        WHEN SE1.E1_SALDO > 0
        AND SE1.E1_SALDO < SE1.E1_VALOR THEN 'BAIXADO PARCIAL'
        WHEN SE1.E1_SALDO = SE1.E1_VALOR THEN 'EM ABERTO'
        ELSE 'OUTROS'
    END AS SITUACAO_TIT,
    -- 3. Valores Financeiros de Baixa (Acréscimos, Decréscimos e Recebido)
    ISNULL(SE5_SUM.VL_BAIXADO_PRINCIPAL, 0) AS VL_BAIXADO_PRINCIPAL,
    ISNULL(SE5_SUM.VL_ACRESCIMOS, 0) AS VL_ACRESCIMOS,
    ISNULL(SE5_SUM.VL_DECRESCIMOS, 0) AS VL_DECRESCIMOS,
    ISNULL(SE5_SUM.VL_COMPENSADO, 0) AS VL_COMPENSADO,
    -- 4. Devoluções Vinculadas por Nota (Faturamento de Entrada)
    ISNULL(DEV_SUM.VL_DEVOLVIDO, 0) AS VL_DEVOLVIDO,
    ISNULL(DEV_SUM.NOTAS_DEVOLUCAO, '-') AS NOTAS_DEVOLUCAO
FROM
    SF2010 SF2 -- Join com Cadastro de Clientes
    INNER JOIN SA1010 SA1 ON SA1.A1_FILIAL = '  '
    AND SA1.A1_COD = SF2.F2_CLIENTE
    AND SA1.A1_LOJA = SF2.F2_LOJA
    AND SA1.D_E_L_E_T_ = ' ' -- Left Join com Financeiro (Contas a Receber) para não ignorar notas que não geram financeiro
    LEFT JOIN SE1010 SE1 ON SE1.E1_FILIAL = SF2.F2_FILIAL
    AND SE1.E1_NUM = SF2.F2_DOC
    AND SE1.E1_PREFIXO = SF2.F2_SERIE
    AND SE1.E1_CLIENTE = SF2.F2_CLIENTE
    AND SE1.E1_LOJA = SF2.F2_LOJA
    AND SE1.D_E_L_E_T_ = ' ' -- Subconsulta de Agrupamento das Movimentações Financeiras (SE5)
    LEFT JOIN (
        SELECT
            E5_FILIAL,
            E5_PREFIXO,
            E5_NUMERO,
            E5_PARCELA,
            E5_TIPO,
            E5_CLIFOR,
            E5_LOJA,
            -- A) Amortização principal do título (Valor recebido descontando acréscimos/decréscimos)
            SUM(
                CASE
                    WHEN E5_TIPODOC IN ('BA', 'VL', 'VLD')
                    AND E5_MOTBX <> 'COMP' THEN (
                        E5_VALOR - E5_VLJUROS - E5_VLMULTA - E5_VLCORRE + E5_VLDESCO
                    )
                    ELSE 0
                END
            ) AS VL_BAIXADO_PRINCIPAL,
            -- B) Acréscimos (Juros, multas, correção, acréscimos diversos)
            SUM(
                CASE
                    WHEN E5_TIPODOC IN ('BA', 'VL', 'VLD', 'JR', 'MT') THEN (
                        E5_VLJUROS + E5_VLMULTA + E5_VLCORRE + E5_VLACRES
                    )
                    ELSE 0
                END
            ) AS VL_ACRESCIMOS,
            -- C) Decréscimos (Descontos concedidos, abatimentos, decréscimos diversos)
            SUM(
                CASE
                    WHEN E5_TIPODOC IN ('BA', 'VL', 'VLD', 'DC') THEN (E5_VLDESCO + E5_VLDECRE)
                    ELSE 0
                END
            ) AS VL_DECRESCIMOS,
            -- D) Compensações Financeiras (Compensações com NCC / Créditos de Clientes)
            SUM(
                CASE
                    WHEN E5_TIPODOC IN ('CMP', 'CP')
                    OR E5_MOTBX = 'COMP' THEN E5_VALOR
                    ELSE 0
                END
            ) AS VL_COMPENSADO
        FROM
            SE5010
        WHERE
            D_E_L_E_T_ = ' '
        GROUP BY
            E5_FILIAL,
            E5_PREFIXO,
            E5_NUMERO,
            E5_PARCELA,
            E5_TIPO,
            E5_CLIFOR,
            E5_LOJA
    ) SE5_SUM ON SE5_SUM.E5_FILIAL = SE1.E1_FILIAL
    AND SE5_SUM.E5_PREFIXO = SE1.E1_PREFIXO
    AND SE5_SUM.E5_NUMERO = SE1.E1_NUM
    AND SE5_SUM.E5_PARCELA = SE1.E1_PARCELA
    AND SE5_SUM.E5_TIPO = SE1.E1_TIPO
    AND SE5_SUM.E5_CLIFOR = SE1.E1_CLIENTE
    AND SE5_SUM.E5_LOJA = SE1.E1_LOJA -- Subconsulta de Devoluções de Clientes vinculadas à NF de Venda original
    LEFT JOIN (
        SELECT
            D1_FILIAL,
            D1_NFORI,
            D1_SERIORI,
            D1_FORNECE,
            D1_LOJA,
            A2_CGC,
            SUM(D1_TOTAL) AS VL_DEVOLVIDO,
            -- Agrupa todas as Notas de Devolução (Entrada) em uma única string (Compatível com SQL Server)
            STUFF(
                (
                    SELECT
                        ', ' + RTRIM(D.D1_DOC) + '/' + RTRIM(D.D1_SERIE)
                    FROM
                        SD1010 D
                    WHERE
                        D.D1_FILIAL = SD.D1_FILIAL
                        AND D.D1_NFORI = SD.D1_NFORI
                        AND D.D1_SERIORI = SD.D1_SERIORI
                        AND D.D1_FORNECE = SD.D1_FORNECE
                        AND D.D1_LOJA = SD.D1_LOJA
                        AND D.D1_TIPO = 'D'
                        AND D.D_E_L_E_T_ = ' ' FOR XML PATH(''),
                        TYPE
                ).value('.', 'NVARCHAR(MAX)'),
                1,
                2,
                ''
            ) AS NOTAS_DEVOLUCAO
        FROM
            SD1010 SD INNER JOIN SA2010 SA2 ON 1 = 1
            AND SD.D1_FORNECE = SA2.A2_COD
            AND SD.D1_LOJA = SA2.A2_LOJA
        WHERE
            D1_TIPO = 'D' -- Devolução de Cliente
            AND SD.D_E_L_E_T_ = ' '
            AND SA2.D_E_L_E_T_ = ' '
        GROUP BY
            D1_FILIAL,
            D1_NFORI,
            D1_SERIORI,
            D1_FORNECE,
            D1_LOJA,A2_CGC
    ) DEV_SUM ON DEV_SUM.D1_FILIAL = SF2.F2_FILIAL
    AND DEV_SUM.D1_NFORI = SF2.F2_DOC
    AND DEV_SUM.D1_SERIORI = SF2.F2_SERIE
    --AND DEV_SUM.A2_CGC = A1_CGC
WHERE
    SF2.D_E_L_E_T_ = ' ' -- Exemplos de filtros comuns (Descomentar e preencher para utilizar):
    AND SF2.F2_CLIENTE = '002287'
    AND SF2.F2_EMISSAO >= '20230101'
ORDER BY
    SF2.F2_CLIENTE,
    SF2.F2_LOJA,
    SF2.F2_EMISSAO DESC,
    SF2.F2_DOC,
    SE1.E1_PARCELA;

SELECT
    A2_COD,
    A2_LOJA,
    A2_NOME,
    A2_CGC,
    *
FROM
    SA2010
WHERE
    A2_COD = '002287';

SELECT
    A1_COD, A2_COD,
    A1_LOJA,
    A1_NOME, A2_NOME,
    A1_CGC,
    *
FROM
    SA1010 A
    INNER JOIN SA2010 ON 1 = 1
    AND A.A1_CGC = A2_CGC
WHERE
    A1_COD = '002287';