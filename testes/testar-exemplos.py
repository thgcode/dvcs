"""Executa os exemplos C, Java e Python e envia teclas às janelas do Dosvox."""

import argparse
import ctypes as ct
from ctypes import wintypes as win
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time


RAIZ = Path(__file__).resolve().parent.parent
BUILD = RAIZ / "build" / "win64"
PYTHON = RAIZ / "exemplos" / "python" / "testes-de-funcoes"
WM_CHAR = 0x0102


class JanelasDosvox:
    def __init__(self):
        self.user32 = ct.WinDLL("user32", use_last_error=True)
        self.enumerador = ct.WINFUNCTYPE(win.BOOL, win.HWND, win.LPARAM)
        self.user32.EnumWindows.argtypes = [self.enumerador, win.LPARAM]
        self.user32.GetWindowThreadProcessId.argtypes = [win.HWND, ct.POINTER(win.DWORD)]
        self.user32.GetClassNameW.argtypes = [win.HWND, win.LPWSTR, ct.c_int]
        self.user32.PostMessageW.argtypes = [win.HWND, win.UINT, win.WPARAM, win.LPARAM]

    def localizar(self, pid):
        resultado = None

        @self.enumerador
        def visitar(janela, _):
            nonlocal resultado
            processo = win.DWORD()
            self.user32.GetWindowThreadProcessId(janela, ct.byref(processo))
            if processo.value == pid:
                classe = ct.create_unicode_buffer(80)
                self.user32.GetClassNameW(janela, classe, len(classe))
                if classe.value == "DvWinCrt":
                    resultado = janela
                    return False
            return True

        self.user32.EnumWindows(visitar, 0)
        return resultado

    def aguardar(self, processo):
        prazo = time.monotonic() + 8
        while processo.poll() is None and time.monotonic() < prazo:
            janela = self.localizar(processo.pid)
            if janela is not None:
                return janela
            time.sleep(0.04)
        raise RuntimeError(f"Janela DvWinCrt ausente no processo {processo.pid}")

    def enviar(self, janela, tecla):
        if not self.user32.PostMessageW(janela, WM_CHAR, ord(tecla), 1):
            erro = ct.get_last_error()
            if erro == 1400:  # A janela já foi fechada pelo exemplo.
                return False
            raise ct.WinError(erro)
        return True


def digitar(janelas, processo, exemplo):
    janela = janelas.aguardar(processo)
    time.sleep(0.3)
    if exemplo == "testasenha":
        for tecla in "7\r123\r":
            if not janelas.enviar(janela, tecla):
                raise RuntimeError("A janela fechou antes de receber a senha do teste")
            time.sleep(0.12)
        return

    # O formulário descarta entradas antigas ao abrir o próximo painel.
    tecla = "\r" if exemplo == "testacores" else "\x1b"
    for _ in range(18):
        if processo.poll() is not None or not janelas.enviar(janela, tecla):
            break
        time.sleep(0.25)


def executar(cmd, exemplo, janelas):
    ambiente = dict(os.environ, PYTHONPATH=str(BUILD), PYTHONDONTWRITEBYTECODE="1")
    with tempfile.TemporaryDirectory(prefix="dvc-teste-") as pasta:
        with subprocess.Popen(
            cmd, cwd=pasta, env=ambiente, stdout=subprocess.PIPE, stderr=subprocess.PIPE
        ) as processo:
            try:
                if exemplo in ("testacores", "testasenha", "testaform"):
                    digitar(janelas, processo, exemplo)
                saida, erros = processo.communicate(timeout=15)
            except (RuntimeError, OSError, subprocess.TimeoutExpired) as erro:
                if processo.poll() is None:
                    processo.kill()
                saida, erros = processo.communicate()
                raise RuntimeError(
                    f"Falha em {exemplo}: {cmd!r}\n"
                    f"{(saida + erros).decode(errors='replace')}"
                ) from erro
    if processo.returncode != 0:
        detalhes = (saida + erros).decode(errors="replace")
        raise RuntimeError(f"{cmd!r} saiu com código {processo.returncode}\n{detalhes}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--java", default="java", help="executável Java a usar nos testes")
    parser.add_argument(
        "--ambiente", action="store_true",
        help="também executa o teste que grava e apaga uma chave de teste no Dosvox.ini",
    )
    args = parser.parse_args()
    if sys.platform != "win32" or ct.sizeof(ct.c_void_p) != 8:
        parser.error("execute no Windows com Python de 64 bits")
    if not (BUILD / "dvc.dll").is_file():
        parser.error("execute testes/compilar-exemplos.bat antes de rodar a suíte")

    janelas = JanelasDosvox()
    exemplos = [
        ("testascript", "TestaScript"),
        ("testacores", "TestaCores"),
        ("testasenha", "TestaSenha"),
        ("testaform", "TestaForm"),
    ]
    if args.ambiente:
        exemplos.append(("testaambiente", "TestaAmbiente"))

    java = [args.java, "-cp", str(BUILD / "java")]
    executar(java + ["TestaJni"], "jni", janelas)
    print("Java | JNI OK", flush=True)

    for nome, classe in exemplos:
        extra = [str(PYTHON / "olamundo.pro")] if nome == "testascript" else []
        comandos = {
            "Python": [sys.executable, str(PYTHON / f"{nome}.py")],
            "C": [str(BUILD / f"{nome}.exe")],
            "Java": java + [classe],
        }
        for linguagem, cmd in comandos.items():
            executar(cmd + extra, nome, janelas)
            print(f"{linguagem} | {nome} OK", flush=True)


if __name__ == "__main__":
    main()
