namespace RemObjects.Elements.RTL.DelphiCompatibility;

// The small part of Delphi's SysUtils/Classes/System that ordinary console code needs,
// for building Delphi sources with Oxygene on Island without the Delphi RTL. Opt in with
// `uses RemObjects.Elements.RTL.DelphiCompatibility` (or DefaultUses); nothing here is
// visible otherwise. Semantics follow Delphi, except that strings are the zero-based
// Elements String. Routines that take or return a position (Copy, Pos) are one-based,
// as in Delphi.
//
// Island on Windows and Linux only.

{$IF ISLAND AND (WINDOWS OR LINUX)}

interface

uses
  RemObjects.Elements.RTL;

const
  MaxInt = 2147483647; public;
  // The enum values are also usable without their type name, as in Delphi.
  rfReplaceAll: TReplaceFlag = TReplaceFlag.rfReplaceAll; public;
  rfIgnoreCase: TReplaceFlag = TReplaceFlag.rfIgnoreCase; public;
  ffGeneral: TFloatFormat = TFloatFormat.ffGeneral; public;
  ffExponent: TFloatFormat = TFloatFormat.ffExponent; public;
  ffFixed: TFloatFormat = TFloatFormat.ffFixed; public;
  ffNumber: TFloatFormat = TFloatFormat.ffNumber; public;
  ffCurrency: TFloatFormat = TFloatFormat.ffCurrency; public;
  // Typed on purpose: an untyped #10 crashes the compiler when another project uses it (Island Linux, 3169).
  sLineBreak: String = {$IF WINDOWS}#13#10{$ELSE}#10{$ENDIF}; public;

type
  TObject = public Object;
  TArray<T> = public array of T;

  // Argument lists use this named type on purpose. In Elements 14.0.0.3165 an inline
  // `array of Object` parameter that is not the first one arrives with a wrong length.
  TArgList = public array of Object;

  TInterfacedObject = public class(InterfacedObject)
  end;

  TThread = public static class
  public
    class method GetTickCount64: UInt64;
  end;

  // Adds Delphi's CreateFmt. `on E: Exception` with this type in scope catches these
  // and their descendants only, not exceptions raised by Island itself.
  Exception = public class(RemObjects.Elements.System.Exception)
  public
    constructor Create(const aMessage: String);
    // A class method, so on a descendant it still creates a plain Exception.
    class method CreateFmt(const aFormat: String; const aArgs: TArgList): Exception;
  end;

  EConvertError = public class(Exception)
  end;

  ENotSupportedException = public class(Exception)
  end;

  // Island is garbage-collected: Free does nothing.
  TObjectHelper = public extension class(Object)
  public
    method Free;
    method ClassName: String;
  end;

  TReplaceFlag = public enum (rfReplaceAll, rfIgnoreCase);
  TReplaceFlags = public set of TReplaceFlag;
  TFloatFormat = public enum (ffGeneral, ffExponent, ffFixed, ffNumber, ffCurrency);

  TFormatSettings = public record
  public
    DecimalSeparator: Char;
    ThousandSeparator: Char;
    class method Create: TFormatSettings;
    class method Create(const aLocale: String): TFormatSettings;
    class method Invariant: TFormatSettings;
  end;

  // What Writeln needs of Delphi's text file variable. Island's Console has no stderr,
  // so text written to ErrOutput goes to stdout.
  TTextFile = public class
  end;

  TStringList = public class
  private
    fItems: List<String> := new List<String>;
    method GetCount: Integer;
    method GetItem(aIndex: Integer): String;
    method SetItem(aIndex: Integer; const aValue: String);
    method GetText: String;
    method SetText(const aValue: String);
    method GetDelimitedText: String;
    method SetDelimitedText(const aValue: String);
  public
    method &Add(const aItem: String): Integer;
    method Clear;
    method LoadFromFile(const aFileName: String);
    method SaveToFile(const aFileName: String);
    property Count: Integer read GetCount;
    property Items[aIndex: Integer]: String read GetItem write SetItem; default;
    property Text: String read GetText write SetText;
    property Delimiter: Char := ',';
    property QuoteChar: Char := '"';
    property StrictDelimiter: Boolean;
    property DelimitedText: String read GetDelimitedText write SetDelimitedText;
  end;

