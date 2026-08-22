#Include "Totvs.Ch"

/*/{Protheus.doc} OS200EST
Ponto de entrada na exclusão da carga
@type function
@version  
@author wheber
@since 1/14/2021
@return return_type, return_description
/*/

User Function OS200EST()

//MsgInfo('Ponto OS200EST')

dbSelectArea('DAI')
dbSetOrder(1)
If dbSeek(xFilial('DAI')+ParamIxb[1])
    While !DAI->(Eof()) .And. DAI->DAI_FILIAL+DAI->DAI_COD == xFilial('DAI')+ParamIxb[1]
        dbSelectArea('SC5')
        dbSetOrder(1)
        If dbSeek(xFilial('SC5')+DAI->DAI_PEDIDO)
            RecLock('SC5',.F.)
            Replace SC5->C5_ZCARGA With "      "
            MsUnlock('SC5')
        EndIf
        DAI->(dbSkip())
    Enddo
EndIf

Return()
