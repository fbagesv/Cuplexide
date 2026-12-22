unit IdeFormMain;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs,
  Menus, ComCtrls, ExtCtrls, StdCtrls, Buttons, EditBtn, FileUtil,
  LCLType, LCLIntf, LCLTranslator, LCLProc
  , AboutForm
  , ConstantsCode
  , IdeClass
  , IdeFormConfig
  , ProjectClass
  , ProjectFormNew       
  , ProjectFormEdit
  , FilepickerForm
  , UserDataDialog
  , UtilsCode
  , RunParamsForm
  ;

type
  TTreeNodeData = class
    nPath: string;
    nType: string;
  end;

type

  { TIDEForm }

  TIDEForm = class(TForm)
    BBtnCleanTrace: TBitBtn;
    BBtnCleanOutput: TBitBtn;
    BBtnHideLog: TBitBtn;
    BBtnShowLog: TBitBtn;
    ImageList1: TImageList;
    MainMenu: TMainMenu;
    Memo1: TMemo;
    MemoOutput: TMemo;
    MitNewJava: TMenuItem;
    MitNewTestFile: TMenuItem;
    PopUpMenuViewDoc: TMenuItem;
    MitRun: TMenuItem;
    PopUpMenuCloseProject: TMenuItem;
    PopUpMenuAddResource: TMenuItem;
    PopUpMenuNewTestFile: TMenuItem;
    PopUpMenuNewJavaFile: TMenuItem;
    PopUpMenuAddTest: TMenuItem;
    PopUpMenuAddJava: TMenuItem;
    PopUpMenuExecute: TMenuItem;
    PopUpMenuOpen: TMenuItem;
    PopUpMenuDelete: TMenuItem;
    PopUpMenuCompile: TMenuItem;
    PopUpMenuTest: TMenuItem;    
    MitReportProject: TMenuItem;
    MitEditProject: TMenuItem;
    MitProjectEmpty: TMenuItem;
    MitProject1: TMenuItem;
    MitProject2: TMenuItem;
    MitProject3: TMenuItem;
    MitProject4: TMenuItem;
    MitProject5: TMenuItem;
    MitAddTestFile: TMenuItem;
    MitCloseProject: TMenuItem;
    MitFile: TMenuItem;
    MitAddJava: TMenuItem;
    MitExit: TMenuItem;
    MitAbout: TMenuItem;
    MitConfigureIDE: TMenuItem;
    MitNewProject: TMenuItem;
    MitOpenProject: TMenuItem;
    MitOpenRecent: TMenuItem;
    MitProject: TMenuItem;
    MitAddResource: TMenuItem;
    MitCompile: TMenuItem;
    MitTools: TMenuItem;
    PgCtrlEditors: TPageControl;
    PanelBevel: TPanel;
    PanelRight: TPanel;
    PanelOutput: TPanel;
    PanelTrace: TPanel;
    PgCtrlOutput: TPageControl;
    PnlOutput: TPanel;
    PanelTree: TPanel;
    PanelEditors: TPanel;
    PopupMenu1: TPopupMenu;
    SBtnExit: TSpeedButton;
    Separator1: TMenuItem;
    Separator2: TMenuItem;
    Separator3: TMenuItem;
    Separator4: TMenuItem;
    Separator5: TMenuItem;
    Splitter1: TSplitter;
    Splitter2: TSplitter;
    Splitter3: TSplitter;
    TabCtrlEditors: TTabControl;
    TabOutput: TTabSheet;
    ToolBar: TToolBar;
    TBarOutputPanel: TToolBar;
    TBarTracePanel: TToolBar;
    TreeViewProject: TTreeView;

    procedure FormCreate(Sender: TObject);           // Create
    procedure ShowAboutDialog(Sender: TObject);      // About
    procedure EditIdeConfig(Sender: TObject);        // Configure IDE
    procedure ExitProgram(Sender: TObject);          // Exit IDE
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);

    procedure OpenSavedProject(Sender: TObject);     // Open project
    procedure OpenRecentProject(sender: TObject);    // Recent project
    procedure CreateNewProject(Sender: TObject);     // New project    
    procedure EditProject(Sender: TObject);          // Edit project
    procedure CloseProject(Sender: TObject);         // Close project
    procedure ReportProjectInfo(Sender: TObject);    // Output project info.
    procedure CompileProject(Sender: TObject);       // Compile project
    procedure ExecuteClass(Sender: TObject);         // Execute/test

    procedure AddJavaFile(Sender: TObject);          // Add java file
    procedure NewJavaFile(Sender: TObject);          // Create new java file
    procedure AddTestFile(Sender: TObject);          // Add test file
    procedure NewTestFile(Sender: TObject);          // Create new test file
    procedure AddResourceFile(Sender: TObject);      // Add resourde file
    procedure DeleteProjectFile(Sender: TObject);    // Delete project file
    procedure EditFile(Sender: TObject);             // Edit project file
    procedure ViewDocument(Sender: TObject);         // View resource document

    procedure BBtnHideLogClick(Sender: TObject);
    procedure BBtnShowLogClick(Sender: TObject);
    procedure BBtnCleanOutputClick(Sender: TObject);
    procedure BBtnCleanTraceClick(Sender: TObject);

    procedure PopupMenu1Popup(Sender: TObject);
    procedure TreeViewProjectMouseDown(Sender: TObject;
                                       Button: TMouseButton;
                                       Shift: TShiftState;
                                       X, Y: Integer);

  private
     
    IgnoreCloseQuery: Boolean;
    ClassFileList: TstringList;

    procedure LangSets;
    procedure LoadRecentProjectsToMenu;
    Procedure AddCurrentProjectToMenu;
    procedure ShowProjectFile(pFilename: string); 
    procedure LockMenu(pCause:integer);

    procedure OpenProjectByPath(const Ruta: string); 
    procedure doCloseProject;
    procedure Execute(const progr, params, testFile: string);

    procedure SaveModifiedFiles (const andCloseFile: boolean);
    procedure CloseFileEditor (const FileName: string; const askSave: boolean = false) ;

    procedure LoadTree;
    procedure ClearTree;

  public
                
     IdeConfig:  TIde;
     PrjConfig: TProject;



  end;

var
  IDEForm: TIDEForm;

implementation

{$R *.lfm}
uses
  EditorForm;

{ TIDEForm }


procedure TIDEForm.FormCreate(Sender: TObject);

begin
  inherited;
  IgnoreCloseQuery := false;

  LangSets;     
  MemoOutput.clear;
  Memo1.clear;

  PrjConfig := TProject.Create;

  IdeConfig := TIde.Create;    
  IdeConfig.ConfigFileName := ChangeFileExt(ParamStr(0), '.ini');
  if IdeConfig.ConfigFileExists then
    begin
      IdeConfig.LoadConfig;                    

      if ideConfig.Language <>'' then
        SetDefaultLang(ideConfig.Language, 'languages')
      else                  
        SetDefaultLang('en', 'languages');      

      Memo1.Lines.Add(RS_IDE_HELLO);

      if IdeConfig.Completed then
        begin
          LockMenu(LOCK_NO_PROJECT);
        end
      else
        begin
          EditIdeConfig(self);
        end;
      Memo1.Lines.Add(RS_IDE_LOADED);
      if (not IdeConfig.Completed) then
        begin
          LockMenu(LOCK_NO_CONFIG);
        end
      else
        begin
          LockMenu(LOCK_NO_PROJECT);
        end;
    end
  else
    begin
      EditIdeConfig(Self);  
      if (not IdeConfig.Completed) then
        begin
          LockMenu(LOCK_NO_CONFIG);
        end
      else
        begin
          LockMenu(LOCK_NO_PROJECT);
        end;
    end;

  ClassFileList:= tStringList.Create;

  Memo1.Lines.Add(RS_MENU_LOADED);

  LoadRecentProjectsToMenu;
  if IdeConfig.changed then
    IdeConfig.SaveConfig;
  Memo1.Lines.Add(RS_IDE_READY);

end;   {FormCreate}


                   
procedure TIDEForm.ExitProgram(Sender: TObject);
begin
  if PrjConfig <> nil then
    doCloseProject;
  Close;
end;   {ExitProgram}



procedure TIDEForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if IgnoreCloseQuery then
     canClose := true
  else
     CanClose := MessageDlg(RS_MSG_TITLE, RS_MSG_CONFIRM_EXIT, mtConfirmation, [mbYes, mbNo], 0) = mrYes;

end;  {FormCloseQuery}




Procedure TIDEForm.LoadRecentProjectsToMenu;
var                                            
  Projectes: array[1..5] of string;
  i, j: Integer;
begin

  Projectes[1] := IdeConfig.Project1Path;
  Projectes[2] := IdeConfig.Project2Path;
  Projectes[3] := IdeConfig.Project3Path;
  Projectes[4] := IdeConfig.Project4Path;
  Projectes[5] := IdeConfig.Project5Path;

  for i := 1 to 5 do
    begin
      if (Projectes[i] <> '') then
        begin
          if not FileExists(Projectes[i]) then
            begin
              Projectes[i] := '';
            end;
        end;
    end;

  for i := 1 to 5 do
    begin
      if (Projectes[i] <> '') then
        begin
          for j := i+1 to 5 do
            if SameText(Projectes[i], Projectes[j]) then
              begin
                Projectes[j] := '';
              end;
        end;
    end;

  for i := 1 to 5 do
    begin
      if (Projectes[i] = '') then
        begin
          for j := i to 4 do
            begin
              Projectes[j] := Projectes[j + 1];
            end;
          Projectes[5] := '';
        end;
    end;

  if trim(Projectes[1]) <> '' then
    begin
      IdeConfig.Project1Path := Projectes[1];       
      MitProject1.caption := ChangeFileExt(ExtractFileName(IdeConfig.Project1Path), '');
      MitProject1.hint := ExcludeTrailingPathDelimiter(IdeConfig.Project1Path);
      MitProject1.Onclick := @OpenRecentProject;
      MitProject1.visible := true;

      MitProjectEmpty.visible := false;
    end
  else
    begin                
      IdeConfig.Project1Path := '';
      MitProject1.caption := '';
      MitProject1.hint := '';
      MitProject1.visible := false;             

      MitProjectEmpty.visible := true;
    end;

  if trim(Projectes[2]) <> '' then
    begin
      IdeConfig.Project2Path := Projectes[2];
      MitProject2.caption := ChangeFileExt(ExtractFileName(IdeConfig.Project2Path), '');
      MitProject2.hint := ExcludeTrailingPathDelimiter(IdeConfig.Project2Path);
      MitProject2.Onclick := @OpenRecentProject;
      MitProject2.visible := true;
    end
  else
    begin
      IdeConfig.Project2Path := '';
      MitProject2.caption := '';
      MitProject2.hint := '';
      MitProject2.visible := false;
    end;               

  if trim(Projectes[3]) <> '' then
    begin
      IdeConfig.Project3Path := Projectes[3];
      MitProject3.caption := ChangeFileExt(ExtractFileName(IdeConfig.Project3Path), '');
      MitProject3.hint := ExcludeTrailingPathDelimiter(IdeConfig.Project3Path);
      MitProject3.Onclick := @OpenRecentProject;
      MitProject3.visible := true;
    end
  else
    begin
      IdeConfig.Project3Path := '';
      MitProject3.caption := '';
      MitProject3.hint := '';
      MitProject3.visible := false;
    end;

  if trim(Projectes[4]) <> '' then
    begin
      IdeConfig.Project4Path := Projectes[4];
      MitProject4.caption := ChangeFileExt(ExtractFileName(IdeConfig.Project4Path), '');
      MitProject4.hint := ExcludeTrailingPathDelimiter(IdeConfig.Project4Path);
      MitProject4.Onclick := @OpenRecentProject;
      MitProject4.visible := true;
    end
  else
    begin
      IdeConfig.Project4Path := '';
      MitProject4.caption := '';
      MitProject4.hint := '';
      MitProject4.visible := false;
    end;      

  if trim(Projectes[5]) <> '' then
    begin
      IdeConfig.Project5Path := Projectes[5];
      MitProject5.caption := ChangeFileExt(ExtractFileName(IdeConfig.Project5Path), '');
      MitProject5.hint := ExcludeTrailingPathDelimiter(IdeConfig.Project5Path);
      MitProject5.Onclick := @OpenRecentProject;
      MitProject5.visible := true;
    end
  else
    begin
      IdeConfig.Project5Path := '';
      MitProject5.caption := '';
      MitProject5.hint := '';
      MitProject5.visible := false;
    end;

end;  {LoadRecentProjectsToMenu}


Procedure TIDEForm.AddCurrentProjectToMenu;
var
  Projectes: array[1..5] of string;
  i, j: Integer;
  ProjectPath: string;
begin

  if PrjConfig.GetConfigFilename = '' then exit;    
  if PrjConfig.GetConfigFilename = IdeConfig.Project1Path then exit;

  ProjectPath := PrjConfig.GetConfigFilename;

  Projectes[1] := IdeConfig.Project1Path;
  Projectes[2] := IdeConfig.Project2Path;
  Projectes[3] := IdeConfig.Project3Path;
  Projectes[4] := IdeConfig.Project4Path;
  Projectes[5] := IdeConfig.Project5Path;

  for i := 2 to 5 do
  begin
    if SameText(Projectes[i], ProjectPath) then
    begin
      for j := i to 4 do
        begin
          Projectes[j] := Projectes[j + 1];
        end;
      Projectes[5] := '';
      Break;
    end;
  end;

  for i := 5 downto 2 do
    Projectes[i] := Projectes[i - 1];

  Projectes[1] := ProjectPath;

  IdeConfig.Project1Path := Projectes[1];
  IdeConfig.Project2Path := Projectes[2];
  IdeConfig.Project3Path := Projectes[3];
  IdeConfig.Project4Path := Projectes[4];
  IdeConfig.Project5Path := Projectes[5];

  LoadRecentProjectsToMenu;

end;  {AddCurrentProjectToMenu}




procedure TIDEForm.OpenProjectByPath(const Ruta: string);
begin

  if PrjConfig = nil then PrjConfig.Create;

  PrjConfig.LoadProject(Ruta);
  PrjConfig.Changed := false;
  ShowProjectFile(PrjConfig.GetJLexFilename);
  if PrjConfig.ProjectType = 'Parser' then
     ShowProjectFile(PrjConfig.GetCupFilename);
  LockMenu(LOCK_PROJECT_ASSIGNED);

  LoadTree;

  Memo1.Lines.Add(RS_RECENT_PRJ_OPENED + PrjConfig.ProjectName );

end;  {OpenProjectByPath}


procedure TIDEForm.ShowProjectFile(pFilename: string);
var
  newTabSheet: TTabSheet;
  Editor: TEditor;
  tmpStr: string;
begin

  newTabSheet := TTabSheet.Create(PgCtrlEditors);
  newTabSheet.PageControl := PgCtrlEditors;
  newTabSheet.Caption := ExtractFileName(pFilename);

  Editor := TEditor.Create(newTabSheet);   
  Editor.SourceFilename:= pFilename;
  Editor.Config (self);
  Editor.AssignHightLighter(self);

  tmpStr := ExtractFileExt(pFileName);
  if (tmpStr = '.lex') or (tmpStr = '.cup') then
    Editor.ButtonBar.BBtnClose.visible := False;

  Editor.Parent := newTabSheet;
  Editor.BorderStyle := bsNone;
  Editor.Align := alClient;

  try
    Editor.SynEdit1.Lines.LoadFromFile(pFilename);
  except
    on E: Exception do
    begin
      Editor.Free;
      newTabSheet.Free;
      MessageDlg(RS_MSG_TITLE, 'Fatal error opening: ' + E.Message, mtError, [mbOK], 0);
      Exit;
    end;
  end;

  Editor.SourceFilename := pFilename;

  PgCtrlEditors.activePage := newTabSheet;
  PanelBevel.caption := 'Current project: [' + PrjConfig.ProjectName + ']';

  Editor.Show;

end;  {ShowProjectFile}



procedure TIDEForm.LockMenu(pCause:integer);
begin
  if pCause =  LOCK_NO_CONFIG then
    begin
      MitNewProject.Enabled:= false;    
      MitOpenProject.Enabled:= false;
      MitOpenRecent.Enabled:= false;     
      MitCloseProject.Enabled:= false;
      MitAddJava.Enabled:= false;              
      MitAddtestFile.Enabled:= false;
      MitAddResource.Enabled:= false;
      MitNewJava.Enabled:= false;
      MitNewTestFile.Enabled:= false;
      MitEditProject.Enabled:= false;
      MitCompile.Enabled:= false;
      MitReportProject.Enabled:= false;    
      MitRun.Enabled:= false;
    end
  else if pCause =  LOCK_CONFIG_OK then
    begin
      MitNewProject.Enabled:= true;
      MitOpenProject.Enabled:= true;
      MitOpenRecent.Enabled:= true;
    end
  else if pCause =  LOCK_NO_PROJECT then
    begin        
      MitNewProject.Enabled:= true;
      MitOpenProject.Enabled:= true;
      MitOpenRecent.Enabled:= true;
      MitCloseProject.Enabled:= false;
      MitAddJava.Enabled:= false;
      MitAddResource.Enabled:= false;     
      MitNewJava.Enabled:= false;
      MitNewTestFile.Enabled:= false;
      MitEditProject.Enabled:= false;
      MitAddtestFile.Enabled:= false;
      MitCompile.Enabled:= false;           
      MitReportProject.Enabled:= false;    
      MitRun.Enabled:= false;
    end
  else if pCause =  LOCK_PROJECT_ASSIGNED then
    begin
      MitNewProject.Enabled:= false;
      MitOpenProject.Enabled:= false;
      MitOpenRecent.Enabled:= false;
      MitCloseProject.Enabled:= True;
      MitAddJava.Enabled:= True;
      MitAddResource.Enabled:= True;    
      MitNewJava.Enabled:= True;
      MitNewTestFile.Enabled:= True;
      MitEditProject.Enabled:= True;
      MitAddtestFile.Enabled:= True;
      MitCompile.Enabled:= True;
      MitReportProject.Enabled:= True;    
      MitRun.Enabled:= true;
    end;
end;

