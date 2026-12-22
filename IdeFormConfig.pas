unit IdeFormConfig;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs,
  Buttons, StdCtrls
  , UtilsCode
  , ConstantsCode
  ;

type

  { TConfigIDE }

  TConfigIDE = class(TForm)
    BBtnSaveAndExit: TBitBtn;
    BBtnExitNoSave: TBitBtn;
    BBtnUploadJava: TBitBtn;
    BBtnUploadJavaC: TBitBtn;
    BBtnSearchProject: TBitBtn;
    BBtnSearchJLex: TBitBtn;
    BBtnSearchCup: TBitBtn;
    BBtnSearchjava: TBitBtn;
    BBtnSearchjavaC: TBitBtn;
    CBoxLanguage: TComboBox;
    edUserLanguage: TComboBox;
                               
    EdUserName: TEdit;    
    CBUserDomain: TComboBox;
    EdProjectsPath: TEdit;
    EdJavacPath: TEdit;
    EdJLexPath: TEdit;
    EdCUPPath: TEdit;
    EdSysJavaHome: TEdit;
    EdJavaPath: TEdit;

    IDEFileDialog: TOpenDialog;
    IDEDirDialog: TSelectDirectoryDialog;

    GroupBox1: TGroupBox;
    GroupBox2: TGroupBox;
    GroupBox3: TGroupBox;
    ImageList1: TImageList;
    LblYourName: TLabel;
    LblYourJavaPath: TLabel;
    LblJavahome: TLabel;
    LblJavacPath: TLabel;
    LblJlexPath: TLabel;
    LblYourCupPath: TLabel;
    LblYourDomain: TLabel;
    LblYourRoot: TLabel;
    LblYourLanguage: TLabel;
                                                 
    procedure CBoxLanguageChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);

    procedure BBtnSaveAndExitClick(Sender: TObject);
    procedure BBtnExitNoSaveClick(Sender: TObject);
    procedure BBtnSearchCupClick(Sender: TObject);
    procedure BBtnSearchjavaCClick(Sender: TObject);
    procedure BBtnSearchjavaClick(Sender: TObject);
    procedure BBtnSearchJLexClick(Sender: TObject);
    procedure BBtnSearchProjectClick(Sender: TObject);
    procedure BBtnUploadJavaClick(Sender: TObject);
    procedure BBtnUploadJavaCClick(Sender: TObject);

  private

  public

  end;

implementation

{$R *.lfm}

{ TConfigIDE }


procedure TConfigIDE.FormCreate(Sender: TObject);
begin
  caption := RS_MSG_TITLE;          
  LblYourLanguage.caption := RS_YOUR_LANGUAGE;
  groupbox1.caption       := RESOURCES;
  groupbox2.caption       := RS_YOU;
  LblYourName.caption     := RS_YOUR_NAME;
  LblYourDomain.caption   := RS_YOUR_DOMAIN;
  LblYourRoot.caption     := RS_YOUR_ROOT;
  LblJlexPath.caption     := RS_YOUR_JLEX_PATH;
  LblYourCupPath.caption  := RS_YOUR_CUP_PATH;
  LblYourJavaPath.caption := RS_YOUR_JAVA_PATH;
  LblJavacPath.caption    := RS_YOUR_JAVAC_PATH;
  LblJavahome.caption     := RS_YOUR_JAVAHOME;
  BBtnExitNoSave.caption  := RS_EXIT_NO_SAVE;
  BBtnSaveAndExit.caption := RS_SAVE_AND_EXIT;
end;

procedure TConfigIDE.CBoxLanguageChange(Sender: TObject);
begin
  if cBoxLanguage.ItemIndex >= 0 then
    EdUserLanguage.itemIndex := cBoxLanguage.ItemIndex;
end;




procedure TConfigIDE.BBtnSaveAndExitClick(Sender: TObject);
begin

  if (EdJavaPath.Text<>'') and (not accessibleFile('PATH', EdJavaPath.Text) ) then
    begin    
      MessageDlg( RS_MSG_TITLE, EdJavaPath.Text + RS_NOT_IN_CLASSPATH, mtConfirmation,[mbOk],0 );
      exit;
    end;                      
  if (EdJavacPath.Text<>'') and(not accessibleFile('PATH', EdJavacPath.Text) ) then
    begin
      MessageDlg( RS_MSG_TITLE, EdJavacPath.Text + RS_NOT_IN_CLASSPATH, mtConfirmation,[mbOk],0 );
      exit;
    end;
  if (EdJLexPath.Text<>'') and (not accessibleFile('CLASSPATH', EdJLexPath.Text) ) then
    begin
      MessageDlg( RS_MSG_TITLE, EdJLexPath.Text + RS_NOT_IN_CLASSPATH, mtConfirmation,[mbOk],0 );
      exit;
    end;             
  if (EdCUPPath.Text<>'') and (not accessibleFile('CLASSPATH', EdCUPPath.Text) ) then
    begin
      MessageDlg( RS_MSG_TITLE, EdCUPPath.Text + RS_NOT_IN_CLASSPATH, mtConfirmation,[mbOk],0 );
      exit;
    end;

  ModalResult := mrOk;

end;
                        
procedure TConfigIDE.BBtnExitNoSaveClick(Sender: TObject);
begin
  ModalResult := mrAbort;
end;

procedure TConfigIDE.BBtnSearchCupClick(Sender: TObject);
begin     
  IDEFileDialog.Title := RS_SELECT_CUP;
  IDEFileDialog.Filter := 'CUP (parser.class)|parser.class';

  if IDEFileDialog.Execute then
    EdCupPath.Text := IDEFileDialog.FileName;

end;

procedure TConfigIDE.BBtnSearchjavaCClick(Sender: TObject);
begin          
  IDEFileDialog.Title := RS_SELECT_JAVAC;
  IDEFileDialog.Filter := 'javac exe file (javac.exe)|javac.exe';

  if IDEFileDialog.Execute then
    EdCupPath.Text := IDEFileDialog.FileName;


end;

procedure TConfigIDE.BBtnSearchjavaClick(Sender: TObject);
begin   
  IDEFileDialog.Title := RS_SELECT_JAVA_CLASS;
  IDEFileDialog.Filter := 'java (java.exe)|java.exe';

  if IDEFileDialog.Execute then
    EdjavaPath.Text := IDEFileDialog.FileName;

end;

procedure TConfigIDE.BBtnSearchJLexClick(Sender: TObject);
begin
  IDEFileDialog.Title := RS_SELECT_JLEX_MAIN;
  IDEFileDialog.Filter := 'JLex (Main.class)|Main.class';

  if IDEFileDialog.Execute then
    EdJLexPath.Text := IDEFileDialog.FileName;

end;

procedure TConfigIDE.BBtnSearchProjectClick(Sender: TObject);
begin
  IDEDirDialog.Title := RS_SELECT_PRJ_ROOT;

  if IDEDirDialog.Execute then
    EdProjectsPath.Text := IDEDirDialog.FileName;
end;

procedure TConfigIDE.BBtnUploadJavaCClick(Sender: TObject);    
var
  r:string;
begin
  r := SearchExeFile('javac.exe');
  if r <>'' then
    edJavacPath.text := r;
end;

procedure TConfigIDE.BBtnUploadJavaClick(Sender: TObject);
var
  r:string;
begin
  r := SearchExeFile('java.exe');
  if r <> '' then
    edJavaPath.text := r;
end;


end.

