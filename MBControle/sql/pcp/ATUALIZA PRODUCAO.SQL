-- 1. Declaração das variáveis para armazenar os dados de cada linha
DECLARE 
    @REGD3 INT, 
    @RECNO INT, 
    @ID_Atual INT = 1, 
    @ID_Maximo INT, 
    @OP VARCHAR(12), 
    @PROD VARCHAR(15), 
    @QTDE VARCHAR(15), 
    @DIA VARCHAR(8), 
    @SEC VARCHAR(15), 
    @CHAVE INT, 
    @SIT VARCHAR(2), 
    @UM VARCHAR(2), 
    @GRUPO VARCHAR(5), 
    @CONTA VARCHAR(20), 
    @QTD_ERP DECIMAL(18,4)

-- 2. Limpa a tabela temporária caso ela já exista na sessão
IF OBJECT_ID('tempdb..#TempProducao') IS NOT NULL 
    DROP TABLE #TempProducao;

-- 3. Executa a sua query e insere os resultados na tabela temporária
-- O comando IDENTITY(INT, 1, 1) cria um número sequencial (1, 2, 3...) para usarmos no WHILE
SELECT
    IDENTITY(INT, 1, 1) AS ID_Loop,
    PCF.OP,
    PCF.PROD,
    PCF.QTDE,
    PCF.DIA,
    PCF.SEC,
    PCF.CHAVE,
    PCF.SIT,
    ISNULL(PTR.QTD, 0) QTD_ERP,
    ISNULL(B1_UM, '') UM,
    ISNULL(B1_GRUPO, '') GRUPO,
    ISNULL(B1_CONTA, '') CONTA
INTO #TempProducao
FROM
    (
    SELECT
        a.code OP,
        d.code PROD,
        format(sum(b.WOShiftProd), 'N2', 'pt-BR') QTDE,
        convert(varchar(10), b.DtTimeStamp, 112) DIA,
        format(sum(b.WOShiftRunT), 'N2', 'pt-BR') SEC,
        b.idwohd CHAVE,
        a.status SIT
    FROM PCFactory..TBLWOhd a with (nolock)
        INNER JOIN PCFactory..TBLProductionEv b with (nolock) on a.idwohd = b.idwohd
        INNER JOIN PCFactory..TBLProduct d with (nolock) on a.IDProduct = d.IDProduct
    WHERE 1 = 1
        AND b.WOShiftProd > 0
        AND a.code = '19456701002'
    GROUP BY a.code, d.code, b.idwohd, a.status, convert(varchar(10), b.DtTimeStamp, 112)
) PCF
    LEFT JOIN
    (
    SELECT 
        D3_OP OP, D3_COD PROD, D3_EMISSAO DIA, 
        SUM(D3_QUANT) QTD, B1_UM, B1_GRUPO, B1_CONTA
    FROM 
        ERPPROD..PCP_SD3010 A INNER JOIN
        ERPPROD..SB1010 B ON 1 = 1
        AND D3_FILIAL = B1_FILIAL
        AND D3_COD = B1_COD 
    WHERE 1 = 1
        AND D3_FILIAL = '01'
        AND D3_CF = 'PR0'
        AND A.D_E_L_E_T_ = ''
        AND B.D_E_L_E_T_ = ''
    GROUP BY 
        D3_OP, D3_COD, D3_EMISSAO, 
        B1_UM, B1_GRUPO, B1_CONTA
) PTR ON 1 = 1
        AND PCF.OP COLLATE Latin1_General_BIN = PTR.OP
        AND PCF.PROD COLLATE Latin1_General_BIN = PTR.PROD
        AND PCF.DIA COLLATE Latin1_General_BIN = PTR.DIA
;

-- 4. Descobre quantas linhas a query retornou para definir o limite do WHILE
SELECT @ID_Maximo = ISNULL(MAX(ID_Loop), 0)
FROM #TempProducao;

-- 5. Inicia o Loop WHILE
WHILE @ID_Atual <= @ID_Maximo
BEGIN
    -- 5.1. Alimenta as variáveis com os dados da linha atual
    SELECT
        @OP = OP, @PROD = PROD, @QTDE = QTDE, @DIA = DIA, @SEC = SEC, 
        @CHAVE = CHAVE, @SIT = SIT, @QTD_ERP = QTD_ERP, @UM = UM,
        @GRUPO = GRUPO, @CONTA = CONTA
    FROM 
        #TempProducao
    WHERE 
        ID_Loop = @ID_Atual;

    
    -- ======================================================================================
    -- AQUI VOCÊ COLOCA A SUA LÓGICA (UPDATE, INSERT, EXECUÇÃO DE PROCEDURE, ETC)
    -- Exemplo: Apenas imprimindo os valores na aba "Messages" do SQL Server Management Studio
    -- ======================================================================================
    SET @RECNO = ISNULL((
                            SELECT 
                                MAX(R_E_C_N_O_)
                            FROM 
                                ERPPROD..PCP_SD3010 
                         ), 1)
    SET @REGD3 = ISNULL((
                            SELECT 
                                COUNT(*)
                            FROM 
                                ERPPROD..PCP_SD3010
                            WHERE 1 = 1
                                AND D3_FILIAL = '01'   
                                AND D3_OP = @OP 
                                AND D3_COD = @PROD 
                                AND D3_EMISSAO = @DIA
                            ) ,0)
    IF @REGD3 = 0 AND @RECNO = 0
        BEGIN
        INSERT INTO PCP_SD3010
            (
            D3_FILIAL,
            D3_TM,
            D3_COD,
            D3_OP,
            D3_QUANT,
            D3_LOCAL,
            D3_DOC,
            D3_EMISSAO,
            D3_DTVALID,
            D3_UM,
            D3_CF,
            D3_CONTA,
            D3_GRUPO,
            D3_CUSTO1,
            D3_NUMSEQ,
            D3_IDENT,
            D3_SEGUM,
            D3_QTSEGUM,
            D3_TIPO,
            D3_USUARIO,
            D3_CHAVE,
            D3_ZZIDINT,
            D3_USROPER,

            R_E_C_N_O_
            )
        VALUES
            (
                '01',
                '011',
                @PROD,
                @OP,
                @QTDE,
                '97',
                SUBSTRING(@DIA, 3, 8) + SUBSTRING(CAST(@CHAVE AS VARCHAR(12)), 1,3),
                @DIA,
                @DIA,
                @UM,
                'CF'
                @CONTA,
                @GRUPO,
            D3_CUSTO1,
            D3_NUMSEQ,
            D3_IDENT,
            D3_SEGUM,
            D3_QTSEGUM,
            D3_TIPO,
            D3_USUARIO,
            D3_CHAVE,
            D3_ZZIDINT,
            D3_USROPER,

            R_E_C_N_O_
                @RECNO
            )
    END


    PRINT 'Processando OP: ' + ISNULL(@OP, '') + 
          ' | Produto: ' + ISNULL(@PROD, '') + 
          ' | Qtde PCF: ' + ISNULL(@QTDE, '0') + 
          ' | RECNO: ' + ISNULL(CAST(@RECNO AS VARCHAR), '')+ 
          ' | REG D3: ' + ISNULL(CAST(@REGD3 AS VARCHAR), '')+ 
          ' | Qtde ERP: ' + ISNULL(CAST(@QTD_ERP AS VARCHAR), 'Nulo/Sem Apontamento');

    -- 5.2. Incrementa o contador para ir para a próxima linha
    SET @ID_Atual = @ID_Atual + 1;
END

-- 6. Limpa a tabela temporária da memória ao finalizar
DROP TABLE #TempProducao;