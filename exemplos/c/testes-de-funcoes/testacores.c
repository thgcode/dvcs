#include "../exemplo.h"

enum { BLACK = 0, BLUE = 1, YELLOW = 14 };

int main(void)
{
    iniciar();
    verificar(textColor(BLUE));
    verificar(sintWriteln("Estou escrevendo em azul"));
    verificar(textColor(BLACK));
    verificar(textBackground(YELLOW));
    verificar(sintWriteln("Agora com letras pretas e fundo amarelo"));
    verificar(sintWriteln("Aperte ENTER para fechar"));
    char *linha;
    verificar(readln(&linha));
    dvcs_free(linha);
    return EXIT_SUCCESS;
}
