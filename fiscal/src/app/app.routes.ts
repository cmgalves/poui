import { RouterModule, Routes } from '@angular/router';
import { NgModule } from '@angular/core';
import { InicioComponent } from './inicio/inicio.component';
import { CadastroComponent } from './pages/cadastro/cadastro.component';
import { FuncionarioComponent } from './pages/cadastro/funcionario/funcionario.component';
import { ProlaboreComponent } from './pages/prolabore/prolabore.component';


export const routes: Routes = [

    { path: '', component: InicioComponent },
    { path: 'inicio', component: InicioComponent },
    { path: 'funcionario', component: FuncionarioComponent },
    { path: 'cadastro', component: CadastroComponent },
    { path: 'prolabore', component: ProlaboreComponent },

];

@NgModule({
    imports: [RouterModule.forRoot(routes)],
    exports: [RouterModule]
})
export class AppRoutingModule { }