var
  ErrOutput: TTextFile := new TTextFile; public;
  ExitCode: Integer := 0; public;

// Console and process
procedure Writeln; public;
procedure Writeln(const aText: String); public;
procedure Writeln(params aParts: TArgList); public;
procedure Writeln(const aFile: TTextFile; params aParts: TArgList); public;
procedure &Write(const aText: String); public;
procedure &Write(params aParts: TArgList); public;
procedure Halt(aCode: Integer := 0); public;
function ParamCount: Integer; public;
// Island's argument list omits the program name; index 0 gives an empty string.
function ParamStr(aIndex: Integer): String; public;

// Formatting: [index:][-][width][.precision] with d, u, x, s, f; `*` takes the width or
// precision from the arguments. Anything else raises EConvertError.
function Format(const aFormat: String; const aArgs: TArgList): String; public;
function FloatToStrF(aValue: Double; aFormat: TFloatFormat; aPrecision, aDigits: Integer; const aSettings: TFormatSettings): String; public;
function IntToStr(aValue: Int64): String; public;
function UIntToStr(aValue: UInt64): String; public;
function IntToHex(aValue: Int32; aDigits: Integer): String; public;
function IntToHex(aValue: Int64; aDigits: Integer): String; public;
function IntToHex(aValue: UInt32; aDigits: Integer): String; public;
function IntToHex(aValue: UInt64; aDigits: Integer): String; public;

// Parsing: integers take a sign and `$` or `0x` hex.
function StrToInt(const aText: String): Integer; public;
function StrToIntDef(const aText: String; aDefault: Integer): Integer; public;
function TryStrToInt(const aText: String; var aValue: Integer): Boolean; public;
function StrToInt64(const aText: String): Int64; public;
function StrToInt64Def(const aText: String; aDefault: Int64): Int64; public;
function TryStrToInt64(const aText: String; var aValue: Int64): Boolean; public;
function StrToUInt64(const aText: String): UInt64; public;
function StrToUInt64Def(const aText: String; aDefault: UInt64): UInt64; public;
function TryStrToUInt64(const aText: String; var aValue: UInt64): Boolean; public;
function StrToFloat(const aText: String; const aSettings: TFormatSettings): Double; public;
procedure Val(const aText: String; var aValue: UInt64; var aCode: Integer); public;

// Strings. Case folding is ASCII only, as Delphi's UpperCase/LowerCase/SameText are.
function UpperCase(const aText: String): String; public;
function LowerCase(const aText: String): String; public;
function SameText(const a, b: String): Boolean; public;
function CompareText(const a, b: String): Integer; public;
function Trim(const aText: String): String; public;
function TrimRight(const aText: String): String; public;
function Copy(const aText: String; aIndex, aCount: Integer): String; public;
function Pos(const aSub, aText: String): Integer; public;
function StringOfChar(aChar: Char; aCount: Integer): String; public;
function StringReplace(const aText, aOld, aNew: String; aFlags: TReplaceFlags): String; public;
function ExtractFilePath(const aFileName: String): String; public;

// Numbers
function Abs(aValue: Double): Double; public;
function Sqr(aValue: Double): Double; public;
function Sqrt(aValue: Double): Double; public;
function Trunc(aValue: Double): Int64; public;
function Round(aValue: Double): Int64; public; // to even, like Delphi's default mode
function Odd(aValue: Int64): Boolean; public;

// The Elements RTL's Random, not Delphi's sequence.
function Random(aRange: Integer): Integer; public;
function Random: Double; public;
function GetRandSeed: Integer; public;
procedure SetRandSeed(aValue: Integer); public;
property RandSeed: Integer read GetRandSeed write SetRandSeed; public;

procedure FreeAndNil<T>(var aObject: T); public;
// For value types and fixed arrays of them: overwrites aCount bytes starting at aTarget.
procedure FillChar<T>(var aTarget: T; aCount: Integer; aValue: Byte); public;

implementation

var
  gRandom: RemObjects.Elements.RTL.Random;
  gRandSeed: Integer := 0;

class method TThread.GetTickCount64: UInt64;
begin
  result := UInt64(DateTime.UtcNow.Ticks div 10000);
end;

constructor Exception.Create(const aMessage: String);
begin
  inherited constructor(aMessage);
end;

class method Exception.CreateFmt(const aFormat: String; const aArgs: TArgList): Exception;
begin
  result := new Exception(Format(aFormat, aArgs));
end;

method TObjectHelper.Free;
begin
end;

method TObjectHelper.ClassName: String;
begin
  result := self.GetType.Name;
end;

class method TFormatSettings.Create: TFormatSettings;
begin
  result := Invariant;
end;

class method TFormatSettings.Create(const aLocale: String): TFormatSettings;
begin
  result := Invariant;
end;

class method TFormatSettings.Invariant: TFormatSettings;
begin
  result.DecimalSeparator := '.';
  result.ThousandSeparator := ',';
end;

{ Console and process }

function JoinParts(const aParts: TArgList): String;
begin
  var lSb := new StringBuilder;
  for each lPart in aParts do
    if assigned(lPart) then
      lSb.Append(lPart.ToString);
  result := lSb.ToString;
end;

procedure Writeln;
begin
  Console.WriteLine('');
end;

procedure Writeln(const aText: String);
begin
  Console.WriteLine(coalesce(aText, ''));
end;

procedure Writeln(params aParts: TArgList);
begin
  Console.WriteLine(JoinParts(aParts));
end;

procedure Writeln(const aFile: TTextFile; params aParts: TArgList);
begin
  Console.WriteLine(JoinParts(aParts));
end;

procedure &Write(const aText: String);
begin
  Console.Write(coalesce(aText, ''));
end;

procedure &Write(params aParts: TArgList);
begin
  Console.Write(JoinParts(aParts));
end;

procedure Halt(aCode: Integer);
begin
  RemObjects.Elements.System.Environment.Exit(aCode);
end;

function ParamCount: Integer;
begin
  result := length(RemObjects.Elements.System.Environment.GetCommandLineArgs);
end;

function ParamStr(aIndex: Integer): String;
begin
  result := '';
  var lArgs := RemObjects.Elements.System.Environment.GetCommandLineArgs;
  if (aIndex >= 1) and (aIndex <= length(lArgs)) then
    result := lArgs[aIndex - 1];
end;

{ Formatting }

function PadLeft(const aText: String; aWidth: Integer; aChar: Char): String;
begin
  result := StringOfChar(aChar, aWidth - aText.Length) + aText;
end;

function HexText(aBits: UInt64; aDigits: Integer): String;
begin
  result := Convert.ToHexString(aBits, 0).TrimStart(['0']);
  if result.Length = 0 then
    result := '0';
  result := PadLeft(result, aDigits, '0');
end;

// Fixed notation, rounded half away from zero.
function FixedText(aValue: Double; aDecimals: Integer): String;
begin
  var lScale: Double := 1;
  for i: Integer := 1 to aDecimals do
    lScale := lScale * 10;
  // Beyond 2^53 the scaled value has no fraction left to round. The negated test also
  // sends NaN there.
  if not (Abs(aValue) * lScale < 9007199254740992.0) then
    exit Convert.ToStringInvariant(aValue, aDecimals);
  var lDigits := Int64(Abs(aValue) * lScale + 0.5).ToString.PadStart(aDecimals + 1, '0');
  result := lDigits.Substring(0, lDigits.Length - aDecimals);
  if aDecimals > 0 then
    result := result + '.' + lDigits.Substring(lDigits.Length - aDecimals);
  if aValue < 0 then
    result := '-' + result;
end;

function BadArgument(const aFormat: String): Exception;
begin
  result := new EConvertError('Format "' + aFormat + '" invalid or not compatible with argument');
end;

function IsInteger(aValue: Object): Boolean;
begin
  result := (aValue is Int32) or (aValue is Int64) or (aValue is UInt32) or (aValue is UInt64) or
    (aValue is NativeInt) or (aValue is NativeUInt) or
    (aValue is Byte) or (aValue is SByte) or (aValue is Int16) or (aValue is UInt16);
