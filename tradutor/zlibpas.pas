{ zlib 1.2.3 - FPC 3.2.2 Win32/i386 adaptation }
unit zlibpas;

interface

type
  TAlloc = function(AppData: Pointer; Items, Size: Integer): Pointer;
  TFree = procedure(AppData, Block: Pointer);

  TZStreamRec = packed record
    next_in: PChar;
    avail_in: Integer;
    total_in: Integer;
    next_out: PChar;
    avail_out: Integer;
    total_out: Integer;
    msg: PChar;
    internal: Pointer;
    zalloc: TAlloc;
    zfree: TFree;
    AppData: Pointer;
    data_type: Integer;
    adler: Integer;
    reserved: Integer;
  end;

function inflateInit_(var strm: TZStreamRec; version: PChar; recsize: Integer): Integer; cdecl; external name 'inflateInit_';
function inflate(var strm: TZStreamRec; flush: Integer): Integer; cdecl; external name 'inflate';
function inflateEnd(var strm: TZStreamRec): Integer; cdecl; external name 'inflateEnd';
function inflateReset(var strm: TZStreamRec): Integer; cdecl; external name 'inflateReset';
function deflateInit_(var strm: TZStreamRec; level: Integer; version: PChar; recsize: Integer): Integer; cdecl; external name 'deflateInit_';
function deflate(var strm: TZStreamRec; flush: Integer): Integer; cdecl; external name 'deflate';
function deflateEnd(var strm: TZStreamRec): Integer; cdecl; external name 'deflateEnd';
function adler32(adler: LongInt; const buf: PChar; len: Integer): LongInt; cdecl; external name 'adler32';

const
  zlib_version = '1.2.3';
  Z_NO_FLUSH = 0;
  Z_PARTIAL_FLUSH = 1;
  Z_SYNC_FLUSH = 2;
  Z_FULL_FLUSH = 3;
  Z_FINISH = 4;
  Z_OK = 0;
  Z_STREAM_END = 1;
  Z_NEED_DICT = 2;
  Z_ERRNO = -1;
  Z_STREAM_ERROR = -2;
  Z_DATA_ERROR = -3;
  Z_MEM_ERROR = -4;
  Z_BUF_ERROR = -5;
  Z_VERSION_ERROR = -6;
  Z_NO_COMPRESSION = 0;
  Z_BEST_SPEED = 1;
  Z_BEST_COMPRESSION = 9;
  Z_DEFAULT_COMPRESSION = -1;
  Z_FILTERED = 1;
  Z_HUFFMAN_ONLY = 2;
  Z_DEFAULT_STRATEGY = 0;
  Z_BINARY = 0;
  Z_ASCII = 1;
  Z_UNKNOWN = 2;
  Z_DEFLATED = 8;

implementation

{$L obj\adler32.obj}
{$L obj\deflate.obj}
{$L obj\infback.obj}
{$L obj\inffast.obj}
{$L obj\inflate.obj}
{$L obj\inftrees.obj}
{$L obj\trees.obj}
{$L obj\compress.obj}
{$L obj\crc32.obj}
{$L obj\zutil.obj}

end.
