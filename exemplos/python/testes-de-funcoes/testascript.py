import random
import sys
from pathlib import Path

from dvcs import dvcsExecutaScript, scriptCalculaExpressao, sintFim, sintInic, sintWriteln


def funcao_externa(comando):
    return str(random.randint(1, 100)) if comando.upper() == "RAND" else ""


script = sys.argv[1] if len(sys.argv) > 1 else str(Path(__file__).with_name("olamundo.pro"))
sintInic(0, "")
try:
    sintWriteln("Teste do interpretador de ScriptVox dentro do Python")
    _, _, erros = dvcsExecutaScript(script, funcao_externa)
    sintWriteln("Voltando ao Python")
    if erros:
        sintWriteln("Ocorreram erros")
        raise RuntimeError(f"Erro do ScriptVox {erros}")
    sintWriteln(f"O conteúdo de x é {scriptCalculaExpressao('$x')}")
finally:
    sintFim()
