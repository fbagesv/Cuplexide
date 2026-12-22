unit IdeClass;

{$mode objfpc}{$H+}

interface

uses

  Classes, SysUtils, Dialogs, IniFiles
  ;

type
  TIde = class
  private

    FUserName: string;
    FUserDomain: string;      
    FLanguage: string;

    FProjectsPath: string;
    FJavaPath:     string;
    FJavacPath:    string;
    FClassPath:    string;
    FJlexPath:     string;
    FCupPath:      string;

    FProject1Path: string;
    FProject2Path: string;
    FProject3Path: string;
    FProject4Path: string;
    FProject5Path: string;
                              
    FFileName:     string;
    FChanged:      Boolean;
    FCompleted:    Boolean;

    procedure SetUserName(const Value: string);  
    procedure SetUserDomain(const Value: string);    
    procedure SetLanguage(const Value: string);
    procedure SetProjectsPath(const Value: string);

    procedure SetJavaPath(const Value: string);
    procedure SetJavacPath(const Value: string);
    procedure SetClassPath(const Value: string);

    procedure SetJlexPath(const Value: string);
    procedure SetCupPath(const Value: string);

    procedure SetProject1Path(const Value: string);
    procedure SetProject2Path(const Value: string);
    procedure SetProject3Path(const Value: string);
    procedure SetProject4Path(const Value: string);
    procedure SetProject5Path(const Value: string);

    function  SetGetCompleted: boolean;

  public

    constructor Create;
    function  GetConfigFilename: string;  
    function  ConfigFileExists: Boolean;

    procedure LoadConfig;
    procedure SaveConfig;
    procedure SetDefaults;

    property ConfigFileName: string   read FFileName         write FFileName;
    property Changed:        Boolean  read FChanged          write FChanged;
    property Completed:      Boolean  read SetGetCompleted;
    property UserName:       string   read FUserName         write SetUserName;
    property UserDomain:     string   read FUserDomain       write SetUserDomain;    
    property Language:       string   read FLanguage         write SetLanguage;
    property ProjectsPath:   string   read FProjectsPath     write SetProjectsPath;
    property JavaPath:       string   read FJavaPath         write SetJavaPath;
    property JavacPath:      string   read FJavacPath        write SetJavacPath;
    property ClassPath:      string   read FClassPath        write SetClassPath;
    property JlexPath:       string   read FJlexPath         write SetJlexPath;
    property CupPath:        string   read FCupPath          write SetCupPath;
    property Project1Path:   string   read FProject1Path     write SetProject1Path;
    property Project2Path:   string   read FProject2Path     write SetProject2Path;
    property Project3Path:   string   read FProject3Path     write SetProject3Path;
    property Project4Path:   string   read FProject4Path     write SetProject4Path;
    property Project5Path:   string   read FProject5Path     write SetProject5Path;

  end;

implementation

constructor TIde.Create;
begin
  inherited Create;
  if FileExists(GetConfigFilename) then
    begin
      LoadConfig
    end
  else
    begin
      SetDefaults;
      FChanged := True;
      FCompleted := False;
      saveConfig;
    end;

end;  {Create}


function TIde.GetConfigFilename: string;
var
  ExeName: string;
begin
  ExeName := ParamStr(0);
  Result := ChangeFileExt(ExeName, '.ini');
end;  {GetConfigFilename}


function TIde.ConfigFileExists: Boolean;
var
  FileName: string;
begin
  FileName := ChangeFileExt(ParamStr(0), '.ini');
  Result := FileExists(FileName);
end; {ConfigFileExists}


procedure TIde.SetDefaults;
begin
  FFilename     := GetConfigFilename;
  FUserName     := '';
  FUserDomain   := '';
  FProjectsPath := '';
  FJavaPath     := '';
  FJavacPath    := '';
  FClassPath    := '';
  FJlexPath     := '';
  FCupPath      := '';
  FProject1Path := '';
  FProject2Path := '';
  FProject3Path := '';
  FProject4Path := '';
  FProject5Path := '';
  FChanged      := True;
  FCompleted    := False;
end;  {SetDefaults}


procedure TIde.LoadConfig;
var
  Ini: TIniFile;
begin                      
  FFilename := GetConfigFilename;
  Ini := TIniFile.Create(FFileName);
  try
    FUserName     := Ini.ReadString( 'General', 'username', '');
    FUserDomain   := Ini.ReadString( 'General', 'userdomain', '');   
    FLanguage     := Ini.ReadString( 'General', 'language', '');
    FProjectsPath := Ini.ReadString( 'General', 'projectsPath', '');
    FJavaPath     := Ini.ReadString( 'Java', 'javaPath', '');
    FJavacPath    := Ini.ReadString( 'Java', 'javacPath', '');
    FClassPath    := Ini.ReadString( 'Java', 'classPath', '');
    FJlexPath     := Ini.ReadString( 'Tools', 'jlexPath', '');
    FCupPath      := Ini.ReadString( 'Tools', 'cupPath', '');
    FProject1Path := Ini.ReadString( 'Projects', 'project1Path', '');
    FProject2Path := Ini.ReadString( 'Projects', 'project2Path', '');
    FProject3Path := Ini.ReadString( 'Projects', 'project3Path', '');
    FProject4Path := Ini.ReadString( 'Projects', 'project4Path', '');
    FProject5Path := Ini.ReadString( 'Projects', 'project5Path', '');
    FChanged      := False;
    FCompleted    := (Trim(FUserName) <> '')
                 and (Trim(FUserDomain) <> '')
                 and (Trim(FLanguage) <> '')
                 and (Trim(FProjectsPath) <> '')
                 and (Trim(FJavaPath) <> '')
                 and (Trim(FJavacPath) <> '')
                 and (Trim(FJlexPath) <> '')
                 and (Trim(FCupPath) <> '')  ;
  finally
    Ini.Free;
  end;
