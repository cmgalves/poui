#Include "Protheus.ch"

User Function MbBrwZZP()

Private cCadastro := "Administração de PIN MB "

//BTCALEND_OCEAN.PNG
//CHECKOK.BMP
//EXCLUIR.PNG
//FWSKIN_ERROR_ICO.PNG
//FWSKIN_SUCCES_ICO_CHK.PNG
//FWSKIN_WIZARD_SUCCES_ICO.PNG
//NGBIOALERTA_01.PNG


Private aCores  := {{ 'ZZP_DATA+30 >= Date()' , 'FWSKIN_SUCCES_ICO_CHK.PNG'  },; 
                    { 'ZZP_DATA+10 >= Date()' , 'NGBIOALERTA_01.PNG'  },; 
                    { 'ZZP_DATA < Date() ' , 'EXCLUIR.PNG'  }}
                    

Private aRotina :={{ "Pesquisar" , "AxPesqui" , 0 , 1},;
                                     {"Visualizar"                      , "AxVisual()", 0, 2},;
                                     {"Incluir PIN"               , "AxInclui()", 0, 3},;
                                     {"Documentos"                      , "MsDocument", 0, 4}}

mBrowse( 6, 1,22,75,"ZZP",,,,,,aCores,,,,,,,,)

Return()
