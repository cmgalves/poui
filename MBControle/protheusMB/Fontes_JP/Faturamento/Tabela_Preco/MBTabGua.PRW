#INCLUDE 'TOTVS.CH'

/* Programa Desenvolvido Para Parametrizar Tabelas Padrões do Guarani AFV. - Pedido de Lucilene Boneti. 
    Dev : João Pedro Baldasso - 10/09/2025. */
User Function MBTabGua()

    Local aArea := FWGetArea()

    Local lRet := .T.

    Local cTabGuar := Space(200)
    Local aPrgDesc := {}

    Local cContdTab := ''

    cContdTab := SuperGetMV('MV_TABAFV', .F., '')

    IF MsgYesNo('Deseja visualizar as Tabelas Padrões cadastradas atualmente no Guarani AFV?','Tabelas Padrões - Guarani AFV.')
        MsgInfo(cContdTab)
    EndIF

    aAdd(aPrgDesc, {1,'Informe as Tabelas Padrões', cTabGuar, '@!', '', '', '.T.',120, .F.})
    aAdd(aPrgDesc, {9,'LEMBRE-SE PARA O CADASTRO DAS TABELAS DEVEMOS SEMPRE COLOCAR ; NO MEIO DAS TABELAS E TAMBÉM NO FINAL (EX : <font color="#FF0000">001;002;003;</font>...)',200,40,.T.})

    IF ParamBox(aPrgDesc,'')
        MV_PAR01 := MV_PAR01
    EndIF

    IF MsgYesNo('<b>As Tabelas Padrões Digitadas foram : ' + MV_PAR01 + '</b>' + CRLF + CRLF +;
                '<b><h3><font color="#0d45adff">Deseja Continuar para Alteração dos Parâmetros?</font></h3></b>')

        IF Empty(MV_PAR01)
            IF MsgYesNo('<h3><font color="#FF0000">O Parâmetro está com Valor Nulo, Isso Fará uma Atualização nas Tabelas de Preços...' + CRLF + CRLF + 'Deseja Continuar?</font></h3>','Alerta Paramêtros - Plásticos MB')
                PutMV('MV_TABAFV', MV_PAR01) 
            Else
                lRet := .F.
                Final('Saindo da Tela...')
            EndIF
        Else
            PutMV('MV_TABAFV', MV_PAR01) 
        EndIF

        FWAlertSuccess('<b>Parâmetros de Tabelas Padrões do Guarani AFV Atualizados com Sucesso.</b>','Tabelas Padrões - Guarani AFV')

    EndIF 

    FWRestArea(aArea)

Return(lRet)
