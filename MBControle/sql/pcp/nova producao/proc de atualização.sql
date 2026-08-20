USE [ERPPROD]
GO

/****** Object:  StoredProcedure [dbo].[sp_pcp_aponta_ordem_producao]    Script Date: 14/06/2026 08:36:53 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

ALTER   procedure [dbo].[sp_pcp_aponta_ordem_producao] as

/*
sp_pcp_aponta_ordem_producao
A fonte de dados é a ZZA, nesta tabela tem dois tipos de dados tipo 1 peças boas
neste tipo podem ter valores positivos e nagativos, a soma dos negativos são refugo
que são registrados como tipo 2 peças de refugo, a soma de todos os tipos 2 é 
igual a soma dos tipo 1 negativos.
resumo:
vamos produzir tudo do tipo 1 ignorando o negativo e vamos transferir para refugo tudo
que for do tipo 2
*/

declare 
	@NREC INT, 
	@QTDADE float,
	@ANTECI float,
	@APT012 float,
	@SALDO float,
	@ANTECAP float,
	@MINI int,
	@MAXI int,
	@OP varchar(11),
	@PROD varchar(15),
	@DIA varchar(8),
	@OPER varchar(10),
	@RECS varchar(6),
	@TIPO int,
	@ID int,
	@REG_QTD int,
	@STS varchar(2),
	@FECHAMENTO  varchar(8)

declare opAponta cursor for
SELECT
	ANTEC, MINI, MAXI, OP, PROD, DIA, 
	QTDADE, ANTECI, APT012, SALDO, 
	TIPO, OPER, RECS, ID, REG_QTD, 
	STS, FECHAMENTO
FROM
	(
		SELECT
			MIN(A.R_E_C_N_O_) MINI, MAX(A.R_E_C_N_O_) MAXI,
			ZZA_OP OP, ZZA_PROD PROD, MAX(ZZA_DTAPON) DIA,
			SUM(ZZA_QTDADE) QTDADE,
			SUM(ZZA_ANTECI) ANTECI,
			SUM(ZZA_APT012) APT012,
			SUM(ZZA_QTDADE - ZZA_ANTECI - ZZA_APT012) SALDO,
			ZZA_TIPOTR TIPO,
			CASE
				WHEN ZZA_TIPOTR = 1 THEN ISNULL(MAX(SALDO), 0)
				ELSE 0
			END ANTEC,
			ZZA_OPERAC OPER, ZZA_RECURS RECS, MAX(ZZA_ID) ID,
			COUNT(*) REG_QTD, ZZA_STATUS STS, C2_DATRF FECHAMENTO
		FROM
			ZZA010 A WITH (NOLOCK)
			LEFT JOIN (
				SELECT
					D3_OP, SUM(D3_QUANT) QTDE, SUM(D3_ZANTECI) ANTEC,
					SUM(D3_QUANT - D3_ZANTECI) SALDO
				FROM
					SD3010 B WITH (NOLOCK)
				WHERE
					D3_TM = '013'
					AND D3_QUANT - D3_ZANTECI > 0
					AND D3_FILIAL = '01'
					AND D_E_L_E_T_ = ''
				GROUP BY
					D3_OP
			) B ON ZZA_OP = D3_OP LEFT JOIN 
			SC2010 C WITH (NOLOCK) ON 1 = 1
				AND ZZA_OP = C2_NUM + C2_ITEM + C2_SEQUEN
		WHERE 1 = 1
			AND A.ZZA_FILIAL = '01'
			AND A.ZZA_INTEGR = '1'
			AND A.D_E_L_E_T_ = ' '
		GROUP BY
			A.ZZA_OP, A.ZZA_PROD, A.ZZA_TIPOTR, 
			A.ZZA_OPERAC, A.ZZA_RECURS, 
			A.ZZA_STATUS, C2_DATRF
		HAVING
			SUM(A.ZZA_QTDADE) > 0
	) B
WHERE
	FECHAMENTO = ''
ORDER BY
	1 
open opAponta 
fetch next from opAponta 
into @MINI, @MAXI, @OP, @PROD, @DIA, @QTDADE, @ANTECI, @APT012, @SALDO, @TIPO, @OPER, @RECS, @ID, @REG_QTD, @STS, @FECHAMENTO 

SET @NREC = 0

while @@FETCH_STATUS = 0 
	begin 
		IF @ANTECI < @QTDADE
			BEGIN
				SET @ANTECAP = @ANTECI 
				PRINT 'A'
			END
		ELSE
			BEGIN
				SET @ANTECAP = @QTDADE 
				PRINT 'B'
			END
		--VERIFICA SALDO PARA A PRODUÇÃO
		exec sp_pcp_aponta_ordem_producao_saldo @OP
		
		
		--PRODUÇÃO PEÇAS BOAS
		
		--REFUGO
			
		SET @NREC = @NREC + 1
					

		fetch next from opAponta 
		into @MINI, @MAXI, @OP, @PROD, @DIA, @QTDADE, @ANTECI, @APT012, @SALDO, @TIPO, @OPER, @RECS, @ID, @REG_QTD, @STS, @FECHAMENTO 

end -- fechar o cursor 

PRINT @NREC

close opAponta 
deallocate opAponta
GO


