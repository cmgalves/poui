--AJUSTA O CUSTO DO FECHAMENTO COM O CONTÁBIL
DECLARE 
	@FECHA VARCHAR(8), 
	@IDX FLOAT

SET @FECHA = '20260228'
SET @IDX =  0.86062613313 

SELECT 
	B9_FILIAL, B9_LOCAL, 
	B9_COD, B9_QINI, 
	B9_VINI1, 
	ROUND(B9_VINI1 * @IDX, 5) CUSTOB9,
	ROUND(B9_VINI1 - (B9_VINI1 * @IDX), 5) CUSTOD3,
	'EXEC ERPPROD..sp_Estoque_Ajusta_SaldoInicial_Fechamento ''' + B9_COD+ ''',' + '''' +
	'505' + ''',' + '''' +
	'RE6' + ''',' + '' +
	' 0,' + '' +
	CONVERT(VARCHAR(15), (ROUND(B9_VINI1 - (B9_VINI1 * @IDX), 5))) + ',' + '''' +
	B9_LOCAL + ''',' + '''' + @FECHA + ''''  EXECD3, 
    -- Monta a string do UPDATE fazendo a conta e convertendo para texto corretamente
    'UPDATE ERPPROD..SB9010 SET B9_VINI1 = ' + 
    REPLACE(CAST(CAST(ROUND(B9_VINI1 * @IDX, 5) AS DECIMAL(18,5)) AS VARCHAR(50)), ',', '.') + 
    ' WHERE B9_COD = ''' + B9_COD + 
    ''' AND B9_LOCAL = ''' + B9_LOCAL + 
    ''' AND B9_FILIAL = ''01'' AND B9_DATA = ''' + @FECHA + ''' AND D_E_L_E_T_ = '''';' EXECB9, 
    B9_VINI1, *

FROM 
	ERPPROD..SB9010 
WHERE 1 = 1
	AND B9_FILIAL = '01'
	AND B9_DATA = @FECHA
	AND B9_LOCAL IN ('01', '10', '97')
	AND B9_QINI > 100
	--AND B9_VINI1 > 1000
ORDER BY
	5