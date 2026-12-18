# Contributing

AudiobookshelfAPI translates the Audiobookshelf server contract into Swift. Keep endpoint paths,
wire formats, response mappings and service socket semantics here. Applications own credentials,
storage, recovery and playback policy; reusable transport belongs in RagnarNetworking.

## Source organization

- `Interfaces/<Domain>/`: endpoint declarations and request-local payloads.
- `Models/`: shared server data and reusable write values.
- `Socket/`: grouped event descriptors and Audiobookshelf authentication lifecycle.
- `Compatibility/`: server-version evaluation.
- `Helpers/`: narrow wire-format helpers and shared artwork request options.

An interface places its request first, then its response, errors and static response contract.
Keep larger request payloads in extensions of their existing owner. Shared models stay independent
of transport imports; `Interfaces/Model+InterfaceResponse.swift` supplies response conformances.
Put synthesized coding and Sendable conformances on the main declaration, and substantial custom
coding in focused extensions. Preserve existing public names, nesting and aliases when tidying files.

## Documentation and style

Document public types by their role. Explain field identities, units, absence conditions and unusual
variants. Initializer documentation should clarify caller choices and defaults. Put endpoint error
explanations and HTTP statuses on error cases. Inherited protocol plumbing needs no repeated comments.
Examples belong in the [integration guides](Documentation/README.md) when they explain an integration
pattern. Avoid examples and parameter prose that merely repeat a declaration.

State common omission rules once on a payload. Keep nil, explicit null, false, zero and empty arrays
distinct. Preserve strict decoding and known server variants; verify server producers before changing
fields, optionality, status mappings or event payloads. A source-derived fixture is not deployed
integration verification. Keep relevant source revisions with contract evidence.

Use four spaces, sorted imports and lines up to 120 columns. Separate documented members and logical
sections with one blank line, without padding inside braces. Use `// MARK: - Section` for navigation
in larger files. Keep generated filename/date banners out of sources and retain license notices.
Use `ID`, `URL`, `RSS` and `JSON` in new Swift names. Existing spellings and socket payload names are
compatibility commitments, so handle renames separately with migration guidance.

## Validation

Run the configured checks from the package directory:

```sh
swiftlint lint --strict
swift test -Xswiftc -warnings-as-errors --explicit-target-dependency-import-check error
```

Use a selected full Xcode installation for Apple platform builds and SourceKit-based tools.
CI also builds the supported Apple platforms and tests multiple Swift versions. Keep tests grouped
by interfaces, models, sockets, compatibility and shared support. Name new tests for behavior and
preserve fixture provenance. Documentation and formatting edits do not require new tests; encoding,
decoding and status-handling changes need focused contract coverage.
