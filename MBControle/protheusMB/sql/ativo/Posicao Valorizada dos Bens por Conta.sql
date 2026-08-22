SELECT
    SN1.N1_FILIAL AS Filial,
    SN1.N1_GRUPO AS Grupo,
    SN1.N1_CBASE AS Codigo_Base,
    SN1.N1_ITEM AS Item,
    SN1.N1_DESCRIC AS Descricao,
    CASE
        WHEN N1_AQUISIC = '        '
        OR N1_AQUISIC = '' THEN NULL
        ELSE CAST(N1_AQUISIC AS DATE)
    END AS Data_Aquisicao,
    SN1.N1_PLACA AS Placa,
    SN1.N1_NFISCAL AS Nota_Fiscal,
    SN1.N1_NSERIE AS Serie,
    CASE
        WHEN N1_BAIXA = '        '
        OR N1_BAIXA = '' THEN NULL
        ELSE CAST(N1_BAIXA AS DATE)
    END AS Data_Baixa_Date,
    SN3.N3_CCONTAB AS Conta_Contabil,
    SN3.N3_CCUSTO AS Centro_Custo,
    CASE
        WHEN SN3.N3_TPDEPR = '1' THEN 'Linear'
        ELSE 'Exponencial'
    END AS Tipo_Depreciacao,
    -- Valor de Aquisição na Moeda 1
    SN3.N3_CCDEPR AS Conta_Depr_Acumulada,
    SN3.N3_VORIG1 AS Valor_Principal,
    SN3.N3_VRDBAL1 AS Depreciacao_Periodo,
    SN3.N3_VRDACM1 AS Valor_Depreciado,
    -- Depreciação Acumulada na Moeda 1
    (SN3.N3_VORIG1 - SN3.N3_VRDACM1) AS Saldo_Residual, -- Saldo Líquido
    CASE
        WHEN N1_DTBLOQ = '        '
        OR N1_DTBLOQ = '' THEN NULL
        ELSE CAST(N1_DTBLOQ AS DATE)
    END AS Data_bloqueio
FROM
    SN1010 SN1
    INNER JOIN SN3010 SN3 ON 1 = 1
    AND SN3.N3_FILIAL = SN1.N1_FILIAL
    AND SN3.N3_CBASE = SN1.N1_CBASE
    AND SN3.N3_ITEM = SN1.N1_ITEM
WHERE
    1 = 1
    AND SN1.D_E_L_E_T_ = ' '
    AND SN3.D_E_L_E_T_ = ' '
    AND SN3.N3_TPSALDO = '1' -- Saldo Oficial (Real)
    -- AND SN3.N3_DTBAIXA = '        ' -- Filtra apenas ativos não baixados (data em branco)
ORDER BY
    SN3.N3_CCONTAB,
    SN1.N1_CBASE,
    SN1.N1_ITEM;

SELECT
    *
FROM
    SX3010
WHERE
    X3_ARQUIVO = 'SN1';

SELECT
    *
FROM
    SN1010
WHERE
    N1_CBASE IN ('000045', '000056');

