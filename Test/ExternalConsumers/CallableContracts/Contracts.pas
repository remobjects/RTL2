// Import the built RTL2 API and verify contracts survive export, including
// mapped receiver slots and the different terminal callback lifetimes.
namespace RTLContractTests;

uses System, System.Collections.Generic, System.IO, System.Linq, RemObjects.Elements, RemObjects.Elements.Code,
  RemObjects.Elements.Code.Compiler, RemObjects.Elements.Code.ExternalTypes,
  RemObjects.Elements.Echoes, RemObjects.Elements.Compiler, RemObjects.Elements.Fx;

type
  Program = class
  private
    class var fChecks: Integer;
    class var fSeen := new HashSet<String>;
    class method Check(aCondition: Boolean; aMessage: String);
    begin
      if not aCondition then raise new Exception(aMessage);
      inc(fChecks);
    end;

    // FX wraps the string key in nullability and mapping metadata. Identify
    // overloads by the actual key type, independent of their parameter names.
    class method KeyTypeName(aTarget: not nullable FxTarget; aIndex: Integer): String;
    begin
      var lType := aTarget.Types[aIndex];
      if lType is FxNotNullableType then
        lType := aTarget.Types[FxNotNullableType(lType).SubType];
      if lType is FxRemappedType then
        lType := aTarget.Types[FxRemappedType(lType).MappedType];
      if lType is FxDefinitionType then
        exit aTarget.NamedTypes[Integer(FxDefinitionType(lType).Name)].Name;
      if lType is FxForeignType then begin
        var lName := FxForeignType(lType).ForeignName;
        if lName = 'RemObjects.Oxygene.System.Integer' then exit 'System.Int32'; // Cooper
        exit lName;
      end;
      exit '';
    end;

    // Check public accessors. An attribute on a private GetItem helper alone
    // would not let a caller keep a child through a JsonNode reference.
    class method CheckJsonGetter(aLoader: ExternalTypeLoader; aTarget: FxTarget; aOwner, aKey: String);
    begin
      var lTypeName := 'RemObjects.Elements.RTL.'+aOwner;
      var lName := aOwner+'.Item['+aKey+']';
      var lGetter: FxMember;
      if assigned(aLoader) then begin
        var lType := aLoader.GetTypeInfo(true, lTypeName);
        var lMethod := lType.GetMembers.OfType<IMethodInfo>.SingleOrDefault(m ->
          (m.Name = 'get_Item') and (m.ParameterCount = 1) and
          m.GetParameter(0).MemberType.FullName.EndsWith('.'+aKey));
        Check(assigned(lMethod), 'Missing getter for '+lName);
        lGetter := IHasEMData(lMethod):EMI;
      end
      else begin
        // Cooper lowercases namespaces. Getter names differ on each FX backend.
        var lType := aTarget.Types.OfType<FxDefinitionType>.SingleOrDefault(t ->
          (t.Name <> nil) and String.Equals(aTarget.NamedTypes[Integer(t.Name)].Name, lTypeName, StringComparison.OrdinalIgnoreCase));
        Check(assigned(lType), 'Missing type '+lTypeName);
        lGetter := lType.Members.SingleOrDefault(m ->
          (m.MemberType = FxMemberType.Method) and (m.Name in ['Item', 'get_Item', 'getItem']) and
          (m.Parameters.Count = 1) and KeyTypeName(aTarget, m.Parameters[0].&Type).EndsWith('.'+aKey));
      end;

      var lContract := FxCallableContract.Decode(lGetter:GetAttribute(FxSpecialAttributeID.CallableContract));
      Check(assigned(lContract), 'Missing getter contract for '+lName);
      Check(lContract.ResultOwnership = FxContractOwnership.Retained, lName+' must return a retainable child');
      Check(lContract.ResultVerification = FxContractVerification.Declared, lName+' ownership must remain declared');
    end;

    class method CheckJsonGetters(aLoader: ExternalTypeLoader; aTarget: FxTarget);
    begin
      CheckJsonGetter(aLoader, aTarget, 'JsonNode', 'String');
      CheckJsonGetter(aLoader, aTarget, 'JsonNode', 'Int32');
      CheckJsonGetter(aLoader, aTarget, 'JsonObject', 'String');
      CheckJsonGetter(aLoader, aTarget, 'JsonArray', 'Int32');
    end;

    class method Inspect(aMember: FxMember);
    begin
      if not assigned(aMember) then exit;
      if aMember.Name not in ['RunFullScreen', 'ReadUInt32', 'WriteByteArray', 'Enqueue', 'Push', 'Dequeue', 'Pop'] then exit;
      fSeen.Add(aMember.Name);
      var lContract := FxCallableContract.Decode(aMember.GetAttribute(FxSpecialAttributeID.CallableContract));
      Check(assigned(lContract), 'Missing contract: '+aMember.Name);
      for each lParameter in lContract.Parameters do
        Check(lParameter.Verification = FxContractVerification.Declared, 'Parameter must remain declared');
      for each lObject in lContract.Objects do
        Check(lObject.Verification = FxContractVerification.Declared, 'Mutation must remain declared');
      case aMember.Name of
        'RunFullScreen': begin
          var lCount := lContract.ParameterCount;
          Check(lContract.Parameters.Exists(p -> (p.Index = lCount-1) and (p.Incoming = FxContractOwnership.Borrowed)), 'Body is borrowed');
          if lCount = 5 then
            for i: Integer := 0 to 3 do
              Check(lContract.Parameters.Exists(p -> (p.Index = i) and (p.Incoming = FxContractOwnership.Retained)), 'Stored JVM writer/query is retained');
        end;
        'ReadUInt32': begin
          Check(lContract.Objects.Exists(o -> (o.Index = -1) and (o.Mutation = (if lContract.ParameterCount = 0 then FxContractMutation.Sometimes else FxContractMutation.Never))), 'Reader offset determines receiver mutation');
          Check(lContract.ResultOwnership = FxContractOwnership.Copied, 'Integer result is copied');
        end;
        'WriteByteArray': Check(lContract.Parameters.Exists(p -> (p.Index = 0) and (p.Incoming = FxContractOwnership.Borrowed)), 'Byte buffer is borrowed');
        'Enqueue', 'Push': begin
          var lIndex := if lContract.IsStatic then 1 else 0;
          Check(lContract.Parameters.Exists(p -> (p.Index = lIndex) and (p.Incoming = FxContractOwnership.Retained)), 'Stored item slot');
          if lContract.IsStatic then
            Check(lContract.Parameters.Exists(p -> (p.Index = 0) and (p.Incoming = FxContractOwnership.Borrowed)), 'Mapped receiver slot');
        end;
        'Dequeue', 'Pop': Check(lContract.ResultOwnership = FxContractOwnership.Retained, 'Removed item is retainable, not unique');
      end;
    end;

  public
    class method Main(aArgs: not nullable array of String);
    begin
      Check(aArgs.Length > 0, 'Pass the built RTL2 DLL or FX paths');
      for each lPath in aArgs do begin
        var lBefore := fChecks;
        fSeen.Clear;
        if Path.GetExtension(lPath) = '.dll' then begin
          PassesImplementation.Initialize;
          EchoesTarget.Initialize;
          var lCompiler := new Compiler(new CompilerSettings(Mode := 'Echoes'), nil);
          var lLoader := new ExternalTypeLoader(lCompiler);
          lCompiler.Loader := lLoader;
          var lAssembly: Mono.Cecil.AssemblyDefinition;
          lLoader.LoadAssembly(typeOf(Object).Assembly.Location, out lAssembly);
          lLoader.LoadAssembly(typeOf(System.Collections.Generic.Stack<Object>).Assembly.Location, out lAssembly);
          lLoader.LoadAssembly(lPath, out lAssembly);
          lLoader.InitData;
          for each lName in ['Terminal', 'BinaryReader', 'BinaryWriter', 'Queue`1', 'Stack`1'] do begin
            var lType := lLoader.GetTypeInfo(true, 'RemObjects.Elements.RTL.'+lName);
            Check(assigned(lType), 'Missing type '+lName);
            for each lMethod in lType.GetMembers.OfType<IMethodInfo> do begin
              Inspect(IHasEMData(lMethod):EMI);
            end;
          end;

          CheckJsonGetters(lLoader, nil);
        end
        else begin
          var lFile := new FxFile;
          using lStream := File.OpenRead(lPath) do
            lFile.Read(new RemObjects.ProtoBuffers.ProtoReader(lStream));
          for each lTarget in lFile.Targets do begin
            CheckJsonGetters(nil, lTarget);
            for each lType in lTarget.Types.OfType<FxDefinitionType> do
              // Island also emits anonymous definitions with unrelated Push/Pop methods.
              if lType.Name <> nil then
                for each lMember in lType.Members do Inspect(lMember);
          end;
        end;
        for each lName in ['RunFullScreen', 'ReadUInt32', 'WriteByteArray', 'Enqueue', 'Push', 'Dequeue', 'Pop'] do
          Check(fSeen.Contains(lName), 'Missing API: '+lName);
        Check(fChecks-lBefore >= 20, 'Expected annotated API coverage: '+lPath);
        Console.WriteLine('OK: RTL2 callable contracts '+Path.GetFileName(lPath));
      end;
    end;
  end;
end.
