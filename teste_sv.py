# -*- coding: latin-1 -*-
"""Programa que testa o módulo semântico do Scriptvox com DVCS."""

from sv import *
import sv # Permite acessar variáveis não públicas do módulo para o menu ajuda.
import inspect # Módulo que ajuda a gerar documentação automática.

class Ajuda:
    def __init__(self):
        tela(limpa=True)
        # Cria menu geral para comandos
        #Cria menus a moda Dosvox
        self.comandos = sv.COMANDOS
        self.menus_comandos = {}
        menu = Menu() #Inicializa a criação de um menu.
        menu.cria(1,1)
        for c in self.comandos:
            menu.adiciona(c)
            self.menus_comandos[c] = {"params": None, "doc": None}
        self.menu = menu
        self.menus_comandos["cores"] = None

    def params(self, x, opção):
        """
        Cria menus de parâmetros de comandos.
        x = coordenada x do último menu criado
        opção = texto da opção selecionada.
        """
        este_comando = self.menus_comandos[opção]
        if este_comando["params"] is not None: return
        teclas = False # Adiciona menu de teclas quando a função permite retorno
        comando = globals().get(opção)
        sig = inspect.signature(comando)
        menu = Menu(x+2, 1) # Cria o menu logo na inicialização
        for p in sig.parameters:
            menu.adiciona(sig.parameters[p])
            if p == "tecla": teclas = True
        menu.adiciona("doc")
        x = menu.tam_x
        este_comando["params"] = menu
        este_comando["doc"] = comando.__doc__

        if x <= 70:
            # cria menu já com a lista de opções como parâmetro:
            if opção in ("cor", "fundo"):
                if self.menus_comandos["cores"] is None:
                    self.menus_comandos["cores"] = Menu(x+2, 1)
                    cores = self.menus_comandos["cores"]
                    for c in sv.CORES:
                        cores.adiciona(f"{c} = {getattr(sv, c)}")
            if teclas: este_comando["teclas"] = Menu(x+2, 1, sv.TECLAS)

def continua():
    escreve ("Eu também gostei de você!")
    escreve ("Deseja continuar?")
    resposta = le(minusc = True)
    if resposta == "n" or resposta == "nao" or resposta == "não":
        termina (f"Obrigado, {nome}! Tchau!")

config = "C:/Users/caiog/OneDrive/Documentos/sv/sint.ini"
inicia(arq_config = config)
escreve(sv.SAPIPresente())
escreve ("Olá! Seja muito bem vindo ao Scriptvox em Python!")
escreve ("Esta mensagem não será falada.", mudo=True)
escreve ("Essa mensagem será escrita na mesma linha da próxima ", quebra=False)
escreve ("que não é falada e a linha não é quebrada.", quebra=False, mudo=True)
escreve () #Nada escreve e quebra a linha
fala ("Qual é o seu nome?")
nome = le()
fala ("Qual sua idade?", espera=False)
try:
    idade = le(inteiro=True)
except ValueError:
    escreve ("Não consegui saber sua idade porque não digitou um número.")
soletra ("prazer")
soletra (nome, espera=False)
if teclado(): fala()
escreve ("Não conto sua idade pra ninguém. Tá bom?")

escreve ("Gostou do programa?")
resposta = le(maiusc=True)
if resposta == "N" or resposta == "NAO" or resposta == "NÃO":
    escreve ("Eu também não.", quebra = False)
    termina("Tchau!")
elif resposta == "SIM" or resposta == "S":
    continua()
else:
    escreve (f"Ficou em cima do muro, {nome}? Tecle n ou s")
    resposta = le(tecla=True).decode() # Transforma byte em letra válida
    if resposta == "N" or resposta == "n":
        termina("Agora sim. Se ï¿½ assim, então tchau!")
    elif resposta == "S" or resposta == "s": continua()
    else:
        escreve ("Tá difícil! Mas sou persistente. Tecle n ou s.")
        resposta = le(maiusc = True, tecla = True).decode()
        if resposta == "S": continua()
        elif resposta == "N": termina("Eu também não. Tchau!")

