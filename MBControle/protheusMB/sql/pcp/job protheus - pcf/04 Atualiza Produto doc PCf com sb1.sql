UPDATE 
	PCF_INTEG.dbo.TBLinProduct 
SET
	FamilyProductCode = B1_ZZFCODE,
	ProductTypeCode = B1_TIPO,
	Name = LEFT(B1_DESC,70),
	Unit1Code = B1_UM,
	Description = null, 
	Integrated = 0, 
	DtIntegration = null
FROM
	PCF_INTEG.dbo.TBLinProduct A 
	INNER JOIN ERPPROD..SB1010 B ON
	Code COLLATE Latin1_General_BIN = B1_COD
	AND B.B1_FILIAL = '01'
	AND B.D_E_L_E_T_ = ''
WHERE 
	(FamilyProductCode COLLATE Latin1_General_BIN <> B1_ZZFCODE OR
	ProductTypeCode COLLATE Latin1_General_BIN <> B1_TIPO OR
	Name COLLATE Latin1_General_BIN <> LEFT(B1_DESC,70) OR
	Unit1Code COLLATE Latin1_General_BIN <> B1_UM )