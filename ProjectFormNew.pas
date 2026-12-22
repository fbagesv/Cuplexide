unit ProjectFormNew;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, ComCtrls,
  Dialogs, Buttons, StdCtrls, ExtCtrls, FileUtil
  , ConstantsCode
  ;

type

  { TNewProject }

  TNewProject = class(TForm)
    BBtnSaveAndExit: TBitBtn;
    BBtnExitNoSave: TBitBtn;
    BBtnSearchProject: TBitBtn;

    CBProjectType: TComboBox;
    ChkBoxIgnoreExt: TCheckBox;
    ChkBoxRenameLexer: TCheckBox;
    ChkBoxRenameActions: TCheckBox;
    EdCupFilename: TEdit;
    EdJLexFilename: TEdit;
    EdProjectPath: TEdit;
    EdProjectName: TEdit;

    ImageList1: TImageList;
    LblProjectName: TLabel;
    LblCupFileName: TLabel;
    LblProjectType: TLabel;
    LblProjectRoot: TLabel;
    ProjectFileDialog: TOpenDialog;
    ProjectDirDialog: TSelectDirectoryDialog;
    LblJlexFileName: TLabel;
    PanelBottom: TPanel;
    PanelTop: TPanel;
    SelectDirectoryDialog1: TSelectDirectoryDialog;

    procedure BBtnSearchProjectClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure BBtnSaveAndExitClick(Sender: TObject);
    procedure BBtnExitNoSaveClick(Sender: TObject);
    procedure CBProjectTypeChange(Sender: TObject);
    procedure EdProjectNameChange(Sender: TObject);
    procedure EdJLexFilenameExit(Sender: TObject);
    procedure EdCupFilenameExit(Sender: TObject);
    procedure MoveNextItem(Sender: TObject; var Key: char);

  private

    FUserRootPath: string;
    function  projectFileName(const pPath: string; const pFileName: string): string;

  published      
    property UserRootPath:string read FUserRootPath write FUserRootPath;

  public

  end;

implementation

{$R *.lfm}

{ TNewProject }


procedure TNewProject.FormCreate(Sender: TObject);
begin
  BBtnSaveAndExit.Caption     := RS_CREATE_AND_EXIT;
  BBtnExitNoSave.caption      := RS_CANCEL;
  LblProjectName.Caption      := RS_PROJECT_NAME;
  LblProjectType.caption      := RS_PROJECT_TYPE;
  LblProjectRoot.caption      := RS_PROJECT_ROOT;
  LblJlexFileName.caption     := RS_JLEX_FILENAME;
  LblCupFileName.caption      := RS_CUP_FILENAME;
  ChkBoxRenameLexer.caption   := RS_RENAME_LEXER;
  ChkBoxRenameActions.Caption := RS_RENAME_PARSER_ACTIONS;
  ChkBoxIgnoreExt.Caption     := RS_IGNORE_TESTFILE_EXT;
end;  {FormCreate}

procedure TNewProject.BBtnSearchProjectClick(Sender: TObject);
begin
  
  SelectDirectoryDialog1.Title := RS_MSG_TITLE;

  if SelectDirectoryDialog1.Execute then
    begin
       userRootPath := SelectDirectoryDialog1.FileName ;
       EdProjectPath.Text := SelectDirectoryDialog1.FileName + '\'+EdProjectName.text +'\';
    end;
end;   {BBtnSearchProjectClick}


procedure TNewProject.CBProjectTypeChange(Sender: TObject);
begin
   if CBProjectType.Text = 'Lexer' then
     begin
       EdCupFilename.text := '';
       EdCupFilename.enabled := false;        
       ChkBoxRenameActions.checked := false;
       ChkBoxRenameActions.enabled := false;
     end
   else
     begin
       EdCupFilename.enabled := true;
       ChkBoxRenameActions.checked := true;
       ChkBoxRenameActions.enabled := true;
     end;
end;   {CBProjectTypeChange}

procedure TNewProject.MoveNextItem(Sender: TObject; var Key: char);
begin
  if Key = #13 then
  begin
    Key := #0;
    SelectNext(Sender as TWinControl, True, True);
  end;
end;  {MoveNextItem}




procedure TNewProject.EdProjectNameChange(Sender: TObject);
begin
  if  EdProjectName.text <> '' then
    begin
      EdProjectPath.text :=  userRootPath + '\' +  EdProjectName.text + '\' ;
    end
  else
    begin
      EdProjectPath.text :=  userRootPath + '\';
     end;
end;  {EdProjectNameChange}

procedure TNewProject.EdCupFilenameExit(Sender: TObject);
begin

  if EdCupFilename.text <> '' then
    begin
      EdCupFilename.text := ChangeFileExt(EdCupFilename.text, '.cup');
    end;
end;    {EdCupFilenameExit}




procedure TNewProject.EdJLexFilenameExit(Sender: TObject);
begin
  if EdJLexFilename.text <> '' then
    begin
      EdJLexFilename.text := ChangeFileExt(EdJLexFilename.text, '.lex');
      ChkBoxRenameLexer.caption := RS_RENAME_LEXER_TO + ChangeFileExt(EdJLexFilename.text, '.java');
    end
  else
    begin
      ChkBoxRenameLexer.caption := RS_RENAME_LEXER;
    end;
end;   {EdJLexFilenameExit}


procedure TNewProject.BBtnSaveAndExitClick(Sender: TObject);
begin

  if (EdProjectName.text = '')
   or (EdProjectPath.text = '')
   or (CBProjectType.text = '')
   or (EdJLexFilename.text = '')
   or ( (EdCupFilename.text = '') and (CBProjectType.text = 'Parser') )
  then
    begin
      MessageDlg( RS_MSG_TITLE, RS_INFO_NEEDED  + LineEnding + RS_COMPLETE_OR_CANCEL
                 , mtError
                 , [mbOK]
                 , 0 );
    end
  else if FileExists( projectFilename(EdProjectPath.text, EdProjectName.text) )  then
    begin
       MessageDlg( RS_MSG_TITLE, RS_PROJECT_EXISTS + LineEnding + RS_CHANGE_NAME
                 , mtError
                 , [mbOK]
                 , 0 );
    end
  else
    begin
      ModalResult := mrOk;
   end;
end;     {BBtnSaveAndExitClick}
                        
procedure TNewProject.BBtnExitNoSaveClick(Sender: TObject);
begin
  ModalResult := mrAbort;
end;   {BBtnExitNoSaveClick}


function  TNewProject.projectFileName(const pPath: string; const pFileName: string): string;
begin
  result := pPath + PROJECT_IDE_PATH + pFileName +'.prj' ;
end;    {projectFileName}


end.

