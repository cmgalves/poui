                    SELECT TOP 1000
                        D3_OP OP, D3_LOCAL ARMAZEM, D3_COD PRODUTO, C2_DATRF FECHAMENTO,
                        C2_QUANT QTDE_OP, C2_EMISSAO DIA_PROTHEUS, QTDE_D3, BOAS,
                        BOAS_PROD, BOAS_SALDO, REFUGO, REFUGO_PROD, REFUGO_SALDO
                    FROM
                        SC2010 A INNER JOIN (
                            SELECT
                                D3_FILIAL, D3_OP, D3_LOCAL, D3_COD,
                                SUM(D3_QUANT) QTDE_D3
                            FROM
                                SD3010
                            WHERE
                                1 = 1
                                AND D3_FILIAL = '01'
                                AND D3_ESTORNO = ' '
                                AND D3_CF = 'PR0'
                            GROUP BY
                                D3_FILIAL, D3_OP, D3_LOCAL, D3_COD
                        ) SD3 ON 1 = 1
                        AND D3_FILIAL = C2_FILIAL
                        AND D3_OP = C2_NUM + C2_ITEM + C2_SEQUEN
                        AND D3_COD = C2_PRODUTO
                        AND D3_LOCAL = C2_LOCAL
                        INNER JOIN (
                            SELECT
                                ZZA_FILIAL, ZZA_OP, SUM(BOAS) BOAS,
                                SUM(BOAS_PROD) BOAS_PROD, SUM(BOAS_SALDO) BOAS_SALDO,
                                SUM(REFUGO) REFUGO, SUM(REFUGO_PROD) REFUGO_PROD,
                                SUM(REFUGO_SALDO) REFUGO_SALDO
                            FROM
                                (
                                    SELECT
                                        ZZA_FILIAL, ZZA_OP, ZZA_DCREAT,
                                        CASE
                                            WHEN ZZA_TIPOTR = '1' THEN ZZA_QTDADE
                                            ELSE 0
                                        END BOAS,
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
                                        END REFUGO_SALDO
                                    FROM
                                        ZZA010
                                    WHERE
                                        1 = 1
                                        AND D_E_L_E_T_ = ' '
                                        AND ZZA_FILIAL = '01'
                                        AND ZZA_QTDADE > 0
                                )D
                                GROUP BY
                                    ZZA_FILIAL, ZZA_OP
                        ) ZZA ON 1 = 1
                        AND ZZA_FILIAL = D3_FILIAL
                        AND ZZA_OP = D3_OP
                    WHERE
                        1 = 1
                        AND A.D_E_L_E_T_ = ' '
                        -- ${xcWhere}
                    ORDER BY
                        A.R_E_C_N_O_ DESC;


SELECT
	*
FROM
	PCF_INTEG.dbo.TBLOutWOStatus;

SELECT
	ZZA_FILIAL,
	ZZA_OP,
	ZZA_DCREAT,
	CASE
		WHEN ZZA_TIPOTR = '1' THEN SUM(ZZA_QTDADE)
		ELSE 0
	END BOAS,
	CASE
		WHEN ZZA_TIPOTR = '1' THEN SUM(ZZA_APT012 + ZZA_ANTECI)
		ELSE 0
	END BOAS_PROD,
	CASE
		WHEN ZZA_TIPOTR = '1' THEN SUM(ZZA_QTDADE - ZZA_APT012 + ZZA_ANTECI)
		ELSE 0
	END BOAS_SALDO,
	CASE
		WHEN ZZA_TIPOTR = '2' THEN SUM(ZZA_QTDADE)
		ELSE 0
	END REFUGO,
	CASE
		WHEN ZZA_TIPOTR = '2' THEN SUM(ZZA_APT012 + ZZA_ANTECI)
		ELSE 0
	END REFUGO_PROD,
	CASE
		WHEN ZZA_TIPOTR = '2' THEN SUM(ZZA_QTDADE - ZZA_APT012 + ZZA_ANTECI)
		ELSE 0
	END REFUGO_SALDO
FROM
	ZZA010
WHERE
	1 = 1
	AND D_E_L_E_T_ = ' '
	AND ZZA_FILIAL = '01'
	AND ZZA_QTDADE > 0
	AND ZZA_DCREAT >= '20260501'
GROUP BY
	ZZA_FILIAL,
	ZZA_OP,
	ZZA_DCREAT,
	ZZA_TIPOTR
ORDER BY
	ZZA_OP;

SELECT
	*
FROM
	SC2010
WHERE
	C2_NUM + C2_ITEM + C2_SEQUEN = '103PA000119';

SELECT
	D3_OP OP,
	D3_LOCAL ARMAZEM,
	D3_COD PRODUTO,
	SUM(D3_QUANT) QTDE_D3
FROM
	SD3010
WHERE
	1 = 1
	AND D3_FILIAL = '01'
	AND D3_ESTORNO = ' '
	AND D3_CF = 'PR0'
GROUP BY
	D3_OP,
	D3_LOCAL,
	D3_COD
ORDER BY
	1;
