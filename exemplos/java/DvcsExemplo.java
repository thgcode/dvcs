import dvcs.Dvcs;

public class DvcsExemplo {
    public static void main(String[] args) {
        System.out.println(Dvcs.scriptCalculaExpressao("2+3"));
        if (args.length > 0) {
            Dvcs.ResultadoScript resultado = Dvcs.dvcsExecutaScript(args[0], mensagem -> {
                System.out.println("Callback Java recebeu " + mensagem);
                return "Java: " + mensagem;
            });
            System.out.println(resultado);
            if (resultado.resultado() != 0) {
                throw new IllegalStateException("Erro no ScriptVox");
            }
        }
    }
}
