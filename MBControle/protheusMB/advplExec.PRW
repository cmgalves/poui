#include "rwmake.ch"
#include "protheus.ch"
#INCLUDE "font.ch"
#INCLUDE "colors.ch"
#INCLUDE "topconn.ch"

User Function AdvplExec()

	local bFlag	:= .t.
	local bRet	:= ""

	Private aFunc:= {'','','','','','','','','','','','','','','','','','','',''}
	Private cFileHist := AllTrim(GetTempPath(.T.)) + "advplexec.txt"

	DEFINE MSDIALOG oDlgAdvpl FROM 0,0 TO 400,380 PIXEL TITLE "A D V P L    E X E C"
	DEFINE FONT oFnt NAME "Arial" Size 6,22

		oSay:= tSay():New(10,10,{||"Função | Fonte.PRW | INFO"},oDlgAdvpl,,oFnt,,,,.T.)
		oMemo:= tMultiget():New(20,10,{|u|if(Pcount()>0,aFunc[pcount()+1]:=u,aFunc[1])},oDlgAdvpl,170,70,,,,,,.T.)
		oMemo:appendText(MemoRead(cFileHist))
		oSay:= tSay():New(095,10,{||"Retorno"},oDlgAdvpl,,oFnt,,,,.T.)
		@ 105,10 MSGET oSay VAR bRet SIZE 170,50 OF oDlgAdvpl PIXEL

		@ 170,010 BUTTON oButton PROMPT "OK(S/Err)"  OF oDlgAdvpl PIXEL SIZE 40,15 ACTION {||bRet:=Exc("") 	 , bFlag:=.t., oDlgAdvpl:Refresh() }
		@ 170,050 BUTTON oButton PROMPT "OK(C/Err)"  OF oDlgAdvpl PIXEL SIZE 40,15 ACTION {||bRet:=ExcErr("") , bFlag:=.t., oDlgAdvpl:Refresh() }
		@ 170,130 BUTTON oButton PROMPT "SAIR"  OF oDlgAdvpl PIXEL ACTION {||oDlgAdvpl:End() , bFlag:=.f.     }

	ACTIVATE MSDIALOG oDlgAdvpl CENTERED

Return

