User Function IMPSDQ()

local cDir
local cArq

Processa( {|| U_IMPDQ() }, "Aguarde...", "Realizado importação!",.F.)

return

User Function IMPDQ()
 
Local cLinha   := ""
Local lPrim    := .T.
Local aCampos  := {}
Local aDados   := {}
Local xAutoDad := {}
Local _PosVal  := 0
Local _PosQtd  := 0
Local x        := 0 
Local _Emissao 
local aItem := {}
Private cArqTxt   := cGetFile("Arquivos CSV|*.CSV|Todos os Arquivos|*.*",OemToAnsi("Acertos..."),,,.T.,GETF_LOCALHARD)
Private aErro := {}
private lBloq := .F.
PRIVATE lMsErroAuto := .F.
 
//If !File(cDir+cArq)
If !File(cArqTxt)
	MsgStop("O arquivo " +cArqTxt+ " não foi encontrado. A importação será abortada!","- ATENCAO")
	Return
EndIf

*---------------------*
* Abre o Arquivo Texto   *
*---------------------*
FT_FUSE(cArqTxt) 
//FT_FUSE(cDir+cArq)
ProcRegua(FT_FLASTREC())
FT_FGOTOP()
While !FT_FEOF()
	
	IncProc("Lendo arquivo texto...")
 
	cLinha := FT_FREADLN()
 
	If lPrim
		aCampos := Separa(cLinha,";",.T.)
		lPrim := .F.
	Else
		AADD(aDados,Separa(cLinha,";",.T.))
	EndIf
 
	FT_FSKIP()
EndDo

ProcRegua(Len(aDados))

For y := 1 to Len(aDados)	
  	aItem    := {}      
    nVal     := Val(STRTRAN(aDados[y,5],",","."))
	IncProc("Aplicando o execauto...")
    AAdd(aItem,{"DQ_FILIAL",xFilial("SDQ"),Nil})
    AAdd(aItem,{"DQ_COD",aDados[y,2],Nil})
    AAdd(aItem,{"DQ_LOCAL",aDados[y,3] ,Nil})
    AAdd(aItem,{"DQ_DATA",ddatabase,Nil})
    AAdd(aItem,{"DQ_CM1",nVal ,Nil})
    AAdd(aItem,{"DQ_CM2",0 ,Nil})
    AAdd(aItem,{"DQ_CM3",0 ,Nil})
    AAdd(aItem,{"DQ_CM4",0 ,Nil})
     MSExecAuto({|x,y,z| MATA338(x,y)},aItem,3)//3-Inclusão, 4-Alteração e 5-Exclusão 
    If lMsErroAuto 
        MostraErro()
        Alert("Erro na inclusao!")
    EndIf
Next y	

FT_FUSE()
 
ApMsgInfo("Importação de movimentos concluída!","[IMPSDQ]")
 
Return
