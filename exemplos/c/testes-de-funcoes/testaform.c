#include "../exemplo.h"

static void mostrarFormulario(uint8_t tecla)
{
    int32_t total;
    verificar(formContagem(&total));
    for (int32_t i = 0; i < total; ++i) {
        char *nome;
        char *valor;
        verificar(formValor(i, &nome, &valor));
        verificar(sintWrite(nome));
        verificar(sintWrite(": "));
        verificar(sintWriteln(valor));
        dvcs_free(nome);
        dvcs_free(valor);
    }
    char mensagem[40];
    snprintf(mensagem, sizeof(mensagem), "Tecla de saída: %u", (unsigned)tecla);
    verificar(sintWriteln(mensagem));
}

int main(void)
{
    iniciar();
    uint8_t tecla;
    verificar(formCria());
    verificar(formCampo("", "Nome", "", 20));
    verificar(formCampo("", "Idade", "", 20));
    verificar(formCampo("", "Outro", "", 20));
    verificar(formEdita(1, &tecla));
    mostrarFormulario(tecla);

    verificar(formCria());
    verificar(formCampo("", "Teste", "", 20));
    verificar(formEdita(1, &tecla));
    mostrarFormulario(tecla);

    verificar(sintWriteln("Agora com o campo preenchido"));
    verificar(formCria());
    const char *nome = getenv("USERNAME");
    verificar(formCampo("", "Seu nome de usuário", nome ? nome : "", 20));
    verificar(formEdita(0, &tecla));
    return EXIT_SUCCESS;
}