end;

// The bits of a boxed integer in its own width, so that -1 as an Int32 is $FFFFFFFF.
function BoxedBits(aValue: Object): UInt64;
begin
  if aValue is Int32 then result := UInt32(aValue as Int32)
  else if aValue is Int64 then result := UInt64(aValue as Int64)
  else if aValue is UInt32 then result := aValue as UInt32
  else if aValue is UInt64 then result := aValue as UInt64
  else if aValue is NativeInt then begin
    var lSigned: Int64 := aValue as NativeInt;
    result := UInt64(lSigned);
    if sizeOf(NativeInt) = 4 then
      result := result and $FFFFFFFF;
  end
  else if aValue is NativeUInt then result := aValue as NativeUInt
  else if aValue is Byte then result := aValue as Byte
  else if aValue is SByte then result := UInt32(Int32(aValue as SByte))
  else if aValue is Int16 then result := UInt32(Int32(aValue as Int16))
  else result := aValue as UInt16;
end;

function Format(const aFormat: String; const aArgs: TArgList): String;
begin
  var lSb := new StringBuilder;
  var lArg := 0;
  var i := 0;
  var n := length(aFormat);

  method NextArg: Object;
  begin
    if lArg >= length(aArgs) then
      raise BadArgument(aFormat);
    result := aArgs[lArg];
    inc(lArg);
  end;

  // Digits, or `*` for the next argument; -1 when there is neither.
  method Number: Integer;
  begin
    result := -1;
    if (i < n) and (aFormat[i] = '*') then begin
      inc(i);
      var lValue := NextArg;
      if not IsInteger(lValue) then
        raise BadArgument(aFormat);
      exit Integer(BoxedBits(lValue));
    end;
    while (i < n) and (aFormat[i] >= '0') and (aFormat[i] <= '9') do begin
      result := (if result < 0 then 0 else result * 10) + ord(aFormat[i]) - ord('0');
      inc(i);
    end;
  end;

  while i < n do begin
    var lChar := aFormat[i];
    inc(i);
    if lChar <> '%' then begin
      lSb.Append(lChar);
      continue;
    end;
    if (i < n) and (aFormat[i] = '%') then begin
      lSb.Append('%');
      inc(i);
      continue;
    end;

    var lWidth := -1;
    var lLeft := false;
    if (i < n) and (aFormat[i] <> '-') then
      lWidth := Number;
    if (i < n) and (aFormat[i] = ':') then begin
      if lWidth < 0 then
        raise BadArgument(aFormat);
      lArg := lWidth;
      lWidth := -1;
      inc(i);
    end;
    if (lWidth < 0) and (i < n) and (aFormat[i] = '-') then begin
      lLeft := true;
      inc(i);
    end;
    if lWidth < 0 then
      lWidth := Number;
    var lPrecision := -1;
    if (i < n) and (aFormat[i] = '.') then begin
      inc(i);
      lPrecision := Number;
    end;
    if i >= n then
      raise BadArgument(aFormat);

    var lSpec := aFormat[i];
    inc(i);
    var lValue := NextArg;
    var lText: String;
    case lSpec of
      'd', 'D', 'u', 'U': begin
        if not IsInteger(lValue) then
          raise BadArgument(aFormat);
        lText := if lSpec in ['u', 'U'] then BoxedBits(lValue).ToString else lValue.ToString;
        if lText[0] = '-' then
          lText := '-' + PadLeft(lText.Substring(1), lPrecision, '0')
        else
          lText := PadLeft(lText, lPrecision, '0');
      end;
      'x', 'X': begin
        if not IsInteger(lValue) then
          raise BadArgument(aFormat);
        lText := HexText(BoxedBits(lValue), lPrecision);
      end;
      'f', 'F': begin
        var lDecimals := if lPrecision < 0 then 2 else lPrecision;
        if lValue is Double then
          lText := FixedText(lValue as Double, lDecimals)
        else if lValue is Single then
          lText := FixedText(lValue as Single, lDecimals)
        else
          raise BadArgument(aFormat);
      end;
      's', 'S': begin
        lText := if assigned(lValue) then lValue.ToString else '';
        if (lPrecision >= 0) and (lPrecision < lText.Length) then
          lText := lText.Substring(0, lPrecision);
      end;
      else raise BadArgument(aFormat);
    end;
    if lLeft then
      lText := lText + StringOfChar(' ', lWidth - lText.Length)
    else
      lText := PadLeft(lText, lWidth, ' ');
    lSb.Append(lText);
  end;
  result := lSb.ToString;
