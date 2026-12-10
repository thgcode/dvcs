package dvcs;

import java.net.URISyntaxException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Objects;
import java.util.function.Function;

/** Interface DVCS para Java 8 ou posterior. Use em uma única thread por processo. */
public final class Dvcs {
    public static final class TamanhoTela {
        private final int colunas;
        private final int linhas;

        public TamanhoTela(int colunas, int linhas) {
            this.colunas = colunas;
            this.linhas = linhas;
        }

        public int colunas() { return colunas; }
        public int linhas() { return linhas; }

        @Override
        public boolean equals(Object objeto) {
            if (!(objeto instanceof TamanhoTela)) return false;
            TamanhoTela outro = (TamanhoTela) objeto;
            return colunas == outro.colunas && linhas == outro.linhas;
        }

        @Override
        public int hashCode() {
            return Objects.hash(colunas, linhas);
        }

        @Override
        public String toString() {
            return "TamanhoTela[colunas=" + colunas + ", linhas=" + linhas + "]";
        }
    }

    public static final class Edicao {
        private final String texto;
        private final byte tecla;

        public Edicao(String texto, byte tecla) {
            this.texto = texto;
            this.tecla = tecla;
        }

        public String texto() { return texto; }
        public byte tecla() { return tecla; }

        @Override
        public boolean equals(Object objeto) {
            if (!(objeto instanceof Edicao)) return false;
            Edicao outro = (Edicao) objeto;
            return Objects.equals(texto, outro.texto) && tecla == outro.tecla;
        }

        @Override
        public int hashCode() {
            return Objects.hash(texto, tecla);
        }

        @Override
        public String toString() {
            return "Edicao[texto=" + texto + ", tecla=" + tecla + "]";
        }
    }

    public static final class Formulario {
        private final Map<String, String> campos;
        private final byte tecla;

        public Formulario(Map<String, String> campos, byte tecla) {
            this.campos = campos;
            this.tecla = tecla;
        }

        public Map<String, String> campos() { return campos; }
        public byte tecla() { return tecla; }

        @Override
        public boolean equals(Object objeto) {
            if (!(objeto instanceof Formulario)) return false;
            Formulario outro = (Formulario) objeto;
            return Objects.equals(campos, outro.campos) && tecla == outro.tecla;
        }

        @Override
        public int hashCode() {
            return Objects.hash(campos, tecla);
        }

        @Override
        public String toString() {
            return "Formulario[campos=" + campos + ", tecla=" + tecla + "]";
        }
    }

    public static final class ResultadoScript {
        private final int numeroLinha;
        private final String ultimaLinha;
        private final int resultado;

        public ResultadoScript(int numeroLinha, String ultimaLinha, int resultado) {
            this.numeroLinha = numeroLinha;
            this.ultimaLinha = ultimaLinha;
            this.resultado = resultado;
        }

        public int numeroLinha() { return numeroLinha; }
        public String ultimaLinha() { return ultimaLinha; }
        public int resultado() { return resultado; }

        @Override
        public boolean equals(Object objeto) {
            if (!(objeto instanceof ResultadoScript)) return false;
            ResultadoScript outro = (ResultadoScript) objeto;
            return numeroLinha == outro.numeroLinha && Objects.equals(ultimaLinha, outro.ultimaLinha) && resultado == outro.resultado;
        }

        @Override
        public int hashCode() {
            return Objects.hash(numeroLinha, ultimaLinha, resultado);
        }

        @Override
        public String toString() {
            return "ResultadoScript[numeroLinha=" + numeroLinha + ", ultimaLinha=" + ultimaLinha + ", resultado=" + resultado + "]";
        }
    }

    static {
        System.load(localizarDll().toString());
        if (versaoNativa() != 1) {
            throw new IllegalStateException("Versão incompatível da API do DVCS");
        }
    }

    private Dvcs() {}

    private static native int versaoNativa();

    private static Path localizarDll() {
        Path origem;
        try {
            origem = Paths.get(Dvcs.class.getProtectionDomain().getCodeSource().getLocation().toURI());
        } catch (URISyntaxException erro) {
            throw new IllegalStateException("Não foi possível localizar a classe Dvcs", erro);
        }
        if (Files.isDirectory(origem)) {
            Path dll = origem.resolve("dvc.dll");
            if (Files.isRegularFile(dll)) return dll.toAbsolutePath();
        }
        Path dll = origem.resolveSibling("dvc.dll");
        if (Files.isRegularFile(dll)) return dll.toAbsolutePath();
        throw new IllegalStateException("dvc.dll não encontrada junto às classes ou ao JAR de " + origem);
    }

