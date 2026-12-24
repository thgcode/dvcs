import time, sv

TELA = (80, 25)  # largura e altura da tela, se o dvcs não informar

def tamanho_tela():
    """Largura e altura da tela (sv.tela(tamanho=True)), ou TELA se o dvcs não informar."""
    try: largura, altura = sv.tela(tamanho=True)
    except Exception: return TELA
    return largura, altura


class Menu:
    """Um painel de menu navegável por teclado (baseado no jogo Partes Únicas e nos menus do Dosvox).
    busca incremental por tecla e fala do item focado.
    Se os itens não cabem na altura da tela, o menu continua em novas colunas e rola para o item focado.
    """
    def __init__(self, x: int= 0, y: int= 0, itens: None | list= None, linhas: None | int= None, largura: None | int= None,
        autoconfirma: bool= False, por_posicao: bool= False, bip: bool= False):
        """Inicializa o menu, podendo inclusive adicionar as coordenadas x, y.
        Os itens também já podem ser informados caso já seja uma lista pronta.
        linhas: itens por coluna. Se omitido, é o que cabe da posição y até o fim da tela.
        largura: caracteres que o menu pode ocupar a partir de x. Se omitido, até o fim da tela.
        autoconfirma: a busca incremental que acha um item só já o confirma, como se tivesse dado Enter.
        por_posicao: numa lista sem números, digitar um número escolhe o item pela posição (1, 2, ...).
        bip: a busca incremental bipa a cada tecla."""
        self.idx = 0
        self.busca = ""
        self.itens = []
        self.tempo_tecla = 0.0
        self.maior = 0  # tamanho do maior item
        self.topo = 0  # primeira coluna visível
        self.confirma = False  # a busca autoconfirmou o item: a próxima tecla lida vira Enter
        self.max_linhas, self.max_largura = linhas, largura
        self.autoconfirma, self.por_posicao, self.bip = autoconfirma, por_posicao, bip
        self.cria(x, y)
        if itens:
            for item in itens:
                self.adiciona(item)

    def cria(self, x, y):
        """Cria um menu na posição especificada."""
        self.x = x
        self.y = self.pos_y = y

    def adiciona(self, item):
        """Adiciona um item ao menu."""
        self.maior = max(self.maior, len(str(item)))
        self.itens.append(item)

    def define(self, itens):
        """Troca todos os itens pela lista informada (a própria lista, não uma cópia: se ela mudar, chame mede())."""
        self.itens = itens
        self.mede()

    def mede(self):
        """Recalcula o tamanho do maior item, para quando a lista de itens mudou por fora."""
        self.maior = max((len(str(i)) for i in self.itens), default=0)

    # --- medidas ---
    @property
    def linhas(self):
        """Itens por coluna."""
        return self.max_linhas or max(1, tamanho_tela()[1] - self.y - 1)

    @property
    def colunas(self):
        """Quantas colunas o menu tem, aparecendo ou não."""
        return -(-len(self.itens) // self.linhas)

    @property
    def largura_coluna(self):
        """Largura de uma coluna: o maior item mais dois espaços."""
        return self.maior + 2

    @property
    def visiveis(self):
        """Quantas colunas aparecem: as que cabem da posição x até o fim da tela (ao menos uma)."""
        largura = self.max_largura or tamanho_tela()[0] - self.x + 1
        cabem = (largura + 2) // self.largura_coluna
        return max(1, min(self.colunas, cabem))

    @property
    def tam_x(self):
        """Coluna onde termina a parte visível do menu."""
        return self.x + self.visiveis * self.largura_coluna - 2 if self.itens else self.x

    @property
    def tam_y(self):
        """Linha onde termina o menu."""
        return self.y + min(len(self.itens), self.linhas)

    # --- tela ---
    def posicao(self, i):
        """Coluna e linha da tela do item i, na parte que está visível."""
        return self.x + (i // self.linhas - self.topo) * self.largura_coluna, self.y + i % self.linhas

    def rola(self) -> bool:
        """Ajusta a primeira coluna visível para o item focado aparecer. Retorna True se ela mudou."""
        antes, coluna = self.topo, self.idx // self.linhas
        if coluna < self.topo: self.topo = coluna
        elif coluna >= self.topo + self.visiveis: self.topo = coluna - self.visiveis + 1
        return self.topo != antes

    def mostra(self):
        """Desenha as colunas visíveis do painel. Os itens são completados com espaços, para a rolagem apagar o que havia antes."""
        self.rola()
        linhas = self.linhas
        self.tam_menu = ((self.x, self.y), (self.tam_x, self.tam_y))
        for col in range(self.topo, self.topo + self.visiveis):
            x = self.x + (col - self.topo) * self.largura_coluna
            for lin in range(min(len(self.itens), linhas)):
                i = col * linhas + lin
                sv.tela(x, self.y + lin)
                sv.escreve(str(self.itens[i]).ljust(self.maior) if i < len(self.itens) else " " * self.maior, mudo=True, quebra=False)
        self.pos_y = self.y + min(len(self.itens), linhas)

    def executa(self) -> tuple[bytes, str]:
        """Exibe o menu e aguarda a escolha do usuário.
        Retorna a tecla e o texto da opção escolhida.
        """
        self.mostra()
        while True:
            sv.tela(*self.posicao(self.idx))
            sv.fala(str(self.itens[self.idx]), espera=False)
            tecla = self.le_tecla()
            if not self.navegar(tecla):
                return tecla, self.itens[self.idx]
            if self.rola(): self.mostra()

    def le_tecla(self):
        """Lê a próxima tecla; se a busca já escolheu sozinha o item (autoconfirma), devolve Enter no lugar."""
        if self.confirma:
            self.confirma = False
            return sv.ENTER
        return sv.le(tecla=True)

    # --- navegação ---
    def navegar(self, tecla) -> bool:
        """Trata uma tecla: move o foco, ou alimenta a busca incremental."""
        n = len(self.itens)
        if n == 0:
            return False

        if tecla == sv.BAIXO:
            if self.idx < n - 1: self.idx += 1
            else: sv.bipa()
        elif tecla == sv.CIMA:
            if self.idx > 0: self.idx -= 1
            else: sv.bipa()
        elif tecla == sv.PAGEUP:
            self.idx = max(0, self.idx - 10)
        elif tecla == sv.PAGEDOWN:
            self.idx = min(n - 1, self.idx + 10)
        elif tecla == sv.ESQUERDA:
            self._coluna(-1)
        elif tecla == sv.DIREITA:
            self._coluna(1)
        elif tecla == sv.HOME:
            self.idx = 0
        elif tecla == sv.END:
            self.idx = n - 1
        else:
            return self._busca_incremental(tecla)
        return True

    def _coluna(self, sentido):
        """Vai para a coluna ao lado, na mesma linha (na última coluna, para o último item). Com uma coluna só, não faz nada."""
        if self.colunas == 1: return
        coluna = self.idx // self.linhas + sentido
        if 0 <= coluna < self.colunas: self.idx = min(len(self.itens) - 1, self.idx + sentido * self.linhas)
        else: sv.bipa()

    def _busca_incremental(self, tecla):
        """Vai para o item que começa com o que foi digitado (letras e números, sem diferenciar maiúsculas e ignorando "_").
        Com autoconfirma, o item único encontrado já é confirmado, como se desse Enter."""
        try:
            char = tecla.decode('ascii')
        except Exception:
            return False
        if not char.isalnum():
            return False

        agora = time.time()
        self.busca = char.lower() if (agora - self.tempo_tecla > 1.0) else self.busca + char.lower()
        self.tempo_tecla = agora
        achados = self._acha(self.busca)
        if achados: self.idx = achados[0]
        if self.bip: sv.bipa()
        if self.autoconfirma and len(achados) == 1:
            self.confirma = True
            self.busca, self.tempo_tecla = "", 0  # a próxima busca recomeça do zero (outro menu)
        return True  # letra digitável: sempre continua no menu, ache ou não

    def _acha(self, busca):
        """Posições dos itens que começam com a busca. Com por_posicao, numa lista sem números, a busca de dígitos é a posição do item."""
        if self.por_posicao and busca.isdigit() and not any(c.isdigit() for v in self.itens for c in str(v)):
            chaves = [str(i + 1) for i in range(len(self.itens))]
        else: chaves = [str(v).replace("_", "").lower() for v in self.itens]
        return [i for i, chave in enumerate(chaves) if chave.startswith(busca)]