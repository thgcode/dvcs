unit dvc_win;

interface

function SpeechInitialized: Boolean;

function ApiSintReadln(texto: PPAnsiChar): LongInt; cdecl;
function ApiSintWrite(texto: PAnsiChar): LongInt; cdecl;
function ApiSintWriteln(texto: PAnsiChar): LongInt; cdecl;
function ApiSintFalando(falando: PLongInt): LongInt; cdecl;
function ApiSintSoletra(texto: PAnsiChar): LongInt; cdecl;
function ApiSintSom(arquivo: PAnsiChar): LongInt; cdecl;
function ApiSintPara: LongInt; cdecl;
function ApiSintCut: LongInt; cdecl;
function ApiSintBip: LongInt; cdecl;
function ApiSintClek: LongInt; cdecl;
function ApiSintAmbiente(secao: PAnsiChar; item: PAnsiChar; valor: PPAnsiChar): LongInt; cdecl;
function ApiSintReadKey(tecla: PByte): LongInt; cdecl;
function ApiSintInic(velocidade: LongInt; dir_sons: PAnsiChar): LongInt; cdecl;
function ApiSintFim: LongInt; cdecl;
function ApiExisteArqSom(arquivo: PAnsiChar; existe: PLongInt): LongInt; cdecl;
function ApiSintReinic(velocidade: LongInt; usa_sapi: LongInt; tipo: LongInt; voz: LongInt;
  velocidade_sapi: LongInt; tom: LongInt): LongInt; cdecl;
function ApiSintetiza(texto: PAnsiChar): LongInt; cdecl;
function ApiExecutaArquivo(arquivo: PAnsiChar): LongInt; cdecl;
function ApiSintEdita(campo: PAnsiChar; x: LongInt; y: LongInt; tamanho: LongInt; altera: LongInt;
  texto: PPAnsiChar; tecla: PByte): LongInt; cdecl;
function ApiWaitMessage: LongInt; cdecl;
function ApiSintSenha(texto: PPAnsiChar): LongInt; cdecl;
function ApiSintGravaAmbiente(secao: PAnsiChar; item: PAnsiChar; valor: PAnsiChar): LongInt; cdecl;
function ApiSintRemoveAmbiente(secao: PAnsiChar; item: PAnsiChar): LongInt; cdecl;
function ApiSAPIPresente(presente: PLongInt): LongInt; cdecl;
function ApiLeitorDeTela: LongInt; cdecl;
function ApiSintFalapont(configurar, ativada: PLongInt): LongInt; cdecl;
function ApiDvcsLeTecla(falar: LongInt; teclas: PByte; tamanho: PLongInt): LongInt; cdecl;

implementation

uses
  Windows, dvWin, videovox, dvc_common, dvc_crt;

var
  SintIniciada: Boolean;

function SpeechInitialized: Boolean;
begin
  Result := SintIniciada;
end;

function ApiSintReadln(texto: PPAnsiChar): LongInt; cdecl;
var
  linha: string;
begin
  try
    if (texto = nil) then
      Exit(InvalidArgument('sintReadln'));
    dvwin.sintReadln(linha);
    texto^ := EncodeText(linha);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintWrite(texto: PAnsiChar): LongInt; cdecl;
begin
  try
    if (texto = nil) then
      Exit(InvalidArgument('sintWrite'));
    dvwin.sintWrite(DecodeText(texto));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintWriteln(texto: PAnsiChar): LongInt; cdecl;
begin
  try
    if (texto = nil) then
      Exit(InvalidArgument('sintWriteln'));
    dvwin.sintWriteln(DecodeText(texto));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintFalando(falando: PLongInt): LongInt; cdecl;
begin
  try
    if (falando = nil) then
      Exit(InvalidArgument('sintFalando'));
    falando^ := Ord(dvwin.sintFalando);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintSoletra(texto: PAnsiChar): LongInt; cdecl;
begin
  try
    if (texto = nil) then
      Exit(InvalidArgument('sintSoletra'));
    dvwin.sintSoletra(DecodeText(texto));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintSom(arquivo: PAnsiChar): LongInt; cdecl;
begin
  try
    if (arquivo = nil) then
      Exit(InvalidArgument('sintSom'));
    dvwin.sintSom(DecodeText(arquivo));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintPara: LongInt; cdecl;
begin
  try
    dvwin.sintPara;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintCut: LongInt; cdecl;
begin
  try
    dvwin.sintCut;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintBip: LongInt; cdecl;
begin
  try
    dvwin.sintBip;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintClek: LongInt; cdecl;
begin
  try
    dvwin.sintClek;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintAmbiente(secao: PAnsiChar; item: PAnsiChar; valor: PPAnsiChar): LongInt; cdecl;
begin
  try
    if (secao = nil) or (item = nil) or (valor = nil) then
      Exit(InvalidArgument('sintAmbiente'));
    valor^ := EncodeText(dvwin.sintAmbiente(DecodeText(secao), DecodeText(item)));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintReadKey(tecla: PByte): LongInt; cdecl;
