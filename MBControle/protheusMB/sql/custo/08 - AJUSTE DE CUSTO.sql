
-- LIMPA A TABELA DO SISTEMA
IF OBJECT_ID('CUSTOMB') IS NOT NULL
    DROP TABLE ERPPROD..CUSTOMB;

-- CRIA A TABELA DO SISTEMA
SELECT 
    FIL, B1_TIPO TIPO, COD, B1_DESC DESCRIC, CUSTO CUSTOHISTORICO, 
    B1_CUSTD CUSTOSTD, B1_ZZVLIND CUSTOCOMERCIAL, 
    B1_XCSTFAB CUSTOFABRICA
    INTO ERPPROD..CUSTOMB
FROM 
(
    SELECT
        FIL, COD,
        AVG(CUSTO) CUSTO

    FROM (
            SELECT
                B9_FILIAL FIL, B9_COD COD,
                SUM(B9_VINI1) / SUM(B9_QINI) CUSTO
            FROM
                ERPPROD..SB9010
            WHERE 1 = 1
                AND D_E_L_E_T_ = ' '
                AND B9_LOCAL IN ('01', '02', '04', '08', '09', '10', '11', '30', '97', 'QN')
                AND B9_DATA >= '20180101'
                AND B9_QINI > 0
                AND B9_VINI1 > 0
            GROUP BY 
                B9_FILIAL, B9_COD
        UNION ALL
            SELECT
                D2_FILIAL, D2_COD COD,
                SUM(D2_CUSTO1) / SUM(D2_QUANT) CUSTO
            FROM
                ERPPROD..SD2010 A INNER JOIN 
                ERPPROD..SF4010 B ON 1 = 1
                AND D2_TES = F4_CODIGO
                AND D2_FILIAL = F4_FILIAL
            WHERE 1 = 1
                AND A.D_E_L_E_T_ = ' '
                AND B.D_E_L_E_T_ = ' '
                AND D2_CUSTO1 > 0
                AND D2_QUANT > 0
                AND F4_ESTOQUE = 'S'
                AND D2_EMISSAO >= '20180101'
                AND D2_LOCAL IN ('01', '02', '04', '08', '09', '10', '11', '30', '97', 'QN')
            GROUP BY 
                D2_FILIAL, D2_COD
        UNION ALL
            SELECT
                D1_FILIAL, D1_COD COD,
                SUM(D1_CUSTO) / SUM(D1_QUANT) CUSTO
            FROM
                ERPPROD..SD1010 A INNER JOIN 
                ERPPROD..SF4010 B ON 1 = 1
                AND D1_TES = F4_CODIGO
                AND D1_FILIAL = F4_FILIAL
            WHERE 1 = 1
                AND A.D_E_L_E_T_ = ' '
                AND B.D_E_L_E_T_ = ' '
                AND D1_TIPO = 'N'
                AND D1_CUSTO > 0
                AND D1_QUANT > 0
                AND F4_ESTOQUE = 'S'
                AND D1_DTDIGIT >= '20180101'
                AND D1_LOCAL IN ('01', '02', '04', '08', '09', '10', '11', '30', '97', 'QN')
            GROUP BY 
                D1_FILIAL, D1_COD
        UNION ALL
            SELECT
                D3_FILIAL, D3_COD COD,
                SUM(D3_CUSTO1) / SUM(D3_QUANT) CUSTO
            FROM
                ERPPROD..SD3010 A
            WHERE 1 = 1
                AND A.D_E_L_E_T_ = ' '
                AND D3_CUSTO1 > 0
                AND D3_QUANT > 0
                AND D3_EMISSAO >= '20180101'
                AND D3_LOCAL IN ('01', '02', '04', '08', '09', '10', '11', '30', '97', 'QN')
            GROUP BY 
                D3_FILIAL, D3_COD
        -- FIM DA CONSULTA
    )K 
    --and COD = '0461           '
    GROUP BY FIL, COD
) X LEFT JOIN 
ERPPROD..SB1010 B ON 1 = 1
    AND FIL = B1_FILIAL 
    AND COD = B1_COD 
    AND D_E_L_E_T_ = ''
WHERE 1 = 1

/*

SELECT
    D3_COD,
    SUM(D3_CUSTO1) / SUM(D3_QUANT)
FROM
    SD3010 A
WHERE 1 = 1
    AND A.D_E_L_E_T_ = ' '
    AND D3_COD = '0461           '
    AND D3_CUSTO1 > 0
    AND D3_QUANT > 0
GROUP BY D3_COD
ORDER BY 2 DESC;

SELECT
    B9_FILIAL, B9_LOCAL, B9_COD COD,
    SUM(B9_VINI1) / SUM(B9_QINI) CUSTO
FROM
    SB9010
WHERE 1 = 1
    AND D_E_L_E_T_ = ' '
    AND B9_QINI > 0
    AND B9_VINI1 > 0
GROUP BY B9_FILIAL, B9_LOCAL, B9_COD
ORDER BY 4 DESC;


SELECT
    B9_FILIAL, B9_LOCAL, B9_COD, B9_QINI, B9_VINI1, B9_VINI1 / B9_QINI CUSTO, *
FROM
    SB9010
WHERE 1 = 1
    AND D_E_L_E_T_ = ' '
    AND B9_QINI > 0
    AND B9_VINI1 > 0
    AND B9_COD = '0461           '
ORDER BY 6 DESC;
*/


--SELECT B1_FILIAL, B1_COD, B1_TIPO, B1_DESC, B1_CUSTD, B1_ZZVLIND, B1_XCSTFAB FROM SB1010 WHERE B1_FILIAL = '01' AND B1_TIPO = 'PA'


SELECT * FROM ERPPROD..CUSTOMB ORDER BY 1