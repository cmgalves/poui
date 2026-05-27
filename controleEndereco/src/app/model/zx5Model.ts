export class Zx5 {
    filial: string = '';
    tabela: string = '';
    chave: string = '';
    descri: string = '';
    truFal: string = '';
    deChar: string = '';
    teChar: string = '';
    deNume: number | null = null;
    teNume: number | null = null;
    deData: string = '';
    teData: string = '';
    memo: string = '';

    constructor(obj = {}) {
        Object.assign(this, obj);
    }
}
