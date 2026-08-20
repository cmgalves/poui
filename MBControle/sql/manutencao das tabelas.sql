CREATE
OR ALTER PROCEDURE dbo.sp_configuracao_tabelas_mb 
@PAC_CHAVE VARCHAR(03),
@PAC_TXT01 VARCHAR(100) = NULL,
@PAC_VLR01 DECIMAL(12, 3) = NULL,
@PAC_DATA01 VARCHAR(8) = NULL,
@PAC_TIPO VARCHAR(1) = NULL AS BEGIN DECLARE @HORAS DECIMAL(12, 3),
@CM DECIMAL(12, 3)
SET
    @HORAS = (
        SELECT
            SUM(D3_QUANT)
        FROM
            SD3010
        WHERE 1 = 1
            AND D_E_L_E_T_ = ' '
            AND D3_COD = @PAC_TXT01
            AND D3_FILIAL = '01'
            AND D3_LOCAL = '01'
            AND LEFT(D3_EMISSAO, 6) = LEFT(@PAC_DATA01, 6)
    )
SET
    NOCOUNT ON;

SET
    @PAC_VLR01 = ISNULL(@PAC_VLR01, 0);

SET
    @PAC_TXT01 = ISNULL(@PAC_TXT01, '');

SET
    @PAC_DATA01 = ISNULL(@PAC_DATA01, '');

IF @PAC_TIPO = 'U' BEGIN
    UPDATE
        SB2010
    SET
        B2_QATU = 0,
        B2_VATU1 = 0,	 
        B2_VFIM1 = 0,
        B2_CM1 = ROUND(PAC_VLR03, 5),
        B2_CMFIM1 = ROUND(PAC_VLR03, 5),
        B2_DMOV = PAC_DATA01,
        B2_HMOV = '12:00:00'
    FROM
        SB2010 A INNER JOIN 
        PAC010 B ON 1 = 1
        AND B2_COD = PAC_TXT01
    WHERE
        1 = 1
        AND B2_FILIAL = '01'
        AND B2_LOCAL = '01'
        AND PAC_TABELA = 'MO'
        AND PAC_DATA01 = @PAC_DATA01
    SELECT
        'Foi feito o ajusto nos valores de MDO na tabelas de Estoque e Custos - SB2' AS Mensagem;
    RETURN;
END

IF @PAC_TIPO = 'E' BEGIN
    DELETE FROM 
        PAC010 
    WHERE
        PAC_FILIAL = ' '
        AND PAC_TABELA = 'MO'
        AND PAC_CHAVE = @PAC_CHAVE;

    SELECT
        'Custo Médio excluído com sucesso.' AS Mensagem;
END

IF @PAC_TIPO = 'A' BEGIN
    UPDATE 
        PAC010 
    SET
        PAC_VLR01 = @PAC_VLR01,
        PAC_VLR02 = @HORAS,
        PAC_VLR03 = @PAC_VLR01 / NULLIF(@HORAS, 0)
    WHERE
        PAC_FILIAL = ' '
        AND PAC_TABELA = 'MO'
        AND PAC_CHAVE = @PAC_CHAVE;

    SELECT
        'Valor Custo Médio atualizado com sucesso.' AS Mensagem;
END

IF @PAC_TIPO = 'I' BEGIN

    IF @PAC_CHAVE = ' ' OR @PAC_TXT01 = ' ' 
        BEGIN
            SELECT
                'Campos Tabela, Chave e Texto 01 são obrigatórios.' AS Mensagem;
                RETURN;
        END 

    IF EXISTS (
        SELECT
            1
        FROM
            PAC010
        WHERE
            PAC_FILIAL = ' '
            AND PAC_TABELA = 'MO'
            AND PAC_CHAVE = @PAC_CHAVE
        ) 
        BEGIN
            SELECT
                'Registro já existe para Tabela: MO, Chave: ' + @PAC_CHAVE AS Mensagem;
            RETURN;
        END
        INSERT INTO
            PAC010 (
                PAC_TABELA,
                PAC_CHAVE,
                PAC_TXT01,
                PAC_VLR01,
                PAC_VLR02,
                PAC_VLR03,
                PAC_DATA01,
                R_E_C_N_O_
            )
        VALUES
            (
                'MO',
                @PAC_CHAVE,
                @PAC_TXT01,
                @PAC_VLR01,
                @HORAS,
                @PAC_VLR01 / NULLIF(@HORAS, 0),
                @PAC_DATA01,
                (
                    SELECT
                        ISNULL(MAX(R_E_C_N_O_), 0) + 1
                    FROM
                        PAC010
                )
            );

        SELECT
            'Registro Tabela: MO, Chave: ' + @PAC_CHAVE + ' inserido com sucesso.' AS Mensagem;

    END
END
GO
;

exec sp_configuracao_tabelas_mb @PAC_CHAVE = '003',
@PAC_TXT01 = 'MOD10204',
@PAC_VLR01 = 349909.44,
@PAC_DATA01 = '20251231'

SELECT
    *
FROM

    PAC010
WHERE
    1 = 1
    AND PAC_TABELA = 'MO';

select
    *
from
    SB2010
WHERE
    1 = 1
    AND B2_FILIAL = '01'
    AND B2_LOCAL = '01'
    AND B2_COD LIKE '%MOD%';

SELECT
    SUM(D3_QUANT) QTDE
FROM
    SD3010
WHERE
    D3_COD = 'MOD30101       '
    AND D3_FILIAL = '01'
    AND D3_LOCAL = '01'
    AND LEFT(D3_EMISSAO, 6) = '202512';

SELECT
   B2_COD, B2_QATU, B2_VATU1, B2_VFIM1, B2_CM1, PAC_VLR03, B2_CMFIM1, PAC_VLR03, B2_DMOV, B2_HMOV,
   PAC_TXT01, PAC_VLR01, PAC_VLR02, PAC_VLR03, PAC_DATA01

FROM
    SB2010 A INNER JOIN PAC010 B ON 1 = 1
    AND B2_COD = PAC_TXT01
WHERE
    1 = 1
    AND B2_FILIAL = '01'
    AND B2_LOCAL = '01'
    AND PAC_TABELA = 'MO'
    AND PAC_DATA01 = '20260430'
    ;
-- UPDATE ERPPROD..SB2010 SET B2_QATU = 0, B2_VATU1 = 0, B2_VFIM1 = 0, B2_CM1 = 0.87166, B2_CMFIM1 = 0.87166, B2_DMOV = '20260430', B2_HMOV = '12:00:00'	 WHERE B2_COD = 'MOD10204       ' AND B2_LOCAL = '01' AND B2_FILIAL = '01' AND D_E_L_E_T_ = '';