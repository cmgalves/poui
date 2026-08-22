#Include "Protheus.ch"

User Function MALTCLI()
    
Return(.T.)

User Function M030PALT()
    Local aArea := GetArea()
    Local aParam := ParamIxb[1]

    If Type('aAltSa1') == "U" .Or. aParam == 3
        Return()
    EndIf    

    If Len(aAltSa1)> 0
        For a := 1 To Len(aAltSa1)
            dbSelectArea('SA1')
            dbSetOrder(1)
            If dbSeek(xFilial('SA1')+aAltSa1[a][1])
                cCpAtu := Alias()+'->'+trim(aAltSa1[a][6])
                RecLock('ZZH',.T.)
                Replace ZZH_CODCLI With SA1->A1_COD
                Replace ZZH_LOJCLI With SA1->A1_LOJA
                Replace ZZH_CODGRP With SA1->A1_GRPVEN
                Replace ZZH_DTALT With Date()
                Replace ZZH_HRALT With Time()
                Replace ZZH_COMPUT With GetComputerName()
                Replace ZZH_USER With RetCodUsr()+' '+FwGetUserName(RetCodUsr())
                If ValType(&cCpAtu)=="N"
                    Replace ZZH_VALANT With AllTrim(str(&cCpAtu))
                ElseIf ValType(&cCpAtu)=="C"
                    Replace ZZH_VALANT With &cCpAtu
                EndIf
                
                If ValType(aAltSa1[a][4]) =="N"
                    Replace ZZH_VALALT With Alltrim(Str(aAltSa1[a][4]))
                ElseIf ValType(aAltSa1[a][4]) =="C"
                    Replace ZZH_VALALT With aAltSa1[a][4]
                EndIf
                Replace ZZH_CAMPO With aAltSa1[a][6]
                Replace ZZH_NOMECA With aAltSa1[a][5]
                MsUnlock('ZZH')
                
                RecLock('SA1',.F.)
                cCampo := aAltSa1[a][2]
                Replace &cCampo With aAltSa1[a][4]
                MsUnlock('SA1')
            EndIf
        Next a
        //Reposiciona no primeiro cliente (origem)
        dbSelectArea('SA1')
        dbSetOrder(1)
        dbSeek(xFilial('SA1')+aAltSa1[1][1])
    EndIf
    
    aAltSa1 := Nil //Reseta vetor para não retornar na alteração
    Restarea(aArea)
    
Return()
