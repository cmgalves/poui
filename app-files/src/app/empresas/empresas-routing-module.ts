import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { EmpresaList } from './empresa-list/empresa-list';
import { EmpresaForm } from './empresa-form/empresa-form';

const routes: Routes = [
    { path: '', component: EmpresaList },
    { path: 'new', component: EmpresaForm },
    { path: 'edit/:id', component: EmpresaForm }
];

@NgModule({
    imports: [RouterModule.forChild(routes)],
    exports: [RouterModule]
})
export class EmpresasRoutingModule { }
