unit wrapdvsapi;

interface
procedure register;

implementation

uses dvsapi, dvsapglb, pyapi, wrappers;

function pySapiNumVozes(self: pPyObject): pPyObject;
cdecl;
begin
  pySapiNumVozes := pyLong_fromLong(sapiNumVozes);
end;

function pySapiInfo(self: pPyObject; args: pPyObject): pPyObject;
cdecl;
var
  nvoz: integer;
  info: TInfoSAPI;
begin
  pySapiInfo := nil;
  if PyArg_ParseTuple(args, 'i', @nvoz) = 0 then exit;
  sapiInfo(nvoz, info);
  pySapiInfo := converteStringparaOPython(info.nomeVoz);
end;

var
  Methods: array[0..2] of PyMethodDef;

procedure register;
begin
  Methods[0].name := 'sapiNumVozes';
  Methods[0].meth := @pySapiNumVozes;
  Methods[0].flags := METH_NOARGS;
  Methods[0].doc := 'Retorna a quantidade de vozes SAPI disponíveis';
  Methods[1].name := 'sapiInfo';
  Methods[1].meth := @pySapiInfo;
  Methods[1].flags := METH_VARARGS;
  Methods[1].doc := 'Retorna o nome da voz SAPI pelo índice';
  Methods[2].name := nil;
  Methods[2].meth := nil;
  Methods[2].flags := 0;
  Methods[2].doc := nil;
  copiaFuncoes(@Methods[0]);
end;

end.

