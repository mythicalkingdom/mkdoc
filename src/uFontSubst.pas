unit uFontSubst;
{$mode objfpc}{$H+}
{ Stand-ins for fonts that are not installed. Documents made on Windows name Calibri, Cambria, Segoe UI and the like; where those
  are missing, the free font of the same metrics (Carlito for Calibri, Caladea for Cambria, the Liberation fonts for Arial, Times
  New Roman and Courier New) breaks the lines where they broke in the original. No dependency on any font library: the caller
  tries the names in order against what is installed. }

interface

type
  TFontNames = array of string;

{ the free fonts that stand in for Name, best first; empty when Name has no known stand-in }
function SubstituteFonts(const Name: string): TFontNames;

implementation

uses SysUtils;

const
  Table: array[0..31, 0..1] of string = (
    ('Calibri', 'Carlito'),
    ('Calibri Light', 'Carlito'),
    ('Cambria', 'Caladea'),
    ('Cambria Math', 'Caladea'),
    ('Aptos', 'Carlito|Noto Sans'),
    ('Arial', 'Liberation Sans|Arimo|Helvetica|Nimbus Sans|DejaVu Sans'),
    ('Arial Narrow', 'Liberation Sans Narrow|Liberation Sans'),
    ('Helvetica', 'Liberation Sans|Nimbus Sans|Arimo'),
    ('Helvetica Neue', 'Liberation Sans|Nimbus Sans|Arimo'),
    ('Times New Roman', 'Liberation Serif|Tinos|Nimbus Roman|FreeSerif'),
    ('Times', 'Liberation Serif|Tinos|Nimbus Roman|FreeSerif'),
    ('Courier New', 'Liberation Mono|Cousine|Nimbus Mono|DejaVu Sans Mono'),
    ('Courier', 'Liberation Mono|Cousine|Nimbus Mono|DejaVu Sans Mono'),
    ('Consolas', 'Inconsolata|DejaVu Sans Mono|Liberation Mono'),
    ('Lucida Console', 'DejaVu Sans Mono|Liberation Mono'),
    ('Menlo', 'DejaVu Sans Mono|Liberation Mono'),
    ('Monaco', 'DejaVu Sans Mono|Liberation Mono'),
    ('Segoe UI', 'Noto Sans|Open Sans|Cantarell|DejaVu Sans'),
    ('Segoe UI Light', 'Noto Sans|Open Sans|DejaVu Sans'),
    ('Tahoma', 'DejaVu Sans|Noto Sans|Liberation Sans'),
    ('Verdana', 'DejaVu Sans|Noto Sans|Liberation Sans'),
    ('Trebuchet MS', 'Noto Sans|DejaVu Sans|Liberation Sans'),
    ('Georgia', 'Gelasio|DejaVu Serif|Liberation Serif'),
    ('Palatino Linotype', 'TeX Gyre Pagella|P052|FreeSerif|Liberation Serif'),
    ('Book Antiqua', 'TeX Gyre Pagella|P052|FreeSerif|Liberation Serif'),
    ('Garamond', 'EB Garamond|FreeSerif|Liberation Serif'),
    ('Century Gothic', 'URW Gothic|Noto Sans|DejaVu Sans'),
    ('Comic Sans MS', 'Comic Neue|DejaVu Sans'),
    ('MS Gothic', 'Noto Sans CJK JP|DejaVu Sans'),
    ('San Francisco', 'Noto Sans|DejaVu Sans'),
    ('SF Pro', 'Noto Sans|DejaVu Sans'),
    ('Roboto', 'Noto Sans|DejaVu Sans'));

function SubstituteFonts(const Name: string): TFontNames;
var
  i, j, n: Integer;
  parts: TStringArray;
  low: string;
begin
  Result := nil;
  parts := nil;
  for i := 0 to High(Table) do
    if SameText(Table[i, 0], Name) then
    begin
      parts := Table[i, 1].Split('|');
      Break;
    end;
  if parts = nil then
  begin
    { any other font that says what it is }
    low := LowerCase(Name);
    if (Pos('mono', low) > 0) or (Pos('courier', low) > 0) or (Pos('typewriter', low) > 0) or (Pos('code', low) > 0) then
      parts := 'DejaVu Sans Mono|Liberation Mono'.Split('|')
    else Exit;
  end;
  SetLength(Result, Length(parts));
  n := 0;
  for j := 0 to High(parts) do
  begin
    Result[n] := parts[j];
    Inc(n);
  end;
end;

end.
