-- Se a procedure está em outro banco de dados, conecte-se a ele primeiro
-- Exemplo: se estiver em 'master' ou outro banco
USE ERPPROD;
GO

GRANT EXECUTE ON sp_configuracao_tabelas_mb TO [criajson];
GRANT EXECUTE ON sp_pcp_kardex_analitico_diario TO [criajson];
GRANT EXECUTE ON sp_pcp_kardex_terminal_informacoes TO [criajson];
GRANT EXECUTE ON sp_pcp_Entradas_Saidas_Total TO [criajson];
GRANT EXECUTE ON sp_pcp_aponta_ordem_producao_consulta TO [criajson];
GRANT EXECUTE ON sp_pcp_aponta_ordem_producao_por_item TO [criajson];
GRANT EXECUTE ON sp_pcp_aponta_ordem_producao_estoque_atual_mp TO [criajson];
GRANT EXECUTE ON sp_pcp_aponta_ordem_producao_ajusta_custo TO [criajson];
GRANT EXECUTE ON sp_pcp_aponta_ordem_producao_saldo_atual TO [criajson];



GRANT SELECT ON dbo.SA1010 TO [criajson];
GRANT SELECT ON dbo.SA2010 TO [criajson];
GRANT SELECT ON dbo.SB1010 TO [criajson];
GRANT SELECT ON dbo.SB2010 TO [criajson];
GRANT SELECT ON dbo.SB9010 TO [criajson];
GRANT SELECT ON dbo.SC2010 TO [criajson];
GRANT SELECT ON dbo.SD3010 TO [criajson];
GRANT SELECT ON dbo.SDQ010 TO [criajson];
GRANT SELECT ON dbo.SE1010 TO [criajson];
GRANT SELECT ON dbo.SE5010 TO [criajson];
GRANT SELECT ON dbo.SN1010 TO [criajson];
GRANT SELECT ON dbo.SN3010 TO [criajson];
GRANT SELECT ON dbo.SG1010 TO [criajson];
GRANT SELECT ON dbo.ZZA010 TO [criajson];
GO


USE PCFactory;
GO

GRANT SELECT ON TBLWOhd TO [criajson];
GRANT SELECT ON TBLProductionEv TO [criajson];


--Dados1307
