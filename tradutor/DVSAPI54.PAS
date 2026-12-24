{------------------------------------------------------------}
{   Rotinas de tratamento de fala SAPI
{   Autor: José Antonio Borges
{   Em 9/10/2000
{------------------------------------------------------------}

unit DVSAPI54;

interface

uses
    dvcrt, dvsapglb, dvwav, //Patrick. Usa dvwav para recuperar o dispositivo de áudio configurado no Dosvox.
    sysutils, variants, activex, speechLib54_TLB, dvArqLog,
    windows, messages, mmsystem; //Patrick. Necessário para reconhecer WAVE_MAPPER e a saída padrão do Windows.

{$DEFINE SAPI54}
{$INCLUDE sapi5.inc}

end.
