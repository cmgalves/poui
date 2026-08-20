INSERT INTO 	
	PCF_INTEG.dbo.TBLInBillMat (
	WOCode, WODetCode, ProductCode, 
	TotalQty, MatYield, BatchQty, 
	MatFactor, FlgBackFlush, Integrated)

SELECT 
	D4_OP, ISNULL(G2_CODIGO, ''), D4_COD, 
	D4_QTDEORI,'0','0','0','0','0'
FROM 
	SC2010 A INNER JOIN
	SD4010 B ON
	C2_NUM + C2_ITEM + C2_SEQUEN = D4_OP LEFT JOIN
	SG2010 C ON
	C2_PRODUTO = G2_PRODUTO AND 
	C.D_E_L_E_T_ = ' ' 
WHERE
	D4_ZZSTAT = ' '  AND 
	A.D_E_L_E_T_ = ' ' AND 
	B.D_E_L_E_T_ = ' ' AND
	NOT EXISTS 
		(
			SELECT
				WOCode, ProductCode
			FROM 
				PCF_INTEG.dbo.TBLInBillMat
			WHERE
				D4_OP = WOCode COLLATE Latin1_General_BIN AND
				D4_COD = ProductCode COLLATE Latin1_General_BIN
		)