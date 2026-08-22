#Include "Protheus.ch"

User Function MbBrwZBF()

aCores := {}
cFiltro := ''
cCadastro := 'Log Alteração LC'
Private aRotina := {	{"Pesquisar"	,"AxPesqui",0,1} ,;
		            	{"Visualizar"	,"AxVisual",0,2} }

mBrowse( 6, 1,22,75,"ZBF",,,,,,aCores,,,,,,,,cFiltro)

Return()

User Function MbBrwZBH()

aCores := {}
cFiltro := ''
cCadastro := 'Politicas MB'
Private aRotina := {	{"Pesquisar"	,"AxPesqui",0,1} ,;
		            	{"Visualizar"	,"AxVisual",0,2} ,;
       		      		{"Incluir"		,"AxInclui",0,3} ,;
           			  	{"Alterar"		,"AxAltera",0,4} ,;
             			{"Excluir"		,"AxDeleta",0,5} }


mBrowse( 6, 1,22,75,"ZBH",,,,,,aCores,,,,,,,,cFiltro)

Return()

User Function MBLogLc()

Local lRet := .F.
aParam := {}
aRet   := {}

dbSelectArea('ZBG')
dbSetOrder(1)

If GetNewPAr('MB_LOGLC',.T.)

    If !dbSeek(xFilial('ZBG')+RetCodUsr())
        MsgInfo('Você nao possui alçada para alteracao de LC, favor solicitar acesso ao responsável.','Controle de Acesso MB')
        Return(.F.)
    Else
        
        If RetCodUsr()!='000011' //Criada excessão para liberar usuário da Lucilene a qqer opção

            If FunName() == 'FATA110'

                If ACY->ACY_XLIMIT == 0 .And. M->ACY_XLIMIT > 0
                    If M->ACY_XLIMIT > ZBG->ZBG_VINCGR

                        MsgAlert('Sem permissao para alteacao, verifique a alteração:'+Chr(13)+Chr(10)+;
                                    'Valor alterado: '+Transform(M->ACY_XLIMIT,'@E 999,999.99')+Chr(13)+Chr(10)+;
                                    'Valor limite de alçada: '+Transform(ZBG->ZBG_VINCGR,'@E 999,999.99'),'Controle de Acesso MB')
                                    Return(.F.)
                    EndIf
            ElseIf M->ACY_XLIMIT > ZBG->ZBG_VALTGR

                        MsgAlert('Sem permissao para alteacao, verifique a alteração:'+Chr(13)+Chr(10)+;
                                    'Valor alterado: '+Transform(M->ACY_XLIMIT,'@E 999,999.99')+Chr(13)+Chr(10)+;
                                    'Valor limite de alçada: '+Transform(ZBG->ZBG_VALTGR,'@E 999,999.99'),'Controle de Acesso MB')
                                    Return(.F.)
                EndIf

            Else

                nPerAlt := (M->A1_LC/SA1->A1_LC-1)*100
                nValAlt := M->A1_LC //- SA1->A1_LC

                If nPerAlt > 0 .Or. nValAlt > 0 //Apenas Alterações com valor superior
                    /*If nPerAlt > ZBG->ZBG_PERCLC .And. SA1->A1_LC > 0 .And. ZBG->ZBG_PERCLC > 0
                        MsgAlert('Sem permissao para alteacao, verifique a alteração:'+Chr(13)+Chr(10)+;
                                '% Alterado: '+Transform(nPerAlt,'@E 9.999%')+Chr(13)+Chr(10)+;
                                '% Limite de alçada: '+Transform(ZBG->ZBG_PERCLC,'@E 999%'),'Controle de Acesso MB')
                                Return(.F.)
                    EndIf*/
                    If nValAlt > ZBG->ZBG_VALLC
                            MsgAlert('Sem permissao para alteacao, verifique a alteração:'+Chr(13)+Chr(10)+;
                                    'Valor alterado: '+Transform(nvalAlt,'@E 999,999.99')+Chr(13)+Chr(10)+;
                                    'Valor limite de alçada: '+Transform(ZBG->ZBG_VALLC,'@E 999,999.99'),'Controle de Acesso MB')
                                    Return(.F.)
                    EndIf
                Endif

                If SA1->A1_LC == 0 .And. M->A1_LC > ZBG->ZBG_VLCINC .And. ZBG->ZBG_VLCINC > 0
                    MsgAlert('Sem permissao para Inclusão , verifique a alteração:'+Chr(13)+Chr(10)+;
                                'Valor Incluído: '+Transform(nvalAlt,'@E 999,999.99')+Chr(13)+Chr(10)+;
                                'Valor limite de alçada: '+Transform(ZBG->ZBG_VLCINC,'@E 999,999.99'),'Controle de Acesso MB')
                        Return(.F.)
                EndIf

            EndIf

        EndIf
        
        aAdd( aParam ,{11,"Motivo"    ,"" ,".T.",".T.",.T.})
        If MsgYesNo('Confirma Atualizar LC do Cliente/Grupo '+AllTrim(SA1->A1_NOME)+' ?','Controle de Acesso Plasticos MB')
            ParamBox(aParam ,"Alteração Limite de Crédito",aRet)     
            lRet := .T.
            RecLock('ZBF',.T.)
            If FunName() =='FATA110'
                Replace ZBF->ZBF_CLIENT With ACY->ACY_GRPVEN
                Replace ZBF->ZBF_TIPO With 'G'
            Else
                Replace ZBF->ZBF_CLIENT With SA1->A1_COD+SA1->A1_LOJA
                Replace ZBF->ZBF_TIPO With 'C'
            EndIf
            Replace ZBF_DTALT With Date()
            Replace ZBF_HORA With Time()

        
            If FunName() =='FATA110'

                Replace ZBF_LCANT With ACY->ACY_XLIMIT
                Replace ZBF_LCALT With M->ACY_XLIMIT
                If ACY->ACY_XLIMIT > 0 .And. M->ACY_XLIMIT > 0
                    Replace ZBF_PALTER With If( Abs( (M->ACY_XLIMIT/ACY->ACY_XLIMIT-1)*100) > 99999,99999,(M->ACY_XLIMIT/ACY->ACY_XLIMIT-1)*100 )
                EndIf

            Else

                Replace ZBF_LCANT With SA1->A1_LC
                Replace ZBF_LCALT With M->A1_LC
                If SA1->A1_LC > 0 .And. M->A1_LC > 0
                    Replace ZBF_PALTER With If(Abs( (M->A1_LC/SA1->A1_LC-1)*100)>99999,99999, (M->A1_LC/SA1->A1_LC-1)*100 )
                EndIf

            EndIf   

            Replace ZBF_USUARI With FwGetUserName(RetCodUsr())
            Replace ZBF_COMPUT With GetComputerName()
            Replace ZBF_MOTIVO With aret[1]
            MsUnlock('ZBF')
        EndIf
    EndIf
EndIf

Return(lRet)
