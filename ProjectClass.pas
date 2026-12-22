unit ProjectClass;

{$mode objfpc}{$H+}

interface

uses

  Classes, SysUtils, dialogs, IniFiles
  , ConstantsCode
  ;

type
  TProject = class

  private

    FProjectName: string; 
    FProjectPath: string;  
    FProjectType: string; //Lexer or Parser
    FJLexName: string;
    FCupName: string;       
    FRenameLexer: Boolean;
    FRenameCUPactions: Boolean;       
    FChanged: Boolean;  
    FMainClassFile: string;   
    FLastParam: string;
    FTestFileNoExt: Boolean;

    FAuxiliarJavaFiles: TStringList;        
    FTestFiles: TStringList;
    FResourceFiles: TStringList;
                                        
    procedure SetProjectName(const Value: string);  
    procedure SetProjectPath(const Value: string);
    procedure SetProjectType(const Value: string);   
    procedure SetJLexName(const Value: string);      
    procedure SetCupName(const Value: string);
    procedure SetMainClass(const Value: string);         
    procedure SetLastParam(const Value: string);

  published           
    property ProjectName:  string  read FProjectName write SetProjectName;
    property ProjectPath:  string  read FProjectPath write SetProjectPath;
    property ProjectType:  string  read FProjectType write SetProjectType;
    property JLexFilename: string  read FJLexName    write SetJLexName;
    property CupFilename:  string  read FCupName     write SetCupName;

    property RenameLexer:       Boolean read FRenameLexer      write FRenameLexer;
    property RenameCUPactions:  Boolean read FRenameCUPactions write FRenameCUPactions;
    property Changed:           Boolean read FChanged          write FChanged;

    property AuxiliarJavaFiles:TStringList read FAuxiliarJavaFiles write FAuxiliarJavaFiles;
    property TestFiles:TStringList         read FTestFiles         write FTestFiles;
    property ResourceFiles:TStringList     read FResourceFiles     write FResourceFiles;
                                                                                        
    property MainClassFile:     string  read FMainClassFile    write SetMainClass;
    property LastParam:         string  read FLastParam        write SetLastParam;
    property TestFileNoExt:     Boolean read FTestFileNoExt    write FTestFileNoExt;

  public


    constructor Create;
                         
    function  toString: string; override;
    function  ConfigFileExists: Boolean;
    procedure LoadProject (pConfigFilename: string ='');
    procedure SaveProject;                                    
    procedure ClearProject;

    function  Validate(const pRoot:string):string;  
    function  DeleteProjectFile(FileName, FileType: string): boolean;

    function  GetConfigFilename: string;
    function  GetJLexFileName: string;
    function  GetCupFileName: string;
    function  GetJavaFilePath: string;        
    function  GetParserFileName(pUser, pDomain:string): string;

    function  GetJavaFilePath(pUser, pDomain:string): string;
    function  GetJLexFilePath: string;
    function  GetCupFilePath: string;
    function  GetClassFilePath: string;
    function  GetResourceFilePath: string;   
    function  GetTestFilePath: string;

  end;

implementation

constructor TProject.Create;
begin
  inherited Create;     
  FProjectName:='';
  FProjectPath:='';
  FProjectType:='';
  FJLexName:='';
  FCupName:='';
  FRenameLexer := true;
  FRenameCUPactions := true;
  FChanged := false;
                              
  FMainClassFile := '';
  FLastParam := '';
  FTestFileNoExt := false;

  FTestFiles := TStringList.Create;
  FTestFiles.Sorted        := True;
  FTestFiles.Duplicates    := dupIgnore;
  FTestFiles.CaseSensitive := False;

  FAuxiliarJavaFiles := TStringList.Create;
  FAuxiliarJavaFiles.Sorted         := True;
  FAuxiliarJavaFiles.Duplicates     := dupIgnore;
  FAuxiliarJavaFiles.CaseSensitive  := False;

  FResourceFiles := TStringList.Create;
  FResourceFiles.Sorted        := True;
  FResourceFiles.Duplicates    := dupIgnore;
  FResourceFiles.CaseSensitive := False;

end;  {Create}

procedure TProject.ClearProject;
begin
  FProjectName:='';
  FProjectPath:='';
  FProjectType:='';
  FJLexName:='';
  FCupName:='';
  FRenameLexer := true;
  FRenameCUPactions := true;
  FChanged := false;
  FAuxiliarJavaFiles.clear;
  FTestFiles.clear;
  FResourceFiles.clear;
  FMainClassFile := '';      
  FLastParam := '';
  FTestFileNoExt := false;
end;


