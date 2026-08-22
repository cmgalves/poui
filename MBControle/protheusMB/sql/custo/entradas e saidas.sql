--ALTER View [dbo].[vw_Fechamento_Estoque_Ini_Mov_Fim] as
--Grant select on vw_Fechamento_Estoque_Ini_Mov_Fim to cubo

SELECT 
		Filial, Armazem, Referência, 
		[Qtde Inicio], Movimento, Round([Saldo Final],2) 'Saldo Final',
		Round([Valor Inicio],2) 'Valor Inicio', Round(Custo, 2) 'Custo', 
		Round([Valor Final],2) 'Valor Final', Tipo,
		Round(B2_QATU,2) 'Qtde B2', B2_VATU1 'Valor B2', 
		Round([Saldo Final] - B2_QATU,1) 'Diferença Quantidade',
		Round([Valor Final] - B2_VATU1,0,2) 'Diferença Valor'
FROM
	SB2010 A INNER JOIN
	(
	SELECT 
		B9_FILIAL Filial, B9_LOCAL Armazem, B9_COD Referência, 
		B9_QINI 'Qtde Inicio', ISNULL(Movimento,0) Movimento, 
		B9_QINI + ISNULL(Movimento,0) 'Saldo Final',
		B9_VINI1 'Valor Inicio', ISNULL(Custo,0) Custo, 
		B9_VINI1 + ISNULL(Custo,0) 'Valor Final', C.B1_TIPO Tipo
	FROM
		SB9010 A INNER JOIN
		SB1010 C ON 
		B9_COD = B1_COD LEFT JOIN 
	(
		SELECT 
			Filial, Armazem, Referência, 
			Sum(Quantidade) Movimento, Sum(Custo) Custo, B1_TIPO
		FROM
		(
			SELECT 
				D1_FILIAL Filial, 
				D1_LOCAL Armazem, 
				D1_COD Referência, 
				SUM(D1_QUANT) 'Quantidade', 
				SUM(D1_CUSTO) 'Custo',
				B1_TIPO
			FROM 
				SD1010 A INNER JOIN
				SF4010 B ON
				D1_TES = F4_CODIGO INNER JOIN
				SB1010 C ON
				D1_COD = B1_COD
			WHERE 
				D1_FILIAL = '01 ' AND 
				D1_LOCAL BETWEEN '01' AND '98' AND 
				A.D_E_L_E_T_ = ' '  AND
				D1_FILIAL = '01 ' AND 
				B.D_E_L_E_T_ = ' '  AND
				F4_ESTOQUE = 'S'  AND
				LEFT(D1_DTDIGIT,6) = (SELECT	LEFT(CONVERT(VARCHAR(8),CONVERT(DATETIME,MAX(B9_DATA)) + 1,112),6) FROM SB9010 WHERE B9_LOCAL BETWEEN '01' AND '98' AND B9_FILIAL = '01' AND D_E_L_E_T_ = '')
			GROUP BY
				D1_FILIAL, D1_LOCAL, D1_COD, B1_TIPO

			UNION ALL

			SELECT 
				D2_FILIAL Filial, 
				D2_LOCAL Armazem, 
				D2_COD Referência, 
				SUM(-D2_QUANT) 'Quantidade', 
				SUM(-D2_CUSTO1) 'Custo',
				B1_TIPO
			FROM 
				SD2010 A INNER JOIN
				SF4010 B ON
				D2_TES = F4_CODIGO INNER JOIN
				SB1010 C ON
				D2_COD = B1_COD
			WHERE 
				D2_FILIAL = '01 ' AND
				D2_LOCAL BETWEEN '01' AND '98' AND  
				A.D_E_L_E_T_ = ' '  AND
				B1_FILIAL = '01 ' AND 
				C.D_E_L_E_T_ = ' '  AND
				F4_FILIAL = '01 ' AND 
				B.D_E_L_E_T_ = ' '  AND
				F4_ESTOQUE = 'S'  AND
				LEFT(D2_EMISSAO,6) = (SELECT	LEFT(CONVERT(VARCHAR(8),CONVERT(DATETIME,MAX(B9_DATA)) + 1,112),6) FROM SB9010 WHERE B9_LOCAL BETWEEN '01' AND '98' AND  B9_FILIAL = '01' AND D_E_L_E_T_ = '')
			GROUP BY
				D2_FILIAL, D2_LOCAL, D2_COD, B1_TIPO

			UNION ALL

			SELECT 
				D3_FILIAL Filial, 
				D3_LOCAL Armazem, 
				D3_COD Referência, 
				SUM(D3_QUANT) 'Quantidade', 
				SUM(D3_CUSTO1) 'Custo',
				B1_TIPO
			FROM 
				SD3010 A INNER JOIN
				SB1010 B ON
				D3_COD = B1_COD
			WHERE 
				D3_FILIAL = '01 ' AND
				D3_LOCAL BETWEEN '01' AND '98' AND  
				A.D_E_L_E_T_ = ' '  AND
				B1_FILIAL = '01 ' AND 
				B.D_E_L_E_T_ = ' '  AND
				LEFT(D3_EMISSAO,6) = (SELECT	LEFT(CONVERT(VARCHAR(8),CONVERT(DATETIME,MAX(B9_DATA)) + 1,112),6) FROM SB9010 WHERE B9_LOCAL BETWEEN '01' AND '98' AND  B9_FILIAL = '01' AND D_E_L_E_T_ = '') AND
				D3_TM <= '500'
			GROUP BY
				D3_FILIAL, D3_LOCAL, D3_COD, B1_TIPO

			UNION ALL

			SELECT 
				D3_FILIAL Filial, 
				D3_LOCAL Armazem, 
				D3_COD Referência, 
				SUM(-D3_QUANT) 'Quantidade', 
				SUM(-D3_CUSTO1) 'Custo',
				B1_TIPO
			FROM 
				SD3010 A INNER JOIN
				SB1010 B ON
				D3_COD = B1_COD
			WHERE 
				D3_FILIAL = '01 ' AND
				D3_LOCAL BETWEEN '01' AND '98' AND  
				A.D_E_L_E_T_ = ' '  AND
				B1_FILIAL = '01 ' AND 
				B.D_E_L_E_T_ = ' '  AND
				LEFT(D3_EMISSAO,6) = (SELECT	LEFT(CONVERT(VARCHAR(8),CONVERT(DATETIME,MAX(B9_DATA)) + 1,112),6) FROM SB9010 WHERE B9_LOCAL BETWEEN '01' AND '98' AND  B9_FILIAL = '01' AND D_E_L_E_T_ = '') AND
				D3_TM  > '500'
			GROUP BY
				D3_FILIAL, D3_LOCAL, D3_COD, B1_TIPO

			) B
		GROUP BY
			Filial, Armazem, Referência, B1_TIPO
	) E ON
		B9_FILIAL = Filial AND 
		B9_LOCAL = Armazem AND 
		B9_COD = Referência
	WHERE
		B9_DATA = (SELECT	MAX(B9_DATA) FROM SB9010 WHERE B9_LOCAL BETWEEN '01' AND '98' AND  B9_FILIAL = '01' AND D_E_L_E_T_ = '') AND
		B9_FILIAL = '01' AND
		B9_LOCAL BETWEEN '01' AND '98' AND 
		A.D_E_L_E_T_ = ''	

	UNION ALL

	SELECT
		Filial, Armazem, Referência, 
		0 'Qtde Inicio', ISNULL(Movimento,0) Movimento, 
		0 + ISNULL(Movimento,0) 'Saldo Final',
		0 'Valor Inicio', ISNULL(Custo,0) Custo, 
		0 + ISNULL(Custo,0) 'Valor Final',
		B1_TIPO
	FROM
	(
	SELECT 
		Filial, Armazem, Referência, 
		Sum(Quantidade) Movimento, Sum(Custo) Custo, B1_TIPO
	FROM
	(
	SELECT 
		D1_FILIAL Filial, 
		D1_LOCAL Armazem, 
		D1_COD Referência, 
		SUM(D1_QUANT) 'Quantidade', 
		SUM(D1_CUSTO) 'Custo',
		B1_TIPO
	FROM 
		SD1010 A INNER JOIN
		SF4010 B ON
		D1_TES = F4_CODIGO INNER JOIN
		SB1010 C ON
		D1_COD = B1_COD
	WHERE 
		D1_FILIAL = '01 ' AND 
		D1_LOCAL BETWEEN '01' AND '98' AND 
		A.D_E_L_E_T_ = ' '  AND
		D1_FILIAL = '01 ' AND 
		B.D_E_L_E_T_ = ' '  AND
		F4_ESTOQUE = 'S'  AND
		LEFT(D1_DTDIGIT,6) = (SELECT	LEFT(CONVERT(VARCHAR(8),CONVERT(DATETIME,MAX(B9_DATA)) + 1,112),6) FROM SB9010 WHERE B9_LOCAL BETWEEN '01' AND '98' AND  B9_FILIAL = '01' AND D_E_L_E_T_ = '')
	GROUP BY
		D1_FILIAL, D1_LOCAL, D1_COD, B1_TIPO

	UNION ALL

	SELECT 
		D2_FILIAL Filial, 
		D2_LOCAL Armazem, 
		D2_COD Referência, 
		SUM(-D2_QUANT) 'Quantidade', 
		SUM(-D2_CUSTO1) 'Custo',
		B1_TIPO
	FROM 
		SD2010 A INNER JOIN
		SF4010 B ON
		D2_TES = F4_CODIGO INNER JOIN
		SB1010 C ON
		D2_COD = B1_COD
	WHERE 
		D2_FILIAL = '01 ' AND
		D2_LOCAL BETWEEN '01' AND '98' AND  
		A.D_E_L_E_T_ = ' '  AND
		B1_FILIAL = '01 ' AND 
		C.D_E_L_E_T_ = ' '  AND
		F4_FILIAL = '01 ' AND 
		B.D_E_L_E_T_ = ' '  AND
		F4_ESTOQUE = 'S'  AND
		LEFT(D2_EMISSAO,6) = (SELECT	LEFT(CONVERT(VARCHAR(8),CONVERT(DATETIME,MAX(B9_DATA)) + 1,112),6) FROM SB9010 WHERE B9_LOCAL BETWEEN '01' AND '98' AND  B9_FILIAL = '01' AND D_E_L_E_T_ = '')
	GROUP BY
		D2_FILIAL, D2_LOCAL, D2_COD, B1_TIPO

	UNION ALL

	SELECT 
		D3_FILIAL Filial, 
		D3_LOCAL Armazem, 
		D3_COD Referência, 
		SUM(D3_QUANT) 'Quantidade', 
		SUM(D3_CUSTO1) 'Custo',
		B1_TIPO
	FROM 
		SD3010 A INNER JOIN
		SB1010 B ON
		D3_COD = B1_COD
	WHERE 
		D3_FILIAL = '01 ' AND
		D3_LOCAL BETWEEN '01' AND '98' AND  
		A.D_E_L_E_T_ = ' '  AND
		B1_FILIAL = '01 ' AND 
		B.D_E_L_E_T_ = ' '  AND
		LEFT(D3_EMISSAO,6) = (SELECT	LEFT(CONVERT(VARCHAR(8),CONVERT(DATETIME,MAX(B9_DATA)) + 1,112),6) FROM SB9010 WHERE B9_LOCAL BETWEEN '01' AND '98' AND  B9_FILIAL = '01' AND D_E_L_E_T_ = '') AND
		D3_TM <= '500'
	GROUP BY
		D3_FILIAL, D3_LOCAL, D3_COD, B1_TIPO



	UNION ALL

	SELECT 
		D3_FILIAL Filial, 
		D3_LOCAL Armazem, 
		D3_COD Referência, 
		SUM(-D3_QUANT) 'Quantidade', 
		SUM(-D3_CUSTO1) 'Custo', 
		B1_TIPO
	FROM 
		SD3010 A INNER JOIN
		SB1010 B ON
		D3_COD = B1_COD
	WHERE 
		D3_FILIAL = '01 ' AND
		D3_LOCAL BETWEEN '01' AND '98' AND  
		B.D_E_L_E_T_ = ' '  AND
		B1_FILIAL = '01 ' AND 
		A.D_E_L_E_T_ = ' '  AND
		LEFT(D3_EMISSAO,6) = (SELECT	LEFT(CONVERT(VARCHAR(8),CONVERT(DATETIME,MAX(B9_DATA)) + 1,112),6) FROM SB9010 WHERE B9_LOCAL BETWEEN '01' AND '98' AND  B9_FILIAL = '01' AND D_E_L_E_T_ = '') AND
		D3_TM  > '500'
	GROUP BY
		D3_FILIAL, D3_LOCAL, D3_COD, B1_TIPO

	) B

	GROUP BY
		Filial, Armazem, Referência, B1_TIPO
	) C  
	WHERE
		NOT EXISTS (
		SELECT
			B9_FILIAL
		FROM
			SB9010
		WHERE
			B9_DATA = (SELECT	MAX(B9_DATA) FROM SB9010 WHERE B9_LOCAL BETWEEN '01' AND '98' AND B9_FILIAL = '01' AND D_E_L_E_T_ = '') AND
			B9_FILIAL = '01' AND
			B9_LOCAL BETWEEN '01' AND '98' AND 
			D_E_L_E_T_ = '' AND
			B9_FILIAL = Filial AND 
			B9_LOCAL = Armazem AND 
			B9_COD = Referência
		)

	) R ON
	B2_FILIAL = Filial AND
	B2_LOCAL = Armazem AND
	B2_COD = Referência
WHERE
	B2_FILIAL = '01' AND
	D_E_L_E_T_ = ''
GO


