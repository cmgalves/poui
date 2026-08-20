import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { CurrentUserService } from '../a_services/current-user.service';
import { ProJsToAdvplService, ProJsToAdvpl } from '@totvs/protheus-lib-core';
import { PoNotificationService } from '@po-ui/ng-components';

@Component({
    selector: 'app-home',
    templateUrl: './home.component.html',
    styleUrls: ['./home.component.css']
})
export class HomeComponent {
    private router = inject(Router);
    public currentUser = inject(CurrentUserService);
    private proJsToAdvplService = inject(ProJsToAdvplService);
    private poNotification = inject(PoNotificationService);

    navigateTo(route: string): void {
        this.router.navigate([route]);
    }

    jsAdvplObs(): void {
        // Variável que enviará as informações para o Protheus
        const sendInfo: ProJsToAdvpl = {
            autoDestruct: false, // Informa se o Observable será destruído assim que tiver um retorno
            receiveId: "myPOData", // ID que será recebido pela aplicação Angular no retorno do Protheus (deve bater com a chave passada no advplToJs)
            sendInfo: { // Objeto com os dados que serão enviados ao Protheus
                type: "XYZvERdEPOIS", // ID que será recebido no jsToAdvpl do AdvPL
                content: JSON.stringify({
                    userName: this.currentUser.user.userName || 'Usuario Teste',
                    extra: 'Testando comunicação do PO-UI com o Protheus via WebChannel!'
                })
            }
        };

        this.poNotification.information('Enviando mensagem para o Protheus...');

        // Callback executado no retorno do Protheus (advplToJs)
        const observableCallback = ({ protheusResponse, subscriber }: { protheusResponse: any, subscriber: any }) => {
            console.log('Resposta bruta do Protheus:', protheusResponse);
            this.poNotification.success(`Resposta do Protheus: ${protheusResponse}`);
            subscriber.next(protheusResponse);
            subscriber.complete();
        };

        // Realiza o envio e se inscreve no retorno
        this.proJsToAdvplService.buildObservable(observableCallback, sendInfo).subscribe({
            next: payLoad => {
                console.log("buildObservable recebido:", payLoad);
            },
            error: err => {
                console.error("Erro na comunicação:", err);
                this.poNotification.error('Erro no retorno de comunicação do Protheus.');
            }
        });
    }
    jsAdvplMV(): void {
        // Variável que enviará as informações para o Protheus
        const buscaRest: ProJsToAdvpl = {
            autoDestruct: false, // Informa se o Observable será destruído assim que tiver um retorno
            receiveId: "urlRest", // ID que será recebido pela aplicação Angular no retorno do Protheus (deve bater com a chave passada no advplToJs)
            sendInfo: { // Objeto com os dados que serão enviados ao Protheus
                type: "urlRest", // ID que será recebido no jsToAdvpl do AdvPL
                content: "content"
            }
        };

        this.poNotification.information('Pesquisando a url...');

        // Callback executado no retorno do Protheus (advplToJs)
        const observableCallback = ({ protheusResponse, subscriber }: { protheusResponse: any, subscriber: any }) => {
            console.log('Resposta bruta do Protheus:', protheusResponse);
            
            this.poNotification.success(`Resposta do Protheus: ${protheusResponse}`);
            
            subscriber.next(protheusResponse);
            
            subscriber.complete();
        };

        // Realiza o envio e se inscreve no retorno
        this.proJsToAdvplService.buildObservable(observableCallback, buscaRest).subscribe({
            next: payLoad => {
                console.log("buildObservable recebido:", payLoad);
            },
            error: err => {
                console.error("Erro na comunicação:", err);
                this.poNotification.error('Erro no retorno de comunicação do Protheus.');
            }
        });
    }
}

