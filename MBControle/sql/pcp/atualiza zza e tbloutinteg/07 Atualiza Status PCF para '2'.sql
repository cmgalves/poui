UPDATE 
	PCF_INTEG.dbo.TBLOutWOStatus 
SET 
	Integrated = 2
FROM 
	PCF_INTEG.dbo.TBLOutWOStatus A INNER JOIN
	SC2010 B ON
	WOCode COLLATE Latin1_General_BIN = C2_NUM+C2_ITEM+C2_SEQUEN
WHERE
	Integrated = 0 AND 
	(Status = 60 OR Status = 70) AND
	C2_DATRF <> ''
