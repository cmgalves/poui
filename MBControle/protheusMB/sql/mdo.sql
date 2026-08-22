DECLARE --.
--.
--.
@DATAINI VARCHAR(8),
@DATAFIM VARCHAR(8),
@ARMINI VARCHAR(2),
@ARMFIM VARCHAR(2),
@FILINI VARCHAR(2),
@FILFIM VARCHAR(2),
@PRODINI VARCHAR(15),
@MO01 VARCHAR(15),
@MO02 VARCHAR(15),
@MO03 VARCHAR(15),
@MO04 VARCHAR(15),
@MDO01 VARCHAR(15),
@MDO02 VARCHAR(15),
@MDO03 VARCHAR(15),
@MDO04 VARCHAR(15),
@PRODFIM VARCHAR(15)
SET
    @DATAINI = '20260301'
SET
    @DATAFIM = '20260331'
SET
    @ARMINI = ' '
SET
    @ARMFIM = 'ZZ'
SET
    @FILINI = '  '
SET
    @FILFIM = 'ZZ'
SET
    @MDO01 = 'MOD10201'
SET
    @MDO02 = 'MOD10203'
SET
    @MDO03 = 'MOD10204'
SET
    @MDO04 = 'MOD30101'
SET
    @MO01 = '10201'
SET
    @MO02 = '10203'
SET
    @MO03 = '10204'
SET
    @MO04 = '30101'
SET
    @PRODINI = ' '
SET
    @PRODFIM = 'ZZZZZ';

-- CONSULTA RETORNANDO OS CUSTOS CONTABILIZADOAS DE MOD POR MÊS
WITH CUSTOCONTABIL AS (
    SELECT
        CUSTO,
        ROUND(SUM(CREDITO), 2) CREDITO,
        ROUND(SUM(DEBITO), 2) DEBITO,
        ROUND(SUM(DEBITO) - SUM(CREDITO), 2) SALDO
    FROM
        (
            SELECT
                CT2_CCC CUSTO,
                CT2_VALOR CREDITO,
                0 DEBITO
            FROM
                CT2010
            WHERE
                1 = 1
                AND D_E_L_E_T_ = ' '
                AND CT2_FILIAL >= @FILINI
                AND CT2_FILIAL <= @FILFIM
                AND CT2_CCC IN ('10201', '10203', '10204', '30101')
                AND CT2_DATA >= @DATAINI
                AND CT2_DATA <= @DATAFIM
            UNION
            ALL
            SELECT
                CT2_CCD,
                0,
                CT2_VALOR
            FROM
                CT2010
            WHERE
                1 = 1
                AND D_E_L_E_T_ = ' '
                AND CT2_FILIAL >= @FILINI
                AND CT2_FILIAL <= @FILFIM
                AND CT2_CCD IN (@MO01, @MO02, @MO03, @MO04)
                AND CT2_DATA >= @DATAINI
                AND CT2_DATA <= @DATAFIM
        ) CTT
    GROUP BY
        CUSTO
),
-- LISTA DAS MOVIMENTAÇÕES DE MOD POR MÊS
MOVIMENTOS AS (
    SELECT
        D3_COD PRODUTO,
        SUBSTRING(D3_COD, 4, 5) CTT,
        ROUND(SUM(D3_QUANT), 2) QUANT,
        ROUND(SUM(D3_CUSTO1), 2) CUSTO
    FROM
        SD3010
    WHERE
        1 = 1
        AND D3_FILIAL >= @FILINI
        AND D3_FILIAL <= @FILFIM
        AND D3_EMISSAO >= @DATAINI
        AND D3_EMISSAO <= @DATAFIM
        AND D_E_L_E_T_ = ' '
        AND D3_COD IN (@MDO01, @MDO02, @MDO03, @MDO04)
    GROUP BY
        D3_COD
) --.
-- FIM DOS LANCAMENTOS NA SD3010
SELECT
    A.PRODUTO,
    A.QUANT,
    A.CUSTO,
    B.SALDO,
    B.CREDITO,
    B.DEBITO
FROM
    MOVIMENTOS A
    LEFT JOIN CUSTOCONTABIL B ON A.CTT = B.CUSTO
WHERE
    1 = 1;

SELECT
    CTT_CUSTO,
    CTT_DESC01,
    B1_COD,
    B1_DESC
