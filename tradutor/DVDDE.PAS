{--------------------------------------------------------}
{
{    Comunicação com servidor DDE
{
{    Autor: Jose' Antonio Borges
{
{    Em 10/12/93
{
{--------------------------------------------------------}

unit dvDDE;

interface

uses
  dvcrt, Windows, Messages, SysUtils;

const
  { Mensagens DDE da API do Windows }
  WM_DDE_INITIATE  = WM_USER + 0;
  WM_DDE_TERMINATE = WM_USER + 1;
  WM_DDE_ADVISE    = WM_USER + 2;
  WM_DDE_UNADVISE  = WM_USER + 3;
  WM_DDE_ACK       = WM_USER + 4;
  WM_DDE_DATA      = WM_USER + 5;
  WM_DDE_REQUEST   = WM_USER + 6;
  WM_DDE_POKE     = WM_USER + 7;
  WM_DDE_EXECUTE  = WM_USER + 8;

  { Flags utilizados na estrutura DDE }
  DDE_FACK       = $8000;
  DDE_FBUSY      = $4000;
  DDE_FDEFERUPD  = $4000;
  DDE_FACKREQ    = $8000;
  DDE_FRELEASE   = $4000;
  DDE_FREQUESTED = $1000;
  DDE_FAPPSTATUS = $00FF;
  DDE_FNOTPROCESSED = $0000;

type
  { Estrutura usada por WM_DDE_POKE }
  TDDEPoke = packed record
    bAppReturnCode: Word;
    reserved: Word;
    cfFormat: Word;
    value: array[0..0] of Char;
  end;

var
  hwndServer: HWnd;
  linkEstabelecido: Boolean;
  DDEStatus: Word;

function enviaServidorDDE(servidor, topico, item: string;
  p: PChar): Boolean;

function enviaStringDDE(servidor, topico, item, s: string): Boolean;

implementation

{--------------------------------------------------------}

procedure setLink(serverName, serverTopic: PChar);
var
  appAtom, appTopic: TAtom;
begin
  appAtom := GlobalAddAtom(serverName);
  appTopic := GlobalAddAtom(serverTopic);

  SendMessage(
    HWND_BROADCAST,
    WM_DDE_INITIATE,
    crtWindow,
    MakeLParam(appAtom, appTopic)
  );

  GlobalDeleteAtom(appAtom);
  GlobalDeleteAtom(appTopic);
end;

{--------------------------------------------------------}

procedure closeLink;
begin
  if hwndServer <> 0 then
    PostMessage(
      hwndServer,
      WM_DDE_TERMINATE,
      crtWindow,
      0
    );

  linkEstabelecido := False;
end;

{--------------------------------------------------------}

procedure pokeLink(serverItem, pText: PChar);
var
  hdata: THandle;
  appTopic: TAtom;
  pPokeData: ^TDDEPoke;
  tamanho: Integer;
begin
  tamanho :=
    StrLen(pText) +
    1 +
    SizeOf(TDDEPoke);

  hdata := GlobalAlloc(
    GMEM_MOVEABLE or GMEM_DDESHARE,
    tamanho
  );

  if hdata = 0 then
    Exit;

  pPokeData := GlobalLock(hdata);

  if pPokeData = nil then
  begin
    GlobalFree(hdata);
    Exit;
  end;

  with pPokeData^ do
  begin
    bAppReturnCode := 0;
    reserved := 0;
    cfFormat := CF_TEXT;

    { DDE_FRELEASE }
    { O Delphi antigo usava "dde_Release" aqui. }
    { No FPC/Win32 usamos diretamente o valor da flag. }
    bAppReturnCode := DDE_FRELEASE;

    StrCopy(@value, pText);
  end;

  GlobalUnlock(hdata);

  appTopic := GlobalAddAtom(serverItem);

  PostMessage(
    hwndServer,
    WM_DDE_POKE,
    crtWindow,
    MakeLParam(hdata, appTopic)
  );

  GlobalDeleteAtom(appTopic);
end;

{--------------------------------------------------------}

procedure myWinProc(
  Window: HWnd;
  Message: UINT;
  WParam: WPARAM;
  LParam: LPARAM;
  var resultx: LRESULT
); far;

var
  appAtom, appTopic: TAtom;
  hmem: THandle;

begin
  resultx := 0;

  case Message of

    WM_DDE_ACK:
      begin

        if not linkEstabelecido then
        begin
          appAtom := LoWord(LParam);
          appTopic := HiWord(LParam);

          if appAtom <> 0 then
            GlobalDeleteAtom(appAtom);

          if appTopic <> 0 then
            GlobalDeleteAtom(appTopic);

          hwndServer := WParam;
          linkEstabelecido := True;
        end

        else
        begin
          DDEStatus := LoWord(LParam);
          hmem := HiWord(LParam);

          if hmem <> 0 then
            GlobalFree(hmem);
        end;

        resultx := 1;
      end;

    WM_DDE_TERMINATE:
      begin
        linkEstabelecido := False;
        resultx := 1;
      end;

  end;
end;

{--------------------------------------------------------}

function enviaServidorDDE(
  servidor,
  topico,
  item: string;
  p: PChar
): Boolean;
begin
  alternateWinProc := myWinProc;
  hasAlternateWinProc := True;

  linkEstabelecido := False;

  servidor := servidor + #0;
  topico := topico + #0;
  item := item + #0;

  setLink(
    PChar(@servidor[1]),
    PChar(@topico[1])
  );

  if linkEstabelecido then
  begin
    enviaServidorDDE := True;

    pokeLink(
      PChar(@item[1]),
      p
    );

    closeLink;
  end
  else
    enviaServidorDDE := False;

  hasAlternateWinProc := False;
end;

{--------------------------------------------------------}

function enviaStringDDE(
  servidor,
  topico,
  item,
  s: string
): Boolean;
begin
  alternateWinProc := myWinProc;
  hasAlternateWinProc := True;

  linkEstabelecido := False;

  servidor := servidor + #0;
  topico := topico + #0;
  item := item + #0;

  setLink(
    PChar(@servidor[1]),
    PChar(@topico[1])
  );

  if linkEstabelecido then
  begin
    enviaStringDDE := True;

    s := s + #0;

    pokeLink(
      PChar(@item[1]),
      PChar(@s[1])
    );

    closeLink;
  end
  else
    enviaStringDDE := False;

  hasAlternateWinProc := False;
end;

{--------------------------------------------------------}

end.
