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
    class method Main(aArgs: array of String);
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

          // Lazy consumers can keep a child even when they only know its parent as JsonNode.
          var lNode := lLoader.GetTypeInfo(true, 'RemObjects.Elements.RTL.JsonNode');
          var lGetter := lNode.GetMembers.OfType<IMethodInfo>.Single(m ->
            (m.Name = 'get_Item') and (m.ParameterCount = 1) and
            (m.GetParameter(0).MemberType.FullName = '[Elements]RemObjects.Elements.RTL.String'));
          var lContract := FxCallableContract.Decode(IHasEMData(lGetter):EMI:GetAttribute(FxSpecialAttributeID.CallableContract));
          Check(assigned(lContract), 'Missing JsonNode.Item[String] getter contract');
          Check(lContract.ResultOwnership = FxContractOwnership.Retained, 'JsonNode.Item[String] returns a retainable child');
          Check(lContract.ResultVerification = FxContractVerification.Declared, 'JSON lookup ownership must remain declared');
        end
        else begin
          var lFile := new FxFile;
          using lStream := File.OpenRead(lPath) do
            lFile.Read(new RemObjects.ProtoBuffers.ProtoReader(lStream));
          for each lTarget in lFile.Targets do
            for each lType in lTarget.Types.OfType<FxDefinitionType> do
              for each lMember in lType.Members do Inspect(lMember);
        end;
        for each lName in ['RunFullScreen', 'ReadUInt32', 'WriteByteArray', 'Enqueue', 'Push', 'Dequeue', 'Pop'] do
          Check(fSeen.Contains(lName), 'Missing API: '+lName);
        Check(fChecks-lBefore >= 20, 'Expected annotated API coverage: '+lPath);
        Console.WriteLine('OK: RTL2 callable contracts '+Path.GetFileName(lPath));
      end;
    end;
  end;
end.
