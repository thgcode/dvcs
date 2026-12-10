unit dvc_common;

interface

function DecodeText(Text: PAnsiChar): string;
function EncodeText(const Text: string): PAnsiChar;
function ReportSuccess: LongInt;
function InvalidArgument(const FunctionName: string): LongInt;
function ReportError(Code: LongInt; const Message: string): LongInt;
function ReportException: LongInt;
function ApiVersion: LongInt; cdecl;
function ApiLastError: PAnsiChar; cdecl;
procedure ApiFree(Memory: Pointer); cdecl;

implementation

uses
  SysUtils;

const
  AbiVersion = 1;
  InvalidArgumentCode = -1;
  EngineErrorCode = -2;

var
  LastError: UTF8String;

function DecodeText(Text: PAnsiChar): string;
begin
  Result := string(UTF8Decode(UTF8String(Text)));
end;

function EncodeText(const Text: string): PAnsiChar;
var
  Utf8: UTF8String;
begin
  Utf8 := UTF8Encode(UnicodeString(Text));
  GetMem(Result, Length(Utf8) + 1);
  if Utf8 <> '' then
    Move(Utf8[1], Result^, Length(Utf8));
  Result[Length(Utf8)] := #0;
end;

function ReportSuccess: LongInt;
begin
  LastError := '';
  Result := 0;
end;

function InvalidArgument(const FunctionName: string): LongInt;
begin
  Result := ReportError(InvalidArgumentCode, 'Argumento invalido em ' + FunctionName);
end;

function ReportError(Code: LongInt; const Message: string): LongInt;
begin
  LastError := UTF8Encode(UnicodeString(Message));
  Result := Code;
end;

function ReportException: LongInt;
begin
  if ExceptObject is Exception then
    Result := ReportError(EngineErrorCode, Exception(ExceptObject).Message)
  else
    Result := ReportError(EngineErrorCode, 'Erro no DVTradutor');
end;

function ApiVersion: LongInt; cdecl;
begin
  Result := AbiVersion;
end;

function ApiLastError: PAnsiChar; cdecl;
begin
  Result := PAnsiChar(LastError);
end;

procedure ApiFree(Memory: Pointer); cdecl;
begin
  if Memory <> nil then
    FreeMem(Memory);
end;

end.
