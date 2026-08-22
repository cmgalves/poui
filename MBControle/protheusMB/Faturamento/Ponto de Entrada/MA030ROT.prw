#Include "Protheus.ch"

User Function MA030Rot()

Local aRet := {}

Aadd(aRet,{"Incluir Contatos","A70INCLUI()" 		                 , 0, 3, 0 ,NIL})
Aadd(aRet,{"Visualizar Contatos","FtContato('SA1',SA1->(RecNo()), 4)", 0, 4, 0 ,NIL})

// Opções Adicionadas Por João Pedro Baldasso - 16/09/2025.
Aadd(aRet,{"* Informações Adicionais","U_zMBZZO()", 0, 3, 0 ,NIL})

If RetCodUsr() $ GetNewPar ("MV_IDMGCLI","000000")
    AAdd(aRet,{'Migra Carteira RCA', "U_MBMigraCli()", 0,3,0,Nil } )
EndIF

Return(aRet)

User Function TK070INC()

If FunName() == "MATA030"
    RecLock('AC8',.T.)
    Replace AC8->AC8_FILIAL With xFilial('AC8')
    Replace AC8->AC8_ENTIDA With 'SA1'
    Replace AC8->AC8_CODENT With SA1->A1_COD+SA1->A1_LOJA
    Replace AC8->AC8_CODCON With SU5->U5_CODCONT
    MsUnlock('AC8')
EndIf

Return()
