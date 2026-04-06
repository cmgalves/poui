import { Injectable } from '@angular/core';

export interface AppFile {
  id?: string;
  filial: string;
  codigo: string;
  nome: string;
  modulo: string;
  modnom: string;
  tipos: string;
  empres: string;
  nomeem: string;
  categ: string;
  usuari: string;
  nomusu: string;
  dtini: Date | string;
  dtfim: Date | string;
  obs: string;
}

@Injectable({
  providedIn: 'root',
})
export class FileService {
  private storageKey = 'app_files';

  constructor() {
    this.initMockData();
  }

  private initMockData() {
    if (!localStorage.getItem(this.storageKey)) {
      const mockFiles: AppFile[] = [
        {
          id: '1',
          filial: '01',
          codigo: '001',
          nome: 'Arquivo de Teste',
          modulo: 'FIN',
          modnom: 'Financeiro',
          tipos: 'Relatório',
          empres: '01',
          nomeem: 'Empresa Teste 01',
          categ: '1',
          usuari: 'Admin',
          nomusu: 'Administrador do Sistema',
          dtini: '2023-01-01',
          dtfim: '2023-12-31',
          obs: 'Relatório mensal de testes'
        }
      ];
      localStorage.setItem(this.storageKey, JSON.stringify(mockFiles));
    }
  }

  getFiles(): AppFile[] {
    const data = localStorage.getItem(this.storageKey);
    return data ? JSON.parse(data) : [];
  }

  getFile(id: string): AppFile | undefined {
    return this.getFiles().find(f => f.id === id);
  }

  saveFile(file: AppFile): AppFile {
    const files = this.getFiles();
    const fileToSave: AppFile = {
      ...file,
      id: file.id || new Date().getTime().toString()
    };

    if (fileToSave.id && file.id) {
      const index = files.findIndex(f => f.id === fileToSave.id);
      if (index !== -1) {
        files[index] = fileToSave;
      } else {
        throw new Error('Arquivo nao encontrado para alteracao.');
      }
    } else {
      files.push(fileToSave);
    }

    localStorage.setItem(this.storageKey, JSON.stringify(files));
    return fileToSave;
  }

  deleteFile(id: string): boolean {
    const files = this.getFiles();
    const filteredFiles = files.filter(f => f.id !== id);

    if (filteredFiles.length === files.length) {
      return false;
    }

    localStorage.setItem(this.storageKey, JSON.stringify(filteredFiles));
    return true;
  }
}
