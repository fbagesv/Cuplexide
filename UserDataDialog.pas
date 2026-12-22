unit UserDataDialog;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, Buttons, StdCtrls;

type


  { TUserDataDialog }

  TUserDataDialog = class(TForm)
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    Edit1: TEdit;
    ImageList1: TImageList;
    Label1: TLabel;

    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);

  private
    FTextInformat: string;          
    FTipusDada: string;
    FTipusFitxer: integer;

  public
    property TextInformat: string  read FTextInformat;   
    property TipusDada: string  read FTipusDada write FTipusDada;   
    property TipusFitxer: integer  read FTipusFitxer write FTipusFitxer;

  end;

implementation

{$R *.lfm}

{ TUserDataDialog }

procedure TUserDataDialog.BitBtn1Click(Sender: TObject);
begin       
  FTextInformat := Edit1.text;
  ModalResult := mrOk; // provisional -- falta validar + extensio.
{
var
  NomFitxer: string;
begin
  NomFitxer := FileNameEdit1.FileName;
  if (NomFitxer <> '') and FileExists(NomFitxer) then
    begin
      FFitxerSeleccionat := NomFitxer;
      ModalResult := mrOk;
    end
  else
    begin
      ModalResult := mrCancel;
    end;
}
end;

procedure TUserDataDialog.BitBtn2Click(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

end.

