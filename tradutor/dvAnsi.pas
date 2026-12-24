{--------------------------------------------------------}
{
{  Conversoes de texto para o DOSVOX em Free Pascal
{
{  O nucleo historico do DOSVOX trabalha com texto ANSI
{  de 8 bits. No FPC, alguns textos podem chegar em UTF-8.
{  Esta unit converte somente UTF-8 valido para ANSI do
{  Windows e conserva intacto o texto que ja estiver em ANSI.
{
{--------------------------------------------------------}

unit dvAnsi;

interface

function NormalizaUTF8ParaANSI(const S: string): string;

implementation

uses
    Windows;

const
    CP_UTF8_DV = 65001;

function UTF8Valido(const S: string): Boolean;
var
    I, N: Integer;
    B1, B2, B3, B4: Byte;
begin
    Result := True;
    I := 1;
    N := Length(S);

    while I <= N do
        begin
            B1 := Byte(S[I]);

            if B1 < $80 then
                begin
                    Inc(I);
                    Continue;
                end;

            { UTF-8 de dois bytes: C2..DF 80..BF }
            if (B1 >= $C2) and (B1 <= $DF) then
                begin
                    if I + 1 > N then
                        begin Result := False; Exit; end;
                    B2 := Byte(S[I + 1]);
                    if (B2 < $80) or (B2 > $BF) then
                        begin Result := False; Exit; end;
                    Inc(I, 2);
                    Continue;
                end;

            { UTF-8 de tres bytes, evitando sobrelongos e surrogates. }
            if (B1 >= $E0) and (B1 <= $EF) then
                begin
                    if I + 2 > N then
                        begin Result := False; Exit; end;
                    B2 := Byte(S[I + 1]);
                    B3 := Byte(S[I + 2]);

                    if (B2 < $80) or (B2 > $BF) or
                       (B3 < $80) or (B3 > $BF) then
                        begin Result := False; Exit; end;

                    if (B1 = $E0) and (B2 < $A0) then
                        begin Result := False; Exit; end;
                    if (B1 = $ED) and (B2 >= $A0) then
                        begin Result := False; Exit; end;

                    Inc(I, 3);
                    Continue;
                end;

            { UTF-8 de quatro bytes, limitado a U+10FFFF. }
            if (B1 >= $F0) and (B1 <= $F4) then
                begin
                    if I + 3 > N then
                        begin Result := False; Exit; end;
                    B2 := Byte(S[I + 1]);
                    B3 := Byte(S[I + 2]);
                    B4 := Byte(S[I + 3]);

                    if (B2 < $80) or (B2 > $BF) or
                       (B3 < $80) or (B3 > $BF) or
                       (B4 < $80) or (B4 > $BF) then
                        begin Result := False; Exit; end;

                    if (B1 = $F0) and (B2 < $90) then
                        begin Result := False; Exit; end;
                    if (B1 = $F4) and (B2 > $8F) then
                        begin Result := False; Exit; end;

                    Inc(I, 4);
                    Continue;
                end;

            { Byte >= 80 fora das formas UTF-8 validas. }
            Result := False;
            Exit;
        end;
end;

function NormalizaUTF8ParaANSI(const S: string): string;
var
    W: WideString;
    nWide, nAnsi: Integer;
begin
    Result := S;

    if (S = '') or (not UTF8Valido(S)) then
        Exit;

    nWide := MultiByteToWideChar(CP_UTF8_DV, 0,
                                 PAnsiChar(S), Length(S), nil, 0);
    if nWide <= 0 then
        Exit;

    SetLength(W, nWide);
    if MultiByteToWideChar(CP_UTF8_DV, 0,
                           PAnsiChar(S), Length(S), PWideChar(W), nWide) = 0 then
        Exit;

    { CP 0 = CP_ACP, isto e, a pagina ANSI do Windows. }
    nAnsi := WideCharToMultiByte(0, 0, PWideChar(W), nWide,
                                 nil, 0, nil, nil);
    if nAnsi <= 0 then
        Exit;

    SetLength(Result, nAnsi);
    if WideCharToMultiByte(0, 0, PWideChar(W), nWide,
                           PAnsiChar(Result), nAnsi, nil, nil) = 0 then
        Result := S;
end;

end.
