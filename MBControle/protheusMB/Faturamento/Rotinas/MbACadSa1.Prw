#Include "Protheus.ch"

User Function MbACadSa1()


Private cCadastro := "Alterações Cadastrais Clientes MB "


Private aCores  := {{ 'alltrim(A1_XSITCLI) == "ATIVO" ' , 'SPS_SUCCESS_S.PNG'  },; 
                    { 'alltrim(A1_XSITCLI) == "LEAD" ' , 'CRDIMG16.PNG'  },; 
                    { 'alltrim(A1_XSITCLI) == "BLOQUEADO" ' , 'SPS_ERROR_S.PNG'  },; 
                    { 'alltrim(A1_XSITCLI) == "INATIVO" ' , 'GCTPIMSE.PNG'  },; 
                    { 'A1_MSBLQL == "1" ' , 'BR_PRETO'  },; 
					{ 'A1_MSBLQL != "1"'  , 'BR_VERDE'}}
                    

Private aRotina :={{ "Pesquisar" , "AxPesqui" , 0 , 1},;
                                     {"Visualizar"                      , "AxVisual()", 0, 2},;
                                     {"Atualiza Cadastro"               , "U_MbUpdSa1", 0, 4},;
                                     {"Consultas Serasa"               , "U_MbConSZQ()", 0, 4},;
                                     {"Posição Cliente"               , "U_MbPosCli()", 0, 4},;
                                     {"Perfil 360"               , "A030Per()", 0, 4},;
                                     {"Documentos"                      , "MsDocument", 0, 4}}

mBrowse( 6, 1,22,75,"SA1",,,,,,aCores,,,,,,,,)

Return()

User function ()

Local aCpVw := { 'A1_COD','A1_LOJA','A1_NOME','A1_NREDUZ','A1_INSCRI','A1_CGC','A1_PESSOA','A1_TIPO','A1_EST','A1_INSCR','A1_REGIAO','A1_EMAIL','A1_DDD','A1_TELEX','A1_TEL','A1_ZZEMAIL','A1_FAX','A1_ZZSKYPE','A1_ZZIDNEX','A1_ZZDDD2','A1_ZZTEL2','A1_HPAGE','A1_ZZMAIL2' }
Local aCpos := { 'A1_EMAIL','A1_DDD','A1_TEL','A1_TELEX','A1_ZZEMAIL','A1_FAX','A1_ZZSKYPE','A1_ZZIDNEX','A1_ZZDDD2','A1_ZZTEL2','A1_HPAGE','A1_ZZMAIL2' }

Private cCadastro := "Alteracao Cliente "+SA1->A1_NOME

nret := AxAltera('SA1',SA1->(Recno()),4,,aCpos)

Return()
