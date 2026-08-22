#include "protheus.ch"
#include "topconn.ch"
User Function SchPed01()
Local cAlias  	 := GetNextAlias()
Local nRegs	  	 := 0
Local nCont		 := 0
Local aAtraso   := {}
Local aEmdia    := {}
Local aVencer   := {}

Private cEmail	 := ""
Private nOntime	 := 0
Private nAtraso	 := 0
Private nPerc	 := 0

Private cHtml2	 := ""
Private cCodCli	 := ""
Private ndiasEnt := 0
Private cMailCli := ""
Private cUsrProp := ""

BeginSQL Alias cAlias
	SELECT 
    C7_NUM,
    C7_FORNECE,
    C7_LOJA,
    CONVERT(DATE,C7_EMISSAO) AS 'Emissao',
    CONVERT(DATE,C7_DATPRF) as 'Prev.Entrega',
    Datediff(day, GETDATE(), C7_DATPRF) as 'Dias',
    C7_EC05DB
    FROM %table:SC7% C7 with (nolock)
    WHERE
    C7_QUJE < C7_QUANT
    AND C7.D_E_L_E_T_ = ''
    AND C7_RESIDUO = ''
    AND C7_FILIAL = '01'
    GROUP BY C7_NUM,C7_FORNECE,C7_LOJA,C7_EMISSAO,C7_DATPRF,C7_EC05DB
    ORDER BY C7_NUM
EndSQL
cquery:=GetLastQuery()
Count to nRegs 
(cAlias)->(dbGoTop())
If nRegs <= 0     
    Return()
EndIf


While (cAlias)->(!Eof())
    If (cAlias)->Dias < 0
        aadd(aAtraso,{})
    elseif (cAlias)->Dias > 0 .and.  (cAlias)->Dias < 7
    
    else 
    
    EndIf
        
        
    (cAlias)->(DbSkip())
EndDo
Return