end;   {LoadConfig}


procedure TIde.SaveConfig;
var
  Ini: TIniFile;
  DirName: string;
begin
  if not FChanged then   Exit;
  DirName := ExtractFileDir(ExpandFileName(FFileName));
  if (DirName <> '') and not DirectoryExists(DirName) then
    if not ForceDirectories(DirName) then
      begin
        raise Exception.CreateFmt( 'No s''ha pogut crear el directori: %s', [DirName])
      end;
  Ini := TIniFile.Create(FFileName);
  try
    Ini.WriteString('General',  'username',     FUserName);
    Ini.WriteString('General',  'userdomain',   FUserDomain);
    Ini.WriteString('General',  'projectsPath', FProjectsPath);   
    Ini.WriteString('General',  'language',     FLanguage);
    Ini.WriteString('Java',     'javaPath',     FJavaPath);
    Ini.WriteString('Java',     'javacPath',    FJavacPath);
    Ini.WriteString('Java',     'classPath',    FClassPath);
    Ini.WriteString('Tools',    'jlexPath',     FJlexPath);
    Ini.WriteString('Tools',    'cupPath',      FCupPath);
    Ini.WriteString('Projects', 'project1Path', FProject1Path);
    Ini.WriteString('Projects', 'project2Path', FProject2Path);
    Ini.WriteString('Projects', 'project3Path', FProject3Path);
    Ini.WriteString('Projects', 'project4Path', FProject4Path);
    Ini.WriteString('Projects', 'project5Path', FProject5Path);
    Ini.UpdateFile;
    FChanged := False;
  finally
    Ini.Free;
  end;
end;   {SaveConfig}


procedure TIde.SetProjectsPath(const Value: string);
begin
  if FProjectsPath <> Value then
  begin
    FProjectsPath := Value;
    FChanged := True;
  end;
end;   {SetProjectsPath}


procedure TIde.SetJavaPath(const Value: string);
begin
  if FJavaPath <> Value then
  begin
    FJavaPath := Value;
    FChanged := True;
  end;
end; {SetJavaPath}


procedure TIde.SetJavacPath(const Value: string);
begin
  if FJavacPath <> Value then
  begin
    FJavacPath := Value;
    FChanged := True;
  end;
end;  {SetJavacPath}


function TIde.SetGetCompleted: boolean;
begin
  FCompleted := (Trim(FUserName) <> '')
             and (Trim(FUserDomain) <> '')
             and (Trim(FProjectsPath) <> '')
             and (Trim(FJavaPath) <> '')
             and (Trim(FJavacPath) <> '')
             and (Trim(FJlexPath) <> '')
             and (Trim(FCupPath) <> '')
             ;
  result := FCompleted;
end;  {SetCompleted}


procedure TIde.SetClassPath(const Value: string);
begin
  if FClassPath <> Value then
  begin
    FClassPath := Value;
    FChanged := True;
  end;
end;   {SetClassPath}


procedure TIde.SetJlexPath(const Value: string);
begin
  if FJlexPath <> Value then
  begin
    FJlexPath := Value;
    FChanged := True;
  end;
end; {SetJlexPath}


procedure TIde.SetCupPath(const Value: string);
begin
  if FCupPath <> Value then
  begin
    FCupPath := Value;
    FChanged := True;
  end;
end;   {SetCupPath}


procedure TIde.SetProject1Path(const Value: string);
begin
  if FProject1Path <> Value then
  begin
    FProject1Path := Value;
    FChanged := True;
  end;
end;     {SetProject1Path}


procedure TIde.SetProject2Path(const Value: string);
begin
  if FProject2Path <> Value then
  begin
    FProject2Path := Value;
    FChanged := True;
  end;
end;    {SetProject2Path}


procedure TIde.SetProject3Path(const Value: string);
begin
  if FProject3Path <> Value then
  begin
    FProject3Path := Value;
    FChanged := True;
  end;
end;  {SetProject3Path}


procedure TIde.SetProject4Path(const Value: string);
begin
  if FProject4Path <> Value then
  begin
    FProject4Path := Value;
    FChanged := True;
  end;
end;   {SetProject4Path}


procedure TIde.SetProject5Path(const Value: string);
begin
  if FProject5Path <> Value then
  begin
    FProject5Path := Value;
    FChanged := True;
  end;
end;  {SetProject5Path}


procedure TIde.SetUserName(const Value: string);
begin
  if FUserName <> Value then
  begin
    FUserName := Value;
    FChanged := True;
  end;
end;  {SetUserName}


procedure TIde.SetUserDomain(const Value: string);
begin
  if FUserDomain <> Value then
  begin
    FUserDomain := Value;
    FChanged := True;
  end;
end;   {SetUserDomain}
                          
procedure TIde.SetLanguage(const Value: string);
begin
  if FLanguage <> Value then
  begin
    FLanguage := Value;
    FChanged := True;
  end;
end;   {SetLanguage}

end.

