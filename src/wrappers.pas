<<<<<<< HEAD
﻿{ DVCS - Funções base para a criação dos wrappers }
=======
{ DVCS - Funções base para a criação dos wrappers }
>>>>>>> 5b849c1b506d0a8a0be2b9d4e130116ff8b5f62d
{ em Novembro/2017 }

unit wrappers;

interface

uses pyapi;

<<<<<<< HEAD
type
=======
type 
>>>>>>> 5b849c1b506d0a8a0be2b9d4e130116ff8b5f62d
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

<<<<<<< HEAD
uses wrapdvcrt, wrapdvform, wrapdvhora, wrapdvwin, wrapdvsapi, sysutils;

const
=======
uses wrapdvarq, wrapdvcrt, wrapdvform, wrapdvhora, wrapdvscript, wrapdvwin, sysutils;

const 
>>>>>>> 5b849c1b506d0a8a0be2b9d4e130116ff8b5f62d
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
<<<<<<< HEAD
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
=======
begin
  converteStringParaOPython := pyUnicode_fromString(@ansiToUTF8(s)[1]);
>>>>>>> 5b849c1b506d0a8a0be2b9d4e130116ff8b5f62d
end;

procedure registerAll;
begin
<<<<<<< HEAD
  wrapdvCrt.register;
  wrapDvForm.register;
  wrapDvHora.register;
wrapdvsapi.register
=======
  wrapdvarq.register;
  wrapdvCrt.register;
  wrapDvForm.register;
  wrapDvHora.register;
  wrapDvScript.register;
>>>>>>> 5b849c1b506d0a8a0be2b9d4e130116ff8b5f62d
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
