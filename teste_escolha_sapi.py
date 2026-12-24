# -*- coding: utf-8 -*-
"""Seleciona uma voz SAPI e grava a escolha em sint.ini."""

import configparser
from pathlib import Path

import sv
from menu import Menu

CONFIG = Path(__file__).with_name("sint.ini")


def grava_voz(indice: int) -> None:
    ini = configparser.ConfigParser()
    ini.read(CONFIG, encoding="utf-8")
    if not ini.has_section("SERVFALA"):
        ini.add_section("SERVFALA")
    ini.set("SERVFALA", "VOZ", str(indice))
    with CONFIG.open("w", encoding="utf-8") as arquivo:
        ini.write(arquivo)


sv.inicia(0, "", str(CONFIG.resolve()))
try:
    total = sv.sapiNumVozes()
    if total < 1:
        sv.escreve("Nenhuma voz SAPI foi encontrada.")
    else:
        itens = [f"{i}: {sv.sapiInfo(i)}" for i in range(1, total + 1)]
        menu = Menu(itens=itens, por_posicao=True)
        sv.escreve("Escolha uma voz SAPI. Escape cancela.")
        tecla, escolha = menu.executa()
        if tecla == sv.ENTER:
            indice = int(escolha.split(":", 1)[0])
            grava_voz(indice)
            sv.sintReinic(3, True, 5, indice, 0, 0)
            sv.escreve(f"Voz selecionada: {sv.sapiInfo(indice)}")
finally:
    sv.termina()
