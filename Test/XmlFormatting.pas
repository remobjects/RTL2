namespace Elements.RTL2.Tests.Shared;

uses
  RemObjects.Elements.RTL,
  RemObjects.Elements.EUnit;

type
  XmlFormatting = public class(Test)
  private
  protected
  public
    {$IF TOFFEE}
    // Formatting a generated document must release its XML tree with the document.
    method GeneratedDocumentDoesNotRetainRoot;
    begin
      var lRoots := Foundation.NSHashTable.weakObjectsHashTable;
      using autoreleasepool do begin
        var lOptions := new XmlFormattingOptions(WhitespaceStyle := XmlWhitespaceStyle.PreserveWhitespaceAroundText,
          NewLineForElements := true, NewLineForAttributes := true);
        var lDocument := XmlDocument.WithRootElement("Cache");
        lRoots.addObject(lDocument.Root);
        lDocument.Root.AddElement("Reference", nil, "Probe.dll");
        Check.IsTrue(lDocument.ToString(lOptions).Contains("Probe.dll"));
      end;
      Check.AreEqual(Integer(lRoots.allObjects.count), 0);
    end;
    {$ENDIF}

    method FirstTest;
    begin

      var lXmlStyle := new XmlFormattingOptions;
      lXmlStyle.WhitespaceStyle := XmlWhitespaceStyle.PreserveWhitespaceAroundText;
      lXmlStyle.NewLineForElements := true;
      lXmlStyle.NewLineForAttributes := true;
      //lXmlStyle.Indentation := #9;

      var xml := XmlDocument.FromString('<foo bar="a" baz="b" />');
      writeLn(xml.ToString(lXmlStyle));
    end;

  end;

end.