unit EditorFrameButtons;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, ExtCtrls, Buttons,
  Dialogs, SynEdit, SynEditTypes, SynEditKeyCmds, ComCtrls
  , EditorFormReplace
  , ConstantsCode
  ;

type

  { TFrameEditorButtons }

  TFrameEditorButtons = class(TFrame)
    BBtnClose: TBitBtn;
    ImageList1: TImageList;

    PanelEditorButtons: TPanel;
    Editor: TSynEdit;

    BBtnCercar: TBitBtn;
    BBtnReemplasar: TBitBtn;
    BBtnUndo: TBitBtn; 
    BBtnSave: TBitBtn;  
    BBtnRedo: TBitBtn;       
    BBtnIdentPlus: TBitBtn;
    BBtnIdentMinus: TBitBtn;
    
    procedure FormCreate(Sender: TObject);
    procedure BBtnCercarClick(Sender: TObject);
    procedure BBtnCloseClick(Sender: TObject);
    procedure BBtnIdentMinusClick(Sender: TObject);
    procedure BBtnReemplasarClick(Sender: TObject);
    procedure BBtnSaveClick(Sender: TObject);
    procedure BBtnUndoClick(Sender: TObject); 
    procedure BBtnRedoClick(Sender: TObject);

    procedure BBtnIdentPlusClick(Sender: TObject);

  private
    FOnCercar: TNotifyEvent;
    FOnReemplasar: TNotifyEvent;
    FOnUndo: TNotifyEvent;             
    FOnRedo: TNotifyEvent;
    
    procedure LangSets;

  public
    property OnCercar: TNotifyEvent     read FOnCercar write FOnCercar;
    property OnReemplasar: TNotifyEvent read FOnReemplasar write FOnReemplasar;
    property OnUndo: TNotifyEvent       read FOnUndo write FOnUndo;                   
    property OnRedo: TNotifyEvent       read FOnRedo write FOnRedo;
              
    procedure FerFind(Sender: TObject);
    procedure FerReplaceAll (Sender: TObject);

  end;

implementation
 uses
   EditorForm;

{$R *.lfm}
                          
  procedure TFrameEditorButtons.FormCreate(Sender: TObject);
  begin
     LangSets;
  end;
  
  procedure TFrameEditorButtons.LangSets;
  begin
    BBtnUndo.caption       := RS_UNDO;  
    BBtnRedo.caption       := RS_REDO;
    BBtnCercar.caption     := RS_FIND;
    BBtnReemplasar.caption := RS_REPLACE;
    BBtnSave.caption       := RS_SAVE;
    BBtnClose.caption      := RS_CLOSE;
  end;

  procedure TFrameEditorButtons.BBtnCercarClick(Sender: TObject);
  begin
    if Assigned(FOnCercar) then
      begin
        FOnCercar(Self);
      end
    else
      begin
        FerFind(Sender);
      end;
  end;

procedure TFrameEditorButtons.BBtnCloseClick(Sender: TObject);
var
  e: Teditor;
  t: TTabSheet;
begin
  e := TEditor(Self.Parent);
  t := TTabSheet(e.parent);
  e.guardar(self);
  e.free;
  t.Free;
end;

procedure TFrameEditorButtons.BBtnIdentMinusClick(Sender: TObject);
begin
  Editor.ExecuteCommand(ecBlockUnindent, ' ', nil);
end;

procedure TFrameEditorButtons.BBtnIdentPlusClick(Sender: TObject);
begin
  Editor.ExecuteCommand(ecBlockIndent, ' ', nil);
end;


procedure TFrameEditorButtons.BBtnRedoClick(Sender: TObject);
begin
  if Assigned(FOnRedo) then
    FOnRedo(Self)
  else
    Editor.Redo;
end;


procedure TFrameEditorButtons.FerFind(Sender: TObject);
var
  TextBuscat: string;
  N: Integer;
begin

  TextBuscat := '';
  if not InputQuery(RS_MSG_TITLE, RS_TEXT_TO_FIND, TextBuscat) then
    Exit;

  if TextBuscat = '' then
    Exit;

  N := Editor.SearchReplace(  TextBuscat, '', [ssoFindContinue] );
  if N = 0 then
    MessageDlg(RS_MSG_TITLE, RS_TEXT_NOT_FOUND, mtInformation, [mbOK], 0);

end;


procedure TFrameEditorButtons.BBtnReemplasarClick(Sender: TObject);
begin
  if Assigned(FOnReemplasar) then
    FOnReemplasar(Self)
  else
    begin
      FerReplaceAll(Sender);
    end;
end;


procedure TFrameEditorButtons.BBtnSaveClick(Sender: TObject);
begin
  if Editor.Modified then
    if mrYes = MessageDlg( RS_MSG_TITLE, RS_MSG_CONFIRM_SAVE
                          , mtConfirmation
                          , [mbYes, mbNo]
                          , 0 ) then
    begin
      TEditor(Editor.Owner).Guardar(self);
    end;
end;


procedure TFrameEditorButtons.FerReplaceAll(Sender: TObject);
var
  FormSubstituir: TFormSubstituir;
begin
 FormSubstituir := TFormSubstituir.Create(Self);
 try
   FormSubstituir.Editor := self.editor;
   FormSubstituir.showModal;
 finally
   FormSubstituir.Free;
 end;
end;


procedure TFrameEditorButtons.BBtnUndoClick(Sender: TObject);
begin
  if Assigned(FOnUndo) then
    FOnUndo(Self)
  else
    Editor.Undo;
end;



end.

