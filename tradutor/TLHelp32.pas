{--------------------------------------------------------}
{
{    Unit de compatibilidade TLHelp32 para FPC/Lazarus
{
{    O FPC nao inclui uma unit "TLHelp32" pronta com esse
{    nome exato (diferente do Delphi, que a traz nativa).
{    Esta unit declara apenas o que dvBrlCliente/pipe.pas
{    precisam: CreateToolhelp32Snapshot, Process32First,
{    Process32Next e o record TProcessEntry32.
{
{    Baseada na API documentada pela Microsoft (tlhelp32.h).
{
{--------------------------------------------------------}

unit TLHelp32;

{$mode delphi}

interface

uses
    Windows;

const
    TH32CS_SNAPHEAPLIST = $00000001;
    TH32CS_SNAPPROCESS  = $00000002;
    TH32CS_SNAPTHREAD   = $00000004;
    TH32CS_SNAPMODULE   = $00000008;
    TH32CS_SNAPMODULE32 = $00000010;
    TH32CS_SNAPALL      = TH32CS_SNAPHEAPLIST or TH32CS_SNAPPROCESS or
                           TH32CS_SNAPTHREAD or TH32CS_SNAPMODULE;
    TH32CS_INHERIT      = $80000000;

    MAX_PATH_TLHELP32 = 260;

type
    tagPROCESSENTRY32 = packed record
        dwSize:              DWORD;
        cntUsage:            DWORD;
        th32ProcessID:       DWORD;
        th32DefaultHeapID:   ULONG_PTR;
        th32ModuleID:        DWORD;
        cntThreads:          DWORD;
        th32ParentProcessID: DWORD;
        pcPriClassBase:      LongInt;
        dwFlags:             DWORD;
        szExeFile:           array [0..MAX_PATH_TLHELP32 - 1] of AnsiChar;
    end;
    PROCESSENTRY32  = tagPROCESSENTRY32;
    TProcessEntry32 = tagPROCESSENTRY32;
    PProcessEntry32 = ^TProcessEntry32;
    LPPROCESSENTRY32 = ^TProcessEntry32;

function CreateToolhelp32Snapshot(dwFlags: DWORD; th32ProcessID: DWORD): THandle; stdcall;
    external 'kernel32.dll' name 'CreateToolhelp32Snapshot';

function Process32First(hSnapshot: THandle; var lppe: TProcessEntry32): BOOL; stdcall;
    external 'kernel32.dll' name 'Process32First';

function Process32Next(hSnapshot: THandle; var lppe: TProcessEntry32): BOOL; stdcall;
    external 'kernel32.dll' name 'Process32Next';

implementation

end.
