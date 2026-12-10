import dvcs.Dvcs;

public class TestaCores {
    private static final int BLACK = 0;
    private static final int BLUE = 1;
    private static final int YELLOW = 14;

    public static void main(String[] args) {
        Dvcs.sintInic(0, "");
        try {
            Dvcs.textColor(BLUE);
            Dvcs.sintWriteln("Estou escrevendo em azul");
            Dvcs.textColor(BLACK);
            Dvcs.textBackground(YELLOW);
            Dvcs.sintWriteln("Agora com letras pretas e fundo amarelo");
            Dvcs.sintWriteln("Aperte ENTER para fechar");
            Dvcs.readln();
        } finally {
            Dvcs.sintFim();
        }
    }
}
