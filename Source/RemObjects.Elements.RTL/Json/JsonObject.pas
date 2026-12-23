namespace RemObjects.Elements.RTL;

type
  JsonObject = public class(JsonNode)
  public

    property NodeKind: JsonNodeKind read JsonNodeKind.Object; override;

    constructor;
    begin
      fItems := new Dictionary<String, JsonNode>;
    end;

    constructor([Ownership(OwnershipKind.Retained)] aItems: Dictionary<String, JsonNode>);
    begin
      fItems := coalesce(aItems, new Dictionary<String, JsonNode>);
    end;

    constructor(aItems: Dictionary<String, String>);
    begin
      fItems := new Dictionary<String, JsonNode> withCapacity(aItems:Count);
      for each k in aItems.Keys do
        fItems[k] := new JsonStringValue(aItems[k]);
    end;

    {$IF NOT TOFFEEV2}
    method UniqueCopy: InstanceType; override;
    begin
      var lValues := new Dictionary<String, JsonNode> withCapacity(fItems.Count);
      for each k in fItems.Keys do
        lValues[k] := fItems[k].UniqueCopy;
      result := new JsonObject(lValues);
    end;
    {$ENDIF}

    //

    class method FromString(aString: not nullable String): not nullable JsonObject; reintroduce;
    begin
      result := JsonDocument.FromString(aString) as JsonObject;
    end;

    [ResultOwnership(OwnershipKind.Retained)]
    class method TryFromString(aString: nullable String; aAllowPartialJson: Boolean := false): nullable JsonObject; reintroduce;
    begin
      aString := aString:Trim;
      if aString:StartsWith("{") and aString:EndsWith("}") then
        result := JsonObject(JsonDocument.TryFromString(aString, aAllowPartialJson));
    end;

    [ResultOwnership(OwnershipKind.Retained)]
    class method TryFromString(aString: nullable String; out aException: Exception): nullable JsonObject; reintroduce;
    begin
      try
        aString := aString:Trim;
        if aString:StartsWith("{") and aString:EndsWith("}") then
          result := JsonDocument.TryFromString(aString, out aException) as JsonObject;
      except
        on E: Exception do
          aException := E;
      end;
    end;

    //

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never)]
    method &Add([Ownership(OwnershipKind.Retained)] aKey: not nullable String; [Ownership(OwnershipKind.Retained)] aValue: not nullable JsonNode);
    begin
      fItems[aKey] := aValue;
    end;

    method &Remove(aKey: not nullable String): Boolean;
    begin
      exit fItems.Remove(aKey);
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never)]
    method Clear;
    begin
      fItems.RemoveAll;
    end;

    // will return false for non-existent keys and for JsonNullValue!
    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ContainsKey([Ownership(OwnershipKind.Borrowed)] aKey: not nullable String): Boolean;
    begin
      var lValue := fItems[aKey];
      exit assigned(lValue) and (lValue is not JsonNullValue);
    end;

    // will return false for non-existent keys and values other than JsonNullValue!
    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Copied)]
    method ContainsExplicitJsonNullValueForKey([Ownership(OwnershipKind.Borrowed)] aKey: not nullable String): Boolean;
    begin
      exit fItems[aKey] is JsonNullValue;
    end;

    //

    [ReceiverEscape(ReceiverEscapeKind.Never)]
    method ToJsonString(aFormat: JsonFormat := JsonFormat.HumanReadable): not nullable String; override;
    begin
      var Serializer := new JsonSerializer(self, aFormat);
      result := Serializer.Serialize;
    end;

    method ToYamlString(aOptions: YamlOptions): not nullable String; override;
    begin
      var Serializer := new YamlSerializer(self, aOptions);
      result := Serializer.Serialize;
    end;

    {$IF NOT TOFFEE}[&Sequence]{$ENDIF}
    method GetSequence: sequence of tuple of (String, JsonNode); iterator; reintroduce;
    begin
      for each kv in fItems do
        yield (kv.Key, kv.Value);
    end;

    //{$IF TOFFEE AND NOT TOFFEEV2}
    //method countByEnumeratingWithState(aState: ^NSFastEnumerationState) objects(stackbuf: ^tuple of (String,JsonNode)) count(len: NSUInteger): NSUInteger;
    //begin
      //if aState^.state <> 0 then
        //exit 0;
      //exit GetProperties.countByEnumeratingWithState(aState) objects(stackbuf) count(len);
    //end;
    //{$ENDIF}

    class method Load(JsonString: String): JsonObject;
    begin
      var Serializer := new JsonDeserializer(JsonString);
      var lValue := Serializer.Deserialize;

      if not (lValue is JsonObject) then
        raise new JsonParserException("String does not contains valid Json object");

      result := lValue as JsonObject;
    end;

    property Count: Integer read fItems.Count; override;
    property Item[aKey: not nullable String]: nullable JsonNode read GetItem write SetItem; default; override;
    property Item[aKey: not nullable String]: nullable String write SetItem; default; override;
    property Item[aKey: not nullable String]: nullable array of String write SetItem; default; override;
    property Item[aKey: not nullable String]: Boolean write SetItem; default; override;
    property Item[aKey: not nullable String]: Int32 write SetItem; default; override;
    property Item[aKey: not nullable String]: Double write SetItem; default; override;
    property Keys: not nullable sequence of String read GetKeys; override;
    property Properties: sequence of tuple of (String,JsonNode) read GetProperties;

    operator &Equal(lhs: JsonObject; rhs: JsonObject): Boolean;
    begin
      if Object(lhs) = Object(rhs) then
        exit true;

      if lhs:Keys.Count ≠ rhs:Keys.Count then
        exit false;
      for each k in lhs:Keys do
        if lhs[k] ≠ rhs[k] then
          exit false;

      result := true;
    end;

    method Any(aName: not nullable String): sequence of JsonNode; override; iterator;
    begin
      with matching j := self[aName] do
        yield j;
      for each j in fItems.Values do
        yield j.Any(aName);
    end;

  private

    fItems: Dictionary<String, JsonNode>;

    [Mutates(MutationKind.Never), ReceiverEscape(ReceiverEscapeKind.Never), ResultOwnership(OwnershipKind.Retained)]
    method GetItem([Ownership(OwnershipKind.Borrowed)] aKey: not nullable String): nullable JsonNode;
    begin
      if fItems.ContainsKey(aKey) then begin
        result := fItems[aKey];
        if result is JsonNullValue then
          result := nil;
      end;
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never)]
    method SetItem([Ownership(OwnershipKind.Retained)] aKey: not nullable String; [Ownership(OwnershipKind.Retained)] aValue: nullable JsonNode);
    begin
      fItems[aKey] := aValue;
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never)]
    method SetItem([Ownership(OwnershipKind.Retained)] aKey: not nullable String; [Ownership(OwnershipKind.Retained)] aValue: nullable String);
    begin
      fItems[aKey] := JsonStringValue.Create(aValue);
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never)]
    method SetItem([Ownership(OwnershipKind.Retained)] aKey: not nullable String; [Ownership(OwnershipKind.Borrowed)] aValue: nullable array of String);
    begin
      fItems[aKey] := new JsonArray(aValue);
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never)]
    method SetItem([Ownership(OwnershipKind.Retained)] aKey: not nullable String; aValue: Boolean);
    begin
      fItems[aKey] := new JsonBooleanValue(aValue);
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never)]
    method SetItem([Ownership(OwnershipKind.Retained)] aKey: not nullable String; aValue: Int32);
    begin
      fItems[aKey] := new JsonIntegerValue(aValue);
    end;

    [Mutates(MutationKind.Sometimes), ReceiverEscape(ReceiverEscapeKind.Never)]
    method SetItem([Ownership(OwnershipKind.Retained)] aKey: not nullable String; aValue: Double);
    begin
      fItems[aKey] := new JsonFloatValue(aValue);
    end;

    method GetKeys: not nullable sequence of String;
    begin
      exit fItems.Keys as not nullable;
    end;

    method GetProperties: sequence of tuple of (String,JsonNode); iterator;
    begin
      for aKey in Keys do
        yield (aKey, Item[aKey]);
    end;

  end;

end.