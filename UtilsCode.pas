unit UtilsCode;

{$mode ObjFPC}{$H+}

interface


uses
  Classes, SysUtils, Process, LConvEncoding, StrUtils, Forms, dialogs
  , ConstantsCode
  ;

type
  TLanguage = record
    Code: string;
    Name: string;
  end;

TLanguages = array of TLanguage;

  procedure EsborraFitxers(const Directori: string; const Mask:string; const excluir: TStringList);
  procedure CuplexExecute(const pCommand, pDirectory: string; var o: string; var e:string; var ec:integer);
  function  ExtractTextBetweenWords(const TextStdOut, inici, final: string): string;
  function  SearchExeFile(const fileName:string): string;
  function  accessibleFile(const pSysVar: string; const Fitxer: string): Boolean;
  procedure ReplaceTextInFile(const FileName, strFind, strReplace: string);
  function  CreateFile (pFileType:integer; pFullFilename: string) : boolean;
  function  loadClassFilesFromDisc (Directory:string): TStringList;
  function  getLexerClassName (fileName:string): string;   
  function  getNewFilesFromProject( LAnterior, LActual:TStringList): TStringList;
  function  getFilesFromProject( const RootDir, ExclDir: string): TStringList;
  function  getLanguageList: TLanguages;

implementation


function  getLexerClassName (fileName:string): string;
var
  tmpStr: string;    
  InputFile: TFileStream;   
  Data: string;

begin
  tmpStr := '';   
  Data := '';
  InputFile := nil;

  try
    InputFile := TFileStream.Create(FileName, fmOpenRead or fmShareDenyWrite);
    try
      SetLength(Data, SizeInt(InputFile.Size));
      if Length(Data) > 0 then
        InputFile.ReadBuffer(Data[1], Length(Data));
    finally
      InputFile.Free;
      InputFile := nil;
    end;  
  except
    on E: Exception do
      exit('');
  end;

  if fileExists(filename) then
    begin
      tmpStr :=  ExtractTextBetweenWords(data, '%class', ''+lineEnding);
      if trim(tmpStr) <> '' then
        begin
          tmpStr := stringsReplace(tmpStr, ['%class', lineEnding, chr(9)], ['','',''], [rfReplaceAll, rfIgnoreCase] );
          tmpStr := trim(tmpStr) + '.class';
        end;
    end;
    result := tmpStr;
end;   {getLexerClassName}


function  loadClassFilesFromDisc (Directory:string): TStringList;
var
  i:integer;
  L:tStringList;         
  SR: TSearchRec;
begin

  L := tStringList.Create;

  i := FindFirst( IncludeTrailingPathDelimiter(Directory) + '*.class',
                  faAnyFile,
                  SR );
  try
    while i = 0 do
      begin
        if (SR.Attr and faDirectory) = 0 then
          begin
            L.Add(Directory+ExtractFileName(SR.Name));
          end;
        i := FindNext(SR);
      end;
  finally
    FindClose(SR);
  end;

  result := L;

end;  {loadClassFilesFromDisc}


procedure EsborraFitxers(const Directori: string;
                         const Mask:string;
                         const excluir: TStringList);
var
  SR: TSearchRec;
  Fitxer: string;
begin
  if FindFirst(IncludeTrailingPathDelimiter(Directori) + Mask, faAnyFile, SR) = 0 then
  begin
    repeat
      if  (SR.Attr and faDirectory) = 0   then
      begin
        Fitxer := IncludeTrailingPathDelimiter(Directori) + SR.Name;
        if (excluir.IndexOf(Fitxer) = -1 ) then
          DeleteFile(Fitxer);
      end;
    until FindNext(SR) <> 0;

    FindClose(SR);
  end;
end; {EsborraFitxers}


procedure CuplexExecute(const pCommand, pDirectory: string; var o: string; var e:string; var ec:integer);
var
  AProcess: TProcess;
  Buffer: array[0..2047] of Byte;
  N: Integer;
  S: String;
