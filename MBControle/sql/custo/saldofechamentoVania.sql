
SELECT
	B9_DATA Dia,
	B9_COD Produto,
	B1_DESC Descricao,
	SUM(B9_QINI) SaldoFinal
FROM
	ERPPROD..SB9010 A WITH (NOLOCK) INNER JOIN
	ERPPROD..SB1010 B WITH (NOLOCK) ON
	B9_COD = B1_COD
WHERE
	B1_FILIAL = '01' AND
	A.D_E_L_E_T_ = '' AND
	B.D_E_L_E_T_ = '' AND
	B9_FILIAL = '01' AND
	B9_DATA >= convert(varchar(8), dateadd(m,-3,getdate()), 112)
GROUP BY
	B9_DATA, B9_COD, B1_DESC
ORDER BY 4
;


select *
FROM fiscalSaldoB9Fechamento;

select
	*
from
	SD3010
where 1 = 1
	AND D3_EMISSAO = '20251231'
	AND D_E_L_E_T_ = ' '
	AND D3_DOC = 'AJU251231';

UPDATE 
	SD3010 
SET
	D_E_L_E_T_ = '*' , 
	D3_FILIAL = 'X1'
where 1 = 1
	AND D3_EMISSAO = '20251231'
	AND D_E_L_E_T_ = ' '
	AND D3_DOC = 'AJU251231';