escreve ("Beleza. Agora escreva uma palavra qualquer.")
palavra = le(mudo=True)
escreve (f"Você escreveu {palavra}")
escreve ("Agora digite uma senha para eu guardar e esquecer dela no final.")
senha = le(senha=True)
escreve ("Não gostei da sua senha. Edite a senha agora.")
senha = le(edita=True, term=senha)
escreve ("Tá bom. Agora escreva uma lista de palavras e no final tecle enter.")
lista = le(lista=True)
escreve ("Você escreveu estas palavras:")
escreve(lista, lista=True)
escreve ("OK. Pode combinar todas essas formas de leitura que dá certo.")
escreve ("Pode fazer lista de teclas, de senhas, pode ser com fala, mudo.")
escreve ("Põe quantos e quais parâmetros quiser e fizer sentido!")

escreve ("Agora vou brincar com a tela.", quebra=False)
x, y = tela()
escreve (f"Estou escrevendo a partir da posição {x}, {y}")
escreve ("A tela está muito cheia. Vou limpar e inverter a cor e fundo.")
tela (limpa=True)
cor(0)
fundo(15)
x, y = tela()
escreve (f"Primeiro estou escrevendo aqui, a partir da posição {x}, {y}")
tela (31, 10)
escreve ("Estou escrevendo praticamente no meio da tela.")
tela (48, 10, limpa=True, do_cursor=True)
escreve ("Para você!")
escreve()
escreve ("Você viu? Escrevi uma frase acima, voltei um pouco,")
escreve ("Apaguei uma parte da frase e escrevi de novo!")

escreve ("Agora vou limpar um pouco essa bagunça, da linha 10 à 19!")
escreve ("E ainda posicionar o cursor na linha 10 para escrever de novo.")
tela(1, 10, limpa=True, linhas=(10,19))
escreve("Pronto. Ficou limpinho mas já sugei de novo!")
escreve ("Você sabe o espaço de tela que temos?")
escreve ("Pouco importa. Eu descubro!")
x, y = tela(tamanho=True)
escreve (f"O espaço que temos é de {x} caracteres por {y} linhas. Você sabia?")
escreve ("Eu não. tive que descobrir!")
escreve
escreve ("Não contente, vou alterar o título da janela.")
janela("teste Scriptvox em Python")
escreve
escreve ("Agora vou mostrar todo o meu poder!")
escreve ("Veja toda a minha lista de comandos no menu que vou criar!")
escreve ("Tab volta para o menu dos comandos.")
escreve ("Esc fecha os menus e o programa.")

comandos = Ajuda() # Gerencia menus de ajuda
x = y = 0
while 1:
    tecla, opção = comandos.menu.executa()
    if tecla == ESC: break
    if tecla == TAB: continue
    if x == 0:  x = comandos.menu.tam_x
    if y == 0: y = comandos.menu.tam_y
    if x < 70: # Não permite uso de mais que 80 caracteres para menus na tela
        comandos.params(x, opção)
        este_comando = comandos.menus_comandos[opção]
        x = este_comando["params"].tam_x
        y = max(y, este_comando["params"].tam_y)
        while 1: # permite exploração dos parâmetros
            tecla, opção = este_comando["params"].executa()
            if tecla == ESC: break
            if tecla == TAB: break
            if opção == "doc":
                tela(1, y)
                escreve(este_comando["doc"])

            elif x <= 70:
                if opção.name == "tecla":
                    opção, tecla = este_comando["teclas"].executa()
                elif opção.name in ("cor", "fundo"):
                    opção, tecla = comandos.menus_comandos["cores"].executa()
        if tecla == ESC: break
        if tecla == TAB: continue

escreve ("Mereço palminhas? é só apertar uma tecla se quiser parar de me aplaudir!")
toca ("c:/winvox/som/letravox/Aplauso")
escreve()
escreve ("Infelizmente eu só sei tocar wav, porque uso sintSom. Mas já tá bom. Não?")
termina ("Vou terminar. Espero que tenha gostado. Tchau!")

