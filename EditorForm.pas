unit EditorForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics,
  ComCtrls, Buttons, ExtCtrls, SynEdit, SynHighlighterJava, Dialogs
  , EditorFormReplace
  , EditorHighlighterJLex      
  , EditorHighlighterCup
  , EditorFrameButtons
  ;

type

  { TEditor }
  TEditor = class(TForm)

    Bevel1: TBevel;
    SynEdit1: TSynEdit;        
    FormSubstituir1: TFormSubstituir;
    ButtonBar: TFrameEditorButtons;

    procedure Guardar(Sender: TObject);
    procedure FormCreate(Sender: TObject);

    procedure SynEdit1Change(Sender: TObject);

  private                   
    FSourceFilename: string;
    FModified: Boolean;
    procedure AssignHighLighterJLex (Sender: TObject);   
    procedure AssignHighLighterCup  (Sender: TObject);
    procedure AssignHighLighterJava (Sender: TObject);

  public
    procedure Config(Sender: TObject);
    procedure AssignHightLighter(Sender: TObject);

  published
    property SourceFilename: string read FSourceFilename write FSourceFilename;   
    property Modified: boolean read FModified write FModified;

  end;

implementation

{$R *.lfm}

{ TEditor }

procedure TEditor.FormCreate(Sender: TObject);
begin
  Modified := false;
end;  {FormCreate}

procedure TEditor.Config(Sender: TObject);
begin
  ButtonBar := TFrameEditorButtons.Create(Self);
  ButtonBar.Parent := Self;
  ButtonBar.Align := alTop;
  ButtonBar.Editor := SynEdit1;

  SynEdit1.Gutter.Width := 40;
  SynEdit1.Gutter.Parts[1].visible := True;

  SynEdit1.Font.Name := 'Courier New';
  SynEdit1.Font.Size := 10;
end;    {Config}
       
procedure TEditor.AssignHightLighter(Sender: TObject);
var
  fileExt: string;
begin
  fileExt := extractFileExt(SourceFilename);
  if fileExt = '.lex' then
    begin
      AssignHighLighterJLex (self);
    end
  else if fileExt = '.cup' then
    begin
      AssignHighLighterCup (self);
    end
  else if fileExt = '.java' then
    begin
      AssignHighLighterJava (self);
    end;
end;    {AssignHightLighter}
                        
procedure TEditor.AssignHighLighterJava (Sender: TObject);
var
  RessaltadorJava: TSynJavaSyn;
begin
  RessaltadorJava := TSynJavaSyn.Create(self);
  RessaltadorJava.KeywordAttribute.Foreground:=clBlue;
  RessaltadorJava.KeywordAttribute.Style := [fsBold];
  RessaltadorJava.CommentAttribute.Foreground:=clTeal;
  RessaltadorJava.StringAttribute.Foreground:=RGBtoColor(0,128,255);

  SynEdit1.Highlighter := RessaltadorJava;
end;   {AssignHighLighterJava}

procedure TEditor.AssignHighLighterJLex (Sender: TObject);
var
  RessaltadorJLex: TSynJLexSyn;
begin       
  RessaltadorJLex := TSynJLexSyn.Create(self);
  RessaltadorJLex.JLexDirAttribute.Foreground := clRed;
  RessaltadorJLex.JLexDirAttribute.Style := [fsBold];
  RessaltadorJLex.JLexOthAttribute.Foreground := clPurple;
  RessaltadorJLex.KeywordAttribute.Foreground:=clBlue;
  RessaltadorJLex.KeywordAttribute.Style := [fsBold];
  RessaltadorJLex.CommentAttribute.Foreground:=clTeal;
  RessaltadorJLex.NumberAttribute.Style := [fsBold];
  RessaltadorJLex.StringAttribute.Foreground:=RGBtoColor(0,128,255);

  SynEdit1.Highlighter := RessaltadorJLex;
end;    {AssignHighLighterJLex}


procedure TEditor.AssignHighLighterCup (Sender: TObject);  
var
  RessaltadorCup: TSynCupSyn;
begin              
  RessaltadorCup := TSynCupSyn.Create(self);
  RessaltadorCup.CupDirAttribute.Foreground := clRed;
  RessaltadorCup.CupDirAttribute.Style := [fsBold];
  RessaltadorCup.CupOthAttribute.Foreground := clPurple;
  RessaltadorCup.KeywordAttribute.Foreground:=clBlue;
  RessaltadorCup.KeywordAttribute.Style := [fsBold];
  RessaltadorCup.CommentAttribute.Foreground:=clTeal;
  RessaltadorCup.NumberAttribute.Style := [fsBold];
  RessaltadorCup.StringAttribute.Foreground:=RGBtoColor(0,128,255);

  SynEdit1.Highlighter := RessaltadorCup;
end;    {AssignHighLighterCup}


procedure TEditor.Guardar(Sender: TObject);
begin
  if modified then
    if sourceFileName <>'' then
        begin
          SynEdit1.Lines.SaveToFile(sourceFileName);
          modified := false;
        end;
end;    {Guardar}

procedure TEditor.SynEdit1Change(Sender: TObject);
begin
  Modified := true;
end;    {SynEdit1Change}

end.

