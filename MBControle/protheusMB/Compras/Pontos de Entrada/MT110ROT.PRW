#Include 'Protheus.ch'

User Function MT110ROT()
    Local nI
    Local cUsrLogado := RetCodUsr()
    Local aUsrBloq   := {"000304", "000535"} 
    Local aRetorno   := {}

    // Garante que a variável Private "aRotina" existe e está acessível
    If Type("aRotina") == "A"
        // Clonamos o array original para manipular com segurança
        aRetorno := aClone(aRotina)
        
        // Valida se o usuário está na lista de bloqueio
        If AScan(aUsrBloq, {|x| x == cUsrLogado}) > 0
            
            // Percorre o array de trás pra frente
            For nI := Len(aRetorno) To 1 Step -1
                
                // O StrTran() remove qualquer "&" oculto do título antes de comparar.
                // A segunda condição checa o nome da função no array, que é à prova de falhas.
                If "APROVA" $ Upper(StrTran(aRetorno[nI][1], "&", "")) .Or. "APROV" $ Upper(aRetorno[nI][2])
                    
                    ADel(aRetorno, nI)
                    ASize(aRetorno, Len(aRetorno) - 1)
                    
                EndIf
                
            Next nI
        EndIf
        
        // Retorna o array modificado para que o FWMBrowse substitua o menu,
        // exatamente como manda a documentação que você encontrou!
        Return aRetorno
    EndIf

    // Retorno de segurança caso o array nativo não seja encontrado
    Return Nil
