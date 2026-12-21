program fontsubst_test;
{$mode objfpc}{$H+}
uses SysUtils, uFontSubst;
var
  fails: Integer = 0;
procedure Check(c: Boolean; const msg: string);
begin
  if not c then begin Inc(fails); WriteLn('FAIL: ', msg); end;
end;
var
  a: TFontNames;
begin
  a := SubstituteFonts('Calibri');
  Check((Length(a) = 1) and (a[0] = 'Carlito'), 'Calibri is Carlito');
  a := SubstituteFonts('cambria');
  Check((Length(a) = 1) and (a[0] = 'Caladea'), 'case does not matter; Cambria is Caladea');
  a := SubstituteFonts('Arial');
  Check((Length(a) >= 2) and (a[0] = 'Liberation Sans'), 'Arial: Liberation Sans first');
  a := SubstituteFonts('Segoe UI');
  Check((Length(a) >= 2) and (a[0] = 'Noto Sans'), 'Segoe UI: Noto Sans first');
  a := SubstituteFonts('Consolas');
  Check(Length(a) >= 2, 'Consolas has stand-ins');
  a := SubstituteFonts('My Fancy Mono');
  Check((Length(a) = 2) and (a[0] = 'DejaVu Sans Mono'), 'a font that says mono gets a monospaced stand-in');
  a := SubstituteFonts('Liberation Sans');
  Check(Length(a) = 0, 'an installed free font has none');
  if fails = 0 then WriteLn('fontsubst_test: all passed') else begin WriteLn('fontsubst_test: ', fails, ' FAILED'); Halt(1); end;
end.