procedure TProject.LoadProject (pConfigFilename: string ='');
var
  Ini: TIniFile;
  tmpStr:String;
begin
  if pConfigFilename ='' then
    Ini := TIniFile.Create(GetConfigFilename)
  else
    begin
      Ini := TIniFile.Create(pConfigFilename)
    end;

  try
    FProjectName := Ini.ReadString( 'General', 'ProjectName', '');
    FProjectPath := Ini.ReadString( 'General', 'ProjectPath', '');     
    FProjectType := Ini.ReadString( 'General', 'ProjectType', '');
    FJLexName := Ini.ReadString( 'General', 'JLexFilename', '');         
    FCupName := Ini.ReadString( 'General', 'CupFilename', '');
    FRenameLexer := (Ini.ReadString( 'General', 'RenameLexer', '') = 'Yes') ;  
    FRenameCUPactions := (Ini.ReadString( 'General', 'RenameActions', '') = 'Yes') ;

    tmpStr := ini.ReadString('OtherFiles', 'TestFiles', '');
    tmpStr := stringReplace(tmpStr,'%PROJECTSPATH%', FProjectPath, [rfReplaceAll, rfIgnoreCase]);           
    FTestFiles.Clear;
    FTestFiles := TStringList.Create;
    FTestFiles.Delimiter := ';';
    FTestFiles.StrictDelimiter := true;
    FTestFiles.DelimitedText := tmpStr;

    tmpStr := ini.ReadString('OtherFiles', 'JavaFiles', '');
    tmpStr := stringReplace(tmpStr,'%PROJECTSPATH%', FProjectPath, [rfReplaceAll, rfIgnoreCase]);
    FAuxiliarJavaFiles.Clear;
    FAuxiliarJavaFiles := TStringList.Create;
    FAuxiliarJavaFiles.Delimiter := ';';
    FAuxiliarJavaFiles.StrictDelimiter := true;
    FAuxiliarJavaFiles.DelimitedText := tmpStr;

    tmpStr := ini.ReadString('OtherFiles', 'ResourceFiles', '');
    tmpStr := stringReplace(tmpStr,'%PROJECTSPATH%', FProjectPath, [rfReplaceAll, rfIgnoreCase]);  
    FResourceFiles.Clear;
    FResourceFiles := TStringList.Create;
    FResourceFiles.Delimiter := ';';
    FResourceFiles.StrictDelimiter := true;
    FResourceFiles.DelimitedText := tmpStr;

    FMainClassFile := Ini.ReadString( 'Run', 'MainClass', '');   
    FLastParam := Ini.ReadString( 'Run', 'LastParam', '');
    FTestFileNoExt := (Ini.ReadString( 'Run', 'IgnoreTestfileExt', '') = 'Yes') ;

  finally
    Ini.Free;
  end;


end;   {LoadProject}


procedure TProject.SaveProject;
var
  Ini: TIniFile;
  Ruta: string;
  tmpStr: string;
begin

  Ruta := IncludeTrailingPathDelimiter(FProjectPath);    
  if ( not DirectoryExists(Ruta) ) then  CreateDir(Ruta);
  
  Ruta := IncludeTrailingPathDelimiter(FProjectPath + PROJECT_IDE_PATH );
  if ( not DirectoryExists(Ruta) ) then  CreateDir(Ruta);

  if (FProjectPath <> '') and (FProjectName<>'') then
    begin
      Ini := TIniFile.Create(GetConfigFilename);
      try                                                         
        Ini.WriteString('IDE', 'Name', APP_NAME);
        Ini.WriteString('IDE', 'Version', APP_VERSION);
        Ini.WriteString('General', 'ProjectName', FProjectName);
        Ini.WriteString('General', 'ProjectPath', FProjectPath);
        Ini.WriteString('General', 'ProjectType', FProjectType);  
        Ini.WriteString('General', 'JLexFilename', FJLexName);
        Ini.WriteString('General', 'CupFilename', FCupName);
        if FRenameLexer then         
           Ini.WriteString('General', 'RenameLexer', 'Yes')
        else   
           Ini.WriteString('General', 'RenameLexer', 'No');        
        if FRenameCUPactions then
           Ini.WriteString('General', 'RenameActions', 'Yes')
        else
           Ini.WriteString('General', 'RenameActions', 'No');

        FTestFiles.Delimiter := ';';
        FTestFiles.StrictDelimiter := true;
        tmpStr := FTestFiles.DelimitedText;
        tmpStr := stringReplace(tmpStr, FProjectPath, '%PROJECTSPATH%', [rfReplaceAll, rfIgnoreCase]);
        Ini.WriteString('OtherFiles', 'TestFiles', tmpStr);

        FAuxiliarJavaFiles.Delimiter := ';';
        FAuxiliarJavaFiles.StrictDelimiter := true;    
        tmpStr := FAuxiliarJavaFiles.DelimitedText;
        tmpStr := stringReplace(tmpStr, FProjectPath, '%PROJECTSPATH%', [rfReplaceAll, rfIgnoreCase]);
        Ini.WriteString('OtherFiles', 'JavaFiles', tmpStr);

        FResourceFiles.Delimiter := ';';
        FResourceFiles.StrictDelimiter := true;
        tmpStr := FResourceFiles.DelimitedText;
        tmpStr := stringReplace(tmpStr, FProjectPath, '%PROJECTSPATH%', [rfReplaceAll, rfIgnoreCase]);
        Ini.WriteString('OtherFiles', 'ResourceFiles', tmpStr);

        Ini.WriteString('Run', 'MainClass', FMainClassFile);    
        Ini.WriteString('Run', 'LastParam', FLastParam);
        if FTestFileNoExt then
           Ini.WriteString('Run', 'IgnoreTestfileExt', 'Yes')
        else
           Ini.WriteString('Run', 'IgnoreTestfileExt', 'No');

        Ini.UpdateFile;

      finally
        Ini.Free;
      end;
    end ;

