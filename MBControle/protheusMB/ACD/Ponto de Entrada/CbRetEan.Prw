#include 'totvs.ch'

User function CBRETEAN()

Local aret := {}
Local cCod := ParamIxb[1]
Conout('Entrou CBRETEAN')

dbSelectArea('SB1')
dbSetOrder(5)
If dbSeek(xFilial('SB1')+cCod)
    Conout('Encontrado produto '+ALLTRIM(SB1->B1_COD)+' '+Substr(SB1->B1_DESC,1,20)+' '+Transform(B1_CONV,'@E 999'))
    aRet :={ SB1->B1_COD, SB1->B1_CONV,Padr(' ',TamSX3("CB8_LOTECT")[1]),Date()+90,Padr(' ',20)}
Else
    Conout('Produto não encontrado')
    VTAlert("Produto não encontrado!","Leitura Produto",.T.,2000)
    aRet :=  {Space(15), 0 , Padr(' ',TamSX3("CB8_LOTECT")[1]),Date()+90,Padr(' ',20)}
EndIF

Return(aRet)

User Function CBRETTIPO()

aInfo := ParamIxb

Return(.T.)