FROM
    CTT010 A
    INNER JOIN SB1010 B ON 1 = 1
    AND CTT_CUSTO = SUBSTRING(B1_COD, 4, 5)
WHERE
    1 = 1
    AND A.D_E_L_E_T_ = ' '
    AND B.D_E_L_E_T_ = ' '
    AND LEFT(B1_COD, 3) = 'MOD'
    AND LEN(CTT_CUSTO) = 5 --.
    -- FIM DA CONSULTA DE CUSTOS CONTABILIZADOS DE MOD POR MÊS
;

SELECT
    TOP 5000 D3_OP OP,
    D3_LOCAL ARMAZEM,
    D3_COD PRODUTO,
    C2_DATRF FECHAMENTO,
    C2_QUANT QTDE_OP,
    C2_EMISSAO DIA_PROTHEUS,
    QTDE_D3,
    FEITAS,
    FEITAS - QTDE_D3 APONTAR,
    REFUGO,
    FEITAS - REFUGO BOAS,
    BOAS_PROD,
    BOAS_SALDO,
    REFUGO_PROD,
    REFUGO_SALDO,
    STS
FROM
    SC2010 A
    INNER JOIN (
        SELECT
            D3_FILIAL,
            D3_OP,
            D3_LOCAL,
            D3_COD,
            SUM(D3_QUANT) QTDE_D3
        FROM
            SD3010
        WHERE
            1 = 1
            AND D3_FILIAL = '01'
            AND D3_ESTORNO = ' '
            AND D3_CF = 'PR0'
        GROUP BY
            D3_FILIAL,
            D3_OP,
            D3_LOCAL,
            D3_COD
    ) SD3 ON 1 = 1
    AND D3_FILIAL = C2_FILIAL
    AND D3_OP = C2_NUM + C2_ITEM + C2_SEQUEN
    AND D3_COD = C2_PRODUTO
    AND D3_LOCAL = C2_LOCAL
    INNER JOIN (
        SELECT
            ZZA_FILIAL,
            ZZA_OP,
            SUM(FEITAS) FEITAS,
            SUM(BOAS_PROD) BOAS_PROD,
            SUM(BOAS_SALDO) BOAS_SALDO,
            SUM(REFUGO) REFUGO,
            SUM(REFUGO_PROD) REFUGO_PROD,
            SUM(REFUGO_SALDO) REFUGO_SALDO,
            MAX(STS) STS
        FROM
            (
                SELECT
                    ZZA_FILIAL,
                    ZZA_OP,
                    ZZA_DCREAT,
                    CASE
                        WHEN ZZA_TIPOTR = '1' THEN ZZA_QTDADE
                        ELSE 0
                    END FEITAS,
                    CASE
                        WHEN ZZA_TIPOTR = '1' THEN ZZA_APT012 + ZZA_ANTECI
                        ELSE 0
                    END BOAS_PROD,
                    CASE
                        WHEN ZZA_TIPOTR = '1' THEN ZZA_QTDADE - ZZA_APT012 + ZZA_ANTECI
                        ELSE 0
                    END BOAS_SALDO,
                    CASE
                        WHEN ZZA_TIPOTR = '2' THEN ZZA_QTDADE
                        ELSE 0
                    END REFUGO,
                    CASE
                        WHEN ZZA_TIPOTR = '2' THEN ZZA_APT012 + ZZA_ANTECI
                        ELSE 0
                    END REFUGO_PROD,
                    CASE
                        WHEN ZZA_TIPOTR = '2' THEN ZZA_QTDADE - ZZA_APT012 + ZZA_ANTECI
                        ELSE 0
                    END REFUGO_SALDO,
                    ZZA_STATUS STS
                FROM
                    ZZA010
                WHERE
                    1 = 1
                    AND D_E_L_E_T_ = ' '
                    AND ZZA_FILIAL = '01'
                    AND ZZA_QTDADE > 0
            ) D
        GROUP BY
            ZZA_FILIAL,
            ZZA_OP,
            STS
    ) ZZA ON 1 = 1
    AND ZZA_FILIAL = D3_FILIAL
    AND ZZA_OP = D3_OP
WHERE
    1 = 1
    AND A.D_E_L_E_T_ = ' ' --${xcWhere}
ORDER BY
    A.R_E_C_N_O_ DESC