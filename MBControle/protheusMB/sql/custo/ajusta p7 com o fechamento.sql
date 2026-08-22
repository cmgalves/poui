EXEC sp_Estoque_Ajusta_SaldoInicial_Fechamento '0001T          ','005','DE6',0,4.47925,'10','20251231'
SELECT 
	B9_FILIAL, B9_LOCAL, B9_COD, B9_VINI1, dif,  
	ROUND(-dif , 5) AJUSTE, 
	'EXEC sp_Estoque_Ajusta_SaldoInicial_Fechamento ''' + B9_COD+ ''',' + '''' +
	CASE WHEN ROUND(-dif , 5) < 0 THEN '005' ELSE '505' END + ''',' + '''' +
	CASE WHEN ROUND(-dif , 5) < 0 THEN 'DE6' ELSE 'RE6' END + ''',' + '' +
	CONVERT(VARCHAR(15), 0) + ',' + '' +
	CASE WHEN ROUND(dif , 5) < 0 THEN CONVERT(VARCHAR(15), ROUND(dif , 5) * -1 ) ELSE CONVERT(VARCHAR(15), ROUND(dif , 5)) END + ',''' + '' +
	B9_LOCAL + ''',' + '''' + '20251231''' execD3,
    'UPDATE SB9010 SET B9_VINI1 = ' + 
    REPLACE(CAST(CAST((B9_VINI1 + dif) AS DECIMAL(18,5)) AS VARCHAR(50)), ',', '.') + 
    ' WHERE B9_COD = ''' + B9_COD + 
    ''' AND B9_LOCAL = ''' + B9_LOCAL + 
    ''' AND B9_FILIAL = ''01'' AND B9_DATA = ''20251231'' AND D_E_L_E_T_ = '''';' AS execB9 
FROM 
(
SELECT 
	produto, dif 
FROM
	(
		SELECT 
			*, round(valor - VLRB9, 5) dif
		FROM 
			ERPPROD..TEMPPRODUTOS A INNER JOIN
			(
				SELECT 
					B9_COD PRODB9, SUM(B9_VINI1) VLRB9
				FROM 
					SB9010
				WHERE 1 = 1
					AND D_E_L_E_T_ = ''
					AND B9_FILIAL = '01'
					AND B9_DATA = '20251231'
				GROUP BY
					B9_COD
			)B ON 1 = 1
			AND produto = PRODB9
		WHERE 1 = 1
	)B
where
	dif <> 0) AA inner JOIN
	(
		SELECT 
			B9_FILIAL, B9_LOCAL, B9_COD, B9_VINI1
	
		FROM 
			(SELECT 
			B9_FILIAL, B9_LOCAL, B9_COD, B9_VINI1 
		FROM 
			SB9010 A INNER JOIN
			(
				SELECT 
					B9_COD PROD, MAX(B9_VINI1) VLR
				FROM 
					SB9010 
				WHERE 1 = 1
					AND B9_FILIAL = '01'
					AND B9_VINI1 > 0
					AND B9_DATA = '20251231'
				GROUP BY
					B9_COD
			)KK ON 1 = 1
			AND B9_COD = PROD	
			AND B9_VINI1 = VLR
		WHERE 1 = 1
			AND B9_FILIAL = '01'
			AND D_E_L_E_T_ = ''
			AND B9_DATA = '20251231') A 
		WHERE 1 = 1
	)KK ON 1 = 1
		AND produto = B9_COD 
	order by
		3
	
	/*
	EXEC sp_Estoque_Ajusta_SaldoInicial_Fechamento '0001T          ','005','DE6',0,4.47203,'10','20251231'	
	UPDATE SB9010 SET B9_VINI1 = 2087.22000 WHERE B9_COD = '0001T          ' AND B9_LOCAL = '10' AND B9_FILIAL = '01' AND B9_DATA = '20251231' AND D_E_L_E_T_ = '';
	*/