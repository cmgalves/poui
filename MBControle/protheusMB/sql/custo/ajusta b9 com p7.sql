

SELECT 
    -- Monta a string do UPDATE fazendo a conta e convertendo para texto corretamente
    'UPDATE SB9010 SET B9_VINI1 = ' + 
    REPLACE(CAST(CAST((B.B9_VINI1 + ISNULL(A.ENTRA, 0) - ISNULL(A.SAI, 0)) AS DECIMAL(18,5)) AS VARCHAR(50)), ',', '.') + 
    ' WHERE B9_COD = ''' + B.B9_COD + 
    ''' AND B9_LOCAL = ''' + B.B9_LOCAL + 
    ''' AND B9_FILIAL = ''01'' AND B9_DATA = ''20251231'' AND D_E_L_E_T_ = '''';' AS execB9, 
    'EXEC sp_Estoque_Ajusta_SaldoInicial_Fechamento ''' + B9_COD+ ''',' + '''' +
	CASE WHEN SAI = 0 THEN '005' ELSE '505' END + ''',' + '''' +
	CASE WHEN SAI = 0 THEN 'DE6' ELSE 'RE6' END + ''',' + '' +
	CONVERT(VARCHAR(15), 0) + ',' + '' +
	CONVERT(VARCHAR(15), ROUND(ENTRA + SAI, 5) ) + ',' + '''' +
	B9_LOCAL + ''',' + '''' + '20251231''' execD3,
    
    B.B9_LOCAL, 
    B.B9_COD, 
    B.B9_VINI1 + A.ENTRA - A.SAI B9_FINAL,
    B.B9_VINI1 - A.ENTRA + A.SAI B9_FINALCORRETO,
    B.B9_VINI1, A.ENTRA, SAI 
    --INTO FECHAMENTO_SB9_P7
FROM 
    FECHAMENTO A 
LEFT JOIN
    (
        SELECT 
            B9_COD, B9_LOCAL, B9_VINI1
        FROM 
            SB9010 A 
        INNER JOIN
            (
                SELECT 
                    B9_COD PROD, MAX(B9_VINI1) VALOR
                FROM 
                    SB9010 
                WHERE 1 = 1
                    AND B9_DATA = '20251231'
                    AND D_E_L_E_T_ = ''
                    AND B9_FILIAL = '01'
                    AND B9_VINI1 > 0
                GROUP BY
                    B9_COD	
            ) B ON 1 = 1
            AND B9_COD = PROD
            AND B9_VINI1 = VALOR
        WHERE 1 = 1
            AND B9_DATA = '20251231'
            AND D_E_L_E_T_ = ''
            AND B9_FILIAL = '01'
            AND B9_VINI1 > 0	
    ) B ON 1 = 1
    AND B.B9_COD = A.PROD
WHERE 1 = 1
    AND B9_COD IN ('ETQ200008', '2106','3770','MSA02550269999','PVC010012','RIN020001')

ORDER BY 
    4;



	--DROP PROCEDURE sp_ImportarFechamento
--	drop table FECHAMENTO


--SELECT * INTO SB9010_20260418_BKP FROM SB9010
--SELECT * INTO SD3010_20260418_BKP FROM SD3010

