unit EditorClassJLex;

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
    // Sobreescriurem el mètode que decideix el tipus de token (paraula) trobat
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
  FJLexKeywords.Sorted := True; // Per fer cerques ultra-ràpides binàries   
  // Afegim les teves paraules de l'ampliació de Java
  FJLexKeywords.Add('begin');
  FJLexKeywords.Add('end');
  FJLexKeywords.Add('%class');

  // Definim l'estil visual de les nostres extensions
  FJLexKeywordsAttri := TSynHighlighterAttributes.Create('Extensions Propies', 'Extensions Propies');
  FJLexKeywordsAttri.Foreground := RGBToColor(255,0,0); // Color vermell
  FJLexKeywordsAttri.Style := [fsBold, fsItalic];

  // atributs originals del codi  java
  // Comentaris
  self.CommentAttri.Foreground:= clTeal;
  // Keywords
  self.KeyAttri.Foreground := clBlue;
  self.KeyAttri.Style := [fsBold];

end;

destructor TJLexSyn.Destroy;
begin
  FJLexKeywords.Free;
  FJLexKeywordsAttri.Free;
  inherited Destroy;
end;

function TJLexSyn.GetTokenAttribute: TSynHighlighterAttributes;
begin
  // Si la paraula que SynEdit està analitzant és una de les nostres, li donem el nostre color
  if ( TtkTokenKind(inherited GetTokenKind) = tkIdentifier ) and (FJLexKeywords.IndexOf(GetToken) >= 0) then
    Result := FJLexKeywordsAttri
  else
    Result := inherited GetTokenAttribute; // Si no, que es pinti com dictamina el Java clàssic
end;

function TJLexSyn.GetTokenKind: integer;
begin
  if (TtkTokenKind(inherited GetTokenKind) = tkIdentifier) and (FJLexKeywords.IndexOf(GetToken) >= 0) then
    Result := 99 // Un codi inventat nostre que no xoca amb els de Java
  else
    Result := inherited GetTokenKind;
end;

end.