end;   {SaveProject}


procedure TProject.SetProjectName(const Value: string);
begin
  if FProjectName <> Value then
    begin
      FProjectName := Value;
    end;
end;  {SetProjectName}


procedure TProject.SetProjectPath(const Value: string);
begin
  if FProjectPath <> Value then
  begin
    FProjectPath := Value;
  end;
end;   {SetProjectPath}


procedure TProject.SetProjectType(const Value: string);
begin
  if FProjectType <> Value then
    begin
      FProjectType := Value;
    end;
end;  {SetProjectType}


procedure TProject.SetJLexName(const Value: string);
begin
  if FJLexName <> Value then
    begin
      FJLexName := Value;
    end;
end;  {SetJLexName}


procedure TProject.SetCupName(const Value: string);
begin
  if FCupName <> Value then
    begin
      FCupName := Value;
    end;
end;  {SetCupName}

procedure TProject.SetMainClass(const Value: string);
begin
  if FMainClassFile <> Value then
    begin
      FMainClassFile := Value;
    end;
end;  {SetMainClass}

procedure TProject.SetLastParam(const Value: string);
begin
  if FLastParam <> Value then
    begin
      FLastParam := Value;
    end;
end;  {SetLastParam}
                 
function TProject.DeleteProjectFile(FileName, FileType: string): boolean;
var
  i: integer;
begin
  if FileType = 'JavaUserFile' then
    begin
      i := FAuxiliarJavaFiles.IndexOf(filename);
      if i >= 0 then FAuxiliarJavaFiles.Delete(i);
    end
  else if FileType = 'TestFile' then
    begin
      i := FTestFiles.IndexOf(filename);
      if i >= 0 then FTestFiles.Delete(i);
    end        
  else if FileType = 'ResourceFile' then
    begin
      i := FResourceFiles.IndexOf(filename);
      if i >= 0 then FResourceFiles.Delete(i);
    end
  else if not (FileType = 'ClassFile') then
    exit(false);

  deleteFile(filename);
  Fchanged := true;
  SaveProject;
  FChanged := false;

  result := true;
end;


function TProject.Validate(const pRoot:string):string;
var
  R: string;
  i: integer;
begin
  R := '';

  if (FProjectType = 'Parser') and (FCupName = '') then
    begin
      R := R + LineEnding + 'Cup file name must be set in a parser project.';
    end;

  if FAuxiliarJavaFiles.Count > 0 then
    begin
      for i := 0 to FAuxiliarJavaFiles.Count - 1 do
        begin
          if not FileExists(FAuxiliarJavaFiles[i]) then
            begin
              R := R + LineEnding
                   + 'Java File ' + FAuxiliarJavaFiles[i] + ' doesn''t exists.';
            end;
        end;
    end;

  if R <> '' then
    R:='Project validation:' + lineEnding + R;
  Result := R;

end;


function TProject.ConfigFileExists: Boolean;
begin                      
  if (FProjectPath = '') or (FProjectName = '') then
    Result := False
  else
    Result := FileExists(GetConfigFilename);
end; {ConfigFileExists}

 
function TProject.GetConfigFilename: string;
begin
  if (FProjectPath <> '') and (FProjectName<>'') then
    Result := FProjectPath + PROJECT_IDE_PATH + FProjectName + '.prj'
  else
    Result := '';
end;  {GetConfigFilename}


