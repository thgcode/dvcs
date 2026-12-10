import dvcs.Dvcs;
import java.util.concurrent.ThreadLocalRandom;

public class TestaScript {
    public static void main(String[] args) {
        String script = args.length > 0 ? args[0] : "exemplos/python/testes-de-funcoes/olamundo.pro";
        Dvcs.sintInic(0, "");
        try {
            Dvcs.sintWriteln("Teste do interpretador de ScriptVox dentro do Java");
            Dvcs.ResultadoScript resultado = Dvcs.dvcsExecutaScript(script, comando -> "RAND".equalsIgnoreCase(comando)
                ? Integer.toString(ThreadLocalRandom.current().nextInt(1, 101)) : "");
            Dvcs.sintWriteln("Voltando ao Java");
            if (resultado.resultado() == 0) {
                Dvcs.sintWriteln("O conteúdo de x é " + Dvcs.scriptCalculaExpressao("$x"));
            } else {
                Dvcs.sintWriteln("Ocorreram erros");
                throw new IllegalStateException("Erro do ScriptVox " + resultado.resultado());
            }
        } finally {
            Dvcs.sintFim();
        }
    }
}
