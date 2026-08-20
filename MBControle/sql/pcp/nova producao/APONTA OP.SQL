USE [ERPPROD]
GO

/****** Object:  StoredProcedure [dbo].[sp_pcp_aponta_ordem_producao]    Script Date: 14/06/2026 08:36:53 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

create or alter procedure [dbo].[sp_pcp_aponta_ordem_producao] as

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
	@OP varchar(11),
	@PROD varchar(15),
	@DIA varchar(8),
	@OPER varchar(10),
	@RECS varchar(6),
	@TIPO int,
	@ID int,
	@STS varchar(2),
	@FECHAMENTO  varchar(8)

declare opAponta cursor for
SELECT
	OP, PROD, DIA, 
	QTDADE, ANTECI, APT012, SALDO, 
	TIPO, OPER, RECS, ID, 
	STS, FECHAMENTO
FROM
	(
		SELECT
			ZZA_OP OP, ZZA_PROD PROD, ZZA_DTAPON DIA,
			ZZA_QTDADE QTDADE,
			ZZA_ANTECI ANTECI,
			ZZA_APT012 APT012,
			ZZA_QTDADE - ZZA_ANTECI - ZZA_APT012 SALDO,
			ZZA_TIPOTR TIPO,
			ZZA_OPERAC OPER, ZZA_RECURS RECS, ZZA_ID ID,
			ZZA_STATUS STS, C2_DATRF FECHAMENTO
		FROM
			ZZA010 A LEFT JOIN 
			SC2010 C WITH (NOLOCK) ON 1 = 1
			AND ZZA_OP = C2_NUM + C2_ITEM + C2_SEQUEN
		WHERE 1 = 1
			AND A.ZZA_FILIAL = '01'
			AND A.ZZA_INTEGR = '1'
			AND A.D_E_L_E_T_ = ' '
			AND ZZA_QTDADE > 0
	) B
WHERE
	FECHAMENTO = ''
ORDER BY
	1 
open opAponta 
fetch next from opAponta 
into @OP, @PROD, @DIA, @QTDADE, @ANTECI, @APT012, @SALDO, @TIPO, @OPER, @RECS, @ID, @STS, @FECHAMENTO 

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
		--exec sp_pcp_aponta_ordem_producao_saldo @OP
		
		
		--PRODUÇÃO PEÇAS BOAS
		
		--REFUGO
			
		SET @NREC = @NREC + 1
					

		fetch next from opAponta 
		into @OP, @PROD, @DIA, @QTDADE, @ANTECI, @APT012, @SALDO, @TIPO, @OPER, @RECS, @ID, @STS, @FECHAMENTO 

end -- fechar o cursor 

PRINT @NREC

close opAponta 
deallocate opAponta
GO


