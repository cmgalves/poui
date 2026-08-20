
select * from 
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
	dif <> 0) a
order by
	1