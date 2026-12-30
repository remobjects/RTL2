namespace RemObjects.Elements.RTL.Tests;

{$IF ISLAND AND (WINDOWS OR LINUX)}

uses
  RemObjects.Elements.EUnit,
  RemObjects.Elements.RTL.DelphiCompatibility;

type
  DelphiCompatibilityTests = public class(Test)
  private
    method Items(aText: String; aStrict: Boolean): String;
    begin
      var lList := new TStringList;
      lList.StrictDelimiter := aStrict;
      lList.DelimitedText := aText;
      result := '';
      for i: Integer := 0 to lList.Count - 1 do
        result := result + '[' + lList[i] + ']';
    end;

  public

    method TestFormat;
    begin
      Check.AreEqual(Format('%d %s %%', [42, 'abc']), '42 abc %');
      Check.AreEqual(Format('[%5d|%-5d|%.5d|%*d]', [42, 42, -42, 4, 7]), '[   42|42   |-00042|   7]');
      Check.AreEqual(Format('%x %.8x %x', [255, 255, -1]), 'FF 000000FF FFFFFFFF');
      Check.AreEqual(Format('%x', [Int64(-1)]), 'FFFFFFFFFFFFFFFF');
      Check.AreEqual(Format('%d %x', [NativeInt(-5), NativeUInt(255)]), '-5 FF');
      Check.AreEqual(Format('%u %d', [UInt64($FFFFFFFFFFFFFFFF), UInt64($FFFFFFFFFFFFFFFF)]), '18446744073709551615 18446744073709551615');
      Check.AreEqual(Format('%f %.0f %.3f %8.2f', [3.14159, 2.5, -0.0625, 1.5]), '3.14 3 -0.063     1.50');
      Check.AreEqual(Format('%1:s %0:s', ['a', 'b']), 'b a');
      Check.AreEqual(Format('%-6.2s|', ['abcd']), 'ab    |');
      Check.Throws(() -> Format('%d', ['x']));
      Check.Throws(() -> Format('%d %d', [1]));
      Check.Throws(() -> Format('%', [1]));
      Check.AreEqual(Exception.CreateFmt('%s=%d', ['n', 5]).Message, 'n=5');
    end;

    method TestParsing;
    begin
      Check.AreEqual(StrToInt('-2147483648'), -2147483648);
      Check.AreEqual(StrToInt('$FF'), 255);
      Check.AreEqual(StrToInt('0x1f'), 31);
      Check.AreEqual(StrToInt('$FFFFFFFF'), -1);
      Check.AreEqual(StrToIntDef('2147483648', 7), 7);
      Check.AreEqual(StrToIntDef('', 7), 7);
      Check.AreEqual(StrToIntDef('$', 7), 7);
      Check.AreEqual(StrToIntDef('5x', 7), 7);
      Check.AreEqual(StrToInt64('-9223372036854775808'), Low(Int64));
      Check.AreEqual(StrToInt64Def('9223372036854775808', 7), Int64(7));
      Check.AreEqual(StrToUInt64('18446744073709551615'), High(UInt64));
      Check.AreEqual(StrToUInt64('$FFFFFFFFFFFFFFFF'), High(UInt64));
      Check.AreEqual(StrToUInt64Def('18446744073709551616', 7), UInt64(7));
      Check.AreEqual(StrToUInt64Def('-1', 7), UInt64(7));
      Check.Throws(() -> StrToInt('abc'));
      Check.AreEqual(StrToFloat('-1.5e3', TFormatSettings.Invariant), -1500.0);
      Check.Throws(() -> StrToFloat('abc', TFormatSettings.Invariant));
    end;

    method TestDelimitedText;
    begin
      Check.AreEqual(Items('a,b c,', true), '[a][b c]');
      Check.AreEqual(Items('a,,b', true), '[a][][b]');
      Check.AreEqual(Items('a b , c', false), '[a][b][c]');
      Check.AreEqual(Items('"a,b","say ""hi""",c', true), '[a,b][say "hi"][c]');
      Check.AreEqual(Items('""', true), '[]');
      Check.AreEqual(Items('', true), '');
      var lList := new TStringList;
      lList.Add('a b');
      lList.Add('q"q');
      lList.Add('');
      Check.AreEqual(lList.DelimitedText, '"a b","q""q",');
      lList.Text := 'x'#13#10#10'y'#10;
      Check.AreEqual(lList.Count, 3);
      Check.AreEqual(lList[2], 'y');
    end;

    method TestStrings;
    begin
      Check.AreEqual(UpperCase('azAZ09{'), 'AZAZ09{');
      Check.AreEqual(LowerCase('azAZ09@['), 'azaz09@[');
      Check.IsTrue(SameText('Hello', 'hELLO'));
      Check.IsFalse(SameText('Hello', 'Hell'));
      Check.IsTrue(CompareText('a', 'B') < 0);
      Check.AreEqual(Copy('abcdef', 2, 3), 'bcd');
      Check.AreEqual(Copy('abc', 2, MaxInt), 'bc');
      Check.AreEqual(Copy('abc', 9, 1), '');
      Check.AreEqual(Pos('c', 'abc'), 3);
      Check.AreEqual(Pos('x', 'abc'), 0);
      Check.AreEqual(Trim('  a b '#9), 'a b');
      Check.AreEqual(StringReplace('aXbx', 'x', '-', []), 'aXb-');
      Check.AreEqual(StringReplace('aXbx', 'x', '-', [TReplaceFlag.rfReplaceAll, TReplaceFlag.rfIgnoreCase]), 'a-b-');
      Check.AreEqual(StringReplace('aXbx', 'x', '-', [rfReplaceAll]), 'aXb-');
      Check.AreEqual(IntToHex(255, 4), '00FF');
      Check.AreEqual(IntToHex(0, 1), '0');
      Check.AreEqual(IntToHex(-1, 8), 'FFFFFFFF');
    end;

    method TestNumbers;
    begin
      Check.AreEqual(Round(2.5), Int64(2));
      Check.AreEqual(Round(3.5), Int64(4));
      Check.AreEqual(Round(-2.6), Int64(-3));
      Check.AreEqual(Trunc(-2.6), Int64(-2));
      Check.IsTrue(Odd(-3));
      RandSeed := 42;
      var a := Random(1000);
      RandSeed := 42;
      Check.AreEqual(Random(1000), a);
      Check.AreEqual(RandSeed, 42);
    end;

  end;

{$ENDIF}

end.
