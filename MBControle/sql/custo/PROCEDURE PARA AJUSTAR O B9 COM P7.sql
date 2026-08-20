-- Verifica se a Tabela Final NÃO existe antes de criar
IF OBJECT_ID('FECHAMENTO', 'U') IS NULL
BEGIN
    CREATE TABLE FECHAMENTO (
        PROD VARCHAR(50),
        DIA VARCHAR(20),
        ENTRA FLOAT,
        SAI FLOAT,
        DataImportacao DATETIME DEFAULT GETDATE()
    );
    PRINT 'Tabela FECHAMENTO criada com sucesso.';
END
ELSE
BEGIN
    PRINT 'A tabela FECHAMENTO já existe. Nenhuma ação realizada.';
END
GO

-- Como a ordem das colunas mudou no CSV, precisamos apagar a Staging antiga (se existir)
IF OBJECT_ID('FECHAMENTO_Staging', 'U') IS NOT NULL
BEGIN
    DROP TABLE FECHAMENTO_Staging;
END
GO

-- Cria a Staging espelhando EXATAMENTE a nova ordem do CSV: SAI vem antes de ENTRA
CREATE TABLE FECHAMENTO_Staging (
    PROD VARCHAR(50),
    DIA VARCHAR(20),
    DIF VARCHAR(50),
    SAI VARCHAR(50),   -- O SAI agora é o 4º campo
    ENTRA VARCHAR(50), -- O ENTRA agora é o 5º campo
    FILIAL VARCHAR(10),
    LOCAL VARCHAR(10)
);
PRINT 'Tabela FECHAMENTO_Staging criada/atualizada com sucesso.';
GO

-- Atualiza a Rotina
ALTER PROCEDURE sp_ImportarFechamento
    @CaminhoArquivo VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- Limpa a staging
        TRUNCATE TABLE FECHAMENTO_Staging;

        -- Importação bruta do CSV
        DECLARE @SQL NVARCHAR(MAX);
        SET @SQL = N'
        BULK INSERT FECHAMENTO_Staging
        FROM ''' + @CaminhoArquivo + '''
        WITH (
            FIELDTERMINATOR = '';'',
            ROWTERMINATOR = ''\n'',
            FIRSTROW = 2, 
            CODEPAGE = ''ACP''
        );';

        EXEC sp_executesql @SQL;

        -- Insere na tabela final APENAS os campos desejados, convertendo para FLOAT
        INSERT INTO FECHAMENTO (
            PROD, 
            DIA, 
            ENTRA, 
            SAI, 
            DataImportacao
        )
        SELECT 
            LTRIM(RTRIM(PROD)),
            LTRIM(RTRIM(DIA)),
            -- O SQL puxa pelos NOMES das colunas da Staging, então agora os dados cairão certos
            CAST(REPLACE(REPLACE(LTRIM(RTRIM(ISNULL(NULLIF(ENTRA, ''), '0'))), '.', ''), ',', '.') AS FLOAT),
            CAST(REPLACE(REPLACE(LTRIM(RTRIM(ISNULL(NULLIF(SAI, ''), '0'))), '.', ''), ',', '.') AS FLOAT),
            GETDATE()
        FROM FECHAMENTO_Staging;

        PRINT 'Importação concluída com sucesso com registro de data/hora.';
    END TRY
    BEGIN CATCH
        -- Se der qualquer erro, ele cai aqui
        PRINT '❌ ERRO NA IMPORTAÇÃO!';
        PRINT 'Mensagem do Servidor: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

-- Executa a importação do csv
-- EXEC sp_ImportarFechamento 'D:\FECHAMENTO\FECHAMENTO_202512.csv'

-- Verifica os dados importados
-- SELECT * FROM FECHAMENTO;

--TRUNCATE TABLE FECHAMENTO