#ifndef DVC_EXEMPLO_H
#define DVC_EXEMPLO_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dvc.h"

static inline void verificar(int32_t status)
{
    if (status != DVCS_OK) {
        fprintf(stderr, "DVCS (%d) %s\n", (int)status, dvcs_last_error());
        exit(EXIT_FAILURE);
    }
}

static inline void finalizar(void)
{
    int32_t status = sintFim();
    if (status != DVCS_OK)
        fprintf(stderr, "DVCS (%d) %s\n", (int)status, dvcs_last_error());
}

static inline void iniciar(void)
{
    verificar(sintInic(0, ""));
    atexit(finalizar);
}

static inline void falarValor(const char *prefixo, const char *valor)
{
    size_t tamanho = strlen(prefixo) + strlen(valor) + 1;
    char *mensagem = malloc(tamanho);
    if (!mensagem) {
        fputs("Memoria insuficiente\n", stderr);
        exit(EXIT_FAILURE);
    }
    snprintf(mensagem, tamanho, "%s%s", prefixo, valor);
    int32_t status = sintWriteln(mensagem);
    free(mensagem);
    verificar(status);
}

#endif
