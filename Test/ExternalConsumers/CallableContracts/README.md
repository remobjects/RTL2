# RTL2 callable contract regression

**Merge prerequisite: deliver a new bootstrap compiler with callable-contract
aspects before merging/importing these RTL2 annotations.** A scratch compiler
build is validation, not bootstrap delivery. Do not import this RTL2 change into
Elements while its bootstrap compiler cannot compile these attributes.

Build the RTL2 projects first. From the RTL2 root, set `compiler` to a Core
compiler folder with callable-contract support and `ebuild` to the path of
`EBuild.dll`. Use the same compiler for the libraries and the consumers.

## Inspect the exported contracts

```sh
tests=Test/ExternalConsumers/CallableContracts
dotnet "$ebuild" "$tests/Contracts.elements" --configuration:Debug --rebuild \
  --setting:CompilerBin="$compiler" --setting:EBuild:ElementsCompilerDll="$compiler/RemObjects.Elements.dll"
dotnet "$tests/bin/RTLContractMetadata.dll" Bin/Echoes/NETStandard2.0/Elements.dll Bin/Toffee/macOS/libElements.fx
```

The inspector accepts one or more DLL or FX paths. For Island, supply the
`Elements.fx` produced for the selected architecture. For Cooper, extract
`METADATA/.metadata.fx` from the rebuilt `elements.jar` and supply that FX.
Each artifact must pass independently.

The inspector checks mapped receiver and item slots, retained removal results,
binary reader offsets, borrowed byte buffers, synchronous terminal bodies
and the JVM writer and query references stored for the active session.
For JSON it checks both overloads on `JsonNode`, the string getter on
`JsonObject` and the integer getter on `JsonArray`. Each public getter must
export a retained result with `Declared` evidence. The declaration lets a
caller keep the returned child while the parent also holds it.

## Compile the JSON callers

```sh
compilerSetting="--setting:EBuild:ElementsCompilerDll=$compiler/RemObjects.Elements.dll"
dotnet "$ebuild" "$tests/JsonLookup.Source.elements" --configuration:Debug --rebuild "$compilerSetting"
dotnet "$ebuild" "$tests/JsonLookup.elements" --targets:Echoes --configuration:Debug --rebuild "$compilerSetting"
dotnet "$ebuild" "$tests/JsonLookup.elements" --targets:Toffee --configuration:Debug --rebuild "$compilerSetting"
```

All four strict Myth returns in `JsonLookup.myth` must compile with the
RTL2 sources, the Echoes DLL and the Toffee macOS FX. Check the exported
metadata too. Toffee can accept a getter under ARC even when the explicit
contract is missing.

Repeat each command above with the following additional argument to compile
the deliberately conflicting overrides in `JsonLookup.Errors.pas`.

```sh
"--setting:ConditionalDefines=MYTH_STRICT_INTEROP;NETSTANDARD;HTTPCLIENT;SERIALIZATION;JSON_CONFLICTS"
```

Expect exactly two inherited result ownership errors, one for each override.
The accessors are named `get_Item` on Echoes and `Item` on Toffee. Returning a
released value would put a new obligation on the caller. A change to the
getter leaves the setter and enumeration contracts independent.

The compiler also has mapped-instance positive guards and ordinary-static
negative guards in `Testcases/CompilerRegression/callable_contract_attributes`.
Those fixtures run through the existing Afterhours infrastructure.

## Annotation scope

- Terminal: synchronous body/draw callbacks borrow; stored JVM writer and query
  callbacks retain. Each grouped query parameter is annotated individually.
- List/Queue/Stack: item storage retains; reads/removals return retainable items;
  direct reads do not mutate; index-based removals mutate. MutableVersion and
  immutable-copy operations can return the original receiver on some platforms.
- List predicates/actions: immediate traversal borrows; FindAll retains its
  predicate for lazy enumeration. Arbitrary callback effects remain unspecified.
- Binary: constructors and writes copy byte content; byte buffers are borrowed.
- BinaryReader: the byte-array constructor retains its backing array; explicit
  offset reads leave receiver state unchanged; implicit offset reads advance it.
- BinaryWriter: retains its Binary, mutates that reachable buffer, borrows input
  byte arrays.
- JSON: direct storage retains nodes/keys; direct lookup returns retainable nodes;
  simple storage and lookup accessors have explicit mutation/receiver contracts.

Generic equality, custom encodings, arbitrary comparators, lazy receiver capture,
and unknown platform behavior are not declared pure or nonescaping by inference.
These are reviewed declarations, not compiler proofs or runtime lifetime changes.
