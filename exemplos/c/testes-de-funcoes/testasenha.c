#include "../exemplo.h"

int main(void)
{
    iniciar();
    for (;;) {
        verificar(sintWrite("Digite a senha:"));
        char *senha;
        verificar(sintSenha(&senha));
        int correta = strcmp(senha, "123") == 0;
        dvcs_free(senha);
        verificar(writeln(""));
        if (correta) {
            verificar(sintWriteln("Senha correta"));
            break;
        }
        verificar(sintWriteln("Senha incorreta"));
    }
    verificar(sintWriteln("Fim do programa"));
    return EXIT_SUCCESS;
}
