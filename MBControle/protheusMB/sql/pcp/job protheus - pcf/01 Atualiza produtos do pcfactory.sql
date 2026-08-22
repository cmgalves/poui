INSERT INTO 
	PCF_INTEG.dbo.TBLinProduct (
	PlantCode,ProductTypeCode,Code,Name,
	Unit1Code,
	FlgPrintP00,FlgPrintP01,FlgPrintP02,
	FlgPrintP03,FlgPrintP04,FlgPrintP05,
	FlgPrintP06,FlgPrintP07,FlgPrintP08,
	FlgPrintP09,FlgPrintP10,FlgPrintP11,
	FlgprintP12,Integrated,FamilyProductCode )
SELECT 
	'-10',B1_TIPO,B1_COD,LEFT(B1_DESC,70),
	B1_UM,
	'0','0','0',
	'0','0','0',
	'0','0','0',
	'0','0','0',
	'0','0',B1_ZZFCODE
FROM 
	SB1010 
WHERE 
	D_E_L_E_T_ = '' AND
	NOT EXISTS
	(
		SELECT 
			Code 
		FROM 
			PCF_INTEG.dbo.TBLinProduct 
		WHERE 
			Code COLLATE Latin1_General_BIN = B1_COD
	)
	AND B1_FILIAL = '01'
	AND B1_TIPO IN ('EM','MO','MP','PA','PI','RI','RN','SP')