begin
  AProcess := TProcess.Create(nil);
  try
    AProcess.Executable := 'cmd.exe';
    AProcess.Parameters.Add('/c');
    AProcess.Parameters.Add(pCommand);
    if pDirectory <> '' then
      AProcess.CurrentDirectory := pDirectory;

    AProcess.Options := [poUsePipes, poNoConsole];
    AProcess.Execute;

    while AProcess.Running or
              (AProcess.Output.NumBytesAvailable > 0) or
              (AProcess.Stderr.NumBytesAvailable > 0) do
        begin
          while AProcess.Output.NumBytesAvailable > 0 do
          begin
            N := AProcess.Output.Read(Buffer, SizeOf(Buffer));

            if N > 0 then
            begin
              SetString(S, PAnsiChar(@Buffer[0]), N);
              o := o + S;
            end;
          end;
          o := ConvertEncoding(o, 'CP850', 'UTF-8');

          while AProcess.Stderr.NumBytesAvailable > 0 do
          begin
            N := AProcess.Stderr.Read(Buffer, SizeOf(Buffer));

            if N > 0 then
            begin
              SetString(S, PAnsiChar(@Buffer[0]), N);
              e := e + S;
            end;
          end;
          e := ConvertEncoding(e, 'CP850', 'UTF-8');

          Application.ProcessMessages;
          Sleep(10);
        end;

    ec := AProcess.ExitStatus;

  finally
    AProcess.Free;
  end;

end; {CuplexExecute}


function ExtractTextBetweenWords(const TextStdOut, inici, final: string): string;
var
  PosInici, PosFinal, PosActual: SizeInt;
begin
  Result := '';
  PosActual := 1;
  while True do
    begin
      PosInici := PosEx(INICI, TextStdOut, PosActual);
      if PosInici = 0 then
        Break;
      PosActual := PosInici + Length(INICI);
      PosFinal := PosEx(FINAL, TextStdOut, PosActual);
      if PosFinal = 0 then
        Break;
      if Result <> '' then
        Result := Result + LineEnding;
      Result := Result + Copy(TextStdOut, PosInici, PosFinal + Length(FINAL) - PosInici);
      PosActual := PosFinal + Length(FINAL);
    end;
end; {ExtractTextBetweenWords}


function SearchExeFile(const filename:string): string;
var
  Proc: TProcess;
  Sortida: TStringList;
begin
  Proc := TProcess.Create(nil);
  Sortida := TStringList.Create;
  try
    Proc.Executable := 'where.exe';
    Proc.Parameters.Add(filename);
    Proc.Options := [poUsePipes, poWaitOnExit, poNoConsole];
    Proc.Execute;

    Sortida.LoadFromStream(Proc.Output);

    if Sortida.Count > 0 then
      result := Sortida[0]
    else
      begin
        result := '';
      end;

  finally
    Sortida.Free;
    Proc.Free;
  end;
end; {SearchExeFile}


function accessibleFile(const pSysVar:string; const Fitxer: string): Boolean;
var
  CP, Element, RutaFitxer: string;
  Llista: TStringList;
  i: Integer;
begin
  Result := False;

  RutaFitxer := ExpandFileName(Fitxer);
  if not FileExists(RutaFitxer) then
    begin
      result := False;
      Exit;
    end;

  CP := GetEnvironmentVariable(pSysVar);
  if CP = '' then
    begin
      result := False;
      Exit;
    end;

  Llista := TStringList.Create;
  try
    Llista.StrictDelimiter := True;
    Llista.Delimiter := ';';
    Llista.DelimitedText := CP;

    for i := 0 to Llista.Count - 1 do
    begin
      Element := Trim(Llista[i]);

      if Element = '.' then
        Element := GetCurrentDir;

      if (Element <> '') and DirectoryExists(Element) then
      begin
        Element := IncludeTrailingPathDelimiter(ExpandFileName(Element));
        if Pos(UpperCase(Element), UpperCase(RutaFitxer)) = 1 then
        begin
          Result := True;
          Exit;
        end;
      end;
    end;
  finally
    Llista.Free;
  end;
end; {accessibleFile}


procedure ReplaceTextInFile(const FileName, strFind, strReplace: string);
var
  Llista: TStringList;
  i: Integer;
