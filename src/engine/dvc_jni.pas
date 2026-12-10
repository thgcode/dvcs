unit dvc_jni;

interface

uses
  jni;

function JniOnLoad(Vm: PJavaVM; Reserved: Pointer): jint; stdcall;

implementation

uses
  SysUtils, dvc_common, dvc_arq, dvc_crt, dvc_form, dvc_hora, dvc_script, dvc_win;

procedure ThrowAscii(Env: PJNIEnv; ClassName, Message: PAnsiChar);
var
  Cls: jclass;
begin
  if Env^^.ExceptionCheck(Env) <> 0 then Exit;
  Cls := Env^^.FindClass(Env, ClassName);
  if Cls = nil then Exit;
  Env^^.ThrowNew(Env, Cls, Message);
  Env^^.DeleteLocalRef(Env, Cls);
end;

function ReadText(Env: PJNIEnv; Source: jstring; out Utf8: UTF8String): Boolean;
var
  Chars: PJChar;
  Count: jsize;
  IsCopy: jboolean;
  Text: UnicodeString;
begin
  Result := False;
  if Source = nil then
  begin
    ThrowAscii(Env, 'java/lang/NullPointerException', 'O DVCS espera uma string');
    Exit;
  end;
  Count := Env^^.GetStringLength(Env, Source);
  Chars := Env^^.GetStringChars(Env, Source, IsCopy);
  if Chars = nil then Exit;
  try
    try
      SetString(Text, PWideChar(Chars), Count);
    finally
      Env^^.ReleaseStringChars(Env, Source, Chars);
    end;
    if Pos(#0, Text) <> 0 then
    begin
      ThrowAscii(Env, 'java/lang/IllegalArgumentException', 'O texto nao pode conter NUL');
      Exit;
    end;
    Utf8 := UTF8Encode(Text);
    Result := True;
  except
    ThrowAscii(Env, 'java/lang/IllegalStateException', 'Falha ao converter texto para UTF-8');
  end;
end;

function JavaText(Env: PJNIEnv; Utf8: PAnsiChar): jstring;
var
  Text: UnicodeString;
  Empty: jchar;
begin
  Result := nil;
  try
    Text := UTF8Decode(UTF8String(Utf8));
    if Length(Text) = 0 then
    begin
      Empty := 0;
      Result := Env^^.NewString(Env, @Empty, 0);
    end
    else
      Result := Env^^.NewString(Env, PJChar(PWideChar(Text)), Length(Text));
  except
    ThrowAscii(Env, 'java/lang/IllegalStateException', 'Falha ao converter texto UTF-8');
  end;
end;

function ConsumeText(Env: PJNIEnv; Utf8: PAnsiChar): jstring;
begin
  try
    Result := JavaText(Env, Utf8);
  finally
    ApiFree(Utf8);
  end;
end;

function JavaObject(Env: PJNIEnv; ClassName, Signature: PAnsiChar;
  const Args: array of jvalue): jobject;
var
  Cls: jclass;
  ConstructorId: jmethodID;
begin
  Result := nil;
  Cls := Env^^.FindClass(Env, ClassName);
  if Cls = nil then Exit;
  try
    ConstructorId := Env^^.GetMethodID(Env, Cls, '<init>', Signature);
    if ConstructorId <> nil then
      Result := Env^^.NewObjectA(Env, Cls, ConstructorId, @Args[0]);
  finally
    Env^^.DeleteLocalRef(Env, Cls);
  end;
end;

function CheckStatus(Env: PJNIEnv; Status: LongInt): Boolean;
var
  Message: UTF8String;
  Args: array[0..0] of jvalue;
  Error: jobject;
begin
  Result := Status = 0;
  if Result or (Env^^.ExceptionCheck(Env) <> 0) then Exit;
  try
    Message := UTF8String('DVCS (' + IntToStr(Status) + ') ') + UTF8String(ApiLastError);
    Args[0].l := JavaText(Env, PAnsiChar(Message));
    if Args[0].l = nil then Exit;
    try
      Error := JavaObject(Env, 'java/lang/IllegalStateException', '(Ljava/lang/String;)V', Args);
      if Error <> nil then
      begin
        Env^^.Throw(Env, Error);
        Env^^.DeleteLocalRef(Env, Error);
      end;
    finally
      Env^^.DeleteLocalRef(Env, Args[0].l);
    end;
  except
    ThrowAscii(Env, 'java/lang/IllegalStateException', 'Erro na API do DVCS');
  end;
end;

function JniObtemNomeArq(Env: PJNIEnv; Cls: jclass; dy: jint): jstring; stdcall;
var
  Value: PAnsiChar;
begin
  Result := nil;
  if CheckStatus(Env, ApiObtemNomeArq(dy, @Value)) then
    Result := ConsumeText(Env, Value);
end;

function JniKeyPressed(Env: PJNIEnv; Cls: jclass): jboolean; stdcall;
var
  Value: LongInt;
begin
  Result := 0;
  if CheckStatus(Env, ApiKeyPressed(@Value)) then
    Result := Ord(Value <> 0);
end;

function JniReadKey(Env: PJNIEnv; Cls: jclass): jbyte; stdcall;
var
  Value: Byte;
begin
  Result := 0;
  if CheckStatus(Env, ApiReadKey(@Value)) then
    Result := jbyte(Value);
end;

function JniWhereX(Env: PJNIEnv; Cls: jclass): jint; stdcall;
var
  Value: LongInt;
begin
  Result := 0;
  if CheckStatus(Env, ApiWhereX(@Value)) then
    Result := Value;
end;

function JniWhereY(Env: PJNIEnv; Cls: jclass): jint; stdcall;
var
  Value: LongInt;
begin
  Result := 0;
  if CheckStatus(Env, ApiWhereY(@Value)) then
    Result := Value;
end;

procedure JniClrScr(Env: PJNIEnv; Cls: jclass); stdcall;
begin
  CheckStatus(Env, ApiClrScr);
end;

procedure JniClrEol(Env: PJNIEnv; Cls: jclass); stdcall;
begin
  CheckStatus(Env, ApiClrEol);
end;

procedure JniTextColor(Env: PJNIEnv; Cls: jclass; cor: jint); stdcall;
begin
  CheckStatus(Env, ApiTextColor(cor));
end;

procedure JniTextBackground(Env: PJNIEnv; Cls: jclass; fundo: jint); stdcall;
begin
  CheckStatus(Env, ApiTextBackground(fundo));
end;

procedure JniSetWindowTitle(Env: PJNIEnv; Cls: jclass; titulo: jstring); stdcall;
var
  Utf8_titulo: UTF8String;
begin
  if not ReadText(Env, titulo, Utf8_titulo) then Exit;
  CheckStatus(Env, ApiSetWindowTitle(PAnsiChar(Utf8_titulo)));
end;

procedure JniGoToXY(Env: PJNIEnv; Cls: jclass; x: jint; y: jint); stdcall;
begin
  CheckStatus(Env, ApiGoToXY(x, y));
end;

function JniReadln(Env: PJNIEnv; Cls: jclass): jstring; stdcall;
var
  Value: PAnsiChar;
begin
  Result := nil;
  if CheckStatus(Env, ApiReadln(@Value)) then
    Result := ConsumeText(Env, Value);
end;

procedure JniWriteln(Env: PJNIEnv; Cls: jclass; linha: jstring); stdcall;
var
  Utf8_linha: UTF8String;
begin
  if not ReadText(Env, linha, Utf8_linha) then Exit;
  CheckStatus(Env, ApiWriteln(PAnsiChar(Utf8_linha)));
end;

procedure JniWrite(Env: PJNIEnv; Cls: jclass; linha: jstring); stdcall;
var
  Utf8_linha: UTF8String;
begin
  if not ReadText(Env, linha, Utf8_linha) then Exit;
  CheckStatus(Env, ApiWrite(PAnsiChar(Utf8_linha)));
end;

procedure JniFalaDia(Env: PJNIEnv; Cls: jclass); stdcall;
begin
  CheckStatus(Env, ApiFalaDia);
end;

procedure JniFalaHora(Env: PJNIEnv; Cls: jclass); stdcall;
begin
  CheckStatus(Env, ApiFalaHora);
end;

function JniSintReadln(Env: PJNIEnv; Cls: jclass): jstring; stdcall;
var
  Value: PAnsiChar;
begin
  Result := nil;
  if CheckStatus(Env, ApiSintReadln(@Value)) then
    Result := ConsumeText(Env, Value);
end;

procedure JniSintWrite(Env: PJNIEnv; Cls: jclass; linha: jstring); stdcall;
var
  Utf8_linha: UTF8String;
begin
  if not ReadText(Env, linha, Utf8_linha) then Exit;
  CheckStatus(Env, ApiSintWrite(PAnsiChar(Utf8_linha)));
end;

procedure JniSintWriteln(Env: PJNIEnv; Cls: jclass; linha: jstring); stdcall;
var
  Utf8_linha: UTF8String;
begin
  if not ReadText(Env, linha, Utf8_linha) then Exit;
  CheckStatus(Env, ApiSintWriteln(PAnsiChar(Utf8_linha)));
end;

function JniSintFalando(Env: PJNIEnv; Cls: jclass): jboolean; stdcall;
var
  Value: LongInt;
begin
  Result := 0;
  if CheckStatus(Env, ApiSintFalando(@Value)) then
    Result := Ord(Value <> 0);
end;

procedure JniSintSoletra(Env: PJNIEnv; Cls: jclass; linha: jstring); stdcall;
var
  Utf8_linha: UTF8String;
begin
  if not ReadText(Env, linha, Utf8_linha) then Exit;
  CheckStatus(Env, ApiSintSoletra(PAnsiChar(Utf8_linha)));
end;

procedure JniSintSom(Env: PJNIEnv; Cls: jclass; arquivo: jstring); stdcall;
var
  Utf8_arquivo: UTF8String;
begin
  if not ReadText(Env, arquivo, Utf8_arquivo) then Exit;
  CheckStatus(Env, ApiSintSom(PAnsiChar(Utf8_arquivo)));
end;

procedure JniSintPara(Env: PJNIEnv; Cls: jclass); stdcall;
begin
  CheckStatus(Env, ApiSintPara);
end;

procedure JniSintCut(Env: PJNIEnv; Cls: jclass); stdcall;
begin
  CheckStatus(Env, ApiSintCut);
end;

procedure JniSintBip(Env: PJNIEnv; Cls: jclass); stdcall;
begin
  CheckStatus(Env, ApiSintBip);
end;

procedure JniSintClek(Env: PJNIEnv; Cls: jclass); stdcall;
begin
  CheckStatus(Env, ApiSintClek);
end;

function JniSintAmbiente(Env: PJNIEnv; Cls: jclass; secao: jstring; item: jstring): jstring; stdcall;
var
  Utf8_secao, Utf8_item: UTF8String;
  Value: PAnsiChar;
begin
  Result := nil;
  if not ReadText(Env, secao, Utf8_secao) then Exit;
  if not ReadText(Env, item, Utf8_item) then Exit;
  if CheckStatus(Env, ApiSintAmbiente(PAnsiChar(Utf8_secao), PAnsiChar(Utf8_item), @Value)) then
    Result := ConsumeText(Env, Value);
end;

function JniSintReadKey(Env: PJNIEnv; Cls: jclass): jbyte; stdcall;
var
  Value: Byte;
begin
  Result := 0;
  if CheckStatus(Env, ApiSintReadKey(@Value)) then
    Result := jbyte(Value);
end;

procedure JniSintInic(Env: PJNIEnv; Cls: jclass; velocidade: jint; dir: jstring); stdcall;
var
  Utf8_dir: UTF8String;
begin
  if not ReadText(Env, dir, Utf8_dir) then Exit;
  CheckStatus(Env, ApiSintInic(velocidade, PAnsiChar(Utf8_dir)));
end;

procedure JniSintFim(Env: PJNIEnv; Cls: jclass); stdcall;
begin
  CheckStatus(Env, ApiSintFim);
end;

function JniExisteArqSom(Env: PJNIEnv; Cls: jclass; arquivo: jstring): jboolean; stdcall;
var
  Utf8_arquivo: UTF8String;
  Value: LongInt;
begin
  Result := 0;
  if not ReadText(Env, arquivo, Utf8_arquivo) then Exit;
  if CheckStatus(Env, ApiExisteArqSom(PAnsiChar(Utf8_arquivo), @Value)) then
    Result := Ord(Value <> 0);
end;

procedure JniSintetiza(Env: PJNIEnv; Cls: jclass; linha: jstring); stdcall;
var
  Utf8_linha: UTF8String;
begin
  if not ReadText(Env, linha, Utf8_linha) then Exit;
  CheckStatus(Env, ApiSintetiza(PAnsiChar(Utf8_linha)));
end;

procedure JniExecutaArquivo(Env: PJNIEnv; Cls: jclass; arquivo: jstring); stdcall;
var
  Utf8_arquivo: UTF8String;
begin
  if not ReadText(Env, arquivo, Utf8_arquivo) then Exit;
  CheckStatus(Env, ApiExecutaArquivo(PAnsiChar(Utf8_arquivo)));
end;

procedure JniWaitMessage(Env: PJNIEnv; Cls: jclass); stdcall;
begin
  CheckStatus(Env, ApiWaitMessage);
end;

function JniSintSenha(Env: PJNIEnv; Cls: jclass): jstring; stdcall;
var
  Value: PAnsiChar;
begin
  Result := nil;
  if CheckStatus(Env, ApiSintSenha(@Value)) then
    Result := ConsumeText(Env, Value);
end;

procedure JniSintGravaAmbiente(Env: PJNIEnv; Cls: jclass; secao: jstring; item: jstring; valor: jstring); stdcall;
var
  Utf8_secao, Utf8_item, Utf8_valor: UTF8String;
begin
  if not ReadText(Env, secao, Utf8_secao) then Exit;
  if not ReadText(Env, item, Utf8_item) then Exit;
  if not ReadText(Env, valor, Utf8_valor) then Exit;
  CheckStatus(Env, ApiSintGravaAmbiente(PAnsiChar(Utf8_secao), PAnsiChar(Utf8_item), PAnsiChar(Utf8_valor)));
end;

procedure JniSintRemoveAmbiente(Env: PJNIEnv; Cls: jclass; secao: jstring; item: jstring); stdcall;
var
  Utf8_secao, Utf8_item: UTF8String;
begin
  if not ReadText(Env, secao, Utf8_secao) then Exit;
  if not ReadText(Env, item, Utf8_item) then Exit;
  CheckStatus(Env, ApiSintRemoveAmbiente(PAnsiChar(Utf8_secao), PAnsiChar(Utf8_item)));
end;

function JniSAPIPresente(Env: PJNIEnv; Cls: jclass): jboolean; stdcall;
var
  Value: LongInt;
begin
  Result := 0;
  if CheckStatus(Env, ApiSAPIPresente(@Value)) then
    Result := Ord(Value <> 0);
end;

procedure JniLeitorDeTela(Env: PJNIEnv; Cls: jclass); stdcall;
begin
  CheckStatus(Env, ApiLeitorDeTela);
end;

procedure JniSintReinic(Env: PJNIEnv; Cls: jclass;
  velocidade: jint; usaSapi: jboolean; tipo: jint; voz: jint; taxa: jint; tom: jint); stdcall;
begin
  CheckStatus(Env, ApiSintReinic(velocidade, Ord(usaSapi <> 0), tipo, voz, taxa, tom));
end;

procedure JniPopupMenuCria(Env: PJNIEnv; Cls: jclass;
  x: jint; y: jint; tamanho: jint; visiveis: jint; fundo: jint); stdcall;
begin
  CheckStatus(Env, ApiPopupMenuCria(x, y, tamanho, visiveis, fundo));
end;

procedure JniPopupMenuAdiciona(Env: PJNIEnv; Cls: jclass; som: jstring; nome: jstring); stdcall;
var
  Utf8_som, Utf8_nome: UTF8String;
begin
  if not ReadText(Env, som, Utf8_som) then Exit;
  if not ReadText(Env, nome, Utf8_nome) then Exit;
  CheckStatus(Env, ApiPopupMenuAdiciona(PAnsiChar(Utf8_som), PAnsiChar(Utf8_nome)));
end;

function JniPopupMenuSeleciona(Env: PJNIEnv; Cls: jclass): jint; stdcall;
var
  Value: LongInt;
begin
  Result := 0;
  if CheckStatus(Env, ApiPopupMenuSeleciona(@Value)) then
    Result := Value;
end;

procedure JniFormCria(Env: PJNIEnv; Cls: jclass); stdcall;
begin
  CheckStatus(Env, ApiFormCria);
end;

procedure JniFormCampo(Env: PJNIEnv; Cls: jclass;
  som: jstring; nome: jstring; padrao: jstring; tamanho: jint); stdcall;
var
  Utf8_som, Utf8_nome, Utf8_padrao: UTF8String;
begin
  if not ReadText(Env, som, Utf8_som) then Exit;
  if not ReadText(Env, nome, Utf8_nome) then Exit;
  if not ReadText(Env, padrao, Utf8_padrao) then Exit;
  CheckStatus(Env, ApiFormCampo(PAnsiChar(Utf8_som), PAnsiChar(Utf8_nome), PAnsiChar(Utf8_padrao), tamanho));
end;

function JniEditarFormulario(Env: PJNIEnv; Cls: jclass; altera: jboolean): jbyte; stdcall;
var
  Value: Byte;
begin
  Result := 0;
  if CheckStatus(Env, ApiFormEdita(Ord(altera <> 0), @Value)) then
    Result := jbyte(Value);
end;

function JniContarCampos(Env: PJNIEnv; Cls: jclass): jint; stdcall;
var
  Value: LongInt;
begin
  Result := 0;
  if CheckStatus(Env, ApiFormContagem(@Value)) then
    Result := Value;
end;

function JniScriptCalculaExpressao(Env: PJNIEnv; Cls: jclass; expressao: jstring): jstring; stdcall;
var
  Utf8_expressao: UTF8String;
  Value: PAnsiChar;
begin
  Result := nil;
  if not ReadText(Env, expressao, Utf8_expressao) then Exit;
  if CheckStatus(Env, ApiScriptCalculaExpressao(PAnsiChar(Utf8_expressao), @Value)) then
    Result := ConsumeText(Env, Value);
end;

function JniVersao(Env: PJNIEnv; Cls: jclass): jint; stdcall;
begin
  Result := ApiVersion;
end;

function JniScreenSize(Env: PJNIEnv; Cls: jclass): jobject; stdcall;
var
  Args: array[0..1] of jvalue;
begin
  Result := nil;
  if CheckStatus(Env, ApiScreenSize(@Args[0].i, @Args[1].i)) then
    Result := JavaObject(Env, 'dvcs/Dvcs$TamanhoTela', '(II)V', Args);
end;

function JniSintFalapontGet(Env: PJNIEnv; Cls: jclass): jboolean; stdcall;
var
  Value: LongInt;
begin
  Result := 0;
  if CheckStatus(Env, ApiSintFalapont(nil, @Value)) then
    Result := Ord(Value <> 0);
end;

procedure JniSintFalapontSet(Env: PJNIEnv; Cls: jclass; Enabled: jboolean); stdcall;
var
  Value: LongInt;
begin
  Value := Ord(Enabled <> 0);
  CheckStatus(Env, ApiSintFalapont(@Value, nil));
end;

function JniSintEdita(Env: PJNIEnv; Cls: jclass; Campo: jstring;
  X, Y, Tamanho: jint; Altera: jboolean): jobject; stdcall;
var
  Input: UTF8String;
  Output: PAnsiChar;
  Key: Byte;
  Args: array[0..1] of jvalue;
begin
  Result := nil;
  if not ReadText(Env, Campo, Input) then Exit;
  if not CheckStatus(Env, ApiSintEdita(PAnsiChar(Input), X, Y, Tamanho,
    Ord(Altera <> 0), @Output, @Key)) then Exit;
  Args[0].l := ConsumeText(Env, Output);
  if Args[0].l = nil then Exit;
  try
    Args[1].b := jbyte(Key);
    Result := JavaObject(Env, 'dvcs/Dvcs$Edicao', '(Ljava/lang/String;B)V', Args);
  finally
    Env^^.DeleteLocalRef(Env, Args[0].l);
  end;
end;

function JniDvcsLeTecla(Env: PJNIEnv; Cls: jclass; Falar: jboolean): jbyteArray; stdcall;
var
  Keys: array[0..1] of Byte;
  Count: LongInt;
begin
  Result := nil;
  if not CheckStatus(Env, ApiDvcsLeTecla(Ord(Falar <> 0), @Keys[0], @Count)) then Exit;
  Result := Env^^.NewByteArray(Env, Count);
  if Result <> nil then
    Env^^.SetByteArrayRegion(Env, Result, 0, Count, PJByte(@Keys[0]));
end;

function JniLerCampo(Env: PJNIEnv; Cls: jclass; Index: jint): jobjectArray; stdcall;
var
  Name, Value: PAnsiChar;
  JName, JValue: jstring;
  StringClass: jclass;
begin
  Result := nil;
  if not CheckStatus(Env, ApiFormValor(Index, @Name, @Value)) then Exit;
  try
    JName := JavaText(Env, Name);
    if JName = nil then Exit;
    try
      JValue := JavaText(Env, Value);
      if JValue = nil then Exit;
      try
        StringClass := Env^^.FindClass(Env, 'java/lang/String');
        if StringClass = nil then Exit;
        try
          Result := Env^^.NewObjectArray(Env, 2, StringClass, JName);
          if Result <> nil then
            Env^^.SetObjectArrayElement(Env, Result, 1, JValue);
        finally
          Env^^.DeleteLocalRef(Env, StringClass);
        end;
      finally
        Env^^.DeleteLocalRef(Env, JValue);
      end;
    finally
      Env^^.DeleteLocalRef(Env, JName);
    end;
  finally
    ApiFree(Name);
    ApiFree(Value);
  end;
end;

type
  PJavaScriptCallback = ^TJavaScriptCallback;
  TJavaScriptCallback = record
    Env: PJNIEnv;
    FunctionRef: jobject;
    Apply: jmethodID;
    Response: UTF8String;
  end;

function CallJavaScriptCallback(Message: PAnsiChar; Context: Pointer;
  Response: PPAnsiChar): LongInt; cdecl;
var
  Callback: PJavaScriptCallback;
  Env: PJNIEnv;
  Args: array[0..0] of jvalue;
  Reply: jstring;
begin
  Result := 1;
  Callback := PJavaScriptCallback(Context);
  Env := Callback^.Env;
  Args[0].l := JavaText(Env, Message);
  if Args[0].l = nil then Exit;
  try
    Reply := Env^^.CallObjectMethodA(Env, Callback^.FunctionRef, Callback^.Apply, @Args[0]);
    if Env^^.ExceptionCheck(Env) <> 0 then Exit;
    try
      if ReadText(Env, Reply, Callback^.Response) then
      begin
        Response^ := PAnsiChar(Callback^.Response);
        Result := 0;
      end;
    finally
      if Reply <> nil then Env^^.DeleteLocalRef(Env, Reply);
    end;
  finally
    Env^^.DeleteLocalRef(Env, Args[0].l);
  end;
end;

function JniExecutar(Env: PJNIEnv; Cls: jclass; Arquivo, Rotulo: jstring;
  Rotina: jobject): jobject; stdcall;
var
  FileName, LabelName: UTF8String;
  CallbackClass: jclass;
  Callback: TJavaScriptCallback;
  Adapter: TScriptCallback;
  Text: PAnsiChar;
  Args: array[0..2] of jvalue;
begin
  Result := nil;
  if not ReadText(Env, Arquivo, FileName) then Exit;
  if not ReadText(Env, Rotulo, LabelName) then Exit;

  Adapter := nil;
  if Rotina <> nil then
  begin
    Callback.Env := Env;
    Callback.FunctionRef := Rotina;
    CallbackClass := Env^^.GetObjectClass(Env, Rotina);
    if CallbackClass = nil then Exit;
    try
      Callback.Apply := Env^^.GetMethodID(Env, CallbackClass, 'apply',
        '(Ljava/lang/Object;)Ljava/lang/Object;');
    finally
      Env^^.DeleteLocalRef(Env, CallbackClass);
    end;
    if Callback.Apply = nil then Exit;
    Adapter := @CallJavaScriptCallback;
  end;

  if not CheckStatus(Env, ApiExecutaScript(PAnsiChar(FileName), PAnsiChar(LabelName),
    Adapter, @Callback, @Args[0].i, @Text, @Args[2].i)) then Exit;
  Args[1].l := ConsumeText(Env, Text);
  if Args[1].l = nil then Exit;
  try
    Result := JavaObject(Env, 'dvcs/Dvcs$ResultadoScript', '(ILjava/lang/String;I)V', Args);
  finally
    Env^^.DeleteLocalRef(Env, Args[1].l);
  end;
end;

function JniOnLoad(Vm: PJavaVM; Reserved: Pointer): jint; stdcall;
const
  Methods: array[0..55] of JNINativeMethod = (
    (name: 'obtemNomeArq'; signature: '(I)Ljava/lang/String;'; fnPtr: @JniObtemNomeArq),
    (name: 'keyPressed'; signature: '()Z'; fnPtr: @JniKeyPressed),
    (name: 'readKey'; signature: '()B'; fnPtr: @JniReadKey),
    (name: 'whereX'; signature: '()I'; fnPtr: @JniWhereX),
    (name: 'whereY'; signature: '()I'; fnPtr: @JniWhereY),
    (name: 'clrScr'; signature: '()V'; fnPtr: @JniClrScr),
    (name: 'clrEol'; signature: '()V'; fnPtr: @JniClrEol),
    (name: 'textColor'; signature: '(I)V'; fnPtr: @JniTextColor),
    (name: 'textBackground'; signature: '(I)V'; fnPtr: @JniTextBackground),
    (name: 'setWindowTitle'; signature: '(Ljava/lang/String;)V'; fnPtr: @JniSetWindowTitle),
    (name: 'goToXY'; signature: '(II)V'; fnPtr: @JniGoToXY),
    (name: 'readln'; signature: '()Ljava/lang/String;'; fnPtr: @JniReadln),
    (name: 'writeln'; signature: '(Ljava/lang/String;)V'; fnPtr: @JniWriteln),
    (name: 'write'; signature: '(Ljava/lang/String;)V'; fnPtr: @JniWrite),
    (name: 'falaDia'; signature: '()V'; fnPtr: @JniFalaDia),
    (name: 'falaHora'; signature: '()V'; fnPtr: @JniFalaHora),
    (name: 'sintReadln'; signature: '()Ljava/lang/String;'; fnPtr: @JniSintReadln),
    (name: 'sintWrite'; signature: '(Ljava/lang/String;)V'; fnPtr: @JniSintWrite),
    (name: 'sintWriteln'; signature: '(Ljava/lang/String;)V'; fnPtr: @JniSintWriteln),
    (name: 'sintFalando'; signature: '()Z'; fnPtr: @JniSintFalando),
    (name: 'sintSoletra'; signature: '(Ljava/lang/String;)V'; fnPtr: @JniSintSoletra),
    (name: 'sintSom'; signature: '(Ljava/lang/String;)V'; fnPtr: @JniSintSom),
    (name: 'sintPara'; signature: '()V'; fnPtr: @JniSintPara),
    (name: 'sintCut'; signature: '()V'; fnPtr: @JniSintCut),
    (name: 'sintBip'; signature: '()V'; fnPtr: @JniSintBip),
    (name: 'sintClek'; signature: '()V'; fnPtr: @JniSintClek),
    (name: 'sintAmbiente'; signature: '(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;'; fnPtr: @JniSintAmbiente),
    (name: 'sintReadKey'; signature: '()B'; fnPtr: @JniSintReadKey),
    (name: 'sintInic'; signature: '(ILjava/lang/String;)V'; fnPtr: @JniSintInic),
    (name: 'sintFim'; signature: '()V'; fnPtr: @JniSintFim),
    (name: 'existeArqSom'; signature: '(Ljava/lang/String;)Z'; fnPtr: @JniExisteArqSom),
    (name: 'Sintetiza'; signature: '(Ljava/lang/String;)V'; fnPtr: @JniSintetiza),
    (name: 'executaArquivo'; signature: '(Ljava/lang/String;)V'; fnPtr: @JniExecutaArquivo),
    (name: 'waitMessage'; signature: '()V'; fnPtr: @JniWaitMessage),
    (name: 'sintSenha'; signature: '()Ljava/lang/String;'; fnPtr: @JniSintSenha),
    (name: 'sintGravaAmbiente'; signature: '(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V'; fnPtr: @JniSintGravaAmbiente),
    (name: 'sintRemoveAmbiente'; signature: '(Ljava/lang/String;Ljava/lang/String;)V'; fnPtr: @JniSintRemoveAmbiente),
    (name: 'SAPIPresente'; signature: '()Z'; fnPtr: @JniSAPIPresente),
    (name: 'leitorDeTela'; signature: '()V'; fnPtr: @JniLeitorDeTela),
    (name: 'sintReinic'; signature: '(IZIIII)V'; fnPtr: @JniSintReinic),
    (name: 'popupMenuCria'; signature: '(IIIII)V'; fnPtr: @JniPopupMenuCria),
    (name: 'popupMenuAdiciona'; signature: '(Ljava/lang/String;Ljava/lang/String;)V'; fnPtr: @JniPopupMenuAdiciona),
    (name: 'popupMenuSeleciona'; signature: '()I'; fnPtr: @JniPopupMenuSeleciona),
    (name: 'formCria'; signature: '()V'; fnPtr: @JniFormCria),
    (name: 'formCampo'; signature: '(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)V'; fnPtr: @JniFormCampo),
    (name: 'editarFormulario'; signature: '(Z)B'; fnPtr: @JniEditarFormulario),
    (name: 'contarCampos'; signature: '()I'; fnPtr: @JniContarCampos),
    (name: 'scriptCalculaExpressao'; signature: '(Ljava/lang/String;)Ljava/lang/String;'; fnPtr: @JniScriptCalculaExpressao),
    (name: 'versaoNativa'; signature: '()I'; fnPtr: @JniVersao),
    (name: 'screenSize'; signature: '()Ldvcs/Dvcs$TamanhoTela;'; fnPtr: @JniScreenSize),
    (name: 'sintFalapont'; signature: '()Z'; fnPtr: @JniSintFalapontGet),
    (name: 'sintFalapont'; signature: '(Z)V'; fnPtr: @JniSintFalapontSet),
    (name: 'sintEdita'; signature: '(Ljava/lang/String;IIIZ)Ldvcs/Dvcs$Edicao;'; fnPtr: @JniSintEdita),
    (name: 'dvcsLeTecla'; signature: '(Z)[B'; fnPtr: @JniDvcsLeTecla),
    (name: 'lerCampo'; signature: '(I)[Ljava/lang/String;'; fnPtr: @JniLerCampo),
    (name: 'executar'; signature: '(Ljava/lang/String;Ljava/lang/String;Ljava/util/function/Function;)Ldvcs/Dvcs$ResultadoScript;'; fnPtr: @JniExecutar)
  );
var
  Env: PJNIEnv;
  Cls: jclass;
begin
  Result := JNI_ERR;
  if Vm^^.GetEnv(Vm, @Env, JNI_VERSION_1_6) <> JNI_OK then Exit;
  Cls := Env^^.FindClass(Env, 'dvcs/Dvcs');
  if Cls = nil then Exit;
  try
    if Env^^.RegisterNatives(Env, Cls, @Methods[0], Length(Methods)) = JNI_OK then
      Result := JNI_VERSION_1_6;
  finally
    Env^^.DeleteLocalRef(Env, Cls);
  end;
end;

end.
