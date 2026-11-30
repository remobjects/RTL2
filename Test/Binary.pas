// Positive regression guards for Island binary ranges. Read must copy every
// source byte. Subdata must copy the selected bytes starting at a nonzero offset.
namespace Elements.RTL2.Tests.Shared;

uses
  RemObjects.Elements.RTL,
  RemObjects.Elements.EUnit;

type
  BinaryRangeTests = public class(Test)
  public

    method ReadCopiesSourceBytes;
    begin
      var lSource: array of Byte := [10, 20, 30, 40];
      var lBinary := new Binary(lSource);
      var lBytes := lBinary.Read(0, 4);
      Check.AreEqual(length(lBytes), 4);
      for i: Integer := 0 to 3 do
        Check.AreEqual(lBytes[i], lSource[i]);
    end;

    method SubdataCopiesSelectedBytes;
    begin
      var lSource: array of Byte := [10, 20, 30, 40];
      var lBinary := new Binary(lSource);
      var lSlice := lBinary.Subdata(1, 2);
      var lBytes := lSlice.ToArray;
      Check.AreEqual(length(lBytes), 2);
      Check.AreEqual(lBytes[0], 20);
      Check.AreEqual(lBytes[1], 30);
    end;

  end;

end.
