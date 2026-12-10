unit dvc_script;

interface

type
  TScriptCallback = function(Mensagem: PAnsiChar; Contexto: Pointer;
    Resposta: PPAnsiChar): LongInt; cdecl;

function ApiScriptCalculaExpressao(expressao: PAnsiChar; texto: PPAnsiChar): LongInt; cdecl;
function ApiExecutaScript(arquivo: PAnsiChar; rotulo: PAnsiChar; callback: TScriptCallback;
  contexto: Pointer; numero_linha: PLongInt; ultima_linha: PPAnsiChar;
  resultado_script: PLongInt): LongInt; cdecl;
function ApiDvcsExecutaScript(arquivo: PAnsiChar; callback: TScriptCallback;
  contexto: Pointer; numero_linha: PLongInt; ultima_linha: PPAnsiChar;
  resultado_script: PLongInt): LongInt; cdecl;

implementation

uses
  dvScript, interp, low, dvc_common, dvc_win;

const
  CallbackErrorCode = -3;

type
  PScriptInvocation = ^TScriptInvocation;
  TScriptInvocation = record
    Callback: TScriptCallback;
    Context: Pointer;
    Failed: Boolean;
  end;

var
  ScriptInvocation: PScriptInvocation;

function RunScriptCallback(Message: string): string;
var
  Utf8: UTF8String;
  Response: PAnsiChar;
begin
  Result := '';
  if (ScriptInvocation = nil) or ScriptInvocation^.Failed or
    not Assigned(ScriptInvocation^.Callback) then
    Exit;
  Utf8 := UTF8Encode(UnicodeString(Message));
  Response := nil;
  ScriptInvocation^.Failed :=
    ScriptInvocation^.Callback(PAnsiChar(Utf8), ScriptInvocation^.Context, @Response) <> 0;
  if not ScriptInvocation^.Failed and (Response <> nil) then
    Result := DecodeText(Response);
end;

function ApiScriptCalculaExpressao(expressao: PAnsiChar; texto: PPAnsiChar): LongInt; cdecl;
begin
  try
    if (expressao = nil) or (texto = nil) then
      Exit(InvalidArgument('scriptCalculaExpressao'));
    texto^ := EncodeText(dvscript.calculaExpressao(DecodeText(expressao)));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiExecutaScript(arquivo: PAnsiChar; rotulo: PAnsiChar; callback: TScriptCallback;
  contexto: Pointer; numero_linha: PLongInt; ultima_linha: PPAnsiChar;
  resultado_script: PLongInt): LongInt; cdecl;
var
  Invocation: TScriptInvocation;
  Previous: PScriptInvocation;
  LineNumber: Integer;
  LastLine: string;
  PreviousVerbose: Boolean;
begin
  try
    if (arquivo = nil) or (rotulo = nil) or (numero_linha = nil) or
      (ultima_linha = nil) or (resultado_script = nil) or
      (numero_linha = resultado_script) then
      Exit(InvalidArgument('executaScript'));
    Invocation.Callback := callback;
    Invocation.Context := contexto;
    Invocation.Failed := False;
    Previous := ScriptInvocation;
    PreviousVerbose := low.verbose;
    ScriptInvocation := @Invocation;
    if not SpeechInitialized then
      low.verbose := False;
    try
      resultado_script^ := Ord(dvscript.execScript(interp.loadScript(DecodeText(arquivo)),
        DecodeText(rotulo), False, LineNumber, LastLine, @RunScriptCallback));
    finally
      low.verbose := PreviousVerbose;
      ScriptInvocation := Previous;
    end;
    if Invocation.Failed then
      Exit(ReportError(CallbackErrorCode, 'O callback do ScriptVox retornou um erro'));
    numero_linha^ := LineNumber;
    ultima_linha^ := EncodeText(LastLine);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiDvcsExecutaScript(arquivo: PAnsiChar; callback: TScriptCallback;
  contexto: Pointer; numero_linha: PLongInt; ultima_linha: PPAnsiChar;
  resultado_script: PLongInt): LongInt; cdecl;
const
  EmptyLabel: array[0..0] of AnsiChar = (#0);
begin
  Result := ApiExecutaScript(arquivo, @EmptyLabel[0], callback, contexto,
    numero_linha, ultima_linha, resultado_script);
end;

end.
