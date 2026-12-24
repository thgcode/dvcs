{ DVCS - Funções base para a criação dos wrappers }
{ em Novembro/2017 }

unit wrappers;

interface

uses pyapi;

type
  tfuncaoString = procedure (s: string);

var dvcs: pyModuleDef;

function retornaBool(valor: boolean): pPyobject;
function pegaStringGenerica(self_: pPyObject; args: ppYobject; func: tFuncaoString): pPyObject;
cdecl;
function converteStringDoPython(s: pAnsiChar): string;
function converteStringparaOPython(s: string): pPyObject;
procedure registerAll;
procedure copiaFuncoes(funcs: pPyMethodDef);
// TODO criar um módulo específico para cada unit do Dosvox e retirar essa função

implementation

uses wrapdvcrt, wrapdvform, wrapdvhora, wrapdvwin, wrapdvsapi, sysutils;

const
  MAX_FUNCOES = 100;

var cont: integer;
  metodos: packed array[0..MAX_FUNCOES] of PyMethodDef;

function retornaBool(valor: boolean): pPyobject;
begin
  if valor then
    begin
      py_IncRef(Py_True);
      retornaBool := Py_True;
    end
  else
    begin
      Py_IncRef(Py_False);
      retornaBool := Py_False;
    end;
end;

function pegaStringGenerica(self_: pPyObject; args: ppYobject; func: tFuncaoString): pPyObject;
cdecl;

var s: pAnsiChar;
begin
  pegaStringGenerica := nil;
  if PyArg_ParseTuple(Args, 's', @s) = 0 then exit;
  func(converteStringDoPython(s));
  py_IncRef(py_none);
  pegaStringGenerica := Py_None;
end;

function converteStringDoPython(s: pAnsiChar): string;
begin
  converteStringDoPython := UTF8ToAnsi(strPas(s));
end;

function converteStringparaOPython(s: string): pPyObject;
var
  u: string;
begin
  { PChar(u) trata string vazia corretamente (aponta pra um terminador
    nulo valido); @u[1] nao -- indexar [1] numa string de tamanho 0 e
    acesso invalido a memoria. Isso quebrava sintReadln()/le() sempre
    que o usuario so apertava Enter (string vazia), inclusive no fim
    natural da leitura de lista (que termina com uma linha vazia). }
  u := ansiToUTF8(s);
  converteStringParaOPython := pyUnicode_fromString(PChar(u));
end;

procedure registerAll;
begin
  wrapdvCrt.register;
  wrapDvForm.register;
  wrapDvHora.register;
wrapdvsapi.register
  wrapdvWin.register;

  with dvcs do
    begin
      m_name := 'dvcs';
      m_doc := 'Módulo que contém as funções internas do tradutor do Dosvox';
      m_size := -1;
      m_methods := @metodos[0];
    end;
end;

procedure copiaFuncoes(funcs: pPyMethodDef);

var m: pPyMethodDef;
begin
  m := funcs;
  while m^.name <> nil do
    begin
      with metodos[cont] do
        begin
          name := m^.name;
          meth := m^.meth;
          flags := m^.flags;
          doc := m^.doc;
        end;
      inc(m);
      inc(cont);
    end;
end;
end.