procedure TIDEForm.LangSets;
begin
  Caption := RS_MSG_TITLE;

  MitFile.caption                := RS_FILE_MENU;
  MitNewProject.caption          := RS_NEW_PROJECT;
  MitOpenProject.caption         := RS_OPEN_PROJECT;
  MitOpenRecent.caption          := RS_REOPEN_PROJECT;
  MitCloseProject.caption        := RS_CLOSE_PROJECT;
  MitExit.caption                := RS_EXIT;

  MitProject.caption             := RS_PROJECT_MENU;
  MitAddJava.caption             := RS_ADD_JAVA_FILE;
  MitAddTestFile.caption         := RS_ADD_TEST_FILE;  
  MitAddResource.caption         := RS_ADD_RESOURCE;    
  MitNewJava.caption             := RS_NEW_JAVA_FILE;
  MitNewTestFile.caption         := RS_NEW_TEST_FILE;
  MitEditProject.caption         := RS_EDIT_PROJECT;
  MitCompile.caption             := RS_CREATE_COMPILER;
  MitRun.caption                 := RS_EXECUTE;

  MitTools.caption               := RS_TOOLS_MENU;
  MitConfigureIDE.caption        := RS_CONFIGURE_IDE;
  MitReportProject.caption       := RS_REPORT_PROJECT;

  MitAbout.caption               := RS_ABOUT_MENU;

  PopUpMenuOpen.caption          := RS_EDIT;
  PopUpMenuDelete.caption        := RS_DELETE;
  PopUpMenuCompile.caption       := RS_CREATE_COMPILER;
  PopUpMenuTest.caption          := RS_TEST;
  PopUpMenuExecute.caption       := RS_EXECUTE;
  PopUpMenuAddJava.caption       := RS_ADD_JAVA_FILE;
  PopUpMenuAddTest.caption       := RS_ADD_TEST_FILE;
  PopUpMenuNewJavaFile.caption   := RS_NEW_JAVA_FILE;
  PopUpMenuNewTestFile.caption   := RS_NEW_TEST_FILE;
  PopUpMenuAddResource.caption   := RS_ADD_RESOURCE;
  PopUpMenuCloseProject.caption  := RS_CLOSE_PROJECT;
  PopUpMenuViewDoc.caption       := RS_VIEW_DOC;

  TabOutput.caption              := RS_OUTPUT;

end;   {LangSets}


// ------------------------------------------------------------------------ Tree
procedure TIDEForm.LoadTree;
var
  ndProject, ndCupLexFiles, ndClassFiles, ndTestFiles: TTreeNode;
  ndJavaFiles, ndCompilerJavaFiles, ndUserJavaFiles : TTreeNode;
  ndResourceFiles : TTreeNode;

  tmpNode:TTreeNode;
  Dades: TTreeNodeData;
  i: integer;
  searchFileName: string;
  SR: TSearchRec;
  fileExt: string;

begin
  TreeViewProject.Items.BeginUpdate;
  try
    TreeViewProject.Items.Clear;

    Dades := TTreeNodeData.Create;
    Dades.nPath := PrjConfig.ProjectPath;
    Dades.nType := 'NodeProject';
    ndProject :=  TreeViewProject.Items.add(nil,PrjConfig.ProjectName);
    ndProject.Data := Dades;
    ndProject.ImageIndex := 6;
    ndProject.SelectedIndex := 6;

    Dades := TTreeNodeData.Create;
    Dades.nPath := PrjConfig.GetJLexFilePath;
    Dades.nType := 'NodeCupLex';
    ndCupLexFiles := TreeViewProject.Items.AddChild(ndProject, JLEX_AND_CUP_FILES);
    ndCupLexFiles.Data := Dades;
    ndCupLexFiles.ImageIndex := 18;   
    ndCupLexFiles.SelectedIndex := 18;

    Dades := TTreeNodeData.Create;
    Dades.nPath := PrjConfig.GetJLexFilename;
    Dades.nType := 'CupLexFile';
    tmpNode := TreeViewProject.Items.AddChild(ndCupLexFiles, PrjConfig.JLexFilename);
    tmpNode.Data := Dades;
    tmpNode.ImageIndex := 30;
    tmpNode.SelectedIndex := 30;

    if (PrjConfig.ProjectType = 'Parser') then
      begin            
        Dades := TTreeNodeData.Create;
        Dades.nPath := PrjConfig.GetCUPFilename;
        Dades.nType := 'CupLexFile';
        tmpNode := TreeViewProject.Items.AddChild(ndCupLexFiles, PrjConfig.CUPFilename);
        tmpNode.Data := Dades;
        tmpNode.ImageIndex := 29;
        tmpNode.SelectedIndex := 29;
      end;

    Dades := TTreeNodeData.Create;
    Dades.nPath := PrjConfig.GetJavaFilePath(IdeConfig.UserName, IdeConfig.UserDomain);
    Dades.nType := 'NodeJava';
    ndJavaFiles   := TreeViewProject.Items.AddChild(ndProject, JAVA_FILES);
    ndJavaFiles.Data := Dades;
    ndJavaFiles.ImageIndex := 10;
    ndJavaFiles.SelectedIndex := 10;

    Dades := TTreeNodeData.Create;
    Dades.nPath := PrjConfig.GetJavaFilePath(IdeConfig.UserName, IdeConfig.UserDomain);
    Dades.nType := 'NodeJavaCompiler';
    ndCompilerJavaFiles   := TreeViewProject.Items.AddChild(ndJavaFiles, COMPILER_FILES);
    ndCompilerJavaFiles.Data := Dades;
    ndCompilerJavaFiles.ImageIndex := 10;
    ndCompilerJavaFiles.SelectedIndex := 10;

    if PrjConfig.RenameLexer then
      searchFileName := PrjConfig.GetJavaFilePath(IdeConfig.UserName, IdeConfig.UserDomain)+'Lexer.java'
    else
      searchFileName := PrjConfig.GetJavaFilePath(IdeConfig.UserName, IdeConfig.UserDomain)+'Lexer.lex.java';
    if fileExists(searchFileName) then
      begin
        Dades := TTreeNodeData.Create;
        Dades.nPath := searchFileName;
        Dades.nType := 'JavaCompilerFile';
        tmpNode := TreeViewProject.Items.AddChild(ndCompilerJavaFiles, ExtractFileName(searchFileName));
        tmpNode.Data := Dades;
        tmpNode.ImageIndex := 7;
        tmpNode.SelectedIndex := 7;
      end;
    if PrjConfig.ProjectType = 'Parser' then
      begin
        searchFileName := PrjConfig.GetJavaFilePath(IdeConfig.UserName, IdeConfig.UserDomain)+'Parser.java';
        if fileExists(searchFileName) then
          begin
            Dades := TTreeNodeData.Create;
            Dades.nPath := searchFileName;
            Dades.nType := 'JavaCompilerFile';
            tmpNode := TreeViewProject.Items.AddChild(ndCompilerJavaFiles, ExtractFileName(searchFileName));
            tmpNode.Data := Dades;
            tmpNode.ImageIndex := 7;
            tmpNode.SelectedIndex := 7;
          end;                 
        searchFileName := PrjConfig.GetJavaFilePath(IdeConfig.UserName, IdeConfig.UserDomain)+'sym.java';
        if fileExists(searchFileName) then
          begin
            Dades := TTreeNodeData.Create;
            Dades.nPath := searchFileName;
            Dades.nType := 'JavaCompilerFile';
            tmpNode := TreeViewProject.Items.AddChild(ndCompilerJavaFiles, ExtractFileName(searchFileName));
            tmpNode.Data := Dades;
            tmpNode.ImageIndex := 7;
            tmpNode.SelectedIndex := 7;
          end;
      end;

    Dades := TTreeNodeData.Create;
    Dades.nPath := PrjConfig.GetJavaFilePath(IdeConfig.UserName, IdeConfig.UserDomain);
    Dades.nType := 'NodeJavaUserFile';
    ndUserJavaFiles   := TreeViewProject.Items.AddChild(ndJavaFiles, USER_FILES);

    ndUserJavaFiles.Data := Dades;
    ndUserJavaFiles.ImageIndex := 10;
    ndUserJavaFiles.SelectedIndex := 10;
    if PrjConfig.AuxiliarJavaFiles.Count >0 then
      begin
        for i := 0 to PrjConfig.AuxiliarJavaFiles.Count-1 do
          begin
            Dades := TTreeNodeData.Create;
            Dades.nPath := PrjConfig.AuxiliarJavaFiles[i];
            Dades.nType := 'JavaUserFile';
            tmpNode := TreeViewProject.Items.AddChild(ndUserJavaFiles
                             , ExtractFileName(PrjConfig.AuxiliarJavaFiles[i]));
            tmpNode.Data := Dades;
            tmpNode.ImageIndex := 7;
            tmpNode.SelectedIndex := 7;
          end;
      end;

    Dades := TTreeNodeData.Create;
    Dades.nPath := 'C:\Dades\Documents';
    Dades.nType := 'NodeClass';
    ndClassFiles  := TreeViewProject.Items.AddChild(ndProject, CLASS_FILES);
    ndClassFiles.Data := Dades;
    ndClassFiles.ImageIndex := 5;
    ndClassFiles.SelectedIndex := 5;

    i := FindFirst(
        IncludeTrailingPathDelimiter(PrjConfig.GetClassFilePath) + '*.class',
        faAnyFile,
        SR );
    try
      while i = 0 do
      begin
        if (SR.Attr and faDirectory) = 0 then
        begin
          Dades := TTreeNodeData.Create;
          Dades.nPath := PrjConfig.GetClassFilePath+ExtractFileName(SR.Name);
          Dades.nType := 'ClassFile';
          tmpNode := TreeViewProject.Items.AddChild(ndClassFiles, ExtractFileName(SR.Name));
          tmpNode.Data := Dades;
          tmpNode.ImageIndex := 20;
          tmpNode.SelectedIndex := 20;
        end;
        i := FindNext(SR);
      end;
    finally
      FindClose(SR);
    end;

    Dades := TTreeNodeData.Create;
    Dades.nPath := PrjConfig.GetTestFilePath;
    Dades.nType := 'NodeTest';
    ndTestFiles   := TreeViewProject.Items.AddChild(ndProject, TEST_FILES);
    ndTestFiles.Data := Dades;
    ndTestFiles.ImageIndex := 3;
    ndTestFiles.SelectedIndex := 3;

    if PrjConfig.TestFiles.Count >0 then
      begin
        for i := 0 to PrjConfig.TestFiles.Count-1 do
          begin
            Dades := TTreeNodeData.Create;
            Dades.nPath := PrjConfig.TestFiles[i];
            Dades.nType := 'TestFile';
            tmpNode := TreeViewProject.Items.AddChild(ndTestFiles, ExtractFileName(PrjConfig.TestFiles[i]));
            tmpNode.Data := Dades;
            tmpNode.ImageIndex := 28;
            tmpNode.SelectedIndex := 28;
          end;
      end;

    Dades := TTreeNodeData.Create;
    Dades.nPath := PrjConfig.GetResourceFilePath;
    Dades.nType := 'NodeResource';
    ndResourceFiles   := TreeViewProject.Items.AddChild(ndProject, RESOURCES);
    ndResourceFiles.Data := Dades;
    ndResourceFiles.ImageIndex := 14;
    ndResourceFiles.SelectedIndex := 14;

    if PrjConfig.ResourceFiles.Count >0 then
      begin
        for i := 0 to PrjConfig.ResourceFiles.Count-1 do
          begin
            Dades := TTreeNodeData.Create;
            Dades.nPath := PrjConfig.ResourceFiles[i];
            Dades.nType := 'ResourceFile';
            tmpNode := TreeViewProject.Items.AddChild(ndResourceFiles
                             , ExtractFileName(PrjConfig.ResourceFiles[i]));
            tmpNode.Data := Dades;
            fileExt := ExtractFileExt( Dades.nPath );
            if fileExt = '.pdf' then
              begin                  
                tmpNode.ImageIndex := 25;
                tmpNode.SelectedIndex := 25;

              end
            else  if (fileExt = '.doc') or (fileExt = '.docx') then
              begin
                tmpNode.ImageIndex := 24;
                tmpNode.SelectedIndex := 24; 
              end
            else  if (fileExt = '.xls') or (fileExt = '.xlsx') then
              begin
                tmpNode.ImageIndex := 26;
                tmpNode.SelectedIndex := 26;

              end                        
            else  if (fileExt = '.bmp') or (fileExt = '.png')
                     or (fileExt = '.jpg') or (fileExt = '.svg') then
              begin
                tmpNode.ImageIndex := 27;
                tmpNode.SelectedIndex := 27;

              end
            else
              begin
                tmpNode.ImageIndex := 7;
                tmpNode.SelectedIndex := 7;
              end;
          end;
      end;
                     
    ndProject.Expand(True);
    TreeViewProject.Selected := TreeViewProject.Items[0];

  finally                    
    TreeViewProject.Items.EndUpdate;
  end;

end;  {LoadTree}


procedure TIDEForm.ClearTree;
var
  i: Integer;
  Node: TTreeNode;
begin
  TreeViewProject.Items.BeginUpdate;
  try
    for i := TreeViewProject.Items.Count - 1 downto 0 do
    begin
      Node := TreeViewProject.Items[i];
      TTreeNodeData(Node.Data).Free;
      Node.Data := nil;
    end;

    TreeViewProject.Items.Clear;
  finally
    TreeViewProject.Items.EndUpdate;
  end;
end;  {ClearTree}


procedure TIDEForm.TreeViewProjectMouseDown(Sender: TObject;
                                            Button: TMouseButton;
                                            Shift: TShiftState;
                                            X, Y: Integer);
var
  Node: TTreeNode;
begin
  if Button = mbRight then
  begin
    Node := TreeViewProject.GetNodeAt(X, Y);

    if Node <> nil then
      TreeViewProject.Selected := Node;
  end;
end;  {TreeViewProjectMouseDown}





procedure TIDEForm.PopupMenu1Popup(Sender: TObject);
var
  Dades: TTreeNodeData;
begin
  if TreeViewProject.Selected = nil then
    begin
      PopUpMenuTest.Visible := False;
      PopUpMenuCompile.Visible := False;
      PopUpMenuDelete.Visible := False;
      PopUpMenuOpen.Visible := False;
    end
  else
    begin
      Dades := TTreeNodeData(TreeViewProject.Selected.Data);

      PopUpMenuTest.Visible    := (Dades.nType = 'TestFile');

      PopUpMenuCompile.Visible := (Dades.nType = 'NodeCupLex');

      PopUpMenuDelete.Visible  := (Dades.nType = 'TestFile')
                                   or (Dades.nType = 'ClassFile')
                                   or (Dades.nType = 'JavaUserFile')
                                   or (Dades.nType = 'ResourceFile');

      PopUpMenuOpen.Visible    := (Dades.nType = 'TestFile')
                                   or (Dades.nType = 'JavaUserFile')    
                                   or (Dades.nType = 'JavaCompilerFile')
                                   or (Dades.nType = 'CupLexFile');

      PopUpMenuExecute.Visible := (Dades.nType = 'NodeClass');
      PopUpMenuAddJava.Visible := (Dades.nType = 'NodeJavaUserFile');
      PopUpMenuNewJavaFile.Visible := (Dades.nType = 'NodeJavaUserFile') ;
      PopUpMenuAddTest.Visible := (Dades.nType = 'NodeTest');
      PopUpMenuNewTestFile.Visible := (Dades.nType = 'NodeTest') ;
      PopUpMenuAddResource.Visible := (Dades.nType = 'NodeResource');
      PopUpMenuCloseProject.Visible := (Dades.nType = 'NodeProject');
      PopUpMenuViewDoc.Visible := (Dades.nType = 'ResourceFile');

    end;
end;  {PopupMenu1Popup}


procedure TIDEForm.EditFile(Sender: TObject);
var
  Dades: TTreeNodeData;
  isOpened: boolean;
  i: integer;
begin
  isOpened := false;
  Dades := TTreeNodeData(TreeViewProject.Selected.Data);
  for i := PgCtrlEditors.PageCount-1 downto 0 do
    if PgCtrlEditors.pages[i].caption = extractFileName(dades.nPath) then
      isOpened := true;
  if isOpened then
    begin
      MessageDlg(RS_MSG_TITLE, RS_FILE_IS_OPEN_YET, mtInformation, [mbOK], 0);
    end
  else
    begin
      showProjectFile(Dades.nPath);
    end;

end;   {EditFile}


procedure TIDEForm.EditIdeConfig (Sender: TObject);
var
  F: TConfigIDE;
  i: integer;      
  langs: TLanguages;
  j: integer;
begin

  F := TConfigIDE.Create(Self);

  F.EdUserLanguage.text := IdeConfig.Language;
  langs := getLanguageList;
  j := 0;
  F.cBoxLanguage.ItemIndex := -1;
  for i := 0 to High(langs) do
    begin
      if fileExists('Languages\Cuplexide.' +  langs [i].Code + '.po') then
       begin
         F.cBoxLanguage.Items.add(langs [i].Name);      
         F.EdUserLanguage.Items.add(langs [i].Code);
         if langs[i].Code = ideConfig.Language then
           begin  
             F.cBoxLanguage.ItemIndex := j;     
             F.EdUserLanguage.ItemIndex := j;
           end;
         j := j + 1;
       end;
    end;

  F.EdUserName.text := IdeConfig.UserName;
  for i := Low(DOMAINS_TABLE) to High(DOMAINS_TABLE) do
    begin
      F.cbUserDomain.Items.Add(DOMAINS_TABLE[i]);
      if DOMAINS_TABLE[i] = IdeConfig.UserDomain then
        begin
          F.cbUserDomain.ItemIndex := i;
        end;
    end;

  if IdeConfig.UserDomain = '' then
    begin
      F.cbUserDomain.ItemIndex := -1;
    end;
  F.EdSysJavaHome.text := GetEnvironmentVariable('JAVA_HOME');
  if trim(F.EdSysJavaHome.text) ='' then
    begin
      F.EdSysJavaHome.text := RS_NOT_DEFINED;
    end;
  F.EdJavaPath.text := IdeConfig.JavaPath;
  F.EdJavacPath.text := IdeConfig.JavacPath;
  F.EdJLexPath.text := IdeConfig.JLexPath;
  F.EdCUPPath.text := IdeConfig.CupPath;
  F.EdProjectsPath.text := IdeConfig.ProjectsPath;

  try
    if F.ShowModal = mrOk then
      begin
        IdeConfig.UserName     := F.EdUserName.text;
        IdeConfig.UserDomain   := F.cbUserDomain.text;      
        IdeConfig.Language     := F.EdUserLanguage.text;
        IdeConfig.JavaPath     := F.EdJavaPath.text;
        IdeConfig.JavacPath    := F.EdJavacPath.text;
        IdeConfig.JLexPath     := F.EdJLexPath.text;
        IdeConfig.CUPPath      := F.EdCUPPath.text;
        IdeConfig.ProjectsPath := F.EdProjectsPath.text;

        if IdeConfig.changed then
          begin
            IdeConfig.SaveConfig;
            if IdeConfig.Completed then
              begin
                 LockMenu(LOCK_CONFIG_OK);
              end;
            Memo1.Lines.Add(RS_CONFIG_CHG_SAVED);
          end;
      end;
  finally
    F.Free;
  end;
end; {EditIdeConfig}



procedure TIDEForm.Execute(const progr, params, testFile: string);
var
  strClassPath: string;
  vCommand: string;
  vClass: string;
  vTestFilename: string;
  vOutput: string;
  vError: string;
  vExitCode: Integer;
  L: TStringList;
  i: integer;
  genFile: String;
begin
  L := getFilesFromProject( PrjConfig.ProjectPath, PrjConfig.GetTestFilePath);
  vOutput := '';
  vError  := '';
  vExitCode  := 0;

  strClassPath := '%CLASSPATH%';
  vClass := ChangeFileExt(progr, '');
  if PrjConfig.TestFileNoExt then
    vTestFilename := ChangeFileExt(testFile, '')
  else
    vTestFilename := testFile;

  vCommand:='java'
           + ' ' + '-classpath ' +  strClassPath
           + ' ' + vClass
           + ' ' + params
           + ' ' + vTestFilename ;
  memo1.Lines.Add( LineEnding + 'RUNNING: ' + LineEnding + vCommand + LineEnding  );
  CuplexExecute(vCommand, PrjConfig.GetClassFilePath, vOutput, vError, vExitCode);
  memoOutput.lines.add(vOutput);
  memoOutput.lines.add(vError);
  if vExitCode <> 0 then
    begin
      memoOutput.lines.add('Compiler ERROR exit code: ' + intToStr(vExitCode));
    end
  else
    begin
      memoOutput.lines.add('Compiler exit code: ' + intToStr(vExitCode));

      if progr <> PrjConfig.MainClassFile then
        begin
          PrjConfig.MainClassFile := progr;   
          PrjConfig.Changed := true;
        end;

      if params <> PrjConfig.LastParam then
        begin
          PrjConfig.LastParam := params;
          PrjConfig.Changed := true;
        end;

      L := getNewFilesFromProject( L
                          , getFilesFromProject(  PrjConfig.ProjectPath
                                                , PrjConfig.GetTestFilePath));
      if L.count > 0 then
        begin
          for i := 0 to L.Count - 1 do
            begin
              genFile := PrjConfig.GetTestFilePath + ExtractFilename(L[i]);
              if fileExists(genFile) then
                begin
                  deletefile(genFile);  
                  renameFile (L[i], genFile);
                end
              else
                begin
                  renameFile (L[i], genFile);
                  PrjConfig.TestFiles.Add(genFile);
                end;
            end;
          PrjConfig.Changed := true;
          ClearTree;
          LoadTree;
        end;
      if PrjConfig.Changed then
        begin
          PrjConfig.SaveProject;
          PrjConfig.Changed := false;
        end;
    end;
  L.Free;
end;


procedure TIDEForm.ExecuteClass(Sender: TObject);
var
  F: TRunParamsForm;
  i: Integer;
  LexerClassFile: string;
  strToAdd: string;
  Dades: TTreeNodeData;
  predefFilename: string;
  fileType: string;
begin

  memo1.lines.add( RS_EXECUTING );

  if PrjConfig.TestFiles.count = 0 then
    begin
      MessageDlg(RS_MSG_TITLE, RS_NO_TEST_FILES, mtError, [mbOK], 0);
      exit;
    end;
  ClassFileList.Clear;
  classFileList := loadClassFilesFromDisc(PrjConfig.GetClassFilePath);
  if classFileList.count = 0 then
    begin                                               
      MessageDlg(RS_MSG_TITLE, RS_NO_CLASS_FILES, mtError, [mbOK], 0);
      exit;
    end;

  Dades := TTreeNodeData(TreeViewProject.Selected.Data);
  fileType := dades.nType;
  if fileType = 'TestFile' then
    begin
      predefFilename := extractFileName(dades.nPath);
    end;

  F := TRunParamsForm.Create(self);
  F.EdExe.enabled := false;
  F.EdParams.Text := PrjConfig.LastParam;

  for i := 0 to PrjConfig.TestFiles.Count-1 do
    begin
      strToAdd := extractFilename(PrjConfig.TestFiles[i]);
      F.CBxTestFile.Items.Add(strToAdd);
      if strToAdd = predefFilename then
         F.CBxTestFile.ItemIndex := i;
    end;

  if (PrjConfig.ProjectType = 'Lexer') then
    LexerClassFile := getLexerClassName( PrjConfig.GetJLexFileName );
  F.CBxClassFile.ItemIndex := -1;
  for i := 0 to classFileList.Count-1 do
    begin
      strToAdd := extractFilename(classFileList[i]);
      F.CBxClassFile.Items.Add(strToAdd);
      if strToAdd = PrjConfig.MainClassFile then
        begin
          F.CBxClassFile.ItemIndex := i;
        end
      else if (F.CBxClassFile.ItemIndex < 0) and (PrjConfig.ProjectType = 'Parser') and (strToAdd = 'parser.class') then
        begin
          F.CBxClassFile.ItemIndex := i;
        end
      else if (F.CBxClassFile.ItemIndex < 0) and (PrjConfig.ProjectType = 'Lexer') and (strToAdd = LexerClassFile) then
        begin
          F.CBxClassFile.ItemIndex := i;
        end;
    end;

  try
    if F.ShowModal = mrCancel then
      begin
        memo1.Lines.Add( RS_CANCELLED_BY_USER);
        MessageDlg(RS_MSG_TITLE, RS_CANCELLED_BY_USER, mtInformation, [mbOK], 0);
      end
    else
      begin
        memo1.Lines.Add( RS_TESTING_COMPILER);
        execute(F.ClassFileName, F.Parameters, PrjConfig.GetTestFilePath+F.TestFileName);
      end;
  finally  
    memo1.Lines.Add(RS_TEST_FINISHED);
    F.Free;
  end;

end;  {ExecuteClass}


procedure TIDEForm.DeleteProjectFile(Sender: TObject);
var
  Dades: TTreeNodeData;
  filename: string;
  fileType: string;
begin

  memo1.lines.add (RS_DELETING_FILE);

  Dades := TTreeNodeData(TreeViewProject.Selected.Data);
  filename := dades.nPath;
  fileType := dades.nType;
  if (fileType = 'TestFile') or (fileType = 'JavaUserFile') then
    CloseFileEditor(FileName) ;
  if PrjConfig.DeleteProjectFile(filename, fileType) then
    begin
      ClearTree;
      LoadTree;
      memo1.lines.add( ExtractFileName(filename) + ' ' + RS_DELETED);
    end;
end; {DeleteProjectFile}



procedure TIDEForm.NewJavaFile(Sender: TObject);
var
  F: TUserDataDialog;
  FileToCreate: string;
begin

  memo1.Lines.add(RS_CREATING_JAVA);

  F := TUserDataDialog.Create(self);
  F.Caption:= RS_MSG_TITLE;
  F.Label1.caption := RS_NEW_JAVA_FILE_NAME;
  F.TipusDada := 'File';
  F.TipusFitxer:= JAVA_FILE_TYPE;
  if F.ShowModal = mrOk then
    begin
      FileToCreate := F.TextInformat;
      FileToCreate := PrjConfig.GetJavaFilePath(IdeConfig.UserName, IdeConfig.UserDomain)
                   + ExtractFilename(FileToCreate);
      if PrjConfig.AuxiliarJavaFiles.IndexOf(FileToCreate) >= 0 then
        begin
          MessageDlg(RS_MSG_TITLE, RS_JAVA_FILE_DUP, mtError, [mbOK], 0);
          memo1.Lines.add(RS_INVALID_FILE);
          exit;
        end
      else
          begin
            if CreateFile (JAVA_FILE_TYPE, FileToCreate) then
              begin
                PrjConfig.AuxiliarJavaFiles.Add(FileToCreate);
                PrjConfig.Changed := true;
                PrjConfig.SaveProject;
                PrjConfig.Changed := false;
                ClearTree;
                LoadTree;
                showProjectFile(FileToCreate);
                memo1.Lines.add( ExtractFilename(FileToCreate) + ' ' + RS_JAVA_ADDED);
              end
            else
              begin
                MessageDlg(RS_MSG_TITLE, RS_JAVA_NO_COPY + ExtractFilename(FileToCreate) , mtError, [mbOK], 0);
                memo1.Lines.add( RS_UNABLE_COPY_FILE+ ' ' + FileToCreate  );
              end;
          end  ;
    end
  else
    begin
      MessageDlg(RS_MSG_TITLE, RS_CANCELLED_BY_USER, mtInformation, [mbOK], 0);
      memo1.Lines.add(RS_CANCELLED_BY_USER);
    end;

end; {NewJavaFile}

procedure TIDEForm.NewTestFile(Sender: TObject);
var
  F: TUserDataDialog;
  FileToCreate: string;
begin

  memo1.Lines.add( RS_CREATING_TEST_FILE);

  F := TUserDataDialog.Create(self);
  F.Caption:= RS_MSG_TITLE;
  F.Label1.caption := 'Test file to create:';
  F.TipusDada := 'File';
  F.TipusFitxer:= TEXT_FILE_TYPE;
  F.Edit1.text := '';
  if F.ShowModal = mrOk then
    begin
      FileToCreate := F.TextInformat;
      FileToCreate := PrjConfig.GetTestFilePath + ExtractFilename(FileToCreate);
      if PrjConfig.TestFiles.IndexOf(FileToCreate) >= 0 then
        begin
          MessageDlg(RS_MSG_TITLE, RS_TEST_FILE_DUP, mtError, [mbOK], 0);
          memo1.Lines.add(RS_TEST_FILE_DUP);
          exit;
        end
      else
          begin
            if CreateFile (TEXT_FILE_TYPE, FileToCreate) then
              begin
                PrjConfig.TestFiles.Add(FileToCreate);
                PrjConfig.Changed := true;
                PrjConfig.SaveProject;
                PrjConfig.Changed := false;
                ClearTree;
                LoadTree;
                showProjectFile(FileToCreate);
                memo1.Lines.add( ExtractFilename(FileToCreate) + ' ' + RS_ADDED_TO_PRJ );
              end
            else
              begin
                MessageDlg(RS_MSG_TITLE, RS_JAVA_NO_COPY + ExtractFilename(FileToCreate) , mtError, [mbOK], 0);
                memo1.Lines.add( RS_JAVA_NO_COPY + ' ' + FileToCreate  );
              end;
          end  ;
    end
  else
    begin
      MessageDlg(RS_MSG_TITLE, RS_CANCELLED_BY_USER, mtInformation, [mbOK], 0);
      memo1.Lines.add(RS_CANCELLED_BY_USER);
    end;
end;   {NewTestFile}


procedure TIDEForm.OpenRecentProject(sender: TObject);
begin
  if Sender is TMenuItem then
    OpenProjectByPath(TMenuItem(Sender).Hint);
end;  {OpenRecentProject}


procedure TIDEForm.ViewDocument(Sender: TObject);
var
  Dades: TTreeNodeData;
  filename: string;
begin
  if Sender is TMenuItem then
    begin                     
      Dades := TTreeNodeData(TreeViewProject.Selected.Data);
      filename := dades.nPath;
      if FileExists(filename) then
        begin
          if not OpenDocument(filename) then
            MessageDlg(RS_MSG_TITLE, RS_CANT_OPEN_RES, mtError, [mbOK], 0);
        end
      else                                                    
        begin
          MessageDlg(RS_MSG_TITLE, RS_FILE_NOT_EXISTS, mtError, [mbOK], 0);
        end;
    end;
end; {ViewDocument}



procedure TIDEForm.CreateNewProject(Sender: TObject);
var
  F: TNewProject;
  i: integer;
begin
  
  Memo1.Lines.Add( RS_CREATING_PRJ );
  if not assigned(PrjConfig)
     then  PrjConfig := TProject.Create;

  F := TNewProject.Create(Self);  
  F.caption := RS_MSG_TITLE;
  F.userRootPath :=  IdeConfig.ProjectsPath;
  F.EdProjectPath.text :=  IdeConfig.ProjectsPath + '\';

  for i := Low(PROJECT_TYPE_TABLE) to High(PROJECT_TYPE_TABLE) do
    begin
      F.CBProjectType.Items.Add(PROJECT_TYPE_TABLE[i]);
      if PROJECT_TYPE_TABLE[i] = 'Parser' then
        begin
          F.CBProjectType.ItemIndex := i;
        end;
    end;
  F.ChkBoxRenameLexer.Checked := true;
  try
    if F.ShowModal = mrOk then
      begin                              
        Memo1.Lines.Add(F.EdProjectName.text + ' ' + RS_CREATING_PRJ );
        PrjConfig.ProjectName := F.EdProjectName.text;
        PrjConfig.ProjectPath := F.EdProjectPath.text;
        PrjConfig.ProjectType := F.CBProjectType.text;
        PrjConfig.CupFilename := F.EdCupFilename.text;
        PrjConfig.JLexFilename:= F.EdJLexFilename.text;

        PrjConfig.AuxiliarJavaFiles.Create;             
        PrjConfig.TestFiles.Create;
        PrjConfig.ResourceFiles.Create;

        PrjConfig.RenameLexer := F.ChkBoxRenameLexer.checked;
        prjConfig.RenameCUPactions := F.ChkBoxRenameActions.checked;

        if CreateFile(JLEX_FILE_TYPE, PrjConfig.GetJLexFileName) then
          begin
            ShowProjectFile(PrjConfig.GetJLexFileName);
            Memo1.Lines.Add(PrjConfig.JLexFilename + ' ' + RS_CREATED);
          end
        else
          begin
            memo1.Lines.add(PrjConfig.JLexFilename + ' ' + RS_ERROR_CREATE_FILE);
            PrjConfig := nil;
            exit;
          end;

        if PrjConfig.ProjectType = 'Parser' then
          begin  
            if CreateFile(CUP_FILE_TYPE, PrjConfig.GetCupFileName) then
              begin
                ShowProjectFile(PrjConfig.GetCupFileName);
                Memo1.Lines.Add(PrjConfig.CupFilename + ' ' + RS_CREATED);
              end
            else
              begin
                memo1.Lines.add(PrjConfig.CupFilename + ' ' + RS_ERROR_CREATE_FILE);
                PrjConfig := nil;
                exit;
              end;     
          end;

        PanelBevel.caption := 'Current project: [' + PrjConfig.ProjectName + '] in [' + PrjConfig.ProjectPath +']';
        LockMenu(LOCK_PROJECT_ASSIGNED);
        clearTree;
        loadTree;

        PrjConfig.Changed:= True;
        PrjConfig.SaveProject;
        PrjConfig.Changed:= false;


      end;

  finally
    F.Free;
  end;        

  Memo1.Lines.Add(RS_PROJECT_CREATED);

end;   {CreateNewProject}


procedure TIDEForm.ShowAboutDialog(Sender: TObject);
var
  F: TFAbout;
begin
  F := TFAbout.Create(Self);
  try
    F.ShowModal;
  finally
    F.Free;
  end;
end;   {ShowAboutDialog}






procedure TIDEForm.EditProject(Sender: TObject);
var
  F: TEditProject;
  i: integer;
begin

  memo1.lines.add (RS_EDITING_PROJECT);

  F := TEditProject.Create(self);
  for i := Low(PROJECT_TYPE_TABLE) to High(PROJECT_TYPE_TABLE) do
    begin
      F.CBProjectType.Items.Add(PROJECT_TYPE_TABLE[i]);
      if PROJECT_TYPE_TABLE[i] = PrjConfig.ProjectType then
        begin
          F.CBProjectType.ItemIndex := i;
        end;
    end;                                                 
  if PrjConfig.ProjectType = 'Parser' then
    begin
      F.ChkBoxRenameActions.enabled := true;
      F.ChkBoxRenameActions.Checked := PrjConfig.RenameCUPactions;
    end
  else
    begin
      F.ChkBoxRenameActions.enabled := false;
      F.ChkBoxRenameActions.Checked := false;
    end;
  F.ChkBoxRenameLexer.Checked := PrjConfig.RenameLexer;
  F.EdProjectName.text   := PrjConfig.ProjectName;
  F.EdProjectPath.text   := PrjConfig.ProjectPath;
  F.EdJLexFilename.text  := PrjConfig.JLexFilename;
  F.EdCupFilename.text   := PrjConfig.CupFilename;  
  F.ChkBoxIgnoreExt.Checked := PrjConfig.TestFileNoExt;

  if PrjConfig.TestFiles.Count > 0 then
    begin
      for i := 0 to PrjConfig.TestFiles.Count - 1 do
          F.LBTestFiles.Items.Add(ExtractFileName(PrjConfig.TestFiles[i]));
      F.LBTestFiles.ItemIndex := 0;
    end;
  if PrjConfig.AuxiliarJavaFiles.Count > 0 then
    begin
      for i := 0 to PrjConfig.AuxiliarJavaFiles.Count - 1 do
          F.LBAuxiliarJavaFiles.Items.Add(ExtractFileName(PrjConfig.AuxiliarJavaFiles[i]));
      F.LBAuxiliarJavaFiles.ItemIndex := 0;
    end;        
  if PrjConfig.ResourceFiles.Count > 0 then
    begin
      for i := 0 to PrjConfig.ResourceFiles.Count - 1 do
          F.LBResourceFiles.Items.Add(ExtractFileName(PrjConfig.ResourceFiles[i]));
      F.LBResourceFiles.ItemIndex := 0;
    end;

  F.hasChanged.Checked := false;
  try
    if F.ShowModal = mrOk then
      begin                                   
        if PrjConfig.RenameLexer <> F.ChkBoxRenameLexer.Checked then
         begin
           PrjConfig.RenameLexer := F.ChkBoxRenameLexer.Checked ;  
           PrjConfig.Changed := true;
         end;
        if PrjConfig.RenameCUPactions <> F.ChkBoxRenameActions.Checked then
         begin
           PrjConfig.RenameCUPactions := F.ChkBoxRenameActions.Checked ; 
           PrjConfig.Changed := true;
         end;
        PrjConfig.ProjectType := F.CBProjectType.text;
        PrjConfig.ProjectName := F.EdProjectName.text;
        PrjConfig.ProjectPath := F.EdProjectPath.text;
        PrjConfig.JLexFilename:= F.EdJLexFilename.text;
        PrjConfig.CupFilename := F.EdCupFilename.text;       
        if PrjConfig.TestFileNoExt <> F.ChkBoxIgnoreExt.Checked then
         begin
           PrjConfig.TestFileNoExt := F.ChkBoxIgnoreExt.Checked ;
           PrjConfig.Changed := true;
         end;
        if PrjConfig.Changed then
          begin
            PrjConfig.SaveProject;
            memo1.lines.add(RS_CONFIG_CHG_SAVED);
          end;
      end
    else
      begin
        MessageDlg(RS_MSG_TITLE, RS_CANCELLED_BY_USER, mtInformation, [mbOK], 0);   
        memo1.lines.add(RS_CANCELLED_BY_USER);
      end;
  finally
    F.Free;
  end;

end; {EditProject}


procedure TIDEForm.AddResourceFile(Sender: TObject);
var
  F: TSelectFileDialog;
  fileToAdd: string;
  fileAdded: string;
begin                                           

  memo1.Lines.add( RS_SELECTING_SOURCE_FILE);

  F := TSelectFileDialog.Create(self);
  F.Label1.caption := RS_SELECT_RESOURCE_FILE;
  F.FileNameEdit1.DialogKind := dkOpen;
  F.FileNameEdit1.DialogTitle := RS_SELECT_RESOURCE_FILE;
  F.FileNameEdit1.InitialDir := IdeConfig.ProjectsPath;
  F.FileNameEdit1.Filter := 'All files (*.*)|*.*|' +
                            'Image (*.jpg;*.jpeg;*.png;*.bmp;*.gif)|*.jpg;*.jpeg;*.png;*.bmp;*.gif|' +
                            'PDF file (*.pdf)|*.pdf|' ;
  try
    if F.ShowModal = mrOk then
      begin
        fileToAdd := F.FileNameEdit1.text;
        fileAdded := PrjConfig.GetResourceFilePath + ExtractFilename(fileToAdd);

        if fileToAdd = fileadded then
          begin
            MessageDlg(RS_MSG_TITLE, RS_FILE_IS_IN_DIR, mtError, [mbOK], 0);
            memo1.Lines.add(RS_INVALID_FILE);
          end
        else
          if PrjConfig.ResourceFiles.IndexOf(fileAdded) >= 0 then
            begin
              MessageDlg(RS_MSG_TITLE, RS_FILE_IS_IN_DIR, mtError, [mbOK], 0);
              memo1.Lines.add(RS_INVALID_FILE);
            end
          else
            begin
              if forceDirectories(PrjConfig.GetResourceFilePath) then
                begin
                  if CopyFile(fileToAdd, fileAdded ) then
                     begin
                       PrjConfig.ResourceFiles.Add(fileAdded);
                       PrjConfig.Changed := true;
                       PrjConfig.SaveProject;
                       PrjConfig.Changed := false;
                       ClearTree;
                       LoadTree;

                       MessageDlg(RS_MSG_TITLE, ExtractFilename(fileToAdd) + RS_ADDED_TO_PRJ, mtInformation, [mbOK], 0);
                       memo1.Lines.add( ExtractFilename(fileToAdd) + ' ' + RS_ADDED_TO_PRJ  );
                     end
                  else
                     begin
                       MessageDlg(RS_MSG_TITLE, RS_UNABLE_COPY_FILE + ExtractFilename(fileToAdd) , mtError, [mbOK], 0);
                       memo1.Lines.add( fileToAdd + ' ' + RS_UNABLE_COPY_FILE);
                     end;
                end
              else
                begin
                  MessageDlg(RS_MSG_TITLE, RS_UNABLE_CREATE_DIR, mtError, [mbOK], 0);
                  memo1.Lines.add(RS_UNABLE_CREATE_DIR);
                end;
            end;
      end
    else
      begin
        MessageDlg(RS_MSG_TITLE, RS_CANCELLED_BY_USER, mtInformation, [mbOK], 0);
        memo1.Lines.add(RS_CANCELLED_BY_USER);
      end;
  finally
    F.Free;
  end;

end;  {AddResourceFile}



procedure TIDEForm.AddJavaFile(Sender: TObject);
var
  F: TSelectFileDialog;
  fileToAdd: string;
  fileAdded: string;
begin

  memo1.Lines.add( RS_SELECTING_JAVA_FILES);

  F := TSelectFileDialog.Create(self);
  F.Label1.caption := RS_SELECT_JAVA_FILE;
  F.FileNameEdit1.DialogKind := dkOpen;
  F.FileNameEdit1.DialogTitle := RS_SELECT_JAVA_FILE;
  F.FileNameEdit1.InitialDir := IdeConfig.ProjectsPath;
  F.FileNameEdit1.Filter := 'Java Files (*.java)|*.java';
  try
    if F.ShowModal = mrOk then
      begin
        fileToAdd := F.FileNameEdit1.text;
        fileAdded := PrjConfig.GetJavaFilePath(IdeConfig.UserName, IdeConfig.UserDomain)
                     + ExtractFilename(fileToAdd);

        if fileToAdd = fileadded then
          begin
            MessageDlg(RS_MSG_TITLE, RS_FILE_IS_IN_DIR, mtError, [mbOK], 0);
            memo1.Lines.add(RS_FILE_IS_IN_DIR);
          end
        else
          if PrjConfig.AuxiliarJavaFiles.IndexOf(fileAdded) >= 0 then
            begin
              MessageDlg(RS_MSG_TITLE, RS_FILE_IS_IN_DIR, mtError, [mbOK], 0);
              memo1.Lines.add(RS_FILE_IS_IN_DIR);
            end
          else
            begin
              if forceDirectories(PrjConfig.GetJavaFilePath(IdeConfig.UserName, IdeConfig.UserDomain)) then
                begin
                  if CopyFile(fileToAdd, fileAdded ) then
                     begin
                       PrjConfig.AuxiliarJavaFiles.Add(fileAdded);   
                       PrjConfig.Changed := true;
                       PrjConfig.SaveProject;
                       PrjConfig.Changed := false;
                       ClearTree;
                       LoadTree;

                       MessageDlg(RS_MSG_TITLE, ExtractFilename(fileToAdd) + RS_ADDED_TO_PRJ, mtInformation, [mbOK], 0);
                       memo1.Lines.add( ExtractFilename(fileToAdd) + ' ' + RS_ADDED_TO_PRJ );
                     end
                  else
                     begin
                       MessageDlg(RS_MSG_TITLE, RS_UNABLE_COPY_FILE + ExtractFilename(fileToAdd) , mtError, [mbOK], 0);
                       memo1.Lines.add( fileToAdd + ' ' + RS_UNABLE_COPY_FILE  );
                     end;
                end
              else
                begin
                  MessageDlg(RS_MSG_TITLE, RS_UNABLE_CREATE_DIR, mtError, [mbOK], 0);
                  memo1.Lines.add(RS_UNABLE_CREATE_DIR);
                end;
            end;
      end
    else
      begin
        MessageDlg(RS_MSG_TITLE, RS_CANCELLED_BY_USER, mtInformation, [mbOK], 0);
        memo1.Lines.add(RS_CANCELLED_BY_USER);
      end;
  finally
    F.Free;
  end;
end;  {AddJavaFile}



procedure TIDEForm.AddTestFile(Sender: TObject);
var
  F: TSelectFileDialog;
  fileToAdd: string;     
  fileAdded: string;
begin                                        

  memo1.Lines.add(RS_SELECTING_TEST_FILES);

  F := TSelectFileDialog.Create(self);
  F.Label1.caption := RS_SELECT_TEST_FILE;
  F.FileNameEdit1.DialogKind := dkOpen;
  F.FileNameEdit1.DialogTitle := RS_SELECT_TEST_FILE;
  F.FileNameEdit1.InitialDir := IdeConfig.ProjectsPath;
  F.FileNameEdit1.Filter := 'All Files (*.*)|*.*';
  try
    if F.ShowModal = mrOk then
      begin
        fileToAdd := F.FileNameEdit1.text;
        fileAdded := PrjConfig.GetTestFilePath + ExtractFilename(fileToAdd);
        if fileToAdd = fileadded then
          begin        
            MessageDlg(RS_MSG_TITLE, RS_FILE_IS_IN_DIR, mtError, [mbOK], 0);
            memo1.Lines.add(RS_FILE_IS_IN_DIR);
          end
        else
          if PrjConfig.TestFiles.IndexOf(fileAdded) >= 0 then
            begin       
              MessageDlg(RS_MSG_TITLE, RS_FILE_IS_IN_DIR, mtError, [mbOK], 0);
              memo1.Lines.add(RS_FILE_IS_IN_DIR);
            end
          else
            begin
              if forceDirectories(PrjConfig.GetTestFilePath) then
                begin
                  if CopyFile(fileToAdd, fileAdded ) then
                     begin
                       PrjConfig.TestFiles.Add(fileAdded);
                       PrjConfig.Changed := true;
                       PrjConfig.SaveProject;
                       PrjConfig.Changed := false;
                       ClearTree;
                       LoadTree;
                       MessageDlg(RS_MSG_TITLE, ExtractFilename(fileToAdd) + RS_ADDED_TO_PRJ, mtInformation, [mbOK], 0);
                       memo1.Lines.add( ExtractFilename(fileToAdd) + ' ' + RS_ADDED_TO_PRJ );
                     end;
                end
              else
                begin
                  MessageDlg(RS_MSG_TITLE, RS_UNABLE_CREATE_DIR, mtError, [mbOK], 0);
                  memo1.Lines.add(RS_UNABLE_CREATE_DIR);
                end;
            end;
      end
    else
      begin
        MessageDlg(RS_MSG_TITLE, RS_CANCELLED_BY_USER, mtInformation, [mbOK], 0);
        memo1.Lines.add(RS_CANCELLED_BY_USER);
      end;
  finally
    F.Free;
  end;
end;     {AddTestFile}


procedure TIDEForm.ReportProjectInfo(Sender: TObject);
begin                                   
  memo1.Lines.add('_______ Project _______');
  memo1.Lines.add(PrjConfig.toString);
end;   {ReportProjectInfo}


procedure TIDEForm.SaveModifiedFiles (const andCloseFile: boolean) ;
var
  i: integer;
  j: integer;
  P: TTabSheet;
  C: TComponent;
  JL: TEditor;
begin
  for i := PgCtrlEditors.PageCount-1 downto 0 do
  begin
    P := PgCtrlEditors.pages[i];
    for j := 0 to P.ControlCount -1 do
    begin
      C := P.Controls[j];
      if C is TEditor then
        begin
          JL := TEditor(C);
          if JL.Modified then
            begin
              if mrYes = MessageDlg( RS_MSG_TITLE, ExtractFileName(JL.Sourcefilename) + ': ' + RS_MSG_CONFIRM_SAVE
                                    , mtConfirmation
                                    , [mbYes, mbNo]
                                    , 0 )
              then
                begin
                  JL.Guardar(TEditor(C));
                end;
            end;
        end;
    end;
    if andCloseFile then
        PgCtrlEditors.pages[i].free;
  end;
end;    {SaveModifiedFiles}



procedure TIDEForm.CloseFileEditor (const FileName: string; const askSave: boolean = false) ;
var
  i: integer;
  j: integer;
  P: TTabSheet;
  C: TComponent;
  JL: TEditor;
begin
  for i := PgCtrlEditors.PageCount-1 downto 0 do
  begin
    P := PgCtrlEditors.pages[i];
    for j := 0 to P.ControlCount -1 do
    begin
      C := P.Controls[j];
      if C is TEditor then
        begin
          JL := TEditor(C);
          if (JL.SourceFilename = FileName) then
            begin
              if JL.Modified and askSave then
                if mrYes = MessageDlg( RS_MSG_TITLE, ExtractFileName(JL.Sourcefilename) + ': ' + RS_MSG_CONFIRM_SAVE
                                    , mtConfirmation
                                    , [mbYes, mbNo]
                                    , 0 ) then
                  JL.Guardar(TEditor(C));
              PgCtrlEditors.pages[i].free;
            end;
        end;
    end;
  end;
end;    {CloseFileEditor}


procedure TIDEForm.doCloseProject;
begin

  memo1.Lines.add(RS_CLOSING_PRJ + ' ' + PrjConfig.ProjectName);

  PanelBevel.caption := '';
  AddCurrentProjectToMenu;
  LockMenu(LOCK_NO_PROJECT);
  ClearTree;
  memoOutput.clear;
  SaveModifiedFiles (CLOSE_FILES) ;
  IdeConfig.SaveConfig;
  if PrjConfig.changed then
    PrjConfig.SaveProject;
  PrjConfig.ClearProject;

  memo1.Lines.add(RS_PROJECT_CLOSED);

end; {doCloseProject}


procedure TIDEForm.CloseProject(Sender: TObject);
begin
  if mrYes = MessageDlg(RS_MSG_TITLE, RS_MSG_CONFIRM_CLOSE_PROJECT, mtConfirmation,[mbYes, mbNo], 0)
  then
    begin
      doCloseProject;
    end;
end;  {CloseProject}



procedure TIDEForm.CompileProject(Sender: TObject);
var
  S: string;
  strClassPath: string;
  strLexerLex:  string;    
  strLexerJavaDir: string;
  strLexerJava: string;    
  strParserJava: string;

  vCommand: string;
  vOutput: string;
  vError: string;
  vExitCode: Integer;
  isOk: boolean;
begin                        

  memo1.Lines.Add(RS_CREATING_COMPILER);

  isOk := true;
  if mrNo = MessageDlg(RS_MSG_TITLE, RS_ASK_CREATE_COMPILER, mtConfirmation, [mbYes, mbNo], 0 )
  then
    exit;
  saveModifiedFiles(NO_CLOSE_FILES);
  memoOutput.clear;
  S :=  PrjConfig.Validate(IdeConfig.ProjectsPath);
  if S <> '' then
    begin
      memo1.Lines.Add(S);
      exit;
    end
  else
    begin
      memo1.Lines.Add(RS_PROJECT_VALIDATED);
    end;

  strLexerJavaDir := PrjConfig.GetJavaFilePath(IdeConfig.UserName, IdeConfig.UserDomain) ;
  if (DirectoryExists(strLexerJavaDir) ) then
    begin
      memo1.Lines.Add( RS_DELETING_JAVA);
      EsborraFitxers(strLexerJavaDir , '*.java', PrjConfig.AuxiliarJavaFiles);
    end
  else
    begin                            
      memo1.Lines.Add( RS_CREATING_JAVA_DIR );
      ForceDirectories(strLexerJavaDir);
    end;

  if (DirectoryExists(PrjConfig.GetClassFilePath) ) then
    begin
      memo1.Lines.Add( RS_DELETING_CLASS_FILES );
      EsborraFitxers(PrjConfig.GetClassFilePath , '*.class', PrjConfig.AuxiliarJavaFiles);
    end
  else
    begin
      memo1.Lines.Add( RS_CREATING_CLASS_DIR);
      ForceDirectories(PrjConfig.GetClassFilePath);
    end;

  strClassPath := '%CLASSPATH%';

  if PrjConfig.ProjectType ='Parser' then
    begin
      memo1.Lines.Add( RS_CREATING_PARSER_CODE );
      vOutput := '';
      vError  := '';
      vExitCode  := 0;
      vCommand:='java'
               + ' ' + '-classpath ' +  strClassPath
               + ' ' + 'java_cup.Main'
               + ' ' + PrjConfig.GetCUPFileName ;
      memo1.Lines.Add( LineEnding + 'RUNNING: ' + LineEnding + vCommand + LineEnding  );
      CuplexExecute(vCommand, PrjConfig.GetJavaFilePath(IdeConfig.UserName, IdeConfig.UserDomain), vOutput, vError, vExitCode);
      memoOutput.lines.add(vOutput);
      memoOutput.lines.add(vError);
      if vExitCode <> 0 then
        begin
          isOk := false;                  
          memoOutput.lines.add('CUP exit code: ' + intToStr(vExitCode));
        end
      else
        if PrjConfig.RenameCUPactions then
          begin
            strParserJava := PrjConfig.GetParserFileName(IdeConfig.UserName, IdeConfig.UserDomain);
            ReplaceTextInFile( strParserJava, 'CUP$parser$actions', 'parser_actions');
            memoOutput.lines.add( RS_INFO_RENAME_ACTIONS);
          end;
    end;

  if isOk then
    begin

    strLexerLex := PrjConfig.GetJLexFileName;
    memo1.Lines.Add( RS_CREATING_LEXER_CODE );
    vOutput := '';
    vError  := '';
    vExitCode  := 0;
    vCommand:='java'
             + ' ' + '-classpath ' +  strClassPath
             + ' ' + 'JLex.Main'
             + ' ' + strLexerLex ;
    memo1.Lines.Add( LineEnding + 'RUNNING: ' + LineEnding + vCommand + LineEnding  );
    CuplexExecute(vCommand, '', vOutput, vError, vExitCode);
    if vOutput <>'' then
      begin
        memoOutput.lines.add(vOutput);         
        memoOutput.lines.add(vError);
      end;
    vError := ExtractTextBetweenWords(vOutput, 'Error:', 'Parse error.');
    if (vExitCode = 0) and (vError='')then
      begin
        memo1.Lines.Add(RS_LEXER_CREATED);
        if PrjConfig.RenameLexer then
          begin
            strLexerJava := strLexerJavaDir + 'Lexer.java';
            RenameFile( strLexerLex + '.java', strLexerJava );
            memo1.Lines.Add( RS_LEXER_RENAMED );
          end
        else
          begin
            strLexerJava := strLexerJavaDir + 'Lexer.Lex.java';
            RenameFile( strLexerLex + '.java', strLexerJava);
          end;
      end
    else
      begin
        memo1.Lines.Add( RS_ERROR_CREATING_LEXER );
        DeleteFile(strLexerLex + '.java');
        isOk := false;
      end;
  end;

  if isOk then
    begin
      memo1.Lines.Add( RS_CREATING_CLASS_FILES );
      vOutput := '';
      vError  := '';
      vExitCode  := 0;
      vCommand:='javac'
               + ' ' + '-d'
               + ' ' + PrjConfig.GetClassFilePath
               + ' ' + '-Xlint:-deprecation'
               + ' ' + PrjConfig.GetJavaFilePath(IdeConfig.UserName, IdeConfig.UserDomain) + '*.java' ;   
      memo1.Lines.Add( LineEnding + 'RUNNING: ' + LineEnding + vCommand + LineEnding  );
      CuplexExecute(vCommand, '', vOutput, vError, vExitCode);
      if (vExitCode = 0) then
        begin
          memo1.Lines.Add( RS_CLASS_FILES_CREATED );
        end
      else
        begin
          memo1.Lines.Add( RS_ERROR_CREATING_CLASSES);
          isOk := false;
        end;
      memoOutput.lines.add(vError);
      memoOutput.Lines.Add(LineEnding + 'javac return code: ' + intToStr(vExitCode) + LineEnding );
    end;

  ClearTree;
  LoadTree;

end;   {CompileProject}


procedure TIDEForm.OpenSavedProject(Sender: TObject);
var
  S: TSelectFileDialog;
  projectFilename: string;
begin

  memo1.Lines.add(RS_SELECTING_PROJECT);

  S := TSelectFileDialog.Create(Self);
  S.Caption:= RS_MSG_TITLE;
  S.Label1.caption := RS_SELECT_PROJECT_FILE ;
  S.FileNameEdit1.DialogKind := dkOpen;
  S.FileNameEdit1.DialogTitle := RS_SELECT_PROJECT_FILE;
  S.FileNameEdit1.InitialDir := IdeConfig.ProjectsPath;
  S.FileNameEdit1.Filter := 'Project Files (*.prj)|*.prj';
  try
    if S.ShowModal = mrOk then
      begin
        projectFilename := s.FitxerSeleccionat;
        OpenProjectByPath(projectFilename);
        memo1.Lines.add(extractFilename(projectFilename) + ' ' + RS_PROJECT_OPENED);
      end
    else
      begin    
        memo1.Lines.add(RS_CANCELLED_BY_USER);
      end;
  finally
    S.Free;
  end;
end;  {OpenSavedProject}


procedure TIDEForm.BBtnCleanTraceClick(Sender: TObject);
begin
  memo1.clear;
end;  {BBtnCleanTraceClick}


procedure TIDEForm.BBtnCleanOutputClick(Sender: TObject);
begin   
  memoOutput.clear;
end;   {BBtnCleanOutputClick}


procedure TIDEForm.BBtnShowLogClick(Sender: TObject);
begin
  PanelTrace.Visible  := true;
  BBtnHideLog.visible := true;
  BBtnHideLog.enabled := true;
  bbtnShowLog.enabled := false;
  bbtnShowLog.visible := false;
end; {BBtnShowLogClick}


procedure TIDEForm.BBtnHideLogClick(Sender: TObject);
begin
  PanelTrace.Visible  := false;
  BBtnHideLog.enabled := false;
  BBtnHideLog.visible := false;
  bbtnShowLog.enabled := true;
  bbtnShowLog.visible := true;
end;  {BBtnHideLogClick}


end.

