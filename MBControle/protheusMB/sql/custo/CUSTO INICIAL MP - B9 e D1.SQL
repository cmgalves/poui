-- CONSULTA PARA VERIFICAR O CUSTO DA MATERIA PRIMA NO FECHAMENTO DO ESTOQUE COM O CUSTO DE ENTRADA NO PERIODO DE FECHAMENTO E COMPRAS REALIZADAS NO PERIODO DE FECHAMENTO
SELECT
    B9_FILIAL FILIAL, B9_COD PRODUTO,
    B9_LOCAL ARMAZEM,
    B9_CM1 CUSTO_INICIAL,
    CASE
        WHEN D1_QUANT = 0 THEN 0
        ELSE ROUND(D1_CUSTO / D1_QUANT, 5)
    END CUSTO_COMPRA,
    ROUND(B9_CM1 / CASE
        WHEN D1_QUANT = 0 THEN 0
        ELSE D1_CUSTO / D1_QUANT
    END, 3) VARICAO,
    D1_DOC NOTA,
    D1_SERIE SERIE,
    B.D1_DTDIGIT ENTRADA, QTD
FROM
    SB9010 A
    INNER JOIN SD1010 B ON 1 = 1
    AND A.B9_FILIAL = B.D1_FILIAL
    AND A.B9_LOCAL = B.D1_LOCAL
    AND A.B9_COD = B.D1_COD
    INNER JOIN SB1010 C ON 1 = 1
    AND A.B9_FILIAL = C.B1_FILIAL
    AND A.B9_COD = C.B1_COD
    INNER JOIN SF4010 D ON 1 = 1
    AND B.D1_FILIAL = D.F4_FILIAL
    AND B.D1_TES = D.F4_CODIGO
    INNER JOIN (
        SELECT
            D1_FILIAL,
            D1_LOCAL,
            D1_COD,
            MAX(A.R_E_C_N_O_) AS REC
        FROM
            SD1010 A
            INNER JOIN SB1010 B ON 1 = 1
            AND A.D1_FILIAL = B.B1_FILIAL
            AND A.D1_COD = B.B1_COD
        WHERE
            1 = 1
            AND B1_TIPO = 'MP'
            AND A.D1_TIPO = 'N'
            AND A.D_E_L_E_T_ = ' '
            AND B.D_E_L_E_T_ = ' '
        GROUP BY
            D1_FILIAL,
            D1_LOCAL,
            D1_COD
    ) E ON 1 = 1
    AND B.D1_FILIAL = E.D1_FILIAL
    AND B.D1_LOCAL = E.D1_LOCAL
    AND B.D1_COD = E.D1_COD
    AND B.R_E_C_N_O_ = E.REC INNER JOIN
    (
        SELECT
            D3_FILIAL, D3_LOCAL, D3_COD, COUNT(*) QTD
        FROM
            SD3010 A INNER JOIN SB1010 C ON 1 = 1
            AND A.D3_FILIAL = C.B1_FILIAL
            AND A.D3_COD = C.B1_COD
        WHERE 1 = 1
            AND C.B1_TIPO = 'MP'
            AND A.D_E_L_E_T_ = ' '
            AND C.D_E_L_E_T_ = ' '
            AND D3_EMISSAO >= '20200101'
        GROUP BY
            D3_FILIAL,
            D3_LOCAL,
            D3_COD        
    ) F ON 1 = 1
    AND B.D1_FILIAL = F.D3_FILIAL
    AND B.D1_LOCAL = F.D3_LOCAL
    AND B.D1_COD = F.D3_COD 
WHERE
    1 = 1
    AND A.B9_DATA = '20260531'
    AND B9_QINI > 0
    AND B1_TIPO = 'MP'
    AND D1_TIPO = 'N'
    AND F4_ESTOQUE = 'S'
    AND A.D_E_L_E_T_ = ' '
    AND B.D_E_L_E_T_ = ' '
    AND C.D_E_L_E_T_ = ' '
    AND D.D_E_L_E_T_ = ' ';

