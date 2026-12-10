import dvcs.Dvcs;
import java.util.UUID;

public class TestaAmbiente {
    public static void main(String[] args) {
        Dvcs.sintInic(0, "");
        String secao = "DVCS_EXEMPLOS";
        String item = "dirdvcs_" + UUID.randomUUID();
        try {
            Dvcs.sintWriteln("Teste das funções do ambiente");
            String diretorio = Dvcs.sintAmbiente("dvcs", "dirdvcs");
            Dvcs.sintWriteln("Diretório configurado do DVCS: " + diretorio);
            String valor = diretorio.isEmpty() ? "teste" : diretorio;
            Dvcs.sintGravaAmbiente(secao, item, valor);
            Dvcs.sintRemoveAmbiente(secao, item);
            if (!Dvcs.sintAmbiente(secao, item).isEmpty()) {
                throw new IllegalStateException("A chave de teste não foi removida");
            }
            Dvcs.sintWriteln("Chave de teste removida. Gravando novamente.");
            Dvcs.sintGravaAmbiente(secao, item, valor);
            if (!valor.equals(Dvcs.sintAmbiente(secao, item))) {
                throw new IllegalStateException("O valor gravado diverge do esperado");
            }
        } finally {
            try {
                Dvcs.sintRemoveAmbiente(secao, item);
            } finally {
                Dvcs.sintFim();
            }
        }
    }
}
