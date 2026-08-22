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

User Function Etiq002()
	Local Arq  		:= CriaTrab(,.F.)+".TXT" //Nome do Arquivo a Gerar
	Local Path 		:= GetTempPath() + Arq //Local de Geração do Arquivo
	Local ENTER		:= Chr(13)+Chr(10)
	Local ni		:= 0
	Local xi		:= 0
	Private cPerg	:= PADR("ETIQ002",10) //Pergunta
	Private cIpImp	:= AllTrim(SuperGetMV("WMS_ETQ001",.F.,"LPT1")) //Define a porta padrão da impressora
	Private nHdl
	nHdl    := fCreate(Path) //Cria Arquivo para gravação das etiquetas

    If !Pergunte(cPerg,.T.)
		Return
	EndIf
	
    DbSelectArea("SB1")
    DbSetOrder(1)
    DbSeek(xFilial("SB1")+MV_PAR01)

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Começa LOOP de impressao³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	//For xi:= 1 to 1//Iif(MV_PAR03=0,1,MV_PAR03)
		ni++
		//cVar := " ^XA~TA000~JSN^LT0^MNW^MTT^PON^PMN^LH0,0^JMA^PR4,4~SD15^JUS^LRN^CI0^XZ"+ENTER
		If ni == 1
			cVar := " ^XA~TA000~JSN^LT0^MNW^MTT^PON^PMN^LH0,0^JMA^PR5,5~~SD30^JUS^LRN^CI27^PA0,1,1,0^XZ"+ENTER
		Else
			cVar := ""
		EndIf

		cVar += " ^XA"+ENTER
		cVar += " ^MMT"+ENTER
		cVar += " ^PW759"+ENTER
		cVar += " ^LL160"+ENTER
		cVar += " ^LS0"+ENTER
		cVar += " ^BY2,3,59^FT10,108^BCN,,Y,N "
		cVar += " ^FH\^FD>;"+Alltrim(SB1->B1_COD)+">61^FS "
//      cVar += " ^BY2,2,31^FT24,93^BEN,,Y,N"
//		cVar += " ^FH\^FD"+Alltrim(SB1->B1_COD)+"^FS "
        cVar += " ^FT26,20^A0N,16,15^FH\^CI28^FDREF. :"+ALLTRIM(SB1->B1_COD)+"^FS^CI27"
        cVar += " ^FT26,40^A0N,16,15^FH\^CI28^FD"+ALLTRIM(SB1->B1_DESC)+"^FS^CI27" 
  		cVar += " ^PQ1,0,1,Y"+ENTER
		cVar += " ^XZ"+ENTER

		If fWrite(nHdl,cVar,Len(cVar)) != Len(cVar) //Gravacao do arquivo
			If !MsgAlert("Ocorreu um erro na gravacao do arquivo !!","Atencao!")
				fClose(nHdl)
				Return
			Endif
		Endif
	//Next
	fClose(nHdl)

	//Mapeia a porta de impressao no cliente
	WaitRun('CMD /C NET USE LPT3 /DELETE')
	WaitRun('CMD /C NET USE LPT3 '+cIpImp) //  \\192.168.0.15\ZEBRA_ZT240 (Exemplo)

	WaitRun('CMD /C COPY "'+Path+'" LPT3')

	WaitRun('CMD /C NET USE LPT3 /DELETE')

	MsgAlert("Arquivo  '" + Path + "'  Gerado com Sucesso e Enviado para Impressora '"+cIpImp+"'!","Atenção")	

	fErase(Path)

Return
