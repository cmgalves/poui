#INCLUDE 'TOTVS.CH'

// Programa Desenvolvido Para Acrescentar Opções no Menu do Cadastro de Produtos (Outras Ações).
User Function MT010BRW()

    Local aRotina := {}

    aAdd(aRotina, { '[MB] Anexos Produto', 'U_MbBrwZZK()', 0, 4 })
    aAdd(aRotina, { '* Segregação'       , 'U_zMBPrSg()' , 0, 3, 0, NIL })

Return(aRotina)
