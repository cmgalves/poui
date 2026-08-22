#Include "Protheus.ch"

User Function M030Alt()

Local lRet      := .F.
Local lCadastro := .F.
Local lAnlCred  := .F.
Local lInfoCli  := .F.

Private aCpos := { 'A1_EMAIL','A1_DDD','A1_TEL','A1_TELEX','A1_ZZEMAIL','A1_FAX','A1_ZZSKYPE','A1_ZZIDNEX','A1_ZZDDD2','A1_ZZTEL2','A1_HPAGE','A1_ZZMAIL2' }
Private cCadastro := "Alteracao Cliente "+SA1->A1_NOME
Private Altera  := .T.
Private Inclui := .F.
/*
//Faz Analise de grupos para tratamento de acesso ao cadastro de cliente.
aGrupos := UsrRetGrp()
IF !Empty(aGrupos)
	lCadastro := aScan(aGrupos,{|x|, x== "000013" } ) > 0
	lAnlCred  := aScan(aGrupos,{|x|, x== "000014" } ) > 0
	lInfoCli  := aScan(aGrupos,{|x|, x== "000015" } ) > 0
EndIF

If !lCadastro
    cCadastro := "Alteracao de cliente MB"
    aButtons := {}
    AxAltera('SA1',SA1->(Recno()),4,,aCpos,,SA1->A1_NOME,,,,aButtons)
Else
    lRet := .T.
EndIf*/

lRet := .T.

Return(lRet)
