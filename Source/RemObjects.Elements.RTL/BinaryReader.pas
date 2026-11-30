namespace RemObjects.Elements.RTL;

type
  Endianess = public enum(Little, Big);

  BinaryReader = public class
  public

    constructor withBinary(aBinary: ImmutableBinary) InitialOffset(aOffset: UInt64 := 0);
    begin
      constructor withBytes(aBinary.ToArray) InitialOffset(aOffset);
    end;

    constructor withBytes([Ownership(OwnershipKind.Retained)] aBytes: array of Byte) InitialOffset(aOffset: UInt64 := 0);
    begin
      fBytes := aBytes;
      fOffset := aOffset;
    end;

    property Endianess: Endianess := Endianess.Little;
    property Position: UInt64 read fOffset write fOffset;
    property length: UInt64 read RemObjects.Elements.System.length(fBytes);

    //
    // Read at specific offset
    //

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt64(aOffset: UInt64): UInt64; /*inline;*/
    begin
      result := ReadUInt64(var aOffset);
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt32(aOffset: UInt64): UInt32; /*inline;*/
    begin
      result := ReadUInt32(var aOffset);
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt16(aOffset: UInt64): UInt16; /*inline;*/
    begin
      result := ReadUInt16(var aOffset);
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt8(aOffset: UInt64): UInt16; /*inline;*/
    begin
      result := ReadUInt8(var aOffset);
    end;

    //

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadInt64(var aOffset: UInt64): UInt64;
    begin
      case Endianess of
        Endianess.Little: result := ReadUInt64LE(var aOffset) as Int64;
        Endianess.Big: result := ReadUInt64BE(var aOffset) as Int64;
      end;
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadInt32(var aOffset: UInt64): UInt32;
    begin
      case Endianess of
        Endianess.Little: result := ReadUInt32LE(var aOffset) as Int32;
        Endianess.Big: result := ReadUInt32BE(var aOffset) as Int32;
      end;
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadInt16(var aOffset: UInt64): UInt16;
    begin
      case Endianess of
        Endianess.Little: result := ReadUInt16LE(var aOffset) as Int16;
        Endianess.Big: result := ReadUInt16BE(var aOffset) as Int16;
      end;
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadInt64LE(var aOffset: UInt64): Int64;
    begin
      result := ReadUInt64LE(var aOffset) as Int64;
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadInt64BE(var aOffset: UInt64): UInt64;
    begin
      result := ReadUInt64BE(var aOffset) as Int64;
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadInt32LE(var aOffset: UInt64): UInt32;
    begin
      result := ReadUInt32LE(var aOffset) as Int32;
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadInt32BE(var aOffset: UInt64): UInt32;
    begin
      result := ReadUInt32BE(var aOffset) as Int32;
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadInt16LE(var aOffset: UInt64): UInt16;
    begin
      result := ReadUInt16LE(var aOffset) as Int16;
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadInt16BE(var aOffset: UInt64): UInt16;
    begin
      result := ReadUInt16BE(var aOffset) as Int16;
    end;

    //

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt64(var aOffset: UInt64): UInt64;
    begin
      case Endianess of
        Endianess.Little: result := ReadUInt64LE(var aOffset);
        Endianess.Big: result := ReadUInt64BE(var aOffset);
      end;
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt32(var aOffset: UInt64): UInt32;
    begin
      case Endianess of
        Endianess.Little: result := ReadUInt32LE(var aOffset);
        Endianess.Big: result := ReadUInt32BE(var aOffset);
      end;
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt16(var aOffset: UInt64): UInt16;
    begin
      case Endianess of
        Endianess.Little: result := ReadUInt16LE(var aOffset);
        Endianess.Big: result := ReadUInt16BE(var aOffset);
      end;
    end;

    //

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt64LE(var aOffset: UInt64): UInt64;
    begin
      result := (UInt64(fBytes[aOffset+0])) +
                (UInt64(fBytes[aOffset+1]) shl  8) +
                (UInt64(fBytes[aOffset+2]) shl 16) +
                (UInt64(fBytes[aOffset+3]) shl 24) +
                (UInt64(fBytes[aOffset+4]) shl 32) +
                (UInt64(fBytes[aOffset+5]) shl 40) +
                (UInt64(fBytes[aOffset+6]) shl 48) +
                (UInt64(fBytes[aOffset+7]) shl 56);
      inc(aOffset, 8);
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt64BE(var aOffset: UInt64): UInt64;
    begin
      result := (UInt64(fBytes[aOffset+7])) +
                (UInt64(fBytes[aOffset+6]) shl  8) +
                (UInt64(fBytes[aOffset+5]) shl 16) +
                (UInt64(fBytes[aOffset+4]) shl 24) +
                (UInt64(fBytes[aOffset+3]) shl 32) +
                (UInt64(fBytes[aOffset+2]) shl 40) +
                (UInt64(fBytes[aOffset+1]) shl 48) +
                (UInt64(fBytes[aOffset+0]) shl 56);
      inc(aOffset, 8);
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt32LE(var aOffset: UInt64): UInt32;
    begin
      result := (fBytes[aOffset+0]) + (fBytes[aOffset+1] shl 8) + (fBytes[aOffset+2] shl 16) + (fBytes[aOffset+3] shl 24);
      inc(aOffset, 4);
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt32BE(var aOffset: UInt64): UInt32;
    begin
      result := (fBytes[aOffset+3]) + (fBytes[aOffset+2] shl 8) + (fBytes[aOffset+1] shl 16) + (fBytes[aOffset+0] shl 24);
      inc(aOffset, 4);
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt16LE(var aOffset: UInt64): UInt16;
    begin
      result := (fBytes[aOffset+0]) + (fBytes[aOffset+1] shl 8);
      inc(aOffset, 2);
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt16BE(var aOffset: UInt64): UInt16;
    begin
      result := (fBytes[aOffset+1]) + (fBytes[aOffset+0] shl 8);
      inc(aOffset, 2);
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt8(var aOffset: UInt64): Byte; /*inline;*/
    begin
      result := fBytes[aOffset];
      inc(aOffset);
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Retained)]
    method ReadGuid(var aOffset: UInt64): not nullable Guid;
    begin
      result := new Guid(fBytes, aOffset);
      inc(aOffset, Guid.Size);
    end;

    //

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadDouble(var aOffset: UInt64): Double;
    begin
      {$IF ECHOES}
      result := BitConverter.Int64BitsToDouble(ReadInt64LE(var aOffset));
      {$ELSEIF COOPER}
      result := Double.longBitsToDouble(ReadInt64LE(var aOffset));
      {$ELSE}
      var lBuffer := ReadByteArray(var aOffset) Length(sizeOf(Double));
      memcpy(@result, @lBuffer[0], sizeOf(Double));
      {$ENDIF}
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadSingle(var aOffset: UInt64): Single;
    begin
      {$IF ECHOES}
      result := BitConverter.ToSingle(BitConverter.GetBytes(ReadUInt32LE(var aOffset)), 0);
      {$ELSEIF COOPER}
      result := Float.intBitsToFloat(ReadInt32LE(var aOffset));
      {$ELSE}
      var lBuffer := ReadByteArray(var aOffset) Length(sizeOf(Single));
      memcpy(@result, @lBuffer[0], sizeOf(Single));
      {$ENDIF}
    end;

    //

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadULEB128(var aOffset: UInt64): UInt32;
    begin
      var lByte := fBytes[aOffset];
      result := lByte and $7f;
      var lShift := 0;
      while lByte and $80 > 0 do begin
        inc(aOffset);
        inc(lShift);
        lByte := fBytes[aOffset];
        result := result + (lByte and $7f) shl (lShift*7);
      end;
      inc(aOffset);
    end;

    method ReadStringWithULEB128LengthIndicator(var aOffset: UInt64) Encoding(aEncoding: Encoding := Encoding.UTF8): String;
    begin
      var lLength := ReadULEB128(var aOffset);
      result := aEncoding.GetString(fBytes, aOffset, lLength);
      inc(aOffset, lLength);
    end;

    method ReadStringWithULEB128LengthIndicator(aOffset: UInt64) Encoding(aEncoding: Encoding := Encoding.UTF8): String; /*inline;*/
    begin
      result := ReadStringWithULEB128LengthIndicator(var aOffset) Encoding(aEncoding);
    end;

    method ReadStringWithUInt32LengthIndicator(var aOffset: UInt64) Encoding(aEncoding: Encoding := Encoding.UTF8): String; /*inline;*/
    begin
      var lLength := ReadUInt32(var aOffset);
      result := aEncoding.GetString(fBytes, aOffset, lLength);
      inc(aOffset, lLength);
    end;

    method ReadStringWithUInt8ByteLengthIndicator(var aOffset: UInt64) Encoding(aEncoding: Encoding := Encoding.UTF8): String; /*inline;*/
    begin
      var lLength := ReadUInt8(var aOffset);
      result := aEncoding.GetString(fBytes, aOffset, lLength);
      inc(aOffset, lLength);
    end;

    method Read8BitStringWithZeroTerminator(var aOffset: UInt64) Encoding(aEncoding: Encoding := Encoding.UTF8): String; /*inline;*/
    begin
      var lZero := aOffset;
      while fBytes[lZero] ≠ 0 do
        inc(lZero);
      result := aEncoding.GetString(fBytes, aOffset, lZero-aOffset);
      aOffset := lZero+1;
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Retained)]
    method ReadByteArray(var aOffset: UInt64) Length(aLength: Integer): array of Byte;
    begin
      result := new Byte[aLength];
      {$IF TOFFEE OR ISLAND}
      memcpy(@result[0], @fBytes[aOffset], aLength);
      {$ELSEIF ECHOES}
      &Array.Copy(fBytes, aOffset, result, 0, aLength);
      {$ELSE}
      for i: UInt64 := 0 to aLength-1 do
        result[i] := fBytes[aOffset+i];
      {$ENDIF}
      inc(aOffset, aLength);
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Retained)]
    method ReadByteArray(aLength: Integer): array of Byte;
    begin
      result := ReadByteArray(var fOffset) Length(aLength);
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Retained)]
    method ReadByteArray: array of Byte;
    begin
      result := ReadByteArray(var fOffset) Length(Length-fOffset);
    end;

    {$IF ISLAND OR TOFFEE}
    method ReadByteArray(var aOffset: UInt64) Length(aLength: Integer) ToAddress(aAddress: ^Void): array of Byte;
    begin
      memcpy(aAddress, @fBytes[aOffset], aLength);
      inc(aOffset, aLength);
    end;
    {$ENDIF}

    //
    // Read at current offset
    //

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never)]
    method &Skip(aByteCount: UInt64);
    begin
      inc(fOffset, aByteCount);
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt8: Byte;
    begin
      result := ReadUInt8(var fOffset);
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt16: UInt16;
    begin
      result := ReadUInt8(var fOffset);
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt32: UInt32;
    begin
      result := ReadUInt32(var fOffset);
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadUInt64: UInt64;
    begin
      result := ReadUInt64(var fOffset);
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ReadDouble: Double;
    begin
      result := ReadDouble(var fOffset);
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Retained)]
    method ReadGuid: not nullable Guid;
    begin
      result := ReadGuid(var fOffset);
    end;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method FindNext(aByte: Byte): nullable UInt64;
    begin
      for i := fOffset to Length-1 do
        if fBytes[i] = aByte then
          exit i;
    end;

    property Offset: UInt64 read fOffset;

  private

    var fBytes: array of Byte;
    var fOffset: UInt64;

  end;

end.