CREATE
OR ALTER PROCEDURE sp_pcp_estoque_atual_entrada_saida @xcArm VARCHAR(2),
@xcProduto VARCHAR(15) AS BEGIN -- Procedure logic here
SELECT
    B2_FILIAL,
    B2_LOCAL,
    B2_COD,
    B1_TIPO,
    B2_LOCAL,
    B2_QATU,
    B2_CM1,
    B2_QFIM,
    B2_CMFIM1,
    B1_ZZVLIND,
    ISNULL(D.CM_ENT, 0) CM_ENT,
    ISNULL(SAI.CM_SAI, 0) CM_SAI
FROM
    SB2010 A
    INNER JOIN SB1010 B ON 1 = 1
    AND B2_FILIAL = B1_FILIAL
    AND B2_COD = B1_COD
    LEFT JOIN (
        SELECT
            D1_FILIAL,
            D1_COD,
            SUM(D1_QUANT) AS QTDE,
            SUM(D1_CUSTO) AS CUSTO,
            SUM(D1_CUSTO) / SUM(D1_QUANT) CM_ENT
        FROM
            SD1010
        WHERE
            1 = 1
            AND D_E_L_E_T_ = ' '
            AND D1_FILIAL = '01'
            AND D1_QUANT > 0
            AND CONVERT(VARCHAR(8), GETDATE() - 365, 112) <= D1_DTDIGIT
        GROUP BY
            D1_FILIAL,
            D1_COD
    ) D ON 1 = 1
    AND B2_FILIAL = D1_FILIAL
    AND B2_COD = D1_COD
    LEFT JOIN(
        SELECT
            D2_FILIAL,
            D2_COD,
            SUM(D2_QUANT) AS QTDE,
            SUM(D2_CUSTO1) AS CUSTO,
            SUM(D2_CUSTO1) / SUM(D2_QUANT) AS CM_SAI
        FROM
            SD2010
        WHERE
            1 = 1
            AND D_E_L_E_T_ = ' '
            AND D2_FILIAL = '01'
            AND D2_QUANT > 0
            AND CONVERT(VARCHAR(8), GETDATE() - 365, 112) <= D2_EMISSAO
        GROUP BY
            D2_FILIAL,
            D2_COD
    ) SAI ON 1 = 1
    AND B2_FILIAL = D2_FILIAL
    AND B2_COD = D2_COD
WHERE
    1 = 1
    AND A.D_E_L_E_T_ = ' '
    AND B.D_E_L_E_T_ = ' '
    AND (
        B2_QATU != 0
        OR B2_CM1 != 0
        OR B2_QFIM != 0
        OR B2_CMFIM1 != 0
        OR B1_ZZVLIND != 0
    );

END
;

-- exec sp_pcp_estoque_atual_entrada_saida
--     @xcArm = '01',
--     @xcProduto = '9415';


 
SELECT
    D1_FILIAL,
    D1_COD,
    SUM(D1_QUANT) AS QTDE,
    SUM(D1_CUSTO) AS CUSTO
FROM
    SD1010
WHERE
    1 = 1
    AND D_E_L_E_T_ = ' '
    AND D1_FILIAL = '01'
    AND CONVERT(VARCHAR(8), GETDATE() - 365, 112) <= D1_DTDIGIT
GROUP BY
    D1_FILIAL,
    D1_COD;

SELECT
    D2_FILIAL,
    D2_COD,
    SUM(D2_QUANT) AS QTDE,
    SUM(D2_CUSTO1) AS CUSTO,
    SUM(D2_CUSTO1) / SUM(D2_QUANT) AS CM_SAI
FROM
    SD2010
WHERE
    1 = 1
    AND D_E_L_E_T_ = ' '
    AND D2_FILIAL = '01'
    AND D2_QUANT > 0
    AND CONVERT(VARCHAR(8), GETDATE() - 365, 112) <= D2_EMISSAO
GROUP BY
    D2_FILIAL,
    D2_COD
    ORDER BY 3 DESC;