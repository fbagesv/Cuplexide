unit RunParamsForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, Buttons, StdCtrls
  , ConstantsCode;

type

  { TRunParamsForm }

  TRunParamsForm = class(TForm)
    BBtnExecute: TBitBtn;
    BBtnCancel: TBitBtn;
    CBxClassFile: TComboBox;
    CBxTestFile: TComboBox;
    EdExe: TEdit;
    EdParams: TEdit;
    ImageList1: TImageList;
    LblExecutable: TLabel;
    LblParameters: TLabel;
    LBLTestFile: TLabel;
    LblClassFile: TLabel;
    procedure BBtnExecuteClick(Sender: TObject);
    procedure BBtnCancelClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    FClassFileName : string;
    FTestFileName: string;     
    FParameters: string;

  published                 
    property ClassFileName: string  read FClassFileName;
    property TestFileName: string  read FTestFileName;
    property Parameters: string  read FParameters;

  public

  end;

var
  Form1: TRunParamsForm;

implementation

{$R *.lfm}

{ TRunParamsForm }
                
procedure TRunParamsForm.FormCreate(Sender: TObject);
begin
  caption :=  RS_MSG_TITLE;

  BBtnCancel.caption    := RS_CANCEL;
  BBtnExecute.caption   := RS_EXECUTE;

  LblExecutable.caption := RS_EXECUTABLE;
  LblParameters.caption := RS_PARAMETERS;
  LBLTestFile.caption   := RS_TEST_FILE;
  LblClassFile.caption  := RS_CLASS_FILE;

end; {FormCreate}

procedure TRunParamsForm.BBtnCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;


procedure TRunParamsForm.BBtnExecuteClick(Sender: TObject);
begin
  FClassFileName := CBxClassFile.Text;
  FTestFileName  := CBxTestFile.Text;
  FParameters    := EdParams.text;

  ModalResult := mrOk;
end;

end.

