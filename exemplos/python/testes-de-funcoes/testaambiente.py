from os import getpid

from dvcs import (
    sintAmbiente, sintFim, sintGravaAmbiente, sintInic, sintRemoveAmbiente, sintWriteln,
)

secao = "DVCS_EXEMPLOS"
item = f"dirdvcs_{getpid()}"
sintInic(0, "")
try:
    sintWriteln("Teste das funções do ambiente")
    diretorio = sintAmbiente("dvcs", "dirdvcs")
    sintWriteln(f"Diretório configurado do DVCS: {diretorio}")
    valor = diretorio or "teste"
    sintGravaAmbiente(secao, item, valor)
    sintRemoveAmbiente(secao, item)
    if sintAmbiente(secao, item):
        raise RuntimeError("A chave de teste não foi removida")
    sintWriteln("Chave de teste removida. Gravando novamente.")
    sintGravaAmbiente(secao, item, valor)
    if sintAmbiente(secao, item) != valor:
        raise RuntimeError("O valor gravado diverge do esperado")
finally:
    try:
        sintRemoveAmbiente(secao, item)
    finally:
        sintFim()
