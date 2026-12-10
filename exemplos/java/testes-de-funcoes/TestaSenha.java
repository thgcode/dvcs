import dvcs.Dvcs;

public class TestaSenha {
    public static void main(String[] args) {
        Dvcs.sintInic(0, "");
        try {
            while (true) {
                Dvcs.sintWrite("Digite a senha:");
                String senha = Dvcs.sintSenha();
                Dvcs.writeln("");
                if ("123".equals(senha)) {
                    Dvcs.sintWriteln("Senha correta");
                    break;
                }
                Dvcs.sintWriteln("Senha incorreta");
            }
            Dvcs.sintWriteln("Fim do programa");
        } finally {
            Dvcs.sintFim();
        }
    }
}
