USE [ERPPROD]
GO

/****** Object:  StoredProcedure [dbo].[sp_Est_Lanca_Sd3]    Script Date: 10/04/2026 06:42:36 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



create Procedure sp_Estoque_Ajusta_SaldoInicial_Fechamento 
	(
	@COD as varchar(15), 
	@TM as varchar(3), 
	@CF as varchar(3), 
	@QTD float, 
	@CST float, 
	@ARM as varchar(2), 
	@DIA as varchar(8)
	)


/*
EXEC sp_Est_Lanca_Sd3 'SUC010001      ', -0.130000000121072, -73686.5317500001, '04', '20181130'

EXEC sp_Est_Lanca_Sd3 '', 0, 0, '', ''
01	499	STR010001      	KG	15,5	DE4	101030104           	              	97 AUMENTA
01	999	STR010001      	KG	15,5	RE4	101030104           	              	01 DIMINUI
*/



as

DECLARE
	@RECNO as int

	SET @RECNO = (SELECT MAX(R_E_C_N_O_) + 1 FROM ERPPROD..SD3010)

INSERT INTO 
	ERPPROD..SD3010(
			D3_FILIAL, D3_TM, D3_COD, D3_UM, D3_GRUPO, 
			D3_QUANT, D3_CUSTO1, D3_CF, D3_CHAVE, D3_LOCAL, 
			D3_DOC, D3_EMISSAO, D3_TIPO, 
			D3_USUARIO, D3_DTLANC, R_E_C_N_O_, 
			D3_MSBLQL, D3_EMPOP, D3_XMOTIVO, D3_NUMSEQ
		)

SELECT 
	'01' D3_FILIAL, 
	@TM D3_TM, 
	B1_COD D3_COD, 
	B1_UM D3_UM,
	B1_GRUPO D3_GRUPO, 
	ROUND(@QTD,3) D3_QUANT, 
	ROUND(@CST,5) D3_CUSTO1, 
	@CF D3_CF, 
	RIGHT(@CF,2) D3_CHAVE, 
	@ARM D3_LOCAL, 
	'AJU' + RIGHT(@DIA,6) D3_DOC, 
	@DIA D3_EMISSAO, 
	B1_TIPO D3_TIPO, 
	'acertoCusto' D3_USUARIO, 
	@DIA D3_DTLANC, 
	@RECNO R_E_C_N_O_,  
	'2' D3_MSBLQL, 
	'N' D3_EMPOP,
	'01' D3_XMOTIVO,
    'ZZAJUS' D3_NUMSEQ
   
FROM	
	ERPPROD..SB1010
WHERE
	D_E_L_E_T_ = '' AND
	B1_FILIAL = '01' AND
	B1_COD = @COD	

GO


