from sv import escreve, fala, le, termina

sv.inicia()
fala("Qual é o seu nome?")
nome = le()

fala(f"Olá, {nome}! O que você gostaria de fazer hoje?")
resposta = le()

escreve(f"Você respondeu: {resposta}")
termina(f"Até mais, {nome}!")

