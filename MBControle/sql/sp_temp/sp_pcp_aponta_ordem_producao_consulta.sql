SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

ALTER   procedure [dbo].[sp_pcp_aponta_ordem_producao_consulta]
	@DIAFECHA VARCHAR(8),
	@PROD VARCHAR(15) as

/*
sp_pcp_aponta_ordem_producao_consulta '', '';
*/

IF @DIAFECHA = ''
	BEGIN
		SET @DIAFECHA = (SELECT MAX(B9_DATA) FROM SB9010 WHERE D_E_L_E_T_ = '' AND B9_FILIAL = '01')
	END

SELECT
	RTRIM(OP) OP, RTRIM(PRODUTO) PRODUTO,
	ARMAZEM, QTDE, FEITAS, DIAOP,
	APONTADO, APONTAR, ESTORNAR, REFUGO
FROM
	(
		SELECT
			C2_OP  COLLATE DATABASE_DEFAULT OP,
			C2_PRODUTO COLLATE DATABASE_DEFAULT PRODUTO,
			C2_LOCAL ARMAZEM, C2_QUANT QTDE,
			FEITAS, APONTADO, REFUGO, C2_EMISSAO DIAOP,
			CASE
				WHEN FEITAS > APONTADO
				THEN FEITAS - APONTADO
				ELSE 0
			END APONTAR,
			CASE
				WHEN FEITAS < APONTADO
				THEN APONTADO - FEITAS
				ELSE 0
			END ESTORNAR
		FROM
			ERPPROD..SC2010 A INNER JOIN
			  (
					SELECT
						a.code COLLATE DATABASE_DEFAULT OP,
						c.Code COLLATE DATABASE_DEFAULT PRODUTO,
						isnull(SUM(b.WOShiftProd + b.WOShiftScrap), 0) FEITAS,
						isnull(SUM(b.WOShiftScrap), 0) REFUGO, APONTADO
					FROM
						PCFactory..TBLWOhd a with (nolock) left join --tabela das ops
						PCFactory..TBLProductionEv b with (nolock) on --lançamentos
						a.idwohd = b.idwohd left join
						PCFactory..TBLProduct c with (nolock) on  --tabela de produo
						a.IDProduct = c.IDProduct left join
					  (
						SELECT
							D3_OP COLLATE DATABASE_DEFAULT D3_OP,
							D3_COD COLLATE DATABASE_DEFAULT D3_COD, SUM(D3_QUANT) APONTADO
						FROM
							ERPPROD..SD3010
						WHERE 1 = 1
							AND D_E_L_E_T_ = ''
							AND D3_CF = 'PR0'
							AND D3_ESTORNO = ''
							AND D3_FILIAL = '01'
						GROUP BY
							D3_OP, D3_COD
					   )d ON 1 = 1
					   AND a.code = D3_OP
					   AND c.Code = D3_COD
					WHERE 1 = 1
						and b.WOShiftProd > 0
						--and a.code = '20834801002'
					GROUP BY
							a.code, c.Code, APONTADO
			  ) B ON 1 = 1
			  AND C2_OP = OP
			  AND C2_PRODUTO = PRODUTO
		WHERE 1 = 1
			AND D_E_L_E_T_ = ''
			AND C2_FILIAL = '01'
			AND C2_EMISSAO > @DIAFECHA
			--CONVERT(VARCHAR(8), GETDATE() - 180, 112)
	)OP
WHERE 1 = 1
	--AND REFUGO > 0 OR APONTAR > 0 OR ESTORNAR > 0
	AND (@PROD IS NULL OR PRODUTO LIKE '%' + RTRIM(@PROD) + '%')
	--AND OP < '18857201002   '
ORDER BY
	OP

/*
sp_pcp_aponta_ordem_producao_consulta '', '5826'
*/
GO
