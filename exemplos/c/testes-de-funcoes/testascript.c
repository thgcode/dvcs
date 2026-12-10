#include <ctype.h>
#include <time.h>
#include "../exemplo.h"

static int32_t responder(const char *comando, void *contexto, const char **resposta)
{
    char *numero = contexto;
    if (strlen(comando) == 4 &&
        toupper((unsigned char)comando[0]) == 'R' &&
        toupper((unsigned char)comando[1]) == 'A' &&
        toupper((unsigned char)comando[2]) == 'N' &&
        toupper((unsigned char)comando[3]) == 'D') {
        snprintf(numero, 4, "%d", 1 + rand() % 100);
        *resposta = numero;
    }
    return 0;
}

int main(int argc, char **argv)
{
    const char *script = argc > 1 ? argv[1] : "exemplos/python/testes-de-funcoes/olamundo.pro";
    iniciar();
    srand((unsigned)time(NULL));
    verificar(sintWriteln("Teste do interpretador de ScriptVox dentro do C"));
    int32_t linha, codigo;
    char *texto;
    char numero[4];
    verificar(dvcsExecutaScript(script, responder, numero, &linha, &texto, &codigo));
    dvcs_free(texto);
    verificar(sintWriteln("Voltando ao C"));
    if (codigo != DVCS_SCR_OK) {
        verificar(sintWriteln("Ocorreram erros"));
        return EXIT_FAILURE;
    }
    char *x;
    verificar(scriptCalculaExpressao("$x", &x));
    falarValor("O conteúdo de x é ", x);
    dvcs_free(x);
    return EXIT_SUCCESS;
}
