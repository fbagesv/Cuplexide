unit EditorFormReplace;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics,
  Dialogs, StdCtrls, Buttons, SynEdit, SynEditTypes
  , ConstantsCode
  ;

type

  { TFormSubstituir }

  TFormSubstituir = class(TForm)

    BtnFind: TBitBtn;
    BtnReplaceAll: TBitBtn;
    BtnExit: TBitBtn;
    BtnReplace: TBitBtn;

    EditCerca: TEdit;
    EditNou: TEdit;
    Label1: TLabel;
    Label2: TLabel;

    procedure BtnFindClick(Sender: TObject);
    procedure BtnReplaceClick(Sender: TObject);
    procedure BtnReplaceAllClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);

  private
    FEditor: TSynEdit;

    procedure LangSets;

  public  
    property Editor: TSynEdit read FEditor write FEditor;

  end;

implementation    
{$R *.lfm}
               
procedure TFormSubstituir.FormCreate(Sender: TObject);
begin
  LangSets;
end;  {FormCreate}
      
procedure TFormSubstituir.LangSets;
begin
  caption               := RS_MSG_TITLE;
  Label1.caption        := RS_SEARCH  + ':';
  Label2.caption        := RS_REPLACE + ':';
  BtnReplaceAll.caption := RS_REPLACE_ALL ;      
  BtnExit.caption       := RS_EXIT ;
  BtnReplace.caption    := RS_REPLACE ;
  BtnFind.caption       := RS_FIND ;
end;  {LangSets}

procedure TFormSubstituir.BtnReplaceClick(Sender: TObject);
var
  N: Integer;
begin

  if not Assigned(FEditor) then Exit;
  if EditCerca.Text = '' then Exit;

  if FEditor.SelAvail then
  begin
    FEditor.CaretXY := FEditor.BlockBegin;
  end;

  N := FEditor.SearchReplace( EditCerca.Text, EditNou.Text, [ssoReplace] );
  if N = 0 then
    MessageDlg(RS_MSG_TITLE, RS_TEXT_NOT_FOUND, mtError, [mbOK], 0);

end;   {BtnReplaceClick}

procedure TFormSubstituir.BtnFindClick(Sender: TObject);
var
  N: Integer;
begin

  if not Assigned(FEditor) then Exit;
  if EditCerca.Text = '' then Exit;

  N := FEditor.SearchReplace( EditCerca.Text, '',[ssoFindContinue] );
  if N = 0 then
  begin
    FEditor.CaretX := 1;
    FEditor.CaretY := 1;
    N := FEditor.SearchReplace( EditCerca.Text, '', [ssoFindContinue] );
    if N = 0 then
      MessageDlg(RS_MSG_TITLE, RS_TEXT_NOT_FOUND, mtError, [mbOK], 0);
  end;

end;   {BtnFindClick}

procedure TFormSubstituir.BtnReplaceAllClick(Sender: TObject);
var
  N: Integer;
begin                                    
  if not Assigned(FEditor) then
    Exit;

  if EditCerca.Text = '' then
    Exit;

  N := FEditor.SearchReplace( EditCerca.Text, EditNou.Text,[ssoReplaceAll, ssoEntireScope]);
  MessageDlg(RS_MSG_TITLE, RS_TEXT_FOUND + IntToStr(N), mtInformation, [mbOK], 0);
end;     {BtnReplaceAllClick}


end.

