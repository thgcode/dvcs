{------------------------------------------------------------}
{   Rotinas de tratamento de fala SAPI
{   Autor: José Antonio Borges
{   Em 9/10/2000
{------------------------------------------------------------}

unit dvSapi5;

interface

uses
    dvcrt, dvsapglb, dvwav, //Patrick. Usa dvwav para recuperar o dispositivo de áudio configurado no Dosvox.
    sysutils, variants, activex, speechLib_TLB, dvArqLog,
    windows, messages, mmsystem, dvAnsi; //Patrick. Necessário para reconhecer WAVE_MAPPER e a saída padrão do Windows.

{$INCLUDE sapi5.inc}

end.

