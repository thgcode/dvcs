unit dvc_crt;

interface

function ApiKeyPressed(pressionada: PLongInt): LongInt; cdecl;
function ApiReadKey(tecla: PByte): LongInt; cdecl;
function ApiWhereX(x: PLongInt): LongInt; cdecl;
function ApiWhereY(y: PLongInt): LongInt; cdecl;
function ApiClrScr: LongInt; cdecl;
function ApiClrEol: LongInt; cdecl;
function ApiTextColor(cor: LongInt): LongInt; cdecl;
function ApiTextBackground(cor: LongInt): LongInt; cdecl;
function ApiSetWindowTitle(titulo: PAnsiChar): LongInt; cdecl;
function ApiGoToXY(x: LongInt; y: LongInt): LongInt; cdecl;
function ApiReadln(texto: PPAnsiChar): LongInt; cdecl;
function ApiWriteln(texto: PAnsiChar): LongInt; cdecl;
function ApiWrite(texto: PAnsiChar): LongInt; cdecl;
function ApiScreenSize(largura: PLongInt; altura: PLongInt): LongInt; cdecl;

implementation

uses
  dvCrt, dvc_common;

function ApiKeyPressed(pressionada: PLongInt): LongInt; cdecl;
begin
  try
    if (pressionada = nil) then
      Exit(InvalidArgument('keyPressed'));
    pressionada^ := Ord(dvcrt.KeyPressed);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiReadKey(tecla: PByte): LongInt; cdecl;
begin
  try
    if (tecla = nil) then
      Exit(InvalidArgument('readKey'));
    tecla^ := Ord(dvcrt.ReadKey);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiWhereX(x: PLongInt): LongInt; cdecl;
begin
  try
    if (x = nil) then
      Exit(InvalidArgument('whereX'));
    x^ := dvcrt.WhereX;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiWhereY(y: PLongInt): LongInt; cdecl;
begin
  try
    if (y = nil) then
      Exit(InvalidArgument('whereY'));
    y^ := dvcrt.WhereY;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiClrScr: LongInt; cdecl;
begin
  try
    dvcrt.ClrScr;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiClrEol: LongInt; cdecl;
begin
  try
    dvcrt.ClrEol;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiTextColor(cor: LongInt): LongInt; cdecl;
begin
  try
    if (cor < 0) or (cor > High(Byte)) then
      Exit(InvalidArgument('textColor'));
    dvcrt.TextColor(cor);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiTextBackground(cor: LongInt): LongInt; cdecl;
begin
  try
    if (cor < 0) or (cor > High(Byte)) then
      Exit(InvalidArgument('textBackground'));
    dvcrt.TextBackground(cor);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSetWindowTitle(titulo: PAnsiChar): LongInt; cdecl;
begin
  try
    if (titulo = nil) then
      Exit(InvalidArgument('setWindowTitle'));
    dvcrt.SetWindowTitle(DecodeText(titulo));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiGoToXY(x: LongInt; y: LongInt): LongInt; cdecl;
begin
  try
    dvcrt.GotoXY(x, y);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiReadln(texto: PPAnsiChar): LongInt; cdecl;
var
  linha: string;
begin
  try
    if (texto = nil) then
      Exit(InvalidArgument('readln'));
    ReadLn(linha);
    texto^ := EncodeText(linha);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiWriteln(texto: PAnsiChar): LongInt; cdecl;
begin
  try
    if (texto = nil) then
      Exit(InvalidArgument('writeln'));
    WriteLn(DecodeText(texto));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiWrite(texto: PAnsiChar): LongInt; cdecl;
begin
  try
    if (texto = nil) then
      Exit(InvalidArgument('write'));
    Write(DecodeText(texto));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiScreenSize(largura: PLongInt; altura: PLongInt): LongInt; cdecl;
begin
  try
    if (largura = nil) or (altura = nil) then
      Exit(InvalidArgument('screenSize'));
    largura^ := dvcrt.ScreenSize.X;
    altura^ := dvcrt.ScreenSize.Y;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

end.
