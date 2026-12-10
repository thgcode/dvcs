package dvcs;

import java.lang.foreign.Arena;
import java.lang.foreign.FunctionDescriptor;
import java.lang.foreign.Linker;
import java.lang.foreign.MemoryLayout;
import java.lang.foreign.MemorySegment;
import java.lang.foreign.SymbolLookup;
import java.lang.invoke.MethodHandle;
import java.lang.invoke.MethodHandles;
import java.lang.invoke.MethodType;
import java.net.URISyntaxException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Objects;
import java.util.function.Function;

import static java.lang.foreign.ValueLayout.ADDRESS;
import static java.lang.foreign.ValueLayout.JAVA_BYTE;
import static java.lang.foreign.ValueLayout.JAVA_INT;

/** Interface DVCS para Java 22 ou posterior. Use em uma única thread por processo. */
public final class Dvcs {
    public record TamanhoTela(int colunas, int linhas) {}
    public record Edicao(String texto, byte tecla) {}
    public record Formulario(Map<String, String> campos, byte tecla) {}
    public record ResultadoScript(int numeroLinha, String ultimaLinha, int resultado) {}

    private static final Linker LINKER = Linker.nativeLinker();
    private static final SymbolLookup SIMBOLOS = SymbolLookup.libraryLookup(localizarDll(), Arena.global());
    private static final Map<String, MethodHandle> FUNCOES = new HashMap<>();
    private static final MethodHandle ULTIMA_FALHA;
    private static final MethodHandle LIBERAR;

    static {
        var versao = localizar("dvcs_abi_version", FunctionDescriptor.of(JAVA_INT));
        if ((int) invocar(versao) != 1) {
            throw new IllegalStateException("Versão incompatível da API do DVCS");
        }
        ULTIMA_FALHA = localizar("dvcs_last_error", FunctionDescriptor.of(ADDRESS));
        LIBERAR = localizar("dvcs_free", FunctionDescriptor.ofVoid(ADDRESS));
    }

    private Dvcs() {}

    private static Path localizarDll() {
        Path origem;
        try {
            origem = Path.of(Dvcs.class.getProtectionDomain().getCodeSource().getLocation().toURI());
        } catch (URISyntaxException erro) {
            throw new IllegalStateException("Não foi possível localizar a classe Dvcs", erro);
        }

        if (Files.isDirectory(origem)) {
            Path dll = origem.resolve("dvc.dll");
            if (Files.isRegularFile(dll)) {
                return dll;
            }
        }
        Path dll = origem.resolveSibling("dvc.dll");
        if (Files.isRegularFile(dll)) {
            return dll;
        }
        throw new IllegalStateException("dvc.dll não encontrada junto às classes ou ao JAR de " + origem);
    }

    private static MethodHandle localizar(String nome, FunctionDescriptor assinatura) {
        return LINKER.downcallHandle(SIMBOLOS.find(nome).orElseThrow(), assinatura);
    }

    private static Object invocar(MethodHandle funcao, Object... argumentos) {
        try {
            return funcao.invokeWithArguments(argumentos);
        } catch (RuntimeException | Error erro) {
            throw erro;
        } catch (Throwable erro) {
            throw new IllegalStateException("Falha na chamada nativa do DVCS", erro);
        }
    }

    private static MemorySegment utf8(Arena arena, String texto) {
        Objects.requireNonNull(texto, "O DVCS espera uma string");
        if (texto.indexOf(0) >= 0) {
            throw new IllegalArgumentException("O texto não pode conter NUL");
        }
        return arena.allocateFrom(texto);
    }

    private static String decodificar(MemorySegment ponteiro) {
        return ponteiro.reinterpret(Long.MAX_VALUE).getString(0);
    }

    private static String consumir(MemorySegment campo) {
        MemorySegment ponteiro = campo.get(ADDRESS, 0);
        try {
            return decodificar(ponteiro);
        } finally {
            invocar(LIBERAR, ponteiro);
        }
    }

    private static int status(Arena arena, String nome, Object... argumentos) {
        Object[] valores = new Object[argumentos.length];
        MemoryLayout[] tipos = new MemoryLayout[argumentos.length];
        for (int i = 0; i < argumentos.length; i++) {
            Object valor = argumentos[i];
            if (valor instanceof Integer) {
                tipos[i] = JAVA_INT;
                valores[i] = valor;
            } else {
                tipos[i] = ADDRESS;
                valores[i] = valor instanceof String texto ? utf8(arena, texto)
                    : (MemorySegment) Objects.requireNonNull(valor);
            }
        }
        MethodHandle funcao = FUNCOES.computeIfAbsent(nome,
            n -> localizar(n, FunctionDescriptor.of(JAVA_INT, tipos)));
        return (int) invocar(funcao, valores);
    }

    private static void conferir(int codigo) {
        if (codigo != 0) {
            var mensagem = (MemorySegment) invocar(ULTIMA_FALHA);
            throw new IllegalStateException("DVCS (" + codigo + ") " + decodificar(mensagem));
        }
    }

    private static void comando(String nome, Object... entrada) {
        try (Arena arena = Arena.ofConfined()) {
            conferir(status(arena, nome, entrada));
        }
    }

    private static void ler(Arena arena, String nome, MemorySegment saida, Object... entrada) {
        Object[] argumentos = Arrays.copyOf(entrada, entrada.length + 1);
        argumentos[entrada.length] = saida;
        conferir(status(arena, nome, argumentos));
    }

    private static int inteiro(String nome, Object... entrada) {
        try (Arena arena = Arena.ofConfined()) {
            MemorySegment saida = arena.allocate(JAVA_INT);
            ler(arena, nome, saida, entrada);
            return saida.get(JAVA_INT, 0);
        }
    }

    private static byte tecla(String nome, Object... entrada) {
        try (Arena arena = Arena.ofConfined()) {
            MemorySegment saida = arena.allocate(JAVA_BYTE);
            ler(arena, nome, saida, entrada);
            return saida.get(JAVA_BYTE, 0);
        }
    }

    private static String texto(String nome, Object... entrada) {
        try (Arena arena = Arena.ofConfined()) {
            MemorySegment saida = arena.allocate(ADDRESS);
            ler(arena, nome, saida, entrada);
            return consumir(saida);
        }
    }

    // Arquivos
    public static String obtemNomeArq(int dy) { return texto("obtemNomeArq", dy); }

    // Console
    public static boolean keyPressed() { return inteiro("keyPressed") != 0; }
    public static byte readKey() { return tecla("readKey"); }
    public static int whereX() { return inteiro("whereX"); }
    public static int whereY() { return inteiro("whereY"); }
    public static void clrScr() { comando("clrScr"); }
    public static void clrEol() { comando("clrEol"); }
    public static void textColor(int cor) { comando("textColor", cor); }
    public static void textBackground(int fundo) { comando("textBackground", fundo); }
    public static void setWindowTitle(String titulo) { comando("setWindowTitle", titulo); }
    public static void goToXY(int x, int y) { comando("goToXY", x, y); }
    public static String readln() { return texto("readln"); }
    public static void writeln(String linha) { comando("writeln", linha); }
    public static void write(String linha) { comando("write", linha); }

    public static TamanhoTela screenSize() {
        try (Arena arena = Arena.ofConfined()) {
            MemorySegment colunas = arena.allocate(JAVA_INT);
            MemorySegment linhas = arena.allocate(JAVA_INT);
            conferir(status(arena, "screenSize", colunas, linhas));
            return new TamanhoTela(colunas.get(JAVA_INT, 0), linhas.get(JAVA_INT, 0));
        }
    }

    // Data e hora
    public static void falaDia() { comando("falaDia"); }
    public static void falaHora() { comando("falaHora"); }

    // Voz e ambiente
    public static String sintReadln() { return texto("sintReadln"); }
    public static void sintWrite(String linha) { comando("sintWrite", linha); }
    public static void sintWriteln(String linha) { comando("sintWriteln", linha); }
    public static boolean sintFalando() { return inteiro("sintFalando") != 0; }
    public static void sintSoletra(String linha) { comando("sintSoletra", linha); }
    public static void sintSom(String arquivo) { comando("sintSom", arquivo); }
    public static void sintPara() { comando("sintPara"); }
    public static void sintCut() { comando("sintCut"); }
    public static void sintBip() { comando("sintBip"); }
    public static void sintClek() { comando("sintClek"); }
    public static String sintAmbiente(String secao, String item) { return texto("sintAmbiente", secao, item); }
    public static byte sintReadKey() { return tecla("sintReadKey"); }
    public static void sintInic(int velocidade, String dir) { comando("sintInic", velocidade, dir); }
    public static void sintFim() { comando("sintFim"); }
    public static boolean existeArqSom(String arquivo) { return inteiro("existeArqSom", arquivo) != 0; }
    public static void Sintetiza(String linha) { comando("Sintetiza", linha); }
    public static void executaArquivo(String arquivo) { comando("executaArquivo", arquivo); }
    public static void waitMessage() { comando("waitMessage"); }
    public static String sintSenha() { return texto("sintSenha"); }
    public static void sintGravaAmbiente(String secao, String item, String valor) {
        comando("sintGravaAmbiente", secao, item, valor);
    }
    public static void sintRemoveAmbiente(String secao, String item) {
        comando("sintRemoveAmbiente", secao, item);
    }
    public static boolean SAPIPresente() { return inteiro("SAPIPresente") != 0; }
    public static void leitorDeTela() { comando("leitorDeTela"); }
    public static void sintReinic(int velocidade, boolean usaSapi, int tipo, int voz, int taxa, int tom) {
        comando("sintReinic", velocidade, usaSapi ? 1 : 0, tipo, voz, taxa, tom);
    }

    public static boolean sintFalapont() {
        return inteiro("sintFalapont", MemorySegment.NULL) != 0;
    }

    public static void sintFalapont(boolean comPontuacao) {
        try (Arena arena = Arena.ofConfined()) {
            MemorySegment valor = arena.allocateFrom(JAVA_INT, comPontuacao ? 1 : 0);
            conferir(status(arena, "sintFalapont", valor, MemorySegment.NULL));
        }
    }

    public static Edicao sintEdita(String campo, int x, int y, int tamanho, boolean altera) {
        try (Arena arena = Arena.ofConfined()) {
            MemorySegment valor = arena.allocate(ADDRESS);
            MemorySegment tecla = arena.allocate(JAVA_BYTE);
            conferir(status(arena, "sintEdita", campo, x, y, tamanho, altera ? 1 : 0, valor, tecla));
            return new Edicao(consumir(valor), tecla.get(JAVA_BYTE, 0));
        }
    }

    public static byte[] dvcsLeTecla() { return dvcsLeTecla(true); }

    public static byte[] dvcsLeTecla(boolean falar) {
        try (Arena arena = Arena.ofConfined()) {
            MemorySegment teclas = arena.allocate(JAVA_BYTE, 2);
            MemorySegment tamanho = arena.allocate(JAVA_INT);
            conferir(status(arena, "dvcsLeTecla", falar ? 1 : 0, teclas, tamanho));
            return teclas.asSlice(0, tamanho.get(JAVA_INT, 0)).toArray(JAVA_BYTE);
        }
    }

    // Formulários e menus
    public static void popupMenuCria(int x, int y, int tamanho, int visiveis, int fundo) {
        comando("popupMenuCria", x, y, tamanho, visiveis, fundo);
    }
    public static void popupMenuAdiciona(String som, String nome) { comando("popupMenuAdiciona", som, nome); }
    public static int popupMenuSeleciona() { return inteiro("popupMenuSeleciona"); }
    public static void formCria() { comando("formCria"); }
    public static void formCampo(String som, String nome, String padrao, int tamanho) {
        comando("formCampo", som, nome, padrao, tamanho);
    }

    public static Formulario formEdita(boolean altera) {
        byte tecla = tecla("formEdita", altera ? 1 : 0);
        int total = inteiro("formContagem");
        Map<String, String> campos = new LinkedHashMap<>();
        try (Arena arena = Arena.ofConfined()) {
            MemorySegment nome = arena.allocate(ADDRESS);
            MemorySegment valor = arena.allocate(ADDRESS);
            for (int i = 0; i < total; i++) {
                conferir(status(arena, "formValor", i, nome, valor));
                try {
                    campos.put(decodificar(nome.get(ADDRESS, 0)), decodificar(valor.get(ADDRESS, 0)));
                } finally {
                    invocar(LIBERAR, nome.get(ADDRESS, 0));
                    invocar(LIBERAR, valor.get(ADDRESS, 0));
                }
            }
        }
        return new Formulario(campos, tecla);
    }

    // ScriptVox
    public static String scriptCalculaExpressao(String expressao) {
        return texto("scriptCalculaExpressao", expressao);
    }

    public static ResultadoScript executaScript(String arquivo, String rotulo, Function<String, String> rotinaExterna) {
        return executar(arquivo, Objects.requireNonNull(rotulo), rotinaExterna);
    }

    public static ResultadoScript dvcsExecutaScript(String arquivo) {
        return dvcsExecutaScript(arquivo, null);
    }

    public static ResultadoScript dvcsExecutaScript(String arquivo, Function<String, String> rotinaExterna) {
        return executar(arquivo, null, rotinaExterna);
    }

    private static ResultadoScript executar(String arquivo, String rotulo, Function<String, String> rotina) {
        try (Arena arena = Arena.ofConfined()) {
            MemorySegment linha = arena.allocate(JAVA_INT);
            MemorySegment texto = arena.allocate(ADDRESS);
            MemorySegment resultado = arena.allocate(JAVA_INT);
            Callback callback = new Callback(arena, rotina);
            MemorySegment funcao = rotina == null ? MemorySegment.NULL : callback.ponteiro();
            int codigo = rotulo == null
                ? status(arena, "dvcsExecutaScript", arquivo, funcao, MemorySegment.NULL, linha, texto, resultado)
                : status(arena, "executaScript", arquivo, rotulo, funcao, MemorySegment.NULL, linha, texto, resultado);
            if (callback.erro != null) {
                throw new IllegalStateException("Falha na rotina externa do ScriptVox", callback.erro);
            }
            conferir(codigo);
            return new ResultadoScript(linha.get(JAVA_INT, 0), consumir(texto), resultado.get(JAVA_INT, 0));
        }
    }

    private static final class Callback {
        private final Arena arena;
        private final Function<String, String> rotina;
        private Throwable erro;

        private Callback(Arena arena, Function<String, String> rotina) {
            this.arena = arena;
            this.rotina = rotina;
        }

        private MemorySegment ponteiro() {
            try {
                var tipo = MethodType.methodType(int.class, MemorySegment.class,
                                                 MemorySegment.class, MemorySegment.class);
                var metodo = MethodHandles.lookup().findVirtual(Callback.class, "responder", tipo).bindTo(this);
                return LINKER.upcallStub(metodo, FunctionDescriptor.of(JAVA_INT, ADDRESS, ADDRESS, ADDRESS), arena);
            } catch (ReflectiveOperationException ex) {
                throw new IllegalStateException("Falha ao preparar a rotina externa", ex);
            }
        }

        private int responder(MemorySegment mensagem, MemorySegment contexto, MemorySegment resposta) {
            try {
                String retorno = rotina.apply(decodificar(mensagem));
                resposta.reinterpret(ADDRESS.byteSize()).set(ADDRESS, 0, utf8(arena, retorno));
                return 0;
            } catch (Throwable ex) {
                erro = ex;
                return 1;
            }
        }
    }
}
