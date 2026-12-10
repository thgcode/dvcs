unit dvc_hora;

interface

function ApiFalaDia: LongInt; cdecl;
function ApiFalaHora: LongInt; cdecl;

implementation

uses
  dvHora, dvc_common;

function ApiFalaDia: LongInt; cdecl;
begin
  try
    dvhora.falaDia;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

function ApiFalaHora: LongInt; cdecl;
begin
  try
    dvhora.falaHora;
    Result := ReportSuccess;
  except
    Result := ReportException;
  end;
end;

end.
