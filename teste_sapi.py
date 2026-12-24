# -*- coding: latin-1 -*-
"""Teste basico dos wrappers de enumeracao de vozes SAPI."""

from pathlib import Path

import sv


config = Path(__file__).with_name("sint.ini").resolve()

try:
    sv.inicia(0, "", str(config))
    quantidade = sv.sapiNumVozes()
    print(f"Vozes SAPI encontradas: {quantidade}")

    for indice in range(1, quantidade + 1):
        nome = sv.sapiInfo(indice)
        print(f"{indice}: {nome}")
finally:
    sv.termina()