//---------------------------------------------------
// Executa e trata algum erro, sfc.
Static Function Exc(xPar01)

	local n			:= 0
	local i			:= 0
	local cR1
	local cResult
	Local cInfoComp
	Local cRes		:= ""
	Local aData		:= {}
	Local aInfoComp	:= {}
	Local oError := ErrorBlock({|e| FWAlertWarning("Ocorreu um Erro: " +chr(10)+ e:Description)})
	Local aFunc2	:= aClone(aFunc)

	cGrv:= ""
	for i:=1 to len(aFunc2)
		cGrv+= aFunc2[i]
	Next
	memowrite( cFileHist, cGrv)

	//Separa as linhas que tiverem ";"
	for n=1 to len(aFunc2)
		xPar01+=alltrim(aFunc2[n])
		aFunc2[n]:=""
	next
	if len(xPar01)>1
		xPar01+=";"
	endif
	//Remove as quebras de linha
	xPar01 := strtran(xPar01,chr(13),"")
	xPar01 := strtran(xPar01,chr(10),"")
	n:=1

	if ";" $ xPar01
		while (at(";",xPar01)>1)
			nPos:=at(";",xPar01)
			aFunc2[n]:=substr(xPar01,1,nPos-1)
			xPar01:=substr(xPar01,nPos+1,len(xPar01))
			n++
		enddo
	endif

	for n=1 to len(aFunc2)
		Begin Sequence
			if !empty(aFunc2[n])
				if (".PRW" $ upper(aFunc2[n])) .or. (".PRX" $ upper(aFunc2[n])) .and. (len(alltrim(aFunc2[n])) < 25)
					aData := GetAPOInfo(aFunc2[n])
					cMsg := "Nome do fonte: "+aData[1]
					cMsg += chr(13)+"Linguagem do fonte: "+aData[2]
					cMsg += chr(13)+"Modo de Compilação: "+aData[3]
					cMsg += chr(13)+"Ultima compilação do arquivo: "+dtoc(aData[4])
					cMsg += chr(13)+"Hora da compilação no RPO: "+aData[5]
					FwAlertInfo(cMsg)
				elseif upper(alltrim(aFunc2[n])) = "INFO"
					aInfoComp := GetRmtInfo()
					cInfoComp:= 'Nome do Computador: ' + aInfoComp[1]+chr(13)+chr(10)+;
						'Sistema Operacional: ' + aInfoComp[2]+chr(13)+chr(10)+;
						'Informação adicional: ' + aInfoComp[3]+chr(13)+chr(10)+;
						'Memória: ' + aInfoComp[4]+chr(13)+chr(10)+;
						'Nr. de Processadores: ' + aInfoComp[5]+chr(13)+chr(10)+;
						'MHZ Processador: ' + aInfoComp[6]+chr(13)+chr(10)+;
						'Descrição Processador: ' + aInfoComp[7]+chr(13)+chr(10)+;
						'Linguagem: ' + aInfoComp[8]+chr(13)+chr(10)+;
						'IP: '+GetClientIP()+chr(13)+chr(10)+;
						'Build: '+GetBuild()+chr(13)+chr(10)+;
						'Environment: '+GetEnvServer()+chr(13)+chr(10)+;
						'Tema: '+PtGetTheme()
					FwAlertInfo(cInfoComp)
				else
					cR1:=&("{|| "+alltrim(aFunc2[n])+" }")
					cResult:=eval(cR1)
					if valtype(cResult)="L"
						if cResult
							cRes+=".T."+chr(13)
						else
							cRes+=".F."+chr(13)
						endif
					elseif valtype(cResult)="N"
						cRes+=alltrim(str(cResult))+chr(13)
					elseif valtype(cResult)="D"
						cRes+=dToc(cResult)+chr(13)
					elseif valtype(cResult)="U"
						cRes+="-"+chr(13)
					else
						cRes+=cResult+chr(13)
					endif
				endif
			endif
		End Sequence
	Next

	Errorblock(oError)

Return(cRes)

//---------------------------------------------------
//Executa porém não trata erro
Static Function ExcErr(xPar01,xPar02)

	local n			:= 0
	local i			:= 0
	local cR1
	local cResult
	Local cInfoComp
	Local cRes		:= ""
	Local aData		:= {}
	Local aInfoComp	:= {}
	Local aFunc2	:= aClone(aFunc)

	cGrv:= ""
	for i:=1 to len(aFunc2)
		cGrv+= aFunc2[i]
	Next
	memowrite( cFileHist, cGrv)

	//Separa as linhas que tiverem ";"
	for n=1 to len(aFunc2)
		xPar01+=alltrim(aFunc2[n])
		aFunc2[n]:=""
	next
	if len(xPar01)>1
		xPar01+=";"
	endif
	//Remove as quebras de linha
	xPar01 := strtran(xPar01,chr(13),"")
	xPar01 := strtran(xPar01,chr(10),"")
	n:=1

	if ";" $ xPar01
		while (at(";",xPar01)>1)
			nPos:=at(";",xPar01)
			aFunc2[n]:=substr(xPar01,1,nPos-1)
			xPar01:=substr(xPar01,nPos+1,len(xPar01))
			n++
		enddo
	endif

	for n=1 to len(aFunc2)
		Begin Sequence
			if !empty(aFunc2[n])
				if (".PRW" $ upper(aFunc2[n])) .or. (".PRX" $ upper(aFunc2[n])) .and. (len(alltrim(aFunc2[n])) < 25)
					aData := GetAPOInfo(aFunc[n])
					cMsg := "Nome do fonte: "+aData[1]
					cMsg += chr(13)+"Linguagem do fonte: "+aData[2]
					cMsg += chr(13)+"Modo de Compilação: "+aData[3]
					cMsg += chr(13)+"Ultima compilação do arquivo: "+dtoc(aData[4])
					cMsg += chr(13)+"Hora da compilação no RPO: "+aData[5]
					FwAlertInfo(cMsg)
				elseif upper(alltrim(aFunc2[n])) = "INFO"
					aInfoComp := GetRmtInfo()
					cInfoComp:= 'Nome do Computador: ' + aInfoComp[1]+chr(13)+chr(10)+;
						'Sistema Operacional: ' + aInfoComp[2]+chr(13)+chr(10)+;
						'Informação adicional: ' + aInfoComp[3]+chr(13)+chr(10)+;
						'Memória: ' + aInfoComp[4]+chr(13)+chr(10)+;
						'Nr. de Processadores: ' + aInfoComp[5]+chr(13)+chr(10)+;
						'MHZ Processador: ' + aInfoComp[6]+chr(13)+chr(10)+;
						'Descrição Processador: ' + aInfoComp[7]+chr(13)+chr(10)+;
						'Linguagem: ' + aInfoComp[8]+chr(13)+chr(10)+;
						'IP: '+GetClientIP()+chr(13)+chr(10)+;
						'Build: '+GetBuild()+chr(13)+chr(10)+;
						'Environment: '+GetEnvServer()+chr(13)+chr(10)+;
						'Tema: '+PtGetTheme()
					FwAlertInfo(cInfoComp)
				else
					cR1:=&("{|| "+alltrim(aFunc2[n])+" }")
					cResult:=eval(cR1)
					if valtype(cResult)="L"
						if cResult
							cRes+=".T."+chr(13)
						else
							cRes+=".F."+chr(13)
						endif
					elseif valtype(cResult)="N"
						cRes+=alltrim(str(cResult))+chr(13)
					elseif valtype(cResult)="D"
						cRes+=dToc(cResult)+chr(13)
					elseif valtype(cResult)="U"
						cRes+="-"+chr(13)
					else
						cRes+=cResult+chr(13)
					endif
				endif
			endif
		End Sequence
	Next

Return(cRes)


//----

User Function AdvplScan()

	local cText := ""
	oDlg = TDialog():New( 0, 0, 228, 500, "Read Barcode",,,.F.,,,,,,.T.,,,,, )
	oDlg:setCss("QPushButton{}")

	oBtn1 := TButton():New( 002, 002, "Lê barcode",oDlg,{|| readBarcode() }, 40,10,,,.F.,.T.,.F.,,.F.,,,.F. )
	oBtn2 := TButton():New( 002, 044, "Habilita na bandeja",oDlg,{|| systray() }, 60,10,,,.F.,.T.,.F.,,.F.,,,.F. )

	oMGet := TMultiget():new(18,01,{| u | if( pCount() > 0, cText := u, cText )},oDlg,252,94,,,,,,.T.)
	oMGet:setCss("font-size: 24px;")
	oDlg:Activate()
return

Static Function readBarcode()
	cFile := getClientDir()+"barcode_scan"
	WaitRun(cFile, 1 )

	oMGet:setFocus()
	alert("De um Ctrl+V no campo")
return

Static Function systray()
	cDir := iif(GetOS()=="UNIX", Subs(getClientDir(),3), getClientDir())
	ShellExecute("Open", cDir + "barcode_scan", "-systray", cDir, 1 )
return

Static Function GetOS()
	local stringOS := Upper(GetRmtInfo()[2])

	if GetRemoteType() == 0 .or. GetRemoteType() == 1
		return "WINDOWS"
	elseif GetRemoteType() == 2
		return "UNIX" // Linux ou MacOS
	elseif GetRemoteType() == 5
		return "HTML" // Smartclient HTML
	elseif ("ANDROID" $ stringOS)
		return "ANDROID"
	elseif ("IPHONEOS" $ stringOS)
		return "IPHONEOS"
	endif

return ""