/*
 Meses Cl.Pis
 Data Classif
 Cod. Diario 
 Seq. Diario 
 Espécie     
 Cod.Tx.Pad. 
 Item        
 Qualificação
 Rot Origem  
 Flag Marca  
 Proc. Refer 
 Natureza Bem
 Tipo Deprec 
 Num. Movimen
 Latitude    
 Longitude   
 Série Doc.  
 Bloq. Depre 
 ID Tributos 
 ID Event TAF
 Filial      
 Grupo       
 Classificac.
 Cod. do Bem 
 Item        
 Dt.Aquisicao
 Descr. Sint.
 Quantidade  
 Dt.de Baixa 
 Num.Plaqueta
 Num. Apolice
 Cod.Cia.Seg.
 Venc Apolice
 Cia.Seguro  
 Tipo Seguro 
 Cod. Fornec.
 Loja Fornec.
 Serie N.F.  
 Nota Fiscal 
 Nro Chassis 
 Numero Placa
 Status Bem  
 Codigo CIAP 
 Icms do Item
 Data bloquei
 Bem MNT     
 Codigo Base 
 Item Sup    
 Calc. PIS   
 Cod. Barras 
 Mtd. Deprec.
 Sit. Penhora
 Vl Aquisicao
 Tp Controle 
 Cod. Margem 
 Rev. Margem 
 Provisão    
 Foto do Bem 
 Tempo Deprec
 USADO       
 DISCRIMINADO
 ART 32 IRC  
 BEM ORIGEM  
 VL REINVES  
 Gera CIAP?  
 Cód. Produto
 Cod. Custod.
 Tipo Custod.
 Tipo Bem    
 Tp. Outros  
 Cod. RGI    
 Nome Cart.  
 Area        
 Rede Prop.  
 Lograd. Imov
 Nro. Imov.  
 Comp. Imov. 
 B. Imovel   
 Mun. Imov.  
 UF Imov.    
 Mun. Imov.  
 Endereco    
 Desc. Local 
 Identif.Bem 
 Utiliz.Bem  
 Orig. Cred. 
 Sit.Trib.PIS
 Aliq. PIS   
 Sit.Trib.Cof
 Aliq. Cofins
 Cod.BC.Cred.
 Tp. processo
 Base PIS/COF
 Indice AVP  
 Taxa Indice 
 Dt. Ini AVP 
 Dt. Execucao
 Tipo AVP    
 Cod. Projeto
 Rev. Projeto
 Etapa Prj   
 Item projeto
 Tipo do Bem 
 Bem em Cons.
 Item Bm Con.
 
 
 Meses Cl.Pis
 Data Classif
 Cod. Diario 
 Seq. Diario 
 Espécie     
 Cod.Tx.Pad. 
 Item        
 Qualificação
 Rot Origem  
 Flag Marca  
 Proc. Refer 
 Natureza Bem
 Tipo Deprec 
 Num. Movimen
 Latitude    
 Longitude   
 Série Doc.  
 Bloq. Depre 
 ID Tributos 
 ID Event TAF
 Filial      
 Grupo       
 Classificac.
 Cod. do Bem 
 Item        
 Dt.Aquisicao
 Descr. Sint.
 Quantidade  
 Dt.de Baixa 
 Num.Plaqueta
 Num. Apolice
 Cod.Cia.Seg.
 Venc Apolice
 Cia.Seguro  
 Tipo Seguro 
 Cod. Fornec.
 Loja Fornec.
 Serie N.F.  
 Nota Fiscal 
 Nro Chassis 
 Numero Placa
 Status Bem  
 Codigo CIAP 
 Icms do Item
 Data bloquei
 Bem MNT     
 Codigo Base 
 Item Sup    
 Calc. PIS   
 Cod. Barras 
 Mtd. Deprec.
 Sit. Penhora
 Vl Aquisicao
 Tp Controle 
 Cod. Margem 
 Rev. Margem 
 Provisão    
 Foto do Bem 
 Tempo Deprec
 USADO       
 DISCRIMINADO
 ART 32 IRC  
 BEM ORIGEM  
 VL REINVES  
 Gera CIAP?  
 Cód. Produto
 Cod. Custod.
 Tipo Custod.
 Tipo Bem    
 Tp. Outros  
 Cod. RGI    
 Nome Cart.  
 Area        
 Rede Prop.  
 Lograd. Imov
 Nro. Imov.  
 Comp. Imov. 
 B. Imovel   
 Mun. Imov.  
 UF Imov.    
 Mun. Imov.  
 Endereco    
 Desc. Local 
 Identif.Bem 
 Utiliz.Bem  
 Orig. Cred. 
 Sit.Trib.PIS
 Aliq. PIS   
 Sit.Trib.Cof
 Aliq. Cofins
 Cod.BC.Cred.
 Tp. processo
 Base PIS/COF
 Indice AVP  
 Taxa Indice 
 Dt. Ini AVP 
 Dt. Execucao
 Tipo AVP    
 Cod. Projeto
 Rev. Projeto
 Etapa Prj   
 Item projeto
 Tipo do Bem 
 Bem em Cons.
 Item Bm Con.*/


                 SELECT
                    SN1.N1_FILIAL AS Filial,
                    RTRIM(SN1.N1_GRUPO) AS Grupo,
                    RTRIM(SN1.N1_CBASE) AS Codigo_Base,
                    RTRIM(SN1.N1_ITEM) AS Item,
                    RTRIM(SN1.N1_DESCRIC) AS Descricao,
                    CASE
                        WHEN N1_AQUISIC = '        '
                        OR N1_AQUISIC = '' THEN NULL
                        ELSE CAST(N1_AQUISIC AS DATE)
                    END AS Data_Aquisicao,
                    RTRIM(SN1.N1_PLACA) AS Placa,
                    RTRIM(SN1.N1_NFISCAL) AS Nota_Fiscal,
                    RTRIM(SN1.N1_NSERIE) AS Serie,
                    CASE
                        WHEN N1_BAIXA = '        '
                        OR N1_BAIXA = '' THEN NULL
                        ELSE CAST(N1_BAIXA AS DATE)
                    END AS Data_Baixa_Date,
                    RTRIM(SN3.N3_CCONTAB) AS Conta_Contabil,
                    RTRIM(SN3.N3_CCUSTO) AS Centro_Custo,
                    CASE
                        WHEN SN3.N3_TPDEPR = '1' THEN 'Linear'
                        ELSE 'Exponencial'
                    END AS Tipo_Depreciacao,
                    -- Valor de Aquisição na Moeda 1
                    SN3.N3_CCDEPR AS Conta_Depr_Acumulada,
                    SN3.N3_VORIG1 AS Valor_Principal,
                    SN3.N3_VRDBAL1 AS Depreciacao_Periodo,
                    SN3.N3_VRDACM1 AS Valor_Depreciado,
                    -- Depreciação Acumulada na Moeda 1
                    (SN3.N3_VORIG1 - SN3.N3_VRDACM1) AS Saldo_Residual, -- Saldo Líquido
                    CASE
                        WHEN N1_DTBLOQ = '        '
                        OR N1_DTBLOQ = '' THEN NULL
                        ELSE CAST(N1_DTBLOQ AS DATE)
                    END AS Data_bloqueio
                FROM
                    SN1010 SN1
                    INNER JOIN SN3010 SN3 ON 1 = 1
                    AND SN3.N3_FILIAL = SN1.N1_FILIAL
                    AND SN3.N3_CBASE = SN1.N1_CBASE
                    AND SN3.N3_ITEM = SN1.N1_ITEM
                WHERE
                    1 = 1
                    AND SN1.D_E_L_E_T_ = ' '
                    AND SN3.D_E_L_E_T_ = ' '
                    AND SN3.N3_TPSALDO = '1' -- Saldo Oficial (Real)
                    -- AND SN3.N3_DTBAIXA = '        ' -- Filtra apenas ativos não baixados (data em branco)
                ORDER BY
                    SN3.N3_CCONTAB,
                    SN1.N1_CBASE,
                    SN1.N1_ITEM;
