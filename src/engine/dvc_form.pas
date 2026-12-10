unit dvc_form;

interface

function ApiPopupMenuCria(x: LongInt; y: LongInt; tamanho: LongInt; opcoes_visiveis: LongInt;
  cor_fundo: LongInt): LongInt; cdecl;
function ApiPopupMenuAdiciona(som: PAnsiChar; nome: PAnsiChar): LongInt; cdecl;
function ApiPopupMenuSeleciona(opcao: PLongInt): LongInt; cdecl;
function ApiFormCria: LongInt; cdecl;
function ApiFormCampo(som: PAnsiChar; nome: PAnsiChar; padrao: PAnsiChar; tamanho: LongInt): LongInt; cdecl;
function ApiFormEdita(altera: LongInt; tecla: PByte): LongInt; cdecl;
function ApiFormContagem(contagem: PLongInt): LongInt; cdecl;
function ApiFormValor(indice: LongInt; nome: PPAnsiChar; valor: PPAnsiChar): LongInt; cdecl;

implementation

uses
  SysUtils, dvForm, dvc_common;

const
  MaxCampos = 100;

type
  PCampo = ^TCampo;
  TCampo = record
    Nome: string;
    Valor: ShortString;
  end;

var
  Campos: array[0..MaxCampos-1] of TCampo;
  ContagemCampos: Integer;

function ApiPopupMenuCria(x: LongInt; y: LongInt; tamanho: LongInt; opcoes_visiveis: LongInt;
  cor_fundo: LongInt): LongInt; cdecl;
begin
  try
    dvform.popupMenuCria(x, y, tamanho, opcoes_visiveis, cor_fundo);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiPopupMenuAdiciona(som: PAnsiChar; nome: PAnsiChar): LongInt; cdecl;
begin
  try
    if (som = nil) or (nome = nil) then
      Exit(InvalidArgument('popupMenuAdiciona'));
    dvform.popupMenuAdiciona(DecodeText(som), DecodeText(nome));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiPopupMenuSeleciona(opcao: PLongInt): LongInt; cdecl;
begin
  try
    if (opcao = nil) then
      Exit(InvalidArgument('popupMenuSeleciona'));
    opcao^ := dvform.popupMenuSeleciona;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiFormCria: LongInt; cdecl;
var
  i: Integer;
begin
  try
    dvform.formCria;
    for i := 0 to ContagemCampos - 1 do
      Campos[i].Nome := '';
    ContagemCampos := 0;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiFormCampo(som: PAnsiChar; nome: PAnsiChar; padrao: PAnsiChar; tamanho: LongInt): LongInt; cdecl;
var
  CampoAtual: PCampo;
begin
  try
    if (som = nil) or (nome = nil) or (padrao = nil) or (tamanho < 0) or
      (tamanho > High(Byte)) then
      Exit(InvalidArgument('formCampo'));
    if ContagemCampos >= MaxCampos then
      raise Exception.Create('Limite de campos do formulario atingido');
    CampoAtual := @Campos[ContagemCampos];
    CampoAtual^.Nome := DecodeText(nome);
    CampoAtual^.Valor := DecodeText(padrao);
    dvform.formCampo(DecodeText(som), CampoAtual^.Nome, CampoAtual^.Valor, tamanho);
    Inc(ContagemCampos);
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiFormEdita(altera: LongInt; tecla: PByte): LongInt; cdecl;
begin
  try
    if (tecla = nil) then
      Exit(InvalidArgument('formEdita'));
    tecla^ := Ord(dvform.formEdita(altera > 0));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiFormContagem(contagem: PLongInt): LongInt; cdecl;
begin
  try
    if (contagem = nil) then
      Exit(InvalidArgument('formContagem'));
    contagem^ := ContagemCampos;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiFormValor(indice: LongInt; nome: PPAnsiChar; valor: PPAnsiChar): LongInt; cdecl;
var
  NomeCampo: PAnsiChar;
begin
  try
    if (nome = nil) or (valor = nil) or (indice < 0) or (nome = valor) then
      Exit(InvalidArgument('formValor'));
    if indice >= ContagemCampos then
      raise Exception.Create('Indice de campo fora do formulario');
    NomeCampo := EncodeText(Campos[indice].Nome);
    try
      valor^ := EncodeText(Campos[indice].Valor);
    except
      FreeMem(NomeCampo);
      raise;
    end;
    nome^ := NomeCampo;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

end.
