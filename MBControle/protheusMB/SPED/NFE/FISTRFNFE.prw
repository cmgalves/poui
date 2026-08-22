#INCLUDE "PROTHEUS.CH"
#include "rwmake.ch"  

/*       
aadd(aRotina,{'TEXTO DO BOTÃO','NOME DA FUNÇÃO' , 0 , 3,0,NIL})   ONDE:
Parametros do array a Rotina:
1. Nome a aparecer no cabecalho
2. Nome da Rotina associada    
3. Reservado                        
4. Tipo de Transação a ser efetuada:
     1 - Pesquisa e Posiciona em um Banco de Dados 
     2 - Simplesmente Mostra os Campos             
     3 - Inclui registros no Bancos de Dados       
     4 - Altera o registro corrente                
     5 - Remove o registro corrente do Banco de Dados 
5. Nivel de acesso                                   
6. Habilita Menu Funcional
*/

// Menu da NF-e
User Function  FISTRFNFE
//Public 
Public aRotina := {}
aadd(aRotina,{'Alterar Veículo','u_xAltVeic()', 0, 4, 0, NIL}) 
Return

//==================================================
User Function xAltVeic()
Local _aArea    := GetArea()
Local _aAreaSF2 := SF2->(GetArea())
Local _cVeic    := Space(8)

If Empty(SF2->F2_CHVNFE)
    @ 115,085 To 280,427 Dialog oDlg Title "Alterar Veículo"
    @ 002,002 To 038,169
    @ 009,008 Say OemToAnsi('Veículo')
    @ 009,050 Get _cVeic Picture "@!" size 53,7 F3 "DA3"
    @ 066,100 BmpButton TYPE 1 ACTION Close(oDlg)
    Activate Dialog oDlg  centered

    If MsgYesNo("Confirma Alteração ?"," Atencao ")
        RecLock("SF2",.F.)
        SF2->F2_VEICUL1 := _cVeic
        SF2->(MsUnLock())
    EndIf 
else
    If MsgYesNo("Deseja Alterar Veículo de Nota Transmitida?"," Atencao ")
        @ 115,085 To 280,427 Dialog oDlg Title "Alterar Veículo"
        @ 002,002 To 038,169
        @ 009,008 Say OemToAnsi('Veículo')
        @ 009,050 Get _cVeic Picture "@!" size 53,7 F3 "DA3"
        @ 066,100 BmpButton TYPE 1 ACTION Close(oDlg)
        Activate Dialog oDlg  centered

        If MsgYesNo("Confirma Alteração ?"," MsgYesNo ")
            RecLock("SF2",.F.)
            SF2->F2_VEICUL1 := _cVeic
            SF2->(MsUnLock())
        EndIf 

    EndIf
EndIf
RestArea(_aAreaSF2)
RestArea(_aArea)
return

