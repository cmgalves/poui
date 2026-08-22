#Include "Protheus.ch"

User function MT360VLD()
local lRet := .F.
Local acond := {}
Local nDias := 0

dbSelectArea('ZBG')
dbSetOrder(1)

If !dbSeek(xFilial('ZBG')+RetCodUsr())
    MsgInfo('Você não possuí liberação para alterar prazo de pagamento. Solicitar acesso a diretoria.','Controle de Acesso MB')
    Return(.F.)
Else

    If Inclui
        aCond := StrTokArr2(M->E4_COND,',')
        If !Empty(aCond)
            For c := 1 To Len(aCond)
                nDias += Val(aCond[c])
            Next c
        EndIf
        nPrazo := nDias/Len(aCond)
    Else
        aCond := Condicao(10000,SE4->E4_CODIGO,,DataValida(Date()+1))
        For p := 1 To Len(aCond)
            nDias += aCond[p][1]-(DataValida(Date()+1))
        Next p	
        nPrazo := nDias/Len(aCond)
    EndIf

    If nPrazo > ZBG->ZBG_PRAZOM
        MsgInfo('Não é possível alterar a condição de pgto devido ao controle de alçadas.'+Chr(13)+Chr(10)+;
                'Prazo médio da condição:'+Transform(nPrazo,'@E 999')+Chr(13)+Chr(10)+;
                'Prazo médio liberado:'+Transform(ZBG->ZBG_PRAZOM,'@E 999'),'Controle de Acesso MB')
        lRet := .F.
    Else
    	M->E4_XPRZMED := nPrazo
		M->E4_XPARCEL := Len(acond)
        lRet := .T.
    EndIf

Endif

Return(lRet)

User Function MT360GRV()

Local aCond  := {}
Local nDias  := 0
Local p      := 0
Local nPrazo := 0

aCond := Condicao(10000,M->E4_CODIGO,,DataValida(Date()+1))
For p := 1 To Len(aCond)
    nDias += aCond[p][1]-(DataValida(Date()+1))
Next p	
nPrazo := nDias/Len(aCond)

RecLock('SE4',.F.)
SE4->E4_XPRZMED := nPrazo
SE4->E4_XPARCEL := Len(acond)
MsUnLock('SE4')

Return()
