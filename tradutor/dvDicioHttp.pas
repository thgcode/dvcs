{-------------------------------------------------------------}
{
{    Consulta centralizada do Dicio e sites derivados
{
{    Autor: Patrick Barboza - patrickbarboza774@gmail.com
{
{   Em Junho/2026
{
{    Baseado na estrutura original de José Antonio Borges e Neno Albernaz
{
{-------------------------------------------------------------}

unit dvDicioHttp;

interface

uses
    Windows,
    dvcrt, dvwin, classes, sysutils, libxmlparser;

function consultaDicioHtml (palavra, enderSite: string): string;
procedure parseDicioHtml (s: string; tagsPagina: TStringList);
procedure montaSaidaDicio (tagsPagina, saida: TStringList);

implementation

{--------------------------------------------------------}
{    Devolve o diretório de instalação do Dosvox
{--------------------------------------------------------}

function pegaDirDosvox: string;
var
    dirDosvox: string;
begin
    dirDosvox := sintAmbiente ('DOSVOX', 'PGMDOSVOX');
    if dirDosvox = '' then
        dirDosvox := 'c:\winvox';
    if dirDosvox[length(dirDosvox)] <> '\' then
        dirDosvox := dirDosvox + '\';
    result := dirDosvox;
end;

{--------------------------------------------------------}
{    Executa o wget e espera o fim do processo
{--------------------------------------------------------}

function executaWget (comando, dirAtual: string): boolean;
var
    zCmd: array [0..8191] of char;
    zDir: array [0..1023] of char;
    StartupInfo: TStartupInfo;
    ProcessInfo: TProcessInformation;
    retorno: cardinal;
begin
    executaWget := false;

    FillChar (StartupInfo, SizeOf (StartupInfo), #0);
    StartupInfo.cb := SizeOf (StartupInfo);
    StartupInfo.dwFlags := STARTF_USESHOWWINDOW;
    StartupInfo.wShowWindow := SW_HIDE;

    StrPCopy (zCmd, comando);
    StrPCopy (zDir, dirAtual);

    FillChar (ProcessInfo, SizeOf (ProcessInfo), #0);

    if not CreateProcess (nil, zCmd, nil, nil, false, CREATE_NO_WINDOW,
                          nil, zDir, StartupInfo, ProcessInfo) then
        exit;

    while WaitForSingleObject (ProcessInfo.hProcess, 50) <> WAIT_OBJECT_0 do
        delay (50);

    GetExitCodeProcess (ProcessInfo.hProcess, retorno);
    CloseHandle (ProcessInfo.hProcess);
    CloseHandle (ProcessInfo.hThread);

    executaWget := retorno = 0;
end;

{--------------------------------------------------------}
{    Baixa o HTML do Dicio ou de um site parceiro
{--------------------------------------------------------}

function consultaDicioHtml (palavra, enderSite: string): string;
var
    tempPath: array [0..MAX_PATH] of char;
    tempArq: array [0..MAX_PATH] of char;
    nomeTemp: string;
    url: string;
    comando: string;
    html: TStringList;
begin
    //IMPORTANTE!
    //Para sites parceiros, consultar e adaptar o parser para variações de página html
    //Este parser foi montado inicialmente para o dicio.com.br
    //Sites parceiros, antonimos.com.br e sinonimos.com.br
    result := '';

    if GetTempPath (SizeOf (tempPath), tempPath) = 0 then
        exit;
    if GetTempFileName (tempPath, 'DIC', 0, tempArq) = 0 then
        exit;

    nomeTemp := string (tempArq);
    url := 'https://' + enderSite + '/' + LowerCase (semAcentos (palavra)) + '/';

    comando := '"' + pegaDirDosvox + 'wget.exe" '
             + '--quiet '
             + '--user-agent="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36" '
             + '--header="Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8" '
             + '--header="Accept-Language: pt-BR,pt;q=0.9,en;q=0.8" '
             + '--header="Accept-Encoding: identity" '
             + '--header="Referer: https://' + enderSite + '/" '
             + '-O ' + '"' + nomeTemp + '"' + ' '
             + '"' + url + '"';

    if not executaWget (comando, pegaDirDosvox) then
        begin
            DeleteFile (nomeTemp);
            exit;
        end;

    html := TStringList.Create;
    try
        html.LoadFromFile (nomeTemp);
        result := html.Text;
    finally
        html.Free;
        DeleteFile (nomeTemp);
    end;
end;

{--------------------------------------------------------}
{    Converte o HTML em tags para processamento
{--------------------------------------------------------}

procedure parseDicioHtml (s: string; tagsPagina: TStringList);
var
    parser: TXmlParser;
    tagCompilada: string;
    i: integer;
    ignoraConteudo: boolean;
    nomeTag: string;
begin
    tagsPagina.Clear;
    if s = '' then exit;

    parser := tXmlParser.create;
    try
        parser.normalize := true;   // compacta espaços em branco
        parser.loadFromBuffer(@s[1]);
        ignoraConteudo := false;

        while parser.scan do
            begin
                case parser.curpartType of
                    ptcomment, ptpi: ;

                    ptendtag:
                        begin
                            nomeTag := AnsiLowerCase (parser.CurName);
                            if (nomeTag = 'style') or
                               (nomeTag = 'script') or
                               (nomeTag = 'noscript') then
                                ignoraConteudo := false;
                        end;

                    ptstarttag, ptemptytag:
                        begin
                            nomeTag := AnsiLowerCase (parser.CurName);
                            if (nomeTag = 'style') or
                               (nomeTag = 'script') or
                               (nomeTag = 'noscript') then
                                ignoraConteudo := true
                            else
                                begin
                                    tagCompilada := 'TAG='+parser.CurName+'|';
                                    for i := 0 to Parser.CurAttr.Count-1 do
                                        begin
                                            tagCompilada := tagCompilada + Parser.CurAttr.Name (i) + '=' +
                                                                  Parser.CurAttr.Value (i)+'|';
                                        end;
                                    tagsPagina.add(tagCompilada);
                                end;
                        end;

                    ptcontent:
                        if not ignoraConteudo then
                            begin
                                tagCompilada := 'T='+parser.curcontent+'|';
                                tagsPagina.add(tagCompilada);
                            end;
                end;
            end;
    finally
        parser.Free;
    end;
end;

{--------------------------------------------------------}
{    Monta a saida final para fala e tela
{--------------------------------------------------------}

procedure montaSaidaDicio (tagsPagina, saida: TStringList);
var
    acumulado: string;

    function busca (i: integer; tag: string): integer;
    var j: integer;
    begin
        for j := i to tagsPagina.Count-1 do
            if pos (tag, tagsPagina[j]) = 1 then break;
        result := j;
    end;

    function pegaTag (i: integer): string;
    begin
        result := copy (tagsPagina[i], pos('=', tagsPagina[i])+1, 999);
        delete (result, length(result), 1);
    end;

    procedure descarrega;
    begin
        saida.add (trim (acumulado));
        acumulado := '';
    end;

    procedure reduzBrancos;
    var i: integer;
    begin
        while (saida.Count > 0) and (saida[0] = '') do
            saida.Delete(0);
        for i := saida.Count-2 downto 1 do
            if (saida[i] = '') and (saida[i-1] = '') then
                saida.delete (i);
    end;

var i: integer;
begin
    saida.Clear;
    i := 0;
    acumulado := '';
    i := busca (i, 'TAG=h2|');
    if i < 0 then exit;

    while (i < tagsPagina.count) and
          (pos ('TAG=div|class=sg-feedback', tagsPagina[i]) <> 1) do
        begin
             if pos ('TAG=h2|', tagsPagina[i]) = 1 then
                 begin
                     descarrega;
                     descarrega;
                     acumulado := acumulado + '**';
                 end
             else
             if pos ('TAG=h3|', tagsPagina[i]) = 1 then
                 begin
                     descarrega;
                     acumulado := acumulado + '*';
                 end
             else
             if pos('TAG=span|class=', tagsPagina[i]) = 1 then
                 begin
                     descarrega;
                     acumulado := acumulado + '+';
                 end
             else
             if (tagsPagina[i] = 'TAG=br|') or
                (tagsPagina[i] = 'TAG=li|') or
                (tagsPagina[i] = 'TAG=span|') or
                (pos ('TAG=div', tagsPagina[i]) = 1) or
                (pos ('TAG=p', tagsPagina[i]) = 1) then
                    descarrega
             else
             if (pos ('TAG=a|', tagsPagina[i]) = 1) or
                (tagsPagina[i] = 'TAG=strong|') or
                (tagsPagina[i] = 'TAG=i|') or
                (tagsPagina[i] = 'TAG=b|') then
                 acumulado := acumulado + ' '
             else
             if pos('T=', tagsPagina[i]) = 1 then
                 acumulado := acumulado + pegaTag(i);

            i := i + 1;
        end;
    descarrega;

    reduzBrancos;
end;

end.