begin
  try
    if (tecla = nil) then
      Exit(InvalidArgument('sintReadKey'));
    tecla^ := Ord(dvwin.sintReadKey);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintInic(velocidade: LongInt; dir_sons: PAnsiChar): LongInt; cdecl;
begin
  try
    if (dir_sons = nil) then
      Exit(InvalidArgument('sintInic'));
    if not SintIniciada then
    begin
      dvwin.sintInic(velocidade, DecodeText(dir_sons));
      SintIniciada := True;
    end;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintFim: LongInt; cdecl;
begin
  try
    if SintIniciada then
    begin
      dvwin.sintFim;
      SintIniciada := False;
    end;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiExisteArqSom(arquivo: PAnsiChar; existe: PLongInt): LongInt; cdecl;
begin
  try
    if (arquivo = nil) or (existe = nil) then
      Exit(InvalidArgument('existeArqSom'));
    existe^ := Ord(dvwin.existeArqSom(DecodeText(arquivo)));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintReinic(velocidade: LongInt; usa_sapi: LongInt; tipo: LongInt; voz: LongInt;
  velocidade_sapi: LongInt; tom: LongInt): LongInt; cdecl;
begin
  try
    dvwin.sintReinic(velocidade, usa_sapi <> 0, tipo, voz, velocidade_sapi, tom);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintetiza(texto: PAnsiChar): LongInt; cdecl;
begin
  try
    if (texto = nil) then
      Exit(InvalidArgument('Sintetiza'));
    dvwin.sintetiza(DecodeText(texto));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiExecutaArquivo(arquivo: PAnsiChar): LongInt; cdecl;
begin
  try
    if (arquivo = nil) then
      Exit(InvalidArgument('executaArquivo'));
    dvwin.executaArquivo(DecodeText(arquivo));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintEdita(campo: PAnsiChar; x: LongInt; y: LongInt; tamanho: LongInt; altera: LongInt;
  texto: PPAnsiChar; tecla: PByte): LongInt; cdecl;
var
  linha: string;
begin
  try
    if (campo = nil) or (texto = nil) or (tecla = nil) or (tamanho < 0) then
      Exit(InvalidArgument('sintEdita'));
    linha := DecodeText(campo);
    tecla^ := Ord(dvwin.sintEdita(linha, x, y, tamanho, altera > 0));
    texto^ := EncodeText(linha);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiWaitMessage: LongInt; cdecl;
begin
  try
    Windows.WaitMessage;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintSenha(texto: PPAnsiChar): LongInt; cdecl;
var
  linha: string;
begin
  try
    if (texto = nil) then
      Exit(InvalidArgument('sintSenha'));
    dvwin.sintSenha(linha);
    texto^ := EncodeText(linha);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintGravaAmbiente(secao: PAnsiChar; item: PAnsiChar; valor: PAnsiChar): LongInt; cdecl;
begin
  try
    if (secao = nil) or (item = nil) or (valor = nil) then
      Exit(InvalidArgument('sintGravaAmbiente'));
    dvwin.sintGravaAmbiente(DecodeText(secao), DecodeText(item), DecodeText(valor));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintRemoveAmbiente(secao: PAnsiChar; item: PAnsiChar): LongInt; cdecl;
begin
  try
    if (secao = nil) or (item = nil) then
      Exit(InvalidArgument('sintRemoveAmbiente'));
    dvwin.sintRemoveAmbiente(DecodeText(secao), DecodeText(item));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSAPIPresente(presente: PLongInt): LongInt; cdecl;
begin
  try
    if (presente = nil) then
      Exit(InvalidArgument('SAPIPresente'));
    presente^ := Ord(dvwin.SAPIPresente);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiLeitorDeTela: LongInt; cdecl;
begin
  try
    videovox.leitorDeTela;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiSintFalapont(configurar, ativada: PLongInt): LongInt; cdecl;
begin
  try
    if (configurar = nil) and (ativada = nil) then
      Exit(InvalidArgument('sintFalapont'));
    if configurar <> nil then
      dvwin.sintFalaPont := configurar^ > 0;
    if ativada <> nil then
      ativada^ := Ord(dvwin.sintFalaPont);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiDvcsLeTecla(falar: LongInt; teclas: PByte; tamanho: PLongInt): LongInt; cdecl;
begin
  if (teclas = nil) or (tamanho = nil) then
    Exit(InvalidArgument('dvcsLeTecla'));

  if falar <> 0 then
    Result := ApiSintReadKey(teclas)
  else
    Result := ApiReadKey(teclas);
  if Result <> 0 then
    Exit;

  if teclas^ <> 0 then
  begin
    tamanho^ := 1;
    Exit;
  end;

  Inc(teclas);
  Result := ApiReadKey(teclas);
  if Result = 0 then
    tamanho^ := 2;
end;

end.
