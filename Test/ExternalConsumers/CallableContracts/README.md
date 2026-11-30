# RTL2 callable contract regression

**Merge prerequisite: deliver a new bootstrap compiler with callable-contract
aspects before merging/importing these RTL2 annotations.** A scratch compiler
build is validation, not bootstrap delivery. Do not import this RTL2 change into
Elements while its bootstrap compiler cannot compile these attributes.

Build `Contracts.elements` with `--setting:CompilerBin=<signed Core compiler
folder>`. This is an Oxygene Elements executable; run its `RTLContractMetadata.dll`
with `dotnet`, passing the freshly built RTL2 `Elements.dll` and/or native `.fx`
files as arguments. For Cooper, extract `METADATA/.metadata.fx` from the built
`elements.jar` and pass that file. Every supplied artifact must pass independently.

The test checks imported declarations, not source text: mapped container self
and item slots, retained removal results, binary reader offset effects, borrowed
byte buffers, synchronous terminal bodies, and the JVM writer/query references
stored for the active session. Evidence must remain Declared, not Verified.

Example (substitute your compiler and output folders):

```sh
dotnet "$compiler/EBuild.dll" Test/ExternalConsumers/CallableContracts/Contracts.elements --rebuild --setting:CompilerBin="$compiler" --out:"$output/test" --intermediatebasefolder:"$output/obj-test"
dotnet "$output/test/RTLContractMetadata.dll" "$output/Elements.dll" "$output/libElements.fx"
```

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
