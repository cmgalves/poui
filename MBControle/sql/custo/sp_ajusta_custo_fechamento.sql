
exec sp_ajuste_custo_fechamento '20251231', '01', 0.05;



ALTER PROCEDURE dbo.sp_ajuste_custo_fechamento
    @DIA VARCHAR(8),
    @FILIAL VARCHAR(2),
    @PERCENT FLOAT
AS
BEGIN
    -- Otimiza a performance da procedure evitando o envio de mensagens de "quantidade de linhas afetadas"
    SET NOCOUNT ON;

    -- Declaração das variáveis para receber os dados do select
    DECLARE 
        @FIL VARCHAR(2),
        @ARM VARCHAR(2),
        @COD VARCHAR(15),
        @TM as varchar(3), 
	    @CF as varchar(3),
        @QINI FLOAT,
        @VINI FLOAT,
        @CUSTO FLOAT,
        @AJUSTE FLOAT,
        @RECNO INT;

    -- Declaração do cursor
    DECLARE cur_itens CURSOR FOR
    SELECT
        B9_FILIAL,
        B9_LOCAL,
        B9_COD,
        B9_QINI,
        B9_VINI1, isnull(CUSTO, 0) CUSTO
    FROM
        SB9010 A
        LEFT JOIN
        CUSTOMB B ON A.B9_COD = B.COD
    WHERE 1 = 1
        AND A.D_E_L_E_T_ = ' '
        AND A.B9_DATA = @DIA
        AND A.B9_FILIAL = @FILIAL;

    -- Abertura do cursor
    OPEN cur_itens;

    -- Primeira leitura
    FETCH NEXT FROM cur_itens INTO @FIL, @ARM, @COD, @QINI, @VINI, @CUSTO;

    -- Loop enquanto houver registros (@@FETCH_STATUS = 0 significa sucesso na leitura)
    WHILE @@FETCH_STATUS = 0
        BEGIN
        IF @QINI < 0
                BEGIN
            SET @AJUSTE =  CASE WHEN @VINI < 0 THEN (@VINI * -1) ELSE (@QINI * -1) * @CUSTO END
            SET @TM = '007'
            SET @CF = 'DE6'
            SET @RECNO = (SELECT MAX(R_E_C_N_O_) + 1
            FROM ERPPROD..SD3010)

            INSERT INTO 
                        ERPPROD..SD3010
                (
                D3_FILIAL, D3_TM, D3_COD, D3_UM, D3_GRUPO,
                D3_QUANT, D3_CUSTO1, D3_CF, D3_CHAVE, D3_LOCAL,
                D3_DOC, D3_EMISSAO, D3_TIPO,
                D3_USUARIO, D3_DTLANC, R_E_C_N_O_,
                D3_MSBLQL, D3_EMPOP, D3_XMOTIVO, D3_NUMSEQ
                )

            SELECT
                @FIL D3_FILIAL,
                @TM D3_TM,
                B1_COD D3_COD,
                B1_UM D3_UM,
                B1_GRUPO D3_GRUPO,
                (@QINI * -1) D3_QUANT,
                ROUND(@AJUSTE,5) D3_CUSTO1,
                @CF D3_CF,
                RIGHT(@CF,2) D3_CHAVE,
                @ARM D3_LOCAL,
                'AJU' + RIGHT(@DIA,6) D3_DOC,
                @DIA D3_EMISSAO,
                B1_TIPO D3_TIPO,
                'Admin' D3_USUARIO,
                @DIA D3_DTLANC,
                @RECNO R_E_C_N_O_,
                '2' D3_MSBLQL,
                'N' D3_EMPOP,
                '01' D3_XMOTIVO,
                'ZZAJUS' D3_NUMSEQ
            -- 'AJUSTE DE SALDO NEGATIVO'

            FROM
                ERPPROD..SB1010
            WHERE 1 = 1
                AND D_E_L_E_T_ = ''
                AND B1_FILIAL = @FILIAL
                AND B1_COD = @COD
        END
            ELSE 
                BEGIN
            IF @QINI = 0
                        BEGIN
                IF @VINI > 0
                                BEGIN
                    SET @TM = '505'
                    SET @CF = 'RE6'
                    SET @RECNO = (SELECT MAX(R_E_C_N_O_) + 1
                    FROM ERPPROD..SD3010)
                    INSERT INTO 
                                        ERPPROD..SD3010
                        (
                        D3_FILIAL, D3_TM, D3_COD, D3_UM, D3_GRUPO,
                        D3_QUANT, D3_CUSTO1, D3_CF, D3_CHAVE, D3_LOCAL,
                        D3_DOC, D3_EMISSAO, D3_TIPO,
                        D3_USUARIO, D3_DTLANC, R_E_C_N_O_,
                        D3_MSBLQL, D3_EMPOP, D3_XMOTIVO, D3_NUMSEQ
                        )
                    SELECT
                        @FIL D3_FILIAL,
                        @TM D3_TM,
                        B1_COD D3_COD,
                        B1_UM D3_UM,
                        B1_GRUPO D3_GRUPO,
                        0 D3_QUANT,
                        ROUND(@VINI,5) D3_CUSTO1,
                        @CF D3_CF,
                        RIGHT(@CF,2) D3_CHAVE,
                        @ARM D3_LOCAL,
                        'AJU' + RIGHT(@DIA,6) D3_DOC,
                        @DIA D3_EMISSAO,
                        B1_TIPO D3_TIPO,
                        'Admin' D3_USUARIO,
                        @DIA D3_DTLANC,
                        @RECNO R_E_C_N_O_,
                        '2' D3_MSBLQL,
                        'N' D3_EMPOP,
                        '02' D3_XMOTIVO,
                        'ZZAJUS' D3_NUMSEQ
                    -- 'QINI = 0 E VINI > 0
                    FROM
                        ERPPROD..SB1010
                    WHERE 1 = 1
                        AND D_E_L_E_T_ = ''
                        AND B1_FILIAL = @FILIAL
                        AND B1_COD = @COD
                END
                IF @VINI < 0
                                BEGIN
                    SET @TM = '005'
                    SET @CF = 'DE6'
                    SET @RECNO = (SELECT MAX(R_E_C_N_O_) + 1
                    FROM ERPPROD..SD3010)
                    INSERT INTO 
                                        ERPPROD..SD3010
                        (
                        D3_FILIAL, D3_TM, D3_COD, D3_UM, D3_GRUPO,
                        D3_QUANT, D3_CUSTO1, D3_CF, D3_CHAVE, D3_LOCAL,
                        D3_DOC, D3_EMISSAO, D3_TIPO,
                        D3_USUARIO, D3_DTLANC, R_E_C_N_O_,
                        D3_MSBLQL, D3_EMPOP, D3_XMOTIVO, D3_NUMSEQ
                        )

                    SELECT
                        @FIL D3_FILIAL,
                        @TM D3_TM,
                        B1_COD D3_COD,
                        B1_UM D3_UM,
                        B1_GRUPO D3_GRUPO,
                        0 D3_QUANT,
                        ROUND((@VINI * -1),5) D3_CUSTO1,
                        @CF D3_CF,
                        RIGHT(@CF,2) D3_CHAVE,
                        @ARM D3_LOCAL,
                        'AJU' + RIGHT(@DIA,6) D3_DOC,
                        @DIA D3_EMISSAO,
                        B1_TIPO D3_TIPO,
                        'Admin' D3_USUARIO,
                        @DIA D3_DTLANC,
                        @RECNO R_E_C_N_O_,
                        '2' D3_MSBLQL,
                        'N' D3_EMPOP,
                        '03' D3_XMOTIVO,
                        'ZZAJUS' D3_NUMSEQ
                    -- 'QINI = 0 E VINI < 0
                    FROM
                        ERPPROD..SB1010
                    WHERE 1 = 1
                        AND D_E_L_E_T_ = ''
                        AND B1_FILIAL = @FILIAL
                        AND B1_COD = @COD
                END
            END

            IF @QINI * @CUSTO > @VINI * (1 + @PERCENT) AND @QINI > 0
                        BEGIN
                SET @AJUSTE =  @QINI * @CUSTO - @VINI
                SET @TM = '005'
                SET @CF = 'DE6'
                SET @RECNO = (SELECT MAX(R_E_C_N_O_) + 1
                FROM ERPPROD..SD3010)
                INSERT INTO 
                                ERPPROD..SD3010
                    (
                    D3_FILIAL, D3_TM, D3_COD, D3_UM, D3_GRUPO,
                    D3_QUANT, D3_CUSTO1, D3_CF, D3_CHAVE, D3_LOCAL,
                    D3_DOC, D3_EMISSAO, D3_TIPO,
                    D3_USUARIO, D3_DTLANC, R_E_C_N_O_,
                    D3_MSBLQL, D3_EMPOP, D3_XMOTIVO, D3_NUMSEQ
                    )

                SELECT
                    @FIL D3_FILIAL,
                    @TM D3_TM,
                    B1_COD D3_COD,
                    B1_UM D3_UM,
                    B1_GRUPO D3_GRUPO,
                    0 D3_QUANT,
                    ROUND(@AJUSTE,5) D3_CUSTO1,
                    @CF D3_CF,
                    RIGHT(@CF,2) D3_CHAVE,
                    @ARM D3_LOCAL,
                    'AJU' + RIGHT(@DIA,6) D3_DOC,
                    @DIA D3_EMISSAO,
                    B1_TIPO D3_TIPO,
                    'Admin' D3_USUARIO,
                    @DIA D3_DTLANC,
                    @RECNO R_E_C_N_O_,
                    '2' D3_MSBLQL,
                    'N' D3_EMPOP,
                    '04' D3_XMOTIVO,
                    'ZZAJUS' D3_NUMSEQ
                -- 'QINI * CUSTO > VINI * (1 + PERCENT) E QINI > 0'
                FROM
                    ERPPROD..SB1010
                WHERE 1 = 1
                    AND D_E_L_E_T_ = ''
                    AND B1_FILIAL = @FILIAL
                    AND B1_COD = @COD
            END
            IF @QINI * @CUSTO < @VINI * (1 - @PERCENT) AND @QINI > 0
                        BEGIN
                SET @AJUSTE =  @VINI - @QINI * @CUSTO
                SET @TM = '505'
                SET @CF = 'RE6'
                SET @RECNO = (SELECT MAX(R_E_C_N_O_) + 1
                FROM ERPPROD..SD3010)
                INSERT INTO 
                                ERPPROD..SD3010
                    (
                    D3_FILIAL, D3_TM, D3_COD, D3_UM, D3_GRUPO,
                    D3_QUANT, D3_CUSTO1, D3_CF, D3_CHAVE, D3_LOCAL,
                    D3_DOC, D3_EMISSAO, D3_TIPO,
                    D3_USUARIO, D3_DTLANC, R_E_C_N_O_,
                    D3_MSBLQL, D3_EMPOP, D3_XMOTIVO, D3_NUMSEQ
                    )

                SELECT
                    @FIL D3_FILIAL,
                    @TM D3_TM,
                    B1_COD D3_COD,
                    B1_UM D3_UM,
                    B1_GRUPO D3_GRUPO,
                    0 D3_QUANT,
                    ROUND(@AJUSTE,5) D3_CUSTO1,
                    @CF D3_CF,
                    RIGHT(@CF,2) D3_CHAVE,
                    @ARM D3_LOCAL,
                    'AJU' + RIGHT(@DIA,6) D3_DOC,
                    @DIA D3_EMISSAO,
                    B1_TIPO D3_TIPO,
                    'Admin' D3_USUARIO,
                    @DIA D3_DTLANC,
                    @RECNO R_E_C_N_O_,
                    '2' D3_MSBLQL,
                    'N' D3_EMPOP,
                    '05' D3_XMOTIVO,
                    'ZZAJUS' D3_NUMSEQ
                -- 'QINI * CUSTO < VINI * (1 + PERCENT) E QINI > 0'
                FROM
                    ERPPROD..SB1010
                WHERE 1 = 1
                    AND D_E_L_E_T_ = ''
                    AND B1_FILIAL = @FILIAL
                    AND B1_COD = @COD
            END
        END
        -- ====================================================================
        -- AQUI VOCÊ COLOCA A LÓGICA QUE DESEJA EXECUTAR PARA CADA REGISTRO
        -- ====================================================================

        -- Leitura do próximo registro
        FETCH NEXT FROM cur_itens INTO @FIL, @ARM, @COD, @QINI, @VINI, @CUSTO;
    END

    -- Fechamento e liberação do cursor da memória
    CLOSE cur_itens;
    DEALLOCATE cur_itens;

END;

GO