end;

function FloatToStrF(aValue: Double; aFormat: TFloatFormat; aPrecision, aDigits: Integer; const aSettings: TFormatSettings): String;
begin
  if aFormat <> TFloatFormat.ffFixed then
    raise new ENotSupportedException('FloatToStrF supports ffFixed only');
  result := FixedText(aValue, aDigits).Replace('.', aSettings.DecimalSeparator.ToString);
end;

function IntToStr(aValue: Int64): String;
begin
  result := aValue.ToString;
end;

function UIntToStr(aValue: UInt64): String;
begin
  result := aValue.ToString;
end;

function IntToHex(aValue: Int32; aDigits: Integer): String;
begin
  result := HexText(UInt32(aValue), aDigits);
end;

function IntToHex(aValue: Int64; aDigits: Integer): String;
begin
  result := HexText(UInt64(aValue), aDigits);
end;

function IntToHex(aValue: UInt32; aDigits: Integer): String;
begin
  result := HexText(aValue, aDigits);
end;

function IntToHex(aValue: UInt64; aDigits: Integer): String;
begin
  result := HexText(aValue, aDigits);
end;

{ Parsing }

// Optional blanks and sign, then decimal digits, or `$` / `0x` and hex digits. False if
// there are none, on a stray character, or if the magnitude does not fit in 64 bits.
function ParseInteger(const aText: String; out aMagnitude: UInt64; out aNegative: Boolean): Boolean;
begin
  aMagnitude := 0;
  aNegative := false;
  result := false;
  var n := length(aText);
  var i := 0;
  while (i < n) and (aText[i] = ' ') do
    inc(i);
  if (i < n) and ((aText[i] = '-') or (aText[i] = '+')) then begin
    aNegative := aText[i] = '-';
    inc(i);
  end;
  var lBase: UInt64 := 10;
  if (i < n) and (aText[i] = '$') then begin
    lBase := 16;
    inc(i);
  end
  else if (i + 1 < n) and (aText[i] = '0') and ((aText[i + 1] = 'x') or (aText[i + 1] = 'X')) then begin
    lBase := 16;
    inc(i, 2);
  end;
  if i >= n then
    exit;
  while i < n do begin
    var c := ord(aText[i]);
    var lDigit: UInt64;
    if (c >= ord('0')) and (c <= ord('9')) then
      lDigit := c - ord('0')
    else if (lBase = 16) and (c >= ord('a')) and (c <= ord('f')) then
      lDigit := c - ord('a') + 10
    else if (lBase = 16) and (c >= ord('A')) and (c <= ord('F')) then
      lDigit := c - ord('A') + 10
    else
      exit;
    if aMagnitude > (High(UInt64) - lDigit) div lBase then
      exit;
    aMagnitude := aMagnitude * lBase + lDigit;
    inc(i);
  end;
  result := true;
end;

