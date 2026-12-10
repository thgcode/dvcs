# Testes dos exemplos no Windows

Compile o DVCS e os exemplos com FPC, Zig e JDK 8 ou posterior. Depois execute
a suíte com Python de 64 bits. Os exemplos de fala usam os recursos da instalação
local do Dosvox e precisam de uma sessão do Windows que permita abrir a janela do
programa.

```powershell
.\testes\compilar-exemplos.bat
python .\testes\testar-exemplos.py
```

Se o Zig estiver fora do PATH, passe o caminho de `zig.exe` como argumento do
script de compilação. Para testar também a gravação e remoção de uma chave de teste no
`Dosvox.ini`, execute `python .\testes\testar-exemplos.py --ambiente`.
Para selecionar uma instalação Java específica, use `--java` com o caminho de
`java.exe`.

A suíte identifica a janela `DvWinCrt` pelo PID do exemplo e posta mensagens
`WM_CHAR` nela. Envia Enter no teste de cores, uma senha incorreta seguida
de `123` no teste de senha e Esc para fechar cada formulário. O teste do
ScriptVox roda com o mesmo `olamundo.pro` nas três linguagens. A suíte verifica
se cada processo consegue concluir com código zero.
O teste Java dedicado também confere a conversão de texto e a propagação de
erros lançados pelo callback do ScriptVox.
