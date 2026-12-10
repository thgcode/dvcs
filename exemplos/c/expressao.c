#include <stdio.h>
#include "dvc.h"

int main(void)
{
    if (dvcs_abi_version() != DVCS_ABI_VERSION) {
        fputs("Versao incompativel da API do DVCS\n", stderr);
        return 1;
    }

    char *resultado;
    if (scriptCalculaExpressao("2+3", &resultado) != DVCS_OK) {
        fprintf(stderr, "%s\n", dvcs_last_error());
        return 1;
    }

    puts(resultado);
    dvcs_free(resultado);
    return 0;
}
