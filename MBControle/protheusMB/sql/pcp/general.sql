SELECT *
FROM PCFactory..TBLWOhd with (nolock)

SELECT *
FROM ERPPROD..SD3010 with (nolock)
WHERE 1 = 1
    AND D3_FILIAL = '01'
    AND D3_EMISSAO >= '20260422'
    AND D3_CF = 'PR0'
	-- AND D3_OP = '19456701002'
	-- AND D3_TM = '013'
    ;