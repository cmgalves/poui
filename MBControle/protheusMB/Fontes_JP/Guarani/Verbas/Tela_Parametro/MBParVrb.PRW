#INCLUDE 'TOTVS.CH'

/* Programa Desenvolvido Para a Alteração dos Paramêtros das Verbas.
    (Dev : João Pedro Baldasso - 01/09/2025) - Pedido de Lucilene */

User Function MBParVrb()

    Local aArea   := FWGetArea()

    Local aPergs  := {} 
    Local nIniDsc := 0 // Variável que Armazenará o Desconto Inicial.
    Local nIntDsc := 0 // Variável que Armazenará o Desconto Intermédiario.
    Local nFinDsc := 0 // Variável que Armazenará o Desconto Final

    /* Paramêtros Utilizados Para Calcular o Desconto Máximo Permitido... 
        1. MV_XDSC5  - Desconto de 5%  - R$ 2.000 à R$ 3.999.
        2. MV_XDSC10 - Desconto de 10% - R$ 4.000 à R$ 14.999.
        3. MV_XDSC15 - Desconto de 15% - R$ Maior que 15.000. */

        aAdd(aPergs, {1, 'Desconto Inicial (R$ 2.000 à R$ 3.999)'       , nIniDsc, '@E 9,999','','','.T.',40,.F. })
        aAdd(aPergs, {1, 'Desconto Intermediário (R$ 4.000 à R$ 14.999)', nIntDsc, '@E 9,999','','','.T.',40,.F. })
        aAdd(aPergs, {1, 'Desconto Final (Maior que R$ 15.000)'         , nFinDsc, '@E 9,999','','','.T.',40,.F. })

        IF ParamBox(aPergs, 'Informe os Paramêtros')
            Alert(MV_PAR01)
            Alert(MV_PAR02)
            Alert(MV_PAR03)
        EndIF


    /* Paramêtros Utilizados Para Calcular a % de Verbas à Plásticos MB + Representantes + Gerentes REP + Gerentes Master.
        1. MV_XVRBPLA - Fator Divisor da Verba Total para à Empresa.
        2. MV_XVRBREP - % de Verba ao Representante. 
        3. MV_XVRBGER - % de Verba ao Gerente do Representante.
        4. MV_XVRBSUP - % de Verba ao Gerente Master. */

    FWRestArea(aArea)

Return()
