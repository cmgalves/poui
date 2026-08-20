UPDATE 
	ERPPROD..SC2010 
SET 
	C2_DATRF = convert(varchar(8), DtLastStatusChange,112), 
	C2_ZZSTAT = '2', 
	C2_ZZDTENV = convert(varchar(8), GETDATE(),112)
FROM 
	PCF_INTEG.dbo.TBLOutWOStatus A INNER JOIN
	ERPPROD..SC2010 B ON
	WOCode COLLATE Latin1_General_BIN = C2_NUM+C2_ITEM+C2_SEQUEN
WHERE
	Integrated = 0 AND 
	(Status = 60 OR Status = 70) AND
	C2_DATRF = ''
	
