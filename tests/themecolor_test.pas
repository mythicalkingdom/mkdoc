program themecolor_test;
{$mode objfpc}{$H+}
{ a text colour that is a colour of a theme: ApplyThemeColors, merging, undo-free recolour, and the ODT file }
uses {$IFDEF UNIX}cwstring,{$ENDIF} SysUtils, Classes, uRich, uOdt, uDocx, uDocxOut;

var
  fails: Integer = 0;

procedure Check(c: Boolean; const msg: string);
begin
  if not c then begin Inc(fails); WriteLn('FAIL: ', msg); end;
end;

const
  Old: array[0..7] of Cardinal = ($202020, $FFFFFF, $9B3D3D, $3B5BC9, $2E8B57, $D98E04, $6B3FA0, $666666);
  New: array[0..7] of Cardinal = ($101010, $FFFFFF, $0050A0, $3B5BC9, $2E8B57, $D98E04, $6B3FA0, $666666);

function Make: TRichDoc;
var
  s: TStyleDef;
begin
  Result := TRichDoc.Create;
  Result.SetPlainText('theme own tinted');
  Result.ApplyChar(DocPos(0, 0), DocPos(0, 5), PropsThemeColor(2, Old[2]));
  Result.ApplyChar(DocPos(0, 6), DocPos(0, 9), PropsColor(Old[2]));          { the same value, picked by hand }
  s := Default(TStyleDef);
  s.Name := 'Tinted';
  s.BasedOn := 'Normal';
  s.Char := PropsThemeColor(2, Old[2]);
  Result.DefineStyle(s);
  Result.SetParaStyle(0, 0, 'Tinted');
end;

function HasField(D: TRichDoc; K: TFieldKind): Boolean;
var
  p: TPara;
  j, i: Integer;
begin
  Result := False;
  for i := 0 to D.ParaCount - 1 do
  begin
    p := D.ParaAt(i);
    for j := 0 to High(p.Runs) do
      if p.Runs[j].Fmt.Field = K then Result := True;
  end;
end;

var
  d, e: TRichDoc;
  tmp: string;
begin
  d := Make;
  try
    Check(d.EffectiveAt(DocPos(0, 2)).Color = Old[2], 'starts with the old colour');
    d.ApplyThemeColors(New);
    Check(d.EffectiveAt(DocPos(0, 2)).Color = New[2], 'text set to the theme colour follows it');
    Check(d.EffectiveAt(DocPos(0, 7)).Color = Old[2], 'the same value picked by hand does not');
    Check(d.EffectiveAt(DocPos(0, 12)).Color = New[2], 'the style that has a theme colour follows too');
    { formatting over a theme colour with a colour of its own takes the slot away }
    d.ApplyChar(DocPos(0, 0), DocPos(0, 2), PropsColor($111111));
    d.ApplyThemeColors(Old);
    Check(d.EffectiveAt(DocPos(0, 1)).Color = $111111, 'a colour of its own over a theme colour: no longer follows');
    Check(d.EffectiveAt(DocPos(0, 3)).Color = Old[2], 'the rest still does');
  finally
    d.Free;
  end;
  { the file }
  d := Make;
  e := TRichDoc.Create;
  tmp := GetTempDir + 'themecolor_test.odt';
  try
    SaveOdt(d, tmp);
    LoadOdt(e, tmp);
    e.ApplyThemeColors(New);
    Check(e.EffectiveAt(DocPos(0, 2)).Color = New[2], 'the slot of a run survives the ODT file');
    Check(e.EffectiveAt(DocPos(0, 7)).Color = Old[2], 'a colour of its own stays one');
    Check(e.EffectiveAt(DocPos(0, 12)).Color = New[2], 'and that of a style');
  finally
    d.Free;
    e.Free;
    DeleteFile(tmp);
  end;
  { the date field }
  d := TRichDoc.Create;
  e := TRichDoc.Create;
  try
    d.SetPlainText('Date: ');
    d.InsertField(DocPos(0, 6), fkDate, EmptyFormat);
    d.InsertField(DocPos(0, 7), fkPage, EmptyFormat);
    Check(HasField(d, fkDate), 'a date field');
    tmp := GetTempDir + 'datefield_test.odt';
    SaveOdt(d, tmp);
    LoadOdt(e, tmp);
    Check(HasField(e, fkDate) and HasField(e, fkPage), 'date and page number fields survive the ODT file');
    DeleteFile(tmp);
  finally
    d.Free;
    e.Free;
  end;
  if fails = 0 then WriteLn('all theme colour tests passed') else begin WriteLn(fails, ' FAILED'); Halt(1); end;
end.
