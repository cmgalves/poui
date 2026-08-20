function(codeType, content) {
    if (codeType === 'userName') {
        sessionStorage.setItem('userName', content);
    } else if (codeType == 'urlRest') {
        sessionStorage.setItem('urlRest', content);
    } else if (codeType == 'dados01') {
        sessionStorage.setItem('dados01', content);
    } else if (codeType == 'dados02') {
        sessionStorage.setItem('dados02', content);
    }
    // Efetua o envio do evento para observable do buildObservable
    this.eventTarget.send(codeType, content);
    console.log(codeType);
    console.log(content);
}