begin
  if not FileExists(FileName) then
    raise Exception.Create('El fitxer no existeix.');

  if strFind = '' then
    raise Exception.Create('La paraula original no pot estar buida.');

  Llista := TStringList.Create;
  try
    Llista.LoadFromFile(FileName);

    for i := 0 to Llista.Count - 1 do
      Llista[i] := StringReplace(
        Llista[i],
        strFind,
        strReplace,
        [rfReplaceAll]
      );

    Llista.SaveToFile(FileName);
  finally
    Llista.Free;
  end;
end; {ReplaceTextInFile}


function CreateFile (pFileType:integer; pFullFilename: string) : boolean;
var
  fitxer: textFile;
  template: string;
  className: string;
begin

  if not ForceDirectories ( ExtractFileDir(pFullFilename) ) then
    begin
      result := false;
      exit;
    end;
  AssignFile(Fitxer, pFullFilename );
  try
    try
      Rewrite(Fitxer);
      if pFileType =  JLEX_FILE_TYPE then
        begin
           template := JLEX_TEMPLATE;
        end
      else if pFileType =  CUP_FILE_TYPE then
        begin
           template := CUP_TEMPLATE;
        end
      else if pFileType =  JAVA_FILE_TYPE then
        begin
           template := JAVA_TEMPLATE;
           className := ChangeFileExt(ExtractFileName(pFullFilename), '');
           template := ReplaceStr(template, 'Sample', className);
        end
      else if pFileType =  TEXT_FILE_TYPE then
        begin
           template := TEXT_TEMPLATE;
        end
      else
        begin
          template := '';
        end;
      Write(Fitxer, template);
      result := true;

    except
      on E: Exception do
        Exit(false);
    end;
  finally
    CloseFile(Fitxer);
  end;
end; {CreateFile}

function getFilesFromProject( const RootDir, ExclDir: string): TStringList;
var
  L, subLlista: TStringList;
  SR: TSearchRec;
  Ruta: string;
begin
  L:= TStringList.create;
  L.Sorted := True;
  L.Duplicates := dupIgnore;
  L.CaseSensitive := False;
  if FindFirst ( RootDir + '\*', faAnyFile, SR) = 0 then
    try
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') then
          begin
            Ruta := IncludeTrailingPathDelimiter(RootDir) + SR.Name;
            if (SR.Attr and faDirectory) <> 0 then
              begin
                Ruta := ExpandFileName(Ruta);
                if not SameText(ExcludeTrailingPathDelimiter(Ruta)
                              , ExcludeTrailingPathDelimiter(ExclDir) ) then
                  begin
                    SubLlista := getFilesFromProject(Ruta, ExclDir);
                    try
                      L.AddStrings(SubLlista);
                    finally
                      SubLlista.Free;
                    end;
                  end;
              end
            else
              begin
                L.Add(ExpandFileName(Ruta));
              end;
          end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  result := L;
end; {getFilesFromProject}

function getNewFilesFromProject( LAnterior, LActual:TStringList): TStringList;
var
  L: TStringList;
  i: integer;
begin
  L:= TStringList.create;
  try
    L.Sorted := True;
    L.Duplicates := dupIgnore;
    L.CaseSensitive := False;
    for i := 0 to LActual.Count - 1 do
      begin
        if LAnterior.IndexOf(LActual[i]) < 0 then
        begin
          L.Add(LActual[i]);
        end;
      end;
    result := L;
  except
    L.Free;
    raise;
  end;
end; {getNewFilesFromProject}
                                                 
function getLanguageList: TLanguages;
var
  Fitxer: TStringList;
  Camps: TStringList;
  i, n: Integer;
begin
  Result := nil;
  Fitxer := TStringList.Create;
  Camps := TStringList.Create;

  try
    if fileExists('Languages\Languages.csv') then
      begin
        Fitxer.LoadFromFile('Languages\Languages.csv');
      end
    else
      begin
        Fitxer.Text := RS_LANGUAGES;
      end;
    n := 0;
    for i := 1 to Fitxer.Count - 1 do
      begin
        Camps.Delimiter := ';';
        Camps.StrictDelimiter := True;
        Camps.DelimitedText := Fitxer[i];
        if Camps.Count = 2 then
          begin
            SetLength(Result, n + 1);
            Result[n].Code := Camps[0];
            Result[n].Name := Camps[1];
            Inc(n);
          end;
    end;

  finally
    Camps.Free;
    Fitxer.Free;
  end;
end; {getLanguageList}

end.

