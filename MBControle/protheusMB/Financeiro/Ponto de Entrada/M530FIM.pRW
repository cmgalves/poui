#INCLUDE "Protheus.ch"

User Function M530FIM()

Local cAlias := ""
Local cQuery := "SELECT R_E_C_N_O_ REC FROM SE3010 SE3 WHERE E3_FILIAL >= '01' AND E3_VENCTO BETWEEN '"+DTOS(mv_par10)+"' AND '"+DTOS(mv_par11)+"' AND E3_DATA = '        ' AND E3_VEND BETWEEN '"+mv_par04+"' AND '"+mv_par05+"' AND D_E_L_E_T_ = ' ' "

cAlias := cAlias := MpSysOpenQuery(cQuery)

While !(cAlias)->(Eof())
    dbSelectArea('SE3')
    SE3->(dbGoto((cAlias)->REC))	
    RecLock('SE3',.F.)
    Replace SE3->E3_DATA With Date()
    MsUnlock('SE3')
    (cAlias)->(dbSkip())
Enddo
(cAlias)->(dbCloseArea())

Return()
