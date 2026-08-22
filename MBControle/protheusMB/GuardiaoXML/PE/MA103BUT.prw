#Include 'Protheus.ch'

User Function MA103BUT()

  Local aButtons := {}

  aADD(aButtons, {'GXML - Reseta Duplicatas', {|| U_FXRESDUP(cNfiscal,cSerie,ca100for,cLoja) }, 'GXML - Reseta Duplicatas'})

Return (aButtons)
