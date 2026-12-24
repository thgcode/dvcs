unit dvjpeg;

{ NOTA (conversao FPC): CopyJpegToBmp foi reescrita usando fpImage
  (TFPReaderJPEG / TFPWriterBMP), units nativas do Free Pascal.
  No Delphi6 esta rotina usava TJpegImage/TBitmap/TCanvas da VCL, que nao
  existem no FPC puro (sem Lazarus/LCL). A versao FPC antiga deste arquivo
  contornava o problema esvaziando a funcao inteira (perdendo o suporte a
  carregar imagens .jpg no dvscript). Aqui optou-se por preservar a
  funcionalidade real, mantendo a mesma assinatura publica e o mesmo
  comportamento externo (le um arquivo JPEG, grava um arquivo BMP). }

interface
uses
  dvcrt,
  classes,
  fpImage,
  fpReadJPEG,
  fpWriteBMP,
  sysUtils;

procedure CopyJpegToBmp (FJpegFile, FBmpFile: string);

implementation

procedure CopyJpegToBmp (FJpegFile, FBmpFile: string);
var
    FImg    : TFPMemoryImage;
    FReader : TFPReaderJPEG;
    FWriter : TFPWriterBMP;
begin
  if FileExists(FBmpFile) then DeleteFile(FBmpFile);

  FImg    := TFPMemoryImage.Create(0, 0);
  FReader := TFPReaderJPEG.Create;
  FWriter := TFPWriterBMP.Create;
  try
    FImg.LoadFromFile(FJpegFile, FReader);
    FImg.SaveToFile(FBmpFile, FWriter);
  finally
    FReader.Free;
    FWriter.Free;
    FImg.Free;
  end;
end;

end.

