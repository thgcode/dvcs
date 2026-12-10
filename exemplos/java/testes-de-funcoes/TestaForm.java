import dvcs.Dvcs;

public class TestaForm {
    public static void main(String[] args) {
        Dvcs.sintInic(0, "");
        try {
            Dvcs.formCria();
            Dvcs.formCampo("", "Nome", "", 20);
            Dvcs.formCampo("", "Idade", "", 20);
            Dvcs.formCampo("", "Outro", "", 20);
            Dvcs.sintWriteln(Dvcs.formEdita(true).toString());

            Dvcs.formCria();
            Dvcs.formCampo("", "Teste", "", 20);
            Dvcs.sintWriteln(Dvcs.formEdita(true).toString());

            Dvcs.sintWriteln("Agora com o campo preenchido");
            Dvcs.formCria();
            Dvcs.formCampo("", "Seu nome de usuário", System.getenv().getOrDefault("USERNAME", ""), 20);
            Dvcs.formEdita(false);
        } finally {
            Dvcs.sintFim();
        }
    }
}
