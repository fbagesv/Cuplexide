unit EditorClassCup;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Graphics
  , SynEdit, SynEditHighlighter, SynHighlighterJava
   ;
type
  TCupSyn = class(TSynJavaSyn)
  private
    FCupKeywordsAttri: TSynHighlighterAttributes;
    FCupKeywords: TStringList;
  protected
  public                                       
    // Sobreescriurem el mètode que decideix el tipus de token (paraula) trobat
    function GetTokenAttribute: TSynHighlighterAttributes; override;
    function GetTokenKind: integer; override;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property PCupKeywordsAttri: TSynHighlighterAttributes read FCupKeywordsAttri;
  end;

implementation

constructor TCupSyn.Create(AOwner: TComponent);
begin

  inherited Create(AOwner);
  FCupKeywords := TStringList.Create;
  FCupKeywords.Sorted := True; // Per fer cerques ultra-ràpides binàries   
  // Afegim les teves paraules de l'ampliació de Java
  FCupKeywords.Add('code');
  FCupKeywords.Add('nonterminal');
  FCupKeywords.Add('action');
  FCupKeywords.Add('parser');
  FCupKeywords.Add('terminal');
  FCupKeywords.Add('non');
  FCupKeywords.Add('init');
  FCupKeywords.Add('scan');
  FCupKeywords.Add('with');
  FCupKeywords.Add('start');
  FCupKeywords.Add('precedence');
  FCupKeywords.Add('right');
  FCupKeywords.Add('left');
  FCupKeywords.Add('nonassoc');
  FCupKeywords.Add('error');        
  FCupKeywords.Add('RESULT');
  //FCupKeywords.Add('import');
  //FCupKeywords.Add('package');

  // Definim l'estil visual de les nostres extensions
  FCupKeywordsAttri := TSynHighlighterAttributes.Create('Extensions Propies', 'Extensions Propies');
  FCupKeywordsAttri.Foreground := RGBToColor(255,0,0); // Color vermell
  FCupKeywordsAttri.Style := [fsBold, fsItalic];

  // atributs originals del codi  java
  // Comentaris
  self.CommentAttri.Foreground:= clTeal;
  // Keywords
  self.KeyAttri.Foreground := clBlue;
  self.KeyAttri.Style := [fsBold];

end;

destructor TCupSyn.Destroy;
begin
  FCupKeywords.Free;
  FCupKeywordsAttri.Free;
  inherited Destroy;
end;

function TCupSyn.GetTokenAttribute: TSynHighlighterAttributes;
begin
  // Si la paraula que SynEdit està analitzant és una de les nostres, li donem el nostre color
  if ( TtkTokenKind(inherited GetTokenKind) = tkIdentifier ) and (FCupKeywords.IndexOf(GetToken) >= 0) then
    Result := FCupKeywordsAttri
  else
    Result := inherited GetTokenAttribute; // Si no, que es pinti com dictamina el Java clàssic
end;

function TCupSyn.GetTokenKind: integer;
begin
  if (TtkTokenKind(inherited GetTokenKind) = tkIdentifier) and (FCupKeywords.IndexOf(GetToken) >= 0) then
    Result := 99 // Un codi inventat nostre que no xoca amb els de Java
  else
    Result := inherited GetTokenKind;
end;

end.

