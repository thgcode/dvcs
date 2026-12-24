# SPDX-License-Identifier: LGPL-3.0-only
# Este arquivo é software livre, sob a GNU Lesser General Public License, versão 3 (veja COPYING.LESSER e COPYING).
"""Som do sistema: a única porta de entrada do áudio. Hoje usa o MCI do Windows (winmm) via ctypes, sem biblioteca externa.
Os sons são arquivos WAV ou MP3. Um nome sem extensão (som.toca("acerto")) procura acerto.wav e depois acerto.mp3 na pasta definida por
define_pasta(); sem pasta definida, o nome vale como caminho, relativo ao diretório atual ou completo (som.toca("c:/sons/aplauso")).
Para trocar de motor um dia, basta reescrever as funções _mci, toca, para e tocando; o resto do sistema só chama som.toca/para/existe."""
import ctypes, os, re
pasta = ""  # onde procurar os sons; quem usa o módulo define com define_pasta(). Vazia: o nome vale como caminho
TIPOS = {".wav": "waveaudio", ".mp3": "mpegvideo"}  # extensão -> tipo do MCI
try: _winmm = ctypes.windll.winmm
except AttributeError: _winmm = None  # fora do Windows o som fica mudo, sem erro
abertos = set()  # nomes com o alias aberto no MCI
# --- MCI ---
def _mci(comando):
    """Manda um comando ao MCI. Devolve (deu certo, texto da resposta)."""
    if _winmm is None: return False, ""
    resposta = ctypes.create_unicode_buffer(128)
    erro = _winmm.mciSendStringW(comando, resposta, 127, 0)
    return erro == 0, resposta.value
def _alias(nome): return "som_" + re.sub(r"\W", "_", nome)  # o alias do MCI não aceita barra nem dois pontos (nome pode ser um caminho)
def _fecha(nome):
    _mci("close " + _alias(nome))
    abertos.discard(nome)
def _limpa():
    """Fecha os sons que já terminaram, para não acumular aliases abertos."""
    for nome in list(abertos):
        if _mci("status " + _alias(nome) + " mode")[1] != "playing": _fecha(nome)
# --- configuração ---
def define_pasta(caminho):
    """Define a pasta dos sons. Nomes sem caminho passam a ser procurados nela."""
    global pasta
    pasta = caminho
# --- consultas ---
def arquivo(nome):
    """(caminho, tipo MCI) do som `nome` (só letras, números e _, ou um caminho sem a extensão), ou (None, None) se não houver."""
    for extensao, tipo in TIPOS.items():
        caminho = os.path.join(pasta, nome + extensao)
        if os.path.isfile(caminho): return os.path.abspath(caminho), tipo
    return None, None
def existe(nome): return arquivo(nome)[0] is not None
def tocando(nome): return nome in abertos and _mci("status " + _alias(nome) + " mode")[1] == "playing"
# --- tocar e parar ---
def toca(nome, espera=False):
    """Toca o som `nome`. Com espera=True só volta quando terminar (as teclas não cortam). Devolve False se não houver o arquivo ou não tocar."""
    caminho, tipo = arquivo(nome)
    if caminho is None: return False
    _fecha(nome)
    _limpa()
    if not _mci('open "' + caminho + '" type ' + tipo + " alias " + _alias(nome))[0]: return False
    abertos.add(nome)
    deu_certo = _mci("play " + _alias(nome) + (" wait" if espera else ""))[0]
    if espera or not deu_certo: _fecha(nome)
    return deu_certo
def para(nome=None):
    """Para o som `nome`, ou todos se não vier nome."""
    for n in list(abertos) if nome is None else [nome]: _fecha(n)