#include <process.h>
#include "../exemplo.h"

static const char secao[] = "DVCS_EXEMPLOS";
static char item[40];

static void limpar(void)
{
    int32_t status = sintRemoveAmbiente(secao, item);
    if (status != DVCS_OK)
        fprintf(stderr, "DVCS (%d) %s\n", (int)status, dvcs_last_error());
}

int main(void)
{
    iniciar();
    snprintf(item, sizeof(item), "dirdvcs_%ld", (long)_getpid());
    atexit(limpar);
    verificar(sintWriteln("Teste das funções do ambiente"));
    char *diretorio;
    verificar(sintAmbiente("dvcs", "dirdvcs", &diretorio));
    falarValor("Diretório configurado do DVCS: ", diretorio);
    const char *valor = *diretorio ? diretorio : "teste";
    verificar(sintGravaAmbiente(secao, item, valor));
    verificar(sintRemoveAmbiente(secao, item));
    char *lido;
    verificar(sintAmbiente(secao, item, &lido));
    int removido = *lido == '\0';
    dvcs_free(lido);
    if (!removido) {
        fputs("A chave de teste nao foi removida\n", stderr);
        dvcs_free(diretorio);
        return EXIT_FAILURE;
    }
    verificar(sintWriteln("Chave de teste removida. Gravando novamente."));
    verificar(sintGravaAmbiente(secao, item, valor));
    verificar(sintAmbiente(secao, item, &lido));
    int igual = strcmp(lido, valor) == 0;
    dvcs_free(lido);
    dvcs_free(diretorio);
    if (!igual) {
        fputs("O valor gravado diverge do esperado\n", stderr);
        return EXIT_FAILURE;
    }
    return EXIT_SUCCESS;
}
