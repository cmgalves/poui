INSERT INTO 
ERPPROD.dbo.ZZA010 (
	ZZA_FILIAL, ZZA_ID, ZZA_PROD, ZZA_OP, ZZA_OPERAC, ZZA_TIPOTR, ZZA_MOTREF, 
	ZZA_RECURS, ZZA_QTDADE, ZZA_INTEGR, ZZA_DTAPON, ZZA_SUMARI,	ZZA_DSTAMP,	
	ZZA_DCREAT, ZZA_USERPC,	R_E_C_N_O_ )

SELECT 
	  ZZA_FILIAL	= '01' 
	, ZZA_ID		= IDOutInteg 
	, ZZA_PROD		= ProductCode
	, ZZA_OP		= WOCode 
	, ZZA_OPERAC	= WODetCode
	, ZZA_TIPOTR	= TransacType 
	, ZZA_MOTREF	= ISNULL(ScrapCode, '') 
	, ZZA_RECURS	= Case When Len(ResourceCode) > 6 then Replace(Ltrim(Rtrim(ResourceCode)), Space(1), Space(0)) else ResourceCode end
	, ZZA_QTDADE	= Qty  
	, ZZA_INTEGR	= [Integrated]
	, ZZA_DTAPON	= (CONVERT(VARCHAR(8), DtCreation,112)) 
	, ZZA_SUMARI	= DataOrigin 
	, ZZA_DSTAMP	= (CONVERT(VARCHAR(8), DtTimeStamp,112))  
	, ZZA_DCREAT	= (CONVERT(VARCHAR(8), DtCreation,112)) 
	, ZZA_USERPC	= UserCode 
	, R_E_C_N_O_	= ROW_NUMBER() OVER(ORDER BY IDOutInteg)+(SELECT MAX(R_E_C_N_O_) FROM ERPPROD..ZZA010) 
FROM 
	PCF_INTEG.dbo.TBLOutInteg as A with (nolock)
	LEFT JOIN ERPPROD..ZZA010 as B with (nolock)
		ON IDOutInteg = ZZA_ID
WHERE 
	[Integrated] = 1
	AND WOCode <> ' ' 
	AND ISNULL(ZZA_ID, '') = '';