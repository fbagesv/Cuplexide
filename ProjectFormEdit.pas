unit ProjectFormEdit;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, ComCtrls,
  Dialogs, Buttons, StdCtrls, ExtCtrls, Menus, FileUtil
  , ConstantsCode
  ;

type

  { TEditProject }

  TEditProject = class(TForm)
    BBtnSaveAndExit: TBitBtn;
    BBtnExitNoSave: TBitBtn;

    CBProjectType: TComboBox;
    ChkBoxIgnoreExt: TCheckBox;
    hasChanged: TCheckBox;
    ChkBoxRenameActions: TCheckBox;
    ChkBoxRenameLexer: TCheckBox;
    EdCupFilename: TEdit;
    EdJLexFilename: TEdit;
    EdProjectPath: TEdit;
    EdProjectName: TEdit;
    Label2: TLabel;
    Label3: TLabel;
    LBResourceFiles: TListBox;
    LBTestFiles: TListBox;      
    LBAuxiliarJavaFiles: TListBox;

    ImageList1: TImageList;
    Label1: TLabel;
    Label11: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    PanelFiles: TPanel;
    ProjectFileDialog: TOpenDialog;
    ProjectDirDialog: TSelectDirectoryDialog;
    Label9: TLabel;
    PanelBottom: TPanel;
    PanelTop: TPanel;

    procedure FormCreate(Sender: TObject);
    procedure BBtnSaveAndExitClick(Sender: TObject);
    procedure BBtnExitNoSaveClick(Sender: TObject);
    procedure CBProjectTypeChange(Sender: TObject);
    procedure EdProjectNameChange(Sender: TObject);
    procedure EdJLexFilenameExit(Sender: TObject);
    procedure EdCupFilenameExit(Sender: TObject);
    procedure MoveNextItem(Sender: TObject; var Key: char);

  private
    function  projectFileName(const pPath: string; const pFileName: string): string;
  public

  end;

implementation

{$R *.lfm}

{ TEditProject }

var
  userRootPath: string;

procedure TEditProject.FormCreate(Sender: TObject);
begin
  inherited;
  caption := RS_TITLE_CONFIG_PRJ;
end; {FormCreate}

procedure TEditProject.CBProjectTypeChange(Sender: TObject);
begin
   if CBProjectType.Text = 'Lexer' then
     begin
       EdCupFilename.text := '';
       EdCupFilename.enabled := false;
     end
   else
     begin
       EdCupFilename.enabled := true;
     end;
end; {CBProjectTypeChange}

procedure TEditProject.MoveNextItem(Sender: TObject; var Key: char);
begin
  if Key = #13 then
  begin
    Key := #0;
    SelectNext(Sender as TWinControl, True, True);
  end;
end; {MoveNextItem}


procedure TEditProject.EdProjectNameChange(Sender: TObject);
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


procedure TEditProject.EdCupFilenameExit(Sender: TObject);
begin

  if EdCupFilename.text <> '' then
    begin
      EdCupFilename.text := ChangeFileExt(EdCupFilename.text, '.cup');
    end;
end;   {EdCupFilenameExit}


procedure TEditProject.EdJLexFilenameExit(Sender: TObject);
begin
  if EdJLexFilename.text <> '' then
    begin
      EdJLexFilename.text := ChangeFileExt(EdJLexFilename.text, '.lex');
      ChkBoxRenameLexer.caption := RS_RENAME_LEXER_TO
                                 + ChangeFileExt(EdJLexFilename.text, '.java');
    end
  else
    begin
      ChkBoxRenameLexer.caption := RS_RENAME_PARSER_ACTIONS;
    end;
end;  {EdJLexFilenameExit}

procedure TEditProject.BBtnSaveAndExitClick(Sender: TObject);
begin

  ModalResult := mrOk;
  exit;
end;  {BBtnSaveAndExitClick}


procedure TEditProject.BBtnExitNoSaveClick(Sender: TObject);
begin
  ModalResult := mrAbort;
end;  {BBtnExitNoSaveClick}


function  TEditProject.projectFileName(const pPath: string;
                                       const pFileName: string): string;
begin
  result := pPath + PROJECT_IDE_PATH + pFileName +'.prj' ;
end;



end.

