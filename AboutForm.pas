unit AboutForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics,
  Dialogs, Buttons, StdCtrls, ExtCtrls
  , ConstantsCode
  ;

type
  { TFabout }
  TFabout = class(TForm)

    BitBtn1: TBitBtn;
    Image1: TImage;

    StaticText1: TStaticText;
    StaticText2: TStaticText;
    StaticText3: TStaticText;
    StaticText4: TStaticText;
                                             
    procedure FormCreate(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);

  private           
    procedure LangSets;

  public

  end;

implementation

{$R *.lfm}

{ TFabout }
           
procedure TFabout.FormCreate(Sender: TObject);
begin
  LangSets;
end;   {FormCreate}
       
procedure TFabout.LangSets;
begin              
  caption             := RS_MSG_TITLE;
  statictext1.Caption := APP_NAME;
  staticText4.caption := 'Ver. ' + APP_VERSION;
  statictext2.Caption := APP_DESCRIPTION;
  bitbtn1.Caption     := RS_CLOSE;
end;    {LangSets}

procedure TFabout.BitBtn1Click(Sender: TObject);
begin
  ModalResult := mrOk;
end;    {BitBtn1Click}




end.