function BadInteger(const aText: String): Exception;
begin
  result := new EConvertError('''' + aText + ''' is not a valid integer value');
end;

function TryStrToInt64(const aText: String; var aValue: Int64): Boolean;
begin
  aValue := 0;
  result := ParseInteger(aText, out var lMagnitude, out var lNegative);
  if not result then
    exit;
  if lNegative then begin
    if lMagnitude > UInt64($8000000000000000) then
      exit false;
    aValue := Int64(0 - lMagnitude);
  end
  else begin
    // Like Delphi, hex may use all 64 bits: $FFFFFFFFFFFFFFFF is -1.
    if (lMagnitude > UInt64(High(Int64))) and not (aText.Contains('$') or aText.Contains('x') or aText.Contains('X')) then
      exit false;
    aValue := Int64(lMagnitude);
  end;
end;

function TryStrToInt(const aText: String; var aValue: Integer): Boolean;
begin
  aValue := 0;
  result := ParseInteger(aText, out var lMagnitude, out var lNegative);
  if not result then
    exit;
  if lNegative then begin
    if lMagnitude > $80000000 then
      exit false;
    aValue := Integer(-Int64(lMagnitude));
  end
  else begin
    // As above: $FFFFFFFF is -1.
    var lHex := aText.Contains('$') or aText.Contains('x') or aText.Contains('X');
    if lMagnitude > (if lHex then UInt64($FFFFFFFF) else UInt64($7FFFFFFF)) then
      exit false;
    aValue := Int32(UInt32(lMagnitude));
  end;
end;

function TryStrToUInt64(const aText: String; var aValue: UInt64): Boolean;
begin
  result := ParseInteger(aText, out var lMagnitude, out var lNegative) and not lNegative;
  aValue := if result then lMagnitude else 0;
end;

function StrToInt(const aText: String): Integer;
begin
  if not TryStrToInt(aText, var result) then
    raise BadInteger(aText);
end;

function StrToIntDef(const aText: String; aDefault: Integer): Integer;
begin
  if not TryStrToInt(aText, var result) then
    result := aDefault;
end;

function StrToInt64(const aText: String): Int64;
begin
  if not TryStrToInt64(aText, var result) then
    raise BadInteger(aText);
end;

function StrToInt64Def(const aText: String; aDefault: Int64): Int64;
begin
  if not TryStrToInt64(aText, var result) then
    result := aDefault;
end;

function StrToUInt64(const aText: String): UInt64;
begin
  if not TryStrToUInt64(aText, var result) then
    raise BadInteger(aText);
end;

function StrToUInt64Def(const aText: String; aDefault: UInt64): UInt64;
begin
  if not TryStrToUInt64(aText, var result) then
    result := aDefault;
end;

function StrToFloat(const aText: String; const aSettings: TFormatSettings): Double;
begin
  var lText := coalesce(aText, '');
  if aSettings.DecimalSeparator <> '.' then
    lText := lText.Replace(aSettings.DecimalSeparator.ToString, '.');
  var lValue := Convert.TryToDoubleInvariant(lText);
  if not assigned(lValue) then
    raise new EConvertError('''' + aText + ''' is not a valid floating point value');
  result := lValue;
end;

// aCode is 0 or 1; it does not give the position of the bad character.
procedure Val(const aText: String; var aValue: UInt64; var aCode: Integer);
begin
  aCode := if TryStrToUInt64(aText, var aValue) then 0 else 1;
end;

{ Strings }

function Fold(aChar: Char; aFirst: Char; aDelta: Integer): Char;
begin
  var lOffset := Integer(ord(aChar)) - Integer(ord(aFirst));
  result := if (lOffset >= 0) and (lOffset < 26) then Char(ord(aChar) + aDelta) else aChar;
end;

// By hand rather than String.ToUpper/ToLower: Delphi's fold ASCII only, and the
// locale-aware ones fail to link on Island Linux in Elements 14.0.0.3169.
function UpperCase(const aText: String): String;
begin
  var lSb := new StringBuilder;
  for i: Integer := 0 to length(aText) - 1 do
    lSb.Append(Fold(aText[i], 'a', -32));
  result := lSb.ToString;
end;

function LowerCase(const aText: String): String;
begin
  var lSb := new StringBuilder;
  for i: Integer := 0 to length(aText) - 1 do
    lSb.Append(Fold(aText[i], 'A', 32));
  result := lSb.ToString;
end;

function CompareText(const a, b: String): Integer;
begin
  for i: Integer := 0 to Math.Min(length(a), length(b)) - 1 do begin
    result := Integer(ord(Fold(a[i], 'a', -32))) - Integer(ord(Fold(b[i], 'a', -32)));
    if result <> 0 then
      exit;
  end;
  result := length(a) - length(b);
end;

function SameText(const a, b: String): Boolean;
begin
  result := (length(a) = length(b)) and (CompareText(a, b) = 0);
end;

function Trim(const aText: String): String;
begin
  var lStart := 0;
  while (lStart < length(aText)) and (aText[lStart] <= ' ') do
    inc(lStart);
  result := TrimRight(coalesce(aText, '').Substring(lStart));
end;

function TrimRight(const aText: String): String;
begin
  var lEnd := length(aText);
  while (lEnd > 0) and (aText[lEnd - 1] <= ' ') do
    dec(lEnd);
  result := coalesce(aText, '').Substring(0, lEnd);
end;

function Copy(const aText: String; aIndex, aCount: Integer): String;
begin
  var lStart := Math.Max(aIndex, 1) - 1;
  var lCount := Math.Min(aCount, length(aText) - lStart);
  result := if lCount > 0 then aText.Substring(lStart, lCount) else '';
end;

function Pos(const aSub, aText: String): Integer;
begin
  result := if (length(aSub) = 0) or (length(aText) = 0) then 0 else aText.IndexOf(aSub) + 1;
end;

function StringOfChar(aChar: Char; aCount: Integer): String;
begin
  result := if aCount > 0 then new String(aChar, aCount) else '';
end;

function StringReplace(const aText, aOld, aNew: String; aFlags: TReplaceFlags): String;
begin
  if (length(aText) = 0) or (length(aOld) = 0) then
    exit coalesce(aText, '');
  var lIgnoreCase := TReplaceFlag.rfIgnoreCase in aFlags;
  var lText := if lIgnoreCase then UpperCase(aText) else aText;
  var lOld := if lIgnoreCase then UpperCase(aOld) else aOld;
  var lSb := new StringBuilder;
  var lStart := 0;
  while lStart < aText.Length do begin
    var lPos := lText.IndexOf(lOld, lStart);
    if lPos < 0 then
      break;
    lSb.Append(aText.Substring(lStart, lPos - lStart));
    lSb.Append(coalesce(aNew, ''));
    lStart := lPos + aOld.Length;
    if not (TReplaceFlag.rfReplaceAll in aFlags) then
      break;
  end;
  lSb.Append(aText.Substring(lStart));
  result := lSb.ToString;
end;

function IsPathSeparator(aChar: Char): Boolean;
begin
  {$IF WINDOWS}
  result := (aChar = '/') or (aChar = '\') or (aChar = ':');
  {$ELSE}
  result := aChar = '/';
  {$ENDIF}
end;

function ExtractFilePath(const aFileName: String): String;
begin
  var i := length(aFileName);
  while (i > 0) and not IsPathSeparator(aFileName[i - 1]) do
    dec(i);
  result := if i > 0 then aFileName.Substring(0, i) else '';
end;

{ Numbers }

function Abs(aValue: Double): Double;
begin
  result := if aValue < 0 then -aValue else aValue;
end;

function Sqr(aValue: Double): Double;
begin
  result := aValue * aValue;
end;

function Sqrt(aValue: Double): Double;
begin
  result := Math.Sqrt(aValue);
end;

function Trunc(aValue: Double): Int64;
begin
  result := Int64(aValue);
end;

function Round(aValue: Double): Int64;
begin
  result := Int64(aValue);
  var lRest := Abs(aValue - result);
  if (lRest > 0.5) or ((lRest = 0.5) and Odd(result)) then
    result := result + (if aValue < 0 then -1 else 1);
end;

function Odd(aValue: Int64): Boolean;
begin
  result := (aValue and 1) <> 0;
end;

function Generator: RemObjects.Elements.RTL.Random;
begin
  if gRandom = nil then
    gRandom := new RemObjects.Elements.RTL.Random;
  result := gRandom;
end;

function Random(aRange: Integer): Integer;
begin
  result := Generator.NextInt(aRange);
end;

function Random: Double;
begin
  result := Generator.NextDouble;
end;

function GetRandSeed: Integer;
begin
  result := gRandSeed;
end;

procedure SetRandSeed(aValue: Integer);
begin
  gRandSeed := aValue;
  gRandom := new RemObjects.Elements.RTL.Random(aValue);
end;

procedure FreeAndNil<T>(var aObject: T);
begin
  aObject := default(T);
end;

procedure FillChar<T>(var aTarget: T; aCount: Integer; aValue: Byte);
begin
  var lTarget := ^Byte(@aTarget);
  for i: Integer := 0 to aCount - 1 do
    lTarget[i] := aValue;
end;

{ TStringList }

method TStringList.GetCount: Integer;
begin
  result := fItems.Count;
end;

method TStringList.GetItem(aIndex: Integer): String;
begin
  result := fItems[aIndex];
end;

method TStringList.SetItem(aIndex: Integer; const aValue: String);
begin
  fItems[aIndex] := coalesce(aValue, '');
end;

method TStringList.Add(const aItem: String): Integer;
begin
  result := fItems.Count;
  fItems.Add(coalesce(aItem, ''));
end;

method TStringList.Clear;
begin
  fItems.RemoveAll;
end;

method TStringList.GetText: String;
begin
  var lSb := new StringBuilder;
  for each lItem in fItems do begin
    lSb.Append(lItem);
    lSb.Append(sLineBreak);
  end;
  result := lSb.ToString;
end;

// CR, LF and CRLF each end a line; a final one does not start another, empty, line.
method TStringList.SetText(const aValue: String);
begin
  Clear;
  var n := length(aValue);
  var lStart := 0;
  while lStart < n do begin
    var i := lStart;
    while (i < n) and (aValue[i] <> #13) and (aValue[i] <> #10) do
      inc(i);
    &Add(aValue.Substring(lStart, i - lStart));
    if (i + 1 < n) and (aValue[i] = #13) and (aValue[i + 1] = #10) then
      inc(i);
    lStart := i + 1;
  end;
end;

method TStringList.LoadFromFile(const aFileName: String);
begin
  Text := File.ReadText(aFileName);
end;

method TStringList.SaveToFile(const aFileName: String);
begin
  File.WriteText(aFileName, Text);
end;

method TStringList.GetDelimitedText: String;
begin
  var lSb := new StringBuilder;
  var lQuote := QuoteChar.ToString;
  for i: Integer := 0 to fItems.Count - 1 do begin
    if i > 0 then
      lSb.Append(Delimiter);
    var lItem := fItems[i];
    var lNeedsQuotes := (lItem.Length = 0) and (fItems.Count = 1);
    for j: Integer := 0 to lItem.Length - 1 do
      if (lItem[j] = Delimiter) or (lItem[j] = QuoteChar) or ((lItem[j] <= ' ') and not StrictDelimiter) then
        lNeedsQuotes := true;
    if lNeedsQuotes then
      lItem := lQuote + lItem.Replace(lQuote, lQuote + lQuote) + lQuote;
    lSb.Append(lItem);
  end;
  result := lSb.ToString;
end;

// Delphi's rules: a field ends at the delimiter (unless StrictDelimiter, also at a blank
// or control character). A field that starts with the quote character runs to the closing
// quote, a doubled quote standing for one. A trailing delimiter adds no item.
method TStringList.SetDelimitedText(const aValue: String);
begin
  Clear;
  var n := length(aValue);
  var i := 0;

  method IsBlank: Boolean;
  begin
    result := not StrictDelimiter and (aValue[i] <= ' ') and (aValue[i] <> Delimiter);
  end;

  while i < n do begin
    while (i < n) and IsBlank do
      inc(i);
    if i >= n then
      break;
    var lField := new StringBuilder;
    if aValue[i] = QuoteChar then begin
      inc(i);
      while i < n do begin
        if aValue[i] = QuoteChar then begin
          if (i + 1 >= n) or (aValue[i + 1] <> QuoteChar) then
            break;
          inc(i);
        end;
        lField.Append(aValue[i]);
        inc(i);
      end;
      inc(i);
    end;
    while (i < n) and (aValue[i] <> Delimiter) and not IsBlank do begin
      lField.Append(aValue[i]);
      inc(i);
    end;
    &Add(lField.ToString);
    while (i < n) and IsBlank do
      inc(i);
    if (i < n) and (aValue[i] = Delimiter) then
      inc(i);
  end;
end;

{$ENDIF}

end.
