
unit wrapdvscript;

interface
procedure register;

implementation

uses dvscript, interp, pyapi, wrappers;

var funcaoExterna: pPyobject;

function scriptRotinaExterna(s: string): string;

var resultado, t, texto: pPyObject;
    utf8: PAnsiChar;
begin
  scriptRotinaExterna := '';
  if (funcaoExterna <> nil) and (funcaoExterna <> Py_None) then
    begin
      texto := converteStringParaOPython(s);
      if texto = nil then exit;
      t := pyTuple_Pack(1, texto);
      py_DecRef(texto);
      if t = nil then exit;
      resultado := pyObject_CallObject(funcaoExterna, t);
      py_DecRef(t);
      if resultado = nil then exit;
      texto := pyUnicode_AsUTF8String(resultado);
      py_DecRef(resultado);
      if texto = nil then exit;
      utf8 := pyBytes_AsString(texto);
      if utf8 <> nil then
        scriptRotinaExterna := converteStringDoPython(utf8);
      py_DecRef(texto);
    end;
end;

function pyExecutaScript(self: pPyobject; args: pPyobject): pPyobject;
cdecl;

var nomeArq, rotulo, ultLinha: pAnsiChar;
  numUltLinha : integer;
  linha: string;
  res: resultado_script;
  ultimoNumero, ultimoTexto, codigo: pPyObject;
  funcao, funcaoAnterior: pPyObject;
begin
  pyExecutaScript := nil;
  if pyArg_ParseTuple(args, 'ssOis', @nomeArq, @rotulo, @funcao, @numUltLinha, @ultLinha) = 0
    then exit;
  linha := converteStringDoPython(ultLinha);
  funcaoAnterior := funcaoExterna;
  funcaoExterna := funcao;
  try
    res := dvScript.execScript(interp.loadScript(converteStringDoPython(nomeArq)),
           converteStringDoPython(rotulo), false, numUltLinha, linha, @scriptRotinaExterna);
  finally
    funcaoExterna := funcaoAnterior;
  end;
  if PyErr_Occurred <> nil then exit;
  ultimoNumero := PyLong_FromLong(numUltLinha);
  ultimoTexto := converteStringParaOPython(linha);
  codigo := PyLong_FromLong(Ord(res));
  try
    if (ultimoNumero <> nil) and (ultimoTexto <> nil) and (codigo <> nil) then
      pyExecutaScript := PyTuple_Pack(3, ultimoNumero, ultimoTexto, codigo);
  finally
    Py_XDecRef(ultimoNumero);
    Py_XDecRef(ultimoTexto);
    Py_XDecRef(codigo);
  end;
end;

function pyScriptCalculaExpressao(self: pPyobject; args: pPyobject): pPyobject;
cdecl;

var res: string;
  s: pAnsiChar;
begin
  pyScriptCalculaExpressao := nil;
  if pyArg_ParseTuple(args, 's', @s) = 0 then exit;
  res := dvscript.calculaExpressao(converteStringDoPython(s));
  pyScriptCalculaExpressao := converteStringParaOPython(res);
end;

var
  methods: packed array[0..2] of PyMethodDef;

procedure register;
begin
  methods[0].name := 'executaScript';
  methods[0].meth := @pyExecutaScript;
  methods[0].flags := METH_VARARGS;
  methods[0].doc := 'Executa um script';

  methods[1].name := 'scriptCalculaExpressao';
  methods[1].meth := @pyScriptCalculaExpressao;
  methods[1].flags := METH_VARARGS;
  methods[1].doc := 'Pega um valor do script';

  methods[2].name := nil;
  methods[2].meth := nil;
  methods[2].flags := 0;
  methods[2].doc := nil;

  copiaFuncoes(@methods[0]);
end;
end.