    // Arquivos
    public static native String obtemNomeArq(int dy);

    // Console
    public static native boolean keyPressed();
    public static native byte readKey();
    public static native int whereX();
    public static native int whereY();
    public static native void clrScr();
    public static native void clrEol();
    public static native void textColor(int cor);
    public static native void textBackground(int fundo);
    public static native void setWindowTitle(String titulo);
    public static native void goToXY(int x, int y);
    public static native String readln();
    public static native void writeln(String linha);
    public static native void write(String linha);
    public static native TamanhoTela screenSize();

    // Data e hora
    public static native void falaDia();
    public static native void falaHora();

    // Voz e ambiente
    public static native String sintReadln();
    public static native void sintWrite(String linha);
    public static native void sintWriteln(String linha);
    public static native boolean sintFalando();
    public static native void sintSoletra(String linha);
    public static native void sintSom(String arquivo);
    public static native void sintPara();
    public static native void sintCut();
    public static native void sintBip();
    public static native void sintClek();
    public static native String sintAmbiente(String secao, String item);
    public static native byte sintReadKey();
    public static native void sintInic(int velocidade, String dir);
    public static native void sintFim();
    public static native boolean existeArqSom(String arquivo);
    public static native void Sintetiza(String linha);
    public static native void executaArquivo(String arquivo);
    public static native void waitMessage();
    public static native String sintSenha();
    public static native void sintGravaAmbiente(String secao, String item, String valor);
    public static native void sintRemoveAmbiente(String secao, String item);
    public static native boolean SAPIPresente();
    public static native void leitorDeTela();
    public static native void sintReinic(int velocidade, boolean usaSapi, int tipo, int voz, int taxa, int tom);
    public static native boolean sintFalapont();
    public static native void sintFalapont(boolean comPontuacao);
    public static native Edicao sintEdita(String campo, int x, int y, int tamanho, boolean altera);

    public static byte[] dvcsLeTecla() { return dvcsLeTecla(true); }
    public static native byte[] dvcsLeTecla(boolean falar);

    // Formulários e menus
    public static native void popupMenuCria(int x, int y, int tamanho, int visiveis, int fundo);
    public static native void popupMenuAdiciona(String som, String nome);
    public static native int popupMenuSeleciona();
    public static native void formCria();
    public static native void formCampo(String som, String nome, String padrao, int tamanho);
    private static native byte editarFormulario(boolean altera);
    private static native int contarCampos();
    private static native String[] lerCampo(int indice);

    public static Formulario formEdita(boolean altera) {
        byte tecla = editarFormulario(altera);
        int total = contarCampos();
        Map<String, String> campos = new LinkedHashMap<>();
        for (int i = 0; i < total; i++) {
            String[] campo = lerCampo(i);
            campos.put(campo[0], campo[1]);
        }
        return new Formulario(campos, tecla);
    }

    // ScriptVox
    public static native String scriptCalculaExpressao(String expressao);
    private static native ResultadoScript executar(String arquivo, String rotulo, Function<String, String> rotina);

    public static ResultadoScript executaScript(String arquivo, String rotulo, Function<String, String> rotinaExterna) {
        return executar(arquivo, Objects.requireNonNull(rotulo), protegerRotina(rotinaExterna));
    }

    public static ResultadoScript dvcsExecutaScript(String arquivo) {
        return dvcsExecutaScript(arquivo, null);
    }

    public static ResultadoScript dvcsExecutaScript(String arquivo, Function<String, String> rotinaExterna) {
        return executar(arquivo, "", protegerRotina(rotinaExterna));
    }

    private static Function<String, String> protegerRotina(Function<String, String> rotina) {
        if (rotina == null) return null;
        return mensagem -> {
            try {
                String resposta = Objects.requireNonNull(rotina.apply(mensagem));
                if (resposta.indexOf(0) >= 0) {
                    throw new IllegalArgumentException("O texto não pode conter NUL");
                }
                return resposta;
            } catch (Throwable erro) {
                throw new IllegalStateException("Falha na rotina externa do ScriptVox", erro);
            }
        };
    }
}
