#include "rwmake.ch"
#INCLUDE "FWMVCDEF.CH"  

User Function MbExcPrg()

Local _cRotina := Space(20)              

If Empty(FunName())
	RPCSetType(3)
	RPCSetEnv( "01", "02", ,,,, {})
EndIf
   
@ 00,00 TO 100,250 DIALOG oDlg TITLE "Executa Função"
@ 15,20 SAY "Funcao"
@ 15,50 GET _cRotina SIZE 50,10
@ 35,060 BmpButton Type 1 Action (oDlg:End(),ProcRot(_cRotina))
@ 35,090 BmpButton Type 2 Action (oDlg:End())

Activate Dialog oDlg Center

Return
           
Static Function ProcRot(_cRotina)
          
If ExistBlock(Alltrim(_cRotina))
	ExecBlock(Alltrim(_cRotina))
Else	
	&(Alltrim(_cRotina)+"()")
Endif

Return()

User Function XVldUser()

cuser := ""
aUser := {'000206','000454'}

RPCSetEnv( "01", "01", ,,,, {})

For u := 1 To Len(aUser)
	CRM710P360(aUser[u])
Next u

Return()


Static Function CRM710P360(cUser)

Local aArea			:= {}
Local cCodUser		:= ""
Local cSeek360		:= ""
Local cGrps			:= ""
Local nX			:= 0
Local nPos			:= 0
Local aEntAOR		:={}
Local aBkpEntAOR	:={}
Local aBkpEntAOQ	:={}
Local lRet			:= .T.

If ( Select("SX2") > 0 .And. Select("SIX") > 0 )

	aArea 		:= GetArea()
	cCodUser	:= cuser
	
	If ( Empty( aMDefEntRel ) .Or. cCodUser <> cPCodUser )
		
		//Atualiza as variaveis estatica ( Melhoria de performance )
		aMDefEntRel	:= {}
		cPCodUser	:= cCodUser
		
		AOR->( DBSetOrder(1) )	
		AOO->( DBSetOrder(1) )
		
		BeginSQL Alias "TRB360"
			SELECT *
			FROM %table:AOP% AOP	
			INNER JOIN %table:AOQ% AOQ ON AOQ.AOQ_FILIAL = AOP.AOP_FILIAL
									AND AOQ.AOQ_CODPAP = AOP.AOP_CODIGO
									AND AOQ.%NotDel% 		 			 
			INNER JOIN %table:AOS% AOS ON AOS.AOS_FILIAL = AOP.AOP_FILIAL 
									AND AOS.AOS_CODPAP = AOP.AOP_CODIGO 					 
									AND %exp:FixQuery( ExistGroup( UsrRetGrp(Nil,cCodUser) ) )% AND AOS.%NotDel%			 	  		
			Where AOP.%NotDel%
			And AOP.AOP_FILIAL = %xFilial:AOP% 
			And AOP.AOP_STATUS = '1'
		EndSQL
		
		// -- Migra os itens de medicoes para a nova revisao
		While !TRB360->(Eof())
			cSeek360 := xFilial("AOR")+TRB360->AOQ_CODPAP+TRB360->AOQ_CODIGO
			AOR->(DbSeek(xFilial("AOR")+TRB360->AOQ_CODPAP+TRB360->AOQ_CODIGO))
			
			While !Eof() .AND. cSeek360 == AOR->AOR_FILIAL+AOR->AOR_CODPAP+AOR->AOR_CODNIV
				If AOR->AOR_STATUS =='1'
					
					If AOO->(DbSeek(xFilial("AOR")+AOR->AOR_CODROT)) .And. ( AllTrim(AOO->AOO_ROTINA) <> "MATA030" )
						
						//Verifica se ja existe rotina cadastrada em outros papeis
						if (aScan( aBkpEntAOR, { |x| Alltrim(x[1]) == AllTrim(AOO->AOO_DESCRI) .And. Alltrim(x[2]) == AllTrim(AOO->AOO_TPFUN) } )>0) 
							lRet := .F.
						EndIf	
						
						//Verifica se descricao do contexto é semelhante a outros papeis para este usuário
						If  lRet .And. (aScan( aBkpEntAOQ, { |x| Alltrim(x[1]) == AllTrim(TRB360->AOQ_DESCRI).And. !( Alltrim(x[1]) == AllTrim(AOO->AOO_CODIGO))})>0)
							nPos:= (aScan( aBkpEntAOQ, { |x| Alltrim(x[1]) == AllTrim(TRB360->AOQ_DESCRI)}))
							aadd(aMDefEntRel[nPos][2],{AOO->AOO_DESCRI,"CRMA710('"+AllTrim(AOO->AOO_ROTINA)+"','"+AOO->AOO_ALIAS+"')",0,8,0 })
							lRet:= .F.
						EndIf
						
						If lRet
							ADD OPTION aEntAOR TITLE AOO->AOO_DESCRI ACTION  "CRMA710('"+AllTrim(AOO->AOO_ROTINA)+"','"+AOO->AOO_ALIAS+"')"  OPERATION  8 ACCESS 0
							aadd(aBkpEntAOR,{AOO->AOO_DESCRI,AOO->AOO_TPFUN})  
						EndIf
					EndIF
				EndIf
			
				AOR->(dbSkip())
				lRet := .T.
				
			EndDo
			
			If len(aEntAOR)>0
				ADD OPTION aMDefEntRel TITLE TRB360->AOQ_DESCRI   ACTION aEntAOR	 OPERATION  8 ACCESS 0		
				aadd(aBkpEntAOQ,{TRB360->AOQ_DESCRI,AOO->AOO_CODIGO})  
				aEntAOR   :={} 
			EndIf
			
			TRB360->( DBSkip() )
			
		EndDo
		
		TRB360->(dbCloseArea())
	
	EndIf	
	
	RestArea(aArea)

EndIf
	
Return( aMDefEntRel )
