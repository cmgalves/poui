import { RouterModule, Routes } from '@angular/router';
import { NgModule } from '@angular/core';
import { InicioComponent } from './inicio/inicio.component';
import { CadastroComponent } from './pages/cadastro/cadastro.component';
import { ClienteComponent } from './pages/cadastro/cliente/cliente.component';
import { BancoComponent } from './pages/cadastro/banco/banco.component';
import { TransporteComponent } from './pages/cadastro/transporte/transporte.component';
import { VendaComponent } from './pages/cadastro/venda/venda.component';
import { DetalheClienteComponent } from './pages/detalheCliente/detalheCliente.component';
import { TransferComponent } from './pages/transfer/transfer.component';
import { TituloComponent } from './pages/titulo/tituloReceber.component';
import { PedidoComponent } from './pages/pedido/pedido.component';
import { NotaComponent } from './pages/nota/nota.component';
import { ComissaoComponent } from './pages/comissao/comissao.component';


export const routes: Routes = [

    { path: '', component: InicioComponent },
    { path: 'inicio', component: InicioComponent },
    { path: 'cliente', component: ClienteComponent },
    { path: 'titulo', component: TituloComponent },
    { path: 'pedido', component: PedidoComponent },
    { path: 'nota', component: NotaComponent },
    { path: 'comissao', component: ComissaoComponent },
    { path: 'cadastro', component: CadastroComponent },
    { path: 'banco', component: BancoComponent },
    { path: 'detalheCliente', component: DetalheClienteComponent },
    { path: 'transfer', component: TransferComponent },
    { path: 'transporte', component: TransporteComponent },
    { path: 'venda', component: VendaComponent },

];

@NgModule({
    imports: [RouterModule.forRoot(routes)],
    exports: [RouterModule]
})
export class AppRoutingModule { }

