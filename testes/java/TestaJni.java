import dvcs.Dvcs;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

public class TestaJni {
    private static void conferir(boolean condicao, String mensagem) {
        if (!condicao) throw new AssertionError(mensagem);
    }

    public static void main(String[] args) throws IOException {
        conferir("café".equals(Dvcs.scriptCalculaExpressao("\"café\"")), "Conversão de texto");
        Dvcs.TamanhoTela tela = Dvcs.screenSize();
        conferir(tela.colunas() > 0 && tela.linhas() > 0, "Tamanho da tela");

        try {
            Dvcs.scriptCalculaExpressao("a\0b");
            throw new AssertionError("A API aceitou texto com NUL");
        } catch (IllegalArgumentException esperado) {
            // O texto precisa caber em uma string C terminada por NUL.
        }

        try {
            Dvcs.textColor(-1);
            throw new AssertionError("A API aceitou uma cor inválida");
        } catch (IllegalStateException esperado) {
            conferir(esperado.getMessage().contains("textColor"), "Mensagem de erro da DVC");
        }

        Path script = Files.createTempFile("dvc-callback-", ".pro");
        try {
            Files.write(script, "CHAMA REMOTO \"ping\" $x\n".getBytes(StandardCharsets.US_ASCII));
            Dvcs.ResultadoScript resultado = Dvcs.dvcsExecutaScript(script.toString(),
                comando -> "ping".equals(comando) ? "café" : "");
            conferir(resultado.resultado() == 0, "Execução do ScriptVox");
            conferir("café".equals(Dvcs.scriptCalculaExpressao("$x")), "Resposta do callback");

            IllegalArgumentException falha = new IllegalArgumentException("teste de callback");
            try {
                Dvcs.dvcsExecutaScript(script.toString(), comando -> { throw falha; });
                throw new AssertionError("A API perdeu a exceção do callback");
            } catch (IllegalStateException esperado) {
                conferir(esperado.getCause() == falha, "Causa da exceção do callback");
            }
            conferir(Dvcs.dvcsExecutaScript(script.toString()).resultado() == 0, "Execução sem callback");
        } finally {
            Files.deleteIfExists(script);
        }
    }
}
