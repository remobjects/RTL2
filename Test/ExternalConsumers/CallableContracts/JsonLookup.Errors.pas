namespace RTLContractTests;

uses RemObjects.Elements.RTL;

{$IF JSON_CONFLICTS}
type
  // A base-typed caller may keep either result. An override cannot impose
  // a release obligation instead, even through a compiled reference.
  ConflictingLookup = public abstract class(JsonNode)
  public

    [read: ResultOwnership(OwnershipKind.Released)]
    property Item[aKey: not nullable String]: nullable JsonNode read nil; default; override;

    [read: ResultOwnership(OwnershipKind.Released)]
    property Item[aIndex: Integer]: not nullable JsonNode read self; default; override;

  end;

{$ENDIF}
end.
