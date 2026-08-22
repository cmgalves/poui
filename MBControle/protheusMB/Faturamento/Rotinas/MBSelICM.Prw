#Include "Protheus.ch"

User Function MbSelIcm()

Local aIcm := {'07-ICMS 7%','12-ICMS 12%','18-ICMS 18%'}
Local cIcm := '071218'


cVar := ReadVar()
cRet := &cVar
public __cRetorn
If f_Opcoes( @cRet ,; //Variavel de Retorno
                 "ICMS para Utilização" ,; //Titulo da Coluna com as opcoes
                 @aIcm ,; //Opcoes de Escolha (Array de Opcoes)
                 cIcm ,; //String de Opcoes para Retorno
                 NIL ,; //Nao Utilizado
                 NIL ,; //Nao Utilizado
                 .F. ,; //Se a Selecao sera de apenas 1 Elemento por vez
                 2 ,; //Tamanho da Chave
                 3 ,; //No maximo de elementos na variavel de retorno
                 .T. ,; //Inclui Botoes para Selecao de Multiplos Itens
                 .F. ,; //Se as opcoes serao montadas a partir de ComboBox de Campo ( X3_CBOX )
                 NIL ,; //Qual o Campo para a Montagem do aOpcoes
                 .T. ,; //Nao Permite a Ordenacao
                 .F. ,; //Nao Permite a Pesquisa    
                 .F. ,; //Forca o Retorno Como Array
                 Nil ; //Consulta F3    
                )
    
    __cRetorn := cRet
EndIf
__cRetorn := cRet
Return(.T.)


User Function MbSelUF()


Local nTamKey := 2
Local cOpcoes := ''
Local nCnt := 0
Local aOpcoes := {}
Local aUf := {}

aUf := FWGetSX5('12')
If Len(aUF)>0
	For f := 1 To Len(aUF)
        aAdd(aOpcoes,AllTrim(aUf[f][3])+". - "+AllTrim(aUf[f][4]))
        cOpcoes += AllTrim(aUf[f][3])+'.'
        ++nCnt
	Next f
EndIf

cVar := ReadVar()
cRet := &cVar
public __cRetorn

If f_Opcoes( @cRet ,; //Variavel de Retorno
                 "Seleção de UFs" ,; //Titulo da Coluna com as opcoes
                 @AOpcoes ,; //Opcoes de Escolha (Array de Opcoes)
                 cOpcoes ,; //String de Opcoes para Retorno
                 NIL ,; //Nao Utilizado
                 NIL ,; //Nao Utilizado
                 .F. ,; //Se a Selecao sera de apenas 1 Elemento por vez
                 3 ,; //Tamanho da Chave
                 nCnt ,; //No maximo de elementos na variavel de retorno
                 .T. ,; //Inclui Botoes para Selecao de Multiplos Itens
                 .F. ,; //Se as opcoes serao montadas a partir de ComboBox de Campo ( X3_CBOX )
                 NIL ,; //Qual o Campo para a Montagem do aOpcoes
                 .T. ,; //Nao Permite a Ordenacao
                 .F. ,; //Nao Permite a Pesquisa    
                 .F. ,; //Forca o Retorno Como Array
                 Nil ; //Consulta F3    
                )    
    __cRetorn := cRet
EndIf
__cRetorn := cRet

Return(.T.)
