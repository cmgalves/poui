SELECT @nCusto1  = COALESCE ( SUM(D3_CUSTO1 ), 0 ), @nCusto2  = COALESCE ( SUM(D3_CUSTO2 ), 0 ), @nCusto3  = COALESCE ( SUM(D3_CUSTO3 ), 
          0 ), @nCusto4  = COALESCE ( SUM(D3_CUSTO4 ), 0 ), @nCusto5  = COALESCE ( SUM(D3_CUSTO5 ), 0 )
     FROM SD3010 SD3, SB1010 SB1
     WHERE SD3.D3_FILIAL  = @cFil_SD3  and SD3.D3_COD  >= @IN_CCODDE  and SD3.D3_COD  <= @IN_CCODATE  and SD3.D3_LOCAL  >= @IN_LOCALDE 
      and SD3.D3_LOCAL  <= @IN_LOCALATE  and SD3.D3_EMISSAO  >= @IN_DATAINI  and SD3.D3_EMISSAO  < @IN_DATAFIM  and SD3.D3_OP  <> '             ' 
      and SUBSTRING ( D3_OP , 7 , 2 ) <> 'OS'  and SD3.D3_CF  <> '             '  and SD3.D3_CF  <> 'PR0'  and SD3.D3_CF  <> 'PR1' 
      and SD3.D3_TM  > '500'  and SD3.D3_ESTORNO  <> 'S'  and SD3.D_E_L_E_T_  = ' '  and SB1.B1_FILIAL  = @cFil_SB1  and SB1.B1_COD  = SD3.D3_COD 
      and SB1.B1_TIPO  = @IN_CTIPO  and SB1.D_E_L_E_T_  = ' ' 
   SET @nCusto1  = COALESCE ( @nCusto1 , 0 )
   SET @nCusto2  = COALESCE ( @nCusto2 , 0 )
   SET @nCusto3  = COALESCE ( @nCusto3 , 0 )
   SET @nCusto4  = COALESCE ( @nCusto4 , 0 )
   SET @nCusto5  = COALESCE ( @nCusto5 , 0 )
   SELECT @nCusReq1  = COALESCE ( SUM(D3_CUSTO1 ), 0 ), @nCusReq2  = COALESCE ( SUM(D3_CUSTO2 ), 0 ), @nCusReq3  = COALESCE ( SUM(D3_CUSTO3 ), 
          0 ), @nCusReq4  = COALESCE ( SUM(D3_CUSTO4 ), 0 ), @nCusReq5  = COALESCE ( SUM(D3_CUSTO5 ), 0 )
     FROM SD3010 SD3, SB1010 SB1
     WHERE SD3.D3_FILIAL  = @cFil_SD3  and SD3.D3_COD  >= @IN_CCODDE  and SD3.D3_COD  <= @IN_CCODATE  and SD3.D3_LOCAL  >= @IN_LOCALDE 
      and SD3.D3_LOCAL  <= @IN_LOCALATE  and SD3.D3_EMISSAO  >= @IN_DATAINI  and SD3.D3_EMISSAO  < @IN_DATAFIM  and SD3.D3_OP  <> '             ' 
      and SUBSTRING ( D3_OP , 7 , 2 ) <> 'OS'  and SD3.D3_CF  <> '             '  and SD3.D3_CF  <> 'PR0'  and SD3.D3_CF  <> 'PR1' 
      and SD3.D3_TM  < '501'  and SD3.D3_ESTORNO  <> 'S'  and SD3.D_E_L_E_T_  = ' '  and SB1.B1_FILIAL  = @cFil_SB1  and SB1.B1_COD  = SD3.D3_COD 
      and SB1.B1_TIPO  = @IN_CTIPO  and SB1.D_E_L_E_T_  = ' ' 