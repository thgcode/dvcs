"""Interface Python da biblioteca nativa dvc.dll."""

import ctypes as _ct
import operator as _operator
from pathlib import Path as _Path

_path = _Path(__file__).resolve().with_name("dvc.dll")
if not _path.is_file() and _path.parent.parts[-2:] == ("bindings", "python"):
    _path = _path.parents[2] / "build" / "win64" / "dvc.dll"
_dll = _ct.CDLL(str(_path))
_dll.dvcs_abi_version.argtypes = []
_dll.dvcs_abi_version.restype = _ct.c_int32
if _dll.dvcs_abi_version() != 1:
    raise ImportError("Versão incompatível da API de dvc.dll")

_dll.dvcs_last_error.argtypes = []
_dll.dvcs_last_error.restype = _ct.c_char_p
_dll.dvcs_free.argtypes = [_ct.c_void_p]
_dll.dvcs_free.restype = None

_int = _ct.c_int32
_byte = _ct.c_uint8
_str = _ct.c_char_p
_ptr = _ct.c_void_p
_ref = _ct.byref
_p = _ct.POINTER
_callback = _ct.CFUNCTYPE(_int, _str, _ptr, _p(_ptr))


def _argument(value, kind):
    if kind is _str:
        if not isinstance(value, str):
            raise TypeError("O DVCS espera uma string")
        if "\0" in value:
            raise ValueError("O texto não pode conter NUL")
        return value.encode("utf-8")
    if kind is _int:
        number = _operator.index(value)
        if not -(2**31) <= number < 2**31:
            raise OverflowError("O DVCS espera um inteiro de 32 bits")
        return number
    return value


def _bind(name, *args):
    fn = getattr(_dll, name)
    fn.argtypes = args
    fn.restype = _int

    def call(*values):
        if len(values) != len(args):
            raise TypeError(f"{name} espera {len(args)} argumentos, recebeu {len(values)}")
        status = fn(*(_argument(value, kind) for value, kind in zip(values, args)))
        if status:
            message = _dll.dvcs_last_error()
            raise RuntimeError(message.decode("utf-8") if message else f"Erro no DVCS ({status})")

    return call


def _read_owned(address):
    return _ct.string_at(address).decode("utf-8")


def _text(value):
    try:
        return _read_owned(value)
    finally:
        _dll.dvcs_free(value)


def _result(name, *args, kind, convert):
    call = _bind(name, *args, _p(kind))

    def wrapped(*values):
        result = kind()
        call(*values, _ref(result))
        return convert(result)

    return wrapped


def _number(value):
    return value.value


def _bool(value):
    return bool(value.value)


def _key(value):
    return bytes([value.value])


def _text_command(name):
    call = _bind(name, _str)

    def wrapped(valor=None):
        call("" if valor is None else str(valor))

    return wrapped


obtemNomeArq = _result("obtemNomeArq", _int, kind=_ptr, convert=_text)
keyPressed = _result("keyPressed", kind=_int, convert=_bool)
readKey = _result("readKey", kind=_byte, convert=_key)
whereX = _result("whereX", kind=_int, convert=_number)
whereY = _result("whereY", kind=_int, convert=_number)
clrScr = _bind("clrScr")
clrEol = _bind("clrEol")
textColor = _bind("textColor", _int)
textBackground = _bind("textBackground", _int)
setWindowTitle = _bind("setWindowTitle", _str)
goToXY = _bind("goToXY", _int, _int)
readln = _result("readln", kind=_ptr, convert=_text)
writeln = _text_command("writeln")
write = _text_command("write")
_screen_size = _bind("screenSize", _p(_int), _p(_int))


def screenSize():
    width, height = _int(), _int()
    _screen_size(_ref(width), _ref(height))
    return width.value, height.value


falaDia = _bind("falaDia")
falaHora = _bind("falaHora")
sintReadln = _result("sintReadln", kind=_ptr, convert=_text)
sintWrite = _text_command("sintWrite")
sintWriteln = _text_command("sintWriteln")
sintFalando = _result("sintFalando", kind=_int, convert=_bool)
sintSoletra = _bind("sintSoletra", _str)
sintSom = _bind("sintSom", _str)
sintPara = _bind("sintPara")
sintCut = _bind("sintCut")
sintBip = _bind("sintBip")
sintClek = _bind("sintClek")
sintAmbiente = _result("sintAmbiente", _str, _str, kind=_ptr, convert=_text)
sintReadKey = _result("sintReadKey", kind=_byte, convert=_key)
sintInic = _bind("sintInic", _int, _str)
sintFim = _bind("sintFim")
existeArqSom = _result("existeArqSom", _str, kind=_int, convert=_bool)
sintReinic = _bind("sintReinic", _int, _int, _int, _int, _int, _int)
Sintetiza = _bind("Sintetiza", _str)
sintetiza = Sintetiza
executaArquivo = _bind("executaArquivo", _str)
_sint_fala_pont = _bind("sintFalapont", _p(_int), _p(_int))


def sintFalapont(comPontuacao=None):
    if comPontuacao is None:
        valor = _int()
        _sint_fala_pont(None, _ref(valor))
        return _bool(valor)
    valor = _int(_operator.index(comPontuacao) > 0)
    _sint_fala_pont(_ref(valor), None)


sintFalaPont = sintFalapont
_sint_edita = _bind("sintEdita", _str, _int, _int, _int, _int, _p(_ptr), _p(_byte))


def sintEdita(campo, x, y, tamanho, altera):
    texto, tecla = _ptr(), _byte()
    _sint_edita(campo, x, y, tamanho, altera, _ref(texto), _ref(tecla))
    return _text(texto), _key(tecla)


waitMessage = _bind("waitMessage")
sintSenha = _result("sintSenha", kind=_ptr, convert=_text)
sintGravaAmbiente = _bind("sintGravaAmbiente", _str, _str, _str)
sintRemoveAmbiente = _bind("sintRemoveAmbiente", _str, _str)
SAPIPresente = _result("SAPIPresente", kind=_int, convert=_bool)
leitorDeTela = _bind("leitorDeTela")
popupMenuCria = _bind("popupMenuCria", _int, _int, _int, _int, _int)
popupMenuAdiciona = _bind("popupMenuAdiciona", _str, _str)
popupMenuSeleciona = _result("popupMenuSeleciona", kind=_int, convert=_number)
formCria = _bind("formCria")
formCampo = _bind("formCampo", _str, _str, _str, _int)
_form_edita = _result("formEdita", _int, kind=_byte, convert=_key)
_form_contagem = _result("formContagem", kind=_int, convert=_number)
_form_valor = _bind("formValor", _int, _p(_ptr), _p(_ptr))


def formEdita(altera):
    tecla = _form_edita(altera)
    campos = {}
    for indice in range(_form_contagem()):
        nome, valor = _ptr(), _ptr()
        _form_valor(indice, _ref(nome), _ref(valor))
        try:
            campos[_read_owned(nome)] = _read_owned(valor)
        finally:
            _dll.dvcs_free(nome)
            _dll.dvcs_free(valor)
    return campos, tecla


scriptCalculaExpressao = _result("scriptCalculaExpressao", _str, kind=_ptr, convert=_text)
_executa_script = _bind(
    "executaScript", _str, _str, _callback, _ptr,
    _p(_int), _p(_ptr), _p(_int),
)
_dvcs_executa_script = _bind(
    "dvcsExecutaScript", _str, _callback, _ptr, _p(_int), _p(_ptr), _p(_int),
)


def _run_script(call, args, funcao_externa):
    numero, texto, codigo = _int(), _ptr(), _int()
    buffer = None
    callback_error = None
    callback = _callback()
    if funcao_externa is not None:
        if not callable(funcao_externa):
            raise TypeError("A rotina externa deve ser chamável")

        @_callback
        def callback(mensagem, contexto, resposta):
            nonlocal buffer, callback_error
            try:
                result = funcao_externa(mensagem.decode("utf-8"))
                buffer = _ct.create_string_buffer(_argument(result, _str))
                resposta[0] = _ct.addressof(buffer)
                return 0
            except BaseException as exc:
                callback_error = exc
                return 1

    try:
        call(*args, callback, None, _ref(numero), _ref(texto), _ref(codigo))
    except RuntimeError:
        if callback_error is not None:
            raise callback_error from None
        raise
    return numero.value, _text(texto), codigo.value


def executaScript(nomeArq, rotulo, numUltLinha, linha, rotinaExterna=None):
    # Accept the historical Python order (callback, number, line) too.
    if callable(numUltLinha) or numUltLinha is None:
        numUltLinha, linha, rotinaExterna = linha, rotinaExterna, numUltLinha
    _argument(numUltLinha, _int)
    _argument(linha, _str)
    return _run_script(_executa_script, (nomeArq, rotulo), rotinaExterna)


def dvcsExecutaScript(nomeArq, funcao_externa=None):
    """Executa um script com ponto de entrada padrão."""
    return _run_script(_dvcs_executa_script, (nomeArq,), funcao_externa)


_dvcs_le_tecla = _bind("dvcsLeTecla", _int, _p(_byte), _p(_int))


def dvcsLeTecla(falar=True):
    teclas, tamanho = (_byte * 2)(), _int()
    _dvcs_le_tecla(int(bool(falar)), teclas, _ref(tamanho))
    return bytes(teclas[:tamanho.value])


def _cria_efes(prefixo, inicio):
    for i in range(1, 13):
        globals()[f"{prefixo}{i}"] = bytes([0, inicio + i - 1])


_cria_efes("F", 59)
_cria_efes("CONTROL_F", 94)
ENTER = b"\r"
ALT_F1 = b"\x00\x68"
INSERT = b"\x00\x52"
DELETE = b"\x00\x53"
HOME = b"\x00\x47"
END = b"\x00\x4f"
PAGEUP = b"\x00\x49"
PAGEDOWN = b"\x00\x51"
CIMA = b"\x00\x48"
BAIXO = b"\x00\x50"
ESQUERDA = b"\x00\x4b"
DIREITA = b"\x00\x4d"
BACKSPACE = b"\x08"
ESC = b"\x1b"
TAB = b"\x09"

BLACK, BLUE, GREEN, CYAN, RED, MAGENTA, BROWN, LIGHTGRAY = range(8)
DARKGRAY, LIGHTBLUE, LIGHTGREEN, LIGHTCYAN, LIGHTRED, LIGHTMAGENTA, YELLOW, WHITE = range(8, 16)

clrscr = clrScr
