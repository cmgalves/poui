#include "protheus.ch"
#include "topconn.ch"
#include "tbiconn.ch"
/*/{Protheus.doc} ETIQ001
IMPRESSAO DE ETIQUETAS DESTINATÁRIO
@author Obify
@since 20/05/2021
@version undefined
@param lAutomatic, logical, Caso seja chamado por rotina automatica
@see www.obify.com.br
/*/

User Function EtqPED01()
	Local Arq  		:= CriaTrab(,.F.)+".TXT" //Nome do Arquivo a Gerar
	Local Path 		:= GetTempPath() + Arq //Local de Geração do Arquivo
	Local ENTER		:= Chr(13)+Chr(10)
	Local i         := 0
    Local ni		:= 0
	Local xi		:= 0
    Local nLin      := 0
    Local nLinha    := 0
	Private cPerg	:= PADR("ETQPED01",10) //Pergunta
	Private cIpImp	:= AllTrim(SuperGetMV("WMS_ETQ001",.F.,"LPT1")) //Define a porta padrão da impressora
	Private nHdl
	nHdl    := fCreate(Path) //Cria Arquivo para gravação das etiquetas

    If !Pergunte(cPerg,.T.)
		Return
	EndIf
	
	//Verifica se a rotina é automatica
    /*
    If !Empty(cProd)
		Pergunte(cPerg,.F.)
		mv_par01 := cProd
		//mv_par02 := cProd
		mv_par02 := nQtde		
		mv_par03 := cLote 
	Else
		If !Pergunte(cPerg,.T.)
			Return
		EndIf
	EndIf
    */
	DbSelectArea("SC5")
    DbSetOrder(1)
	DbSeek(xFilial("SC5")+MV_PAR01)

    DbSelectArea("SA1")
    DbSetOrder(1)
    DbSeek(xFilial("SA1")+SC5->C5_CLIENT+SC5->C5_LOJACLI)

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Começa LOOP de impressao³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	For xi:= 1 to Iif(MV_PAR02=0,1,MV_PAR02)
		nVolume := Iif(MV_PAR03=0,0,MV_PAR03)
		ni++
		//cVar := " ^XA~TA000~JSN^LT0^MNW^MTT^PON^PMN^LH0,0^JMA^PR4,4~SD15^JUS^LRN^CI0^XZ"+ENTER
		If ni == 1
			cVar := "^XA~TA000~JSN^LT0^MNW^MTT^PON^PMN^LH0,0^JMA^PR10,10~SD17^JUS^LRN^CI27^PA0,1,1,0^XZ"+ENTER
		Else
			cVar := ""
		EndIf

		cVar += " ^XA"+ENTER
		cVar += " ^MMT"+ENTER
		cVar += " ^PW823"+ENTER
		cVar += " ^LL488"+ENTER
		cVar += " ^LS0"+ENTER
		cString := SA1->A1_NOME
        nLin := mlcount(cString,20)
        nLinha := 152
		IF !Empty(SA1->A1_NOME)
			cVar += " ^FT21,58^A0N,28,41^FH\^CI28^FD"+DTOC(DATE())+"   "+Time()+"^FS^CI27"
			If nVolume > 0
				cVar += "^FT480,58^A0N,28,41^FH\^CI28^FDVol: "+CVALTOCHAR(ni) +"/"+ cValToChar(nVolume)+"^FS^CI27"
			EndIf

            For i := 1 to nLin
                cVar += "^FT21,"+Str(nLinha)+"^A0N,54,66^FH\^CI28^FD"+memoline(cString,20,i,,.t.)+"^FS^CI27"
                nLinha += 68
            Next
			cVar += "^FT21,420^A0N,96,116^FH\^CI28^FDPEDIDO:"+SC5->C5_NUM+"^FS^CI27"
		EndIf
		cVar += " ^PQ1,0,1,Y"+ENTER
		cVar += " ^XZ"+ENTER

		If fWrite(nHdl,cVar,Len(cVar)) != Len(cVar) //Gravacao do arquivo
			If !MsgAlert("Ocorreu um erro na gravacao do arquivo !!","Atencao!")
				fClose(nHdl)
				Return
			Endif
		Endif
	Next
	fClose(nHdl)

	//Mapeia a porta de impressao no cliente
	WaitRun('CMD /C NET USE LPT3 /DELETE')
	WaitRun('CMD /C NET USE LPT3 '+cIpImp) //  \\192.168.0.15\ZEBRA_ZT240 (Exemplo)

	WaitRun('CMD /C COPY "'+Path+'" LPT3')

	WaitRun('CMD /C NET USE LPT3 /DELETE')

	MsgAlert("Arquivo  '" + Path + "'  Gerado com Sucesso e Enviado para Impressora '"+cIpImp+"'!","Atenção")	

	fErase(Path)
Return
