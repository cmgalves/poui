SELECT op, format(sum(qtde), 'N2', 'pt-BR') FROM (
SELECT
	a.code op,
	d.code produto,
	sum(b.WOShiftProd)qtde,
	convert(varchar(10), b.DtTimeStamp, 112) dtime,
	format(sum(b.WOShiftRunT), 'N2', 'pt-BR') segundos,
	b.idwohd chave,
	a.status
FROM
	PCFactory..TBLWOhd a with (nolock) inner join --tabela das ops
	PCFactory..TBLProductionEv b with (nolock) on --lanamentos
	a.idwohd = b.idwohd inner join
	PCFactory..TBLProduct d with (nolock) on  --tabela de produo
	a.IDProduct = d.IDProduct
where 1 = 1
	and b.WOShiftProd > 0
group by
	a.code,
	d.code,
	b.idwohd,
	a.status,
	convert(varchar(10), b.DtTimeStamp, 112)
)j
where 1 = 1
	and op = '20373601002'
group by
	op


SELECT  
	 *  
FROM  
( 
SELECT  
	MIN(A.R_E_C_N_O_) MINI, 
	MAX(A.R_E_C_N_O_) MAXI, 
	ZZA_OP OP, ZZA_PROD PROD,   
	MAX(ZZA_DTAPON) DIA, 
	SUM(ZZA_QTDADE) QTDE, 
	SUM(ZZA_ANTECI) ANTEC, 
	SUM(ZZA_APT012) APONTA, 
	SUM(ZZA_QTDADE - ZZA_ANTECI - ZZA_APT012) SALDO, 
	ZZA_TIPOTR TIPO,  
	ZZA_OPERAC OPER,   
	ZZA_RECURS RECS, MAX(ZZA_ID) ID, COUNT(*) REG_QTD, ZZA_STATUS STS
FROM   
	ZZA010 A WITH (NOLOCK)
WHERE   
	A.ZZA_FILIAL = '01' AND   
	--A.ZZA_INTEGR = '1' AND   
	A.D_E_L_E_T_ = ' '  
GROUP BY  
	A.ZZA_OP, A.ZZA_PROD, A.ZZA_TIPOTR, A.ZZA_OPERAC, A.ZZA_RECURS, 
	A.ZZA_STATUS 
HAVING  
	SUM(A.ZZA_QTDADE) > 0  
)B 
WHERE 
	OP = '20373601002' 
ORDER BY   
	1 


SELECT 
	D3_OP, SUM(D3_QUANT) 
FROM 
	SD3010 
WHERE 1 = 1 
	AND D_E_L_E_T_ = ''
	--AND D3_COD = 'MSA02760605840'
	AND D3_OP = '20373601002'
	AND D3_CF = 'PR0'
GROUP BY
	D3_OP
SELECT 
	*
FROM 
	SD3010 
WHERE 1 = 1 
	AND D_E_L_E_T_ = ''
	--AND D3_COD = 'MSA02760605840'
	AND D3_OP = '20373601002'
	--AND D3_CF = 'PR0'
