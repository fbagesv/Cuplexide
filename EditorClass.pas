unit EditorClass;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Graphics
  , SynEdit, SynEditHighlighter, SynHighlighterJava
   ;
type
  TJLexSyn = class(TSynJavaSyn)
  private
    FJLexKeywordsAttri: TSynHighlighterAttributes;
    FJLexKeywords: TStringList;
  protected
  public
    function GetTokenAttribute: TSynHighlighterAttributes; override;
    function GetTokenKind: integer; override;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property PJLexKeywordsAttri: TSynHighlighterAttributes read FJLexKeywordsAttri;
  end;

implementation

constructor TJLexSyn.Create(AOwner: TComponent);
begin

  inherited Create(AOwner);
  FJLexKeywords := TStringList.Create;
  FJLexKeywords.Sorted := True;
  FJLexKeywords.Add('begin');
  FJLexKeywords.Add('end');
  FJLexKeywords.Add('%class');

  FJLexKeywordsAttri := TSynHighlighterAttributes.Create('Extensions Propies', 'Extensions Propies');
  FJLexKeywordsAttri.Foreground := RGBToColor(255,0,0);
  FJLexKeywordsAttri.Style := [fsBold, fsItalic];

  self.CommentAttri.Foreground:= clTeal;

  self.KeyAttri.Foreground := clBlue;
  self.KeyAttri.Style := [fsBold];

end;     {Create}

destructor TJLexSyn.Destroy;
begin
  FJLexKeywords.Free;
  FJLexKeywordsAttri.Free;
  inherited Destroy;
end;     {Destroy}

function TJLexSyn.GetTokenAttribute: TSynHighlighterAttributes;
begin
  if ( TtkTokenKind(inherited GetTokenKind) = tkIdentifier ) and (FJLexKeywords.IndexOf(GetToken) >= 0) then
    Result := FJLexKeywordsAttri
  else
    Result := inherited GetTokenAttribute;
end;    {GetTokenAttribute}

function TJLexSyn.GetTokenKind: integer;
begin
  if (TtkTokenKind(inherited GetTokenKind) = tkIdentifier) and (FJLexKeywords.IndexOf(GetToken) >= 0) then
    Result := 99
  else
    Result := inherited GetTokenKind;
end;    {GetTokenKind}

end.

