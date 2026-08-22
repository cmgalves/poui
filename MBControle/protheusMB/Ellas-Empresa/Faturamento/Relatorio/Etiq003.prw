#include "protheus.ch"
#include "topconn.ch"
#include "tbiconn.ch"
/*/{Protheus.doc} ETIQ003
IMPRESSAO DE ETIQUETAS DE PRODUTOS DA NOTA
@author Obify
@since 20/05/2021
@version undefined
@param lAutomatic, logical, Caso seja chamado por rotina automatica
@see www.obify.com.br
/*/

User Function Etiq003()
    Local cNumNF    := ""
    Local cSerie    := ""
	Private cPerg	:= PADR("ETIQ003",10) //Pergunta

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
	DbSelectArea("SF2")
    DbSetOrder(1)
	DbSeek(xFilial("SF2")+MV_PAR01+MV_PAR02)
    cNumNF  := SF2->F2_DOC
    cSerie  := SF2->F2_SERIE
	
	DbSelectArea("SD2")
    DbSetOrder(3)
    DbSeek(xFilial("SD2")+MV_PAR01+MV_PAR02)

    
    While SD2->(!Eof()) .And. SD2->D2_FILIAL == xFilial("SD2") .And. SD2->D2_DOC == cNumNF .And. SD2->D2_SERIE == cSerie
        
        DbSelectArea("SB1")
        DbSetOrder(1)
        DbSeek(xFilial("SB1")+SD2->D2_COD)
        If !Empty(MV_PAR04) 
            If SD2->D2_ITEM == MV_PAR04
                fImprime(SB1->B1_CODBAR,SB1->B1_COD,SB1->B1_DESC,SD2->D2_DOC,MV_PAR03)
            EndIf
        else
            fImprime(SB1->B1_CODBAR,SB1->B1_COD,SB1->B1_DESC,SD2->D2_DOC,MV_PAR03)    
        EndIf
        
        SD2->(DbSkip())
    end
Return

Static Function fImprime(cCodBar,cProd,cDesc,cNF,nEti)

Local Arq  		:= CriaTrab(,.F.)+".TXT" //Nome do Arquivo a Gerar
Local Path 		:= GetTempPath() + Arq //Local de Geração do Arquivo
Local ENTER		:= Chr(13)+Chr(10)
Local ni		:= 0
Local xi		:= 0
Private cIpImp	:= AllTrim(SuperGetMV("WMS_ETQ001",.F.,"LPT1")) //Define a porta padrão da impressora
Private nHdl
nHdl    := fCreate(Path) //Cria Arquivo para gravação das etiquetas

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³Começa LOOP de impressao³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
For xi:= 1 to Iif(nEti=0,1,nEti)
    ni++
    //cVar := " ^XA~TA000~JSN^LT0^MNW^MTT^PON^PMN^LH0,0^JMA^PR4,4~SD15^JUS^LRN^CI0^XZ"+ENTER
    If ni == 1
        cVar := " ^XA~TA000~JSN^LT0^MNW^MTT^PON^PMN^LH0,0^JMA^PR2,2~SD15^JUS^LRN^CI27^PA0,1,1,0^XZ"+ENTER
    Else
        cVar := ""
    EndIf

    cVar += " ^XA"+ENTER
    cVar += " ^MMT"+ENTER
    cVar += " ^PW871"+ENTER
    cVar += " ^LL535"+ENTER
    cVar += " ^LS0"+ENTER
    cVar += "^BY5,3,87^FT144,427^BCN,,Y,N"
    cVar += "^FH\^FD>;"+cCodBar+"^FS"
    //cVar += "^FT28,285^A0N,28,28^FH\^CI28^FDEAN 13:^FS^CI27"
    cVar += "^FT20,83^A0N,62,66^FH\^CI28^FDRef.:"+AllTrim(cProd)+"^FS^CI27"
    cVar += "^FT20,149^A0N,62,56^FH\^CI28^FD"+Substr(ALLTRIM(cDesc),1,27)+"^FS^CI27"
    cVar += "^FO2,3^GB817,259,8^FS"
    cVar += "^FT20,222^A0N,62,56^FH\^CI28^FD"+Substr(ALLTRIM(cDesc),28,40)+"^FS^CI27"
    cVar += "^FT20,304^A0N,28,28^FH\^CI28^FDNota Fiscal:"+cNF+"^FS^CI27"
    cVar += "^PQ1,0,1,Y"
    cVar += "^XZ"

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

//MsgAlert("Arquivo  '" + Path + "'  Gerado com Sucesso e Enviado para Impressora '"+cIpImp+"'!","Atenção")	

fErase(Path)
Return






	
Return