function TProject.GetTestFilePath: string;
begin
  if (FProjectPath <> '') then
    Result := FProjectPath + TEST_FILES_PATH
  else
    Result := '';
end;  {GetJLexFilename}


function TProject.GetJLexFilename: string;
begin
  if (FProjectPath <> '') and (FJLexName<>'') then
    Result := FProjectPath + CUPLEX_SOURCE_PATH + FJLexName
  else
    Result := '';
end;  {GetJLexFilename}


function TProject.GetJLexFilePath: string;
begin
  if (FProjectPath <> '') then
    Result := FProjectPath + CUPLEX_SOURCE_PATH
  else
    Result := '';
end;  {GetJLexFilename}


function TProject.GetCupFilename: string;
begin
  if (FProjectPath <> '') and (FCupName<>'') then
    Result := FProjectPath + CUPLEX_SOURCE_PATH + FCupName
  else
    Result := '';
end;  {GetCupFilename}


function  TProject.GetCupFilePath: string;   
begin
  if (FProjectPath <> '') then
    Result := FProjectPath + CUPLEX_SOURCE_PATH
  else
    Result := '';
end;  {GetCupFilename}


function  TProject.GetJavaFilePath: string;
begin
  if (FProjectPath <> '') then
    Result := FProjectPath + JAVA_SOURCE_PATH
  else
    Result := '';
end;  {GetJavaFilePath}


function TProject.GetJavaFilePath(pUser, pDomain:string): string;
begin
  if (FProjectPath <> '') then
    Result := FProjectPath + JAVA_SOURCE_PATH + pDomain + '\' + pUser + '\'
  else
    Result := '';
end;  {GetJavaFilePath}


function  TProject.GetParserFileName(pUser, pDomain:string): string;
begin
  if (FProjectPath <> '') then
    Result := FProjectPath + JAVA_SOURCE_PATH + pDomain
              + '\' + pUser + '\' + 'parser.java'
  else
    Result := '';
end;   {GetParserFileName}


function  TProject.GetClassFilePath: string;
begin
  if (FProjectPath <> '') then
    Result := FProjectPath + CLASS_FILES_PATH
  else
    Result := '';
end;  {GetClassFilePath}
                     
function TProject.GetResourceFilePath: string;
begin
  if (FProjectPath <> '') then
    Result := FProjectPath + RESOURCE_FILES_PATH
  else
    Result := '';
end;  {GetResourceFilePath}

function  TProject.ToString: string;
var
  s: string;
begin
  s:='';
                                               
  s := s + '[IDE]' + LineEnding;
  s := s + 'Name=' + APP_NAME + LineEnding;
  s := s + 'Version=' + APP_VERSION + LineEnding;
  s := s + LineEnding;
  s := s + '[General]' + LineEnding;
  s := s + 'ProjectName=' + FProjectName + LineEnding;
  s := s + 'ProjectPath='+ FProjectPath + LineEnding;
  s := s + 'ProjectType='+ FProjectType + LineEnding;
  s := s + 'JLexFilename='+ FJLexName + LineEnding;
  s := s + 'CupFilename='+ FCupName + LineEnding;
  if FRenameLexer then
     s := s + 'RenameLexer=' + 'Yes'+ LineEnding
  else
     s := s + 'RenameLexer='+ 'No'+ LineEnding;
  if FRenameCUPactions then
     s := s + 'RenameActions=' + 'Yes'+ LineEnding
  else
     s := s + 'RenameActions='+ 'No'+ LineEnding;              
  s := s + LineEnding;

  s := s + '[OtherFiles]' + LineEnding;
  FTestFiles.Delimiter := ';';
  FTestFiles.StrictDelimiter := true;
  s := s + 'TestFiles=' + FTestFiles.DelimitedText + LineEnding;

  FAuxiliarJavaFiles.Delimiter := ';';
  FAuxiliarJavaFiles.StrictDelimiter := true;
  s := s + 'JavaFiles=' + FAuxiliarJavaFiles.DelimitedText + LineEnding;
                                                                          
  FResourceFiles.Delimiter := ';';
  FResourceFiles.StrictDelimiter := true;
  s := s + 'ResourceFiles=' + FResourceFiles.DelimitedText + LineEnding;

  s := s + '[Run]' + LineEnding;      
  s := s + 'MainClass='+ FMainClassFile + LineEnding;    
  s := s + 'LastParam='+ FLastParam + LineEnding;
  if FTestFileNoExt then
     s := s + 'IgnoreTestfileExt=' + 'Yes'+ LineEnding
  else
     s := s + 'IgnoreTestfileExt='+ 'No'+ LineEnding;
  result := s;

end;  {ToString}

end.

