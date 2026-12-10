unit dvc_arq;

interface

function ApiObtemNomeArq(altura: LongInt; texto: PPAnsiChar): LongInt; cdecl;

implementation

uses
  dvArq, dvc_common;

function ApiObtemNomeArq(altura: LongInt; texto: PPAnsiChar): LongInt; cdecl;
begin
  try
    if (texto = nil) then
      Exit(InvalidArgument('obtemNomeArq'));
    texto^ := EncodeText(dvarq.obtemNomeArq(altura));
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

end.
