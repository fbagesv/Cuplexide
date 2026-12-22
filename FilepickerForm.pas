unit FilepickerForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, EditBtn,
  Buttons, StdCtrls
  , ConstantsCode;

type

  { TSelectFileDialog }

  TSelectFileDialog = class(TForm)
    BitBtnSelect: TBitBtn;
    BitBtnCancel: TBitBtn;
    FileNameEdit1: TFileNameEdit;
    ImageList1: TImageList;
    Label1: TLabel;

    procedure BitBtnSelectClick(Sender: TObject);
    procedure BitBtnCancelClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);

  private
    FFitxerSeleccionat: string;

    procedure LangSets;

  public
    property FitxerSeleccionat: string  read FFitxerSeleccionat;

  end;

var
  Form2: TSelectFileDialog;

implementation

{$R *.lfm}

{ TSelectFileDialog }
                    
procedure TSelectFileDialog.FormCreate(Sender: TObject);
begin
  LangSets;
end;  {FormCreate}

procedure TSelectFileDialog.LangSets;
begin
  Caption              := RS_MSG_TITLE;
  BitBtnSelect.caption := RS_SELECT_CONTINUE;
  BitBtnCancel.caption := RS_CANCEL;
end;  {LangSets}

procedure TSelectFileDialog.BitBtnSelectClick(Sender: TObject);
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
end;  {BitBtn1Click}

procedure TSelectFileDialog.BitBtnCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;  {BitBtn2Click}


end.

