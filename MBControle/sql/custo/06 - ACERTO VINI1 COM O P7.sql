



SELECT 
    -- Monta a string do UPDATE fazendo a conta e convertendo para texto corretamente
    'UPDATE SB9010 SET B9_VINI1 = ' + 
    REPLACE(CAST(CAST((B.B9_VINI1 + ISNULL(A.ENTRA, 0) - ISNULL(A.SAI, 0)) AS DECIMAL(18,5)) AS VARCHAR(50)), ',', '.') + 
    ' WHERE B9_COD = ''' + B.B9_COD + 
    ''' AND B9_LOCAL = ''' + B.B9_LOCAL + 
    ''' AND B9_FILIAL = ''01'' AND B9_DATA = ''20251231'' AND D_E_L_E_T_ = '''';' AS SCRIPT_UPDATE, 
    
    B.B9_LOCAL, 
    B.B9_COD, 
    B.B9_VINI1, 
    A.ENTRA, 
    A.SAI 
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
    AND B.B9_COD = A.PROD;



	--DROP PROCEDURE sp_ImportarFechamento
--	drop table FECHAMENTO



SELECT 
	*
FROM 
	SD3010 
WHERE 1 = 1
	AND D_E_L_E_T_ = ''
	AND D3_DOC = 'AJU' + RIGHT(@FECHA, 6)
	AND D3_EMISSAO = @FECHA 
ORDER BY 
	1