# Native Windows request dry-run

The existing `ConvertFrom-UFNativeEvidenceRequest` is both validator and plan
builder. Do not generate a YAML or PowerShell job by replacing text. The
request has exactly `source_sha`, `probe_blob_sha`, `profile`; trusted
approval is supplied by reviewed caller code, never by the request. The
returned structured fields are sufficient for a future runner to bind its
three verified identities, pinned engine, and exact lane counts.

This is offline only. The examples compare against two already-public,
immutable workflow revisions ([one lane](https://github.com/Love-DC/CI/blob/bc9c0c83791a1ffa09762f94418bf22729559d69/.github/workflows/uf-drill-release.yml),
[two lanes](https://github.com/Love-DC/CI/blob/4a08dfa6641731de57cfd066b11edeb491ba4060/.github/workflows/uf-isolator.yml)).
Known historical commits here are comparison input, not future source approval.

## Run from this public checkout

```powershell
. ./tools/uf-native-request.ps1
$approved = @{
  drill_release = @{ SourceSha = 'dbbed52cb2418272b5e3dc551e8b78943638accc'; ProbeBlobSha = 'bd0d9618446822ab214854b7594d4dcb8af9d129' }
  circuit_isolator = @{ SourceSha = 'a017deb1e7398f610b24f04682e18ef197ad2ab9'; ProbeBlobSha = '92ac8aa24fb40628bdbf85531e0b19228986ca68' }
}
foreach ($id in @('drill_release','circuit_isolator')) {
  $request = [ordered]@{
    source_sha = $approved[$id].SourceSha
    probe_blob_sha = $approved[$id].ProbeBlobSha
    profile = $id
  }
  ConvertFrom-UFNativeEvidenceRequest -Json ($request | ConvertTo-Json -Compress) -Approval $approved |
    ConvertTo-Json -Depth 6
}
```

## Dry-run binding diff

```diff
  SourceRepository   Love-DC/Unbroken-Frontier
  EngineVersion      4.7.2-stable
  EngineUri          https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_win64.exe.zip
  EngineSha256       731980f9608d61333e5baf54a2ef17210acc7a538446c0cb9969f002aca1e953

- Profile            drill_release
- SourceSha          dbbed52cb2418272b5e3dc551e8b78943638accc
- ProbeBlobSha       bd0d9618446822ab214854b7594d4dcb8af9d129
- Lanes              new=17
+ Profile            circuit_isolator
+ SourceSha          a017deb1e7398f610b24f04682e18ef197ad2ab9
+ ProbeBlobSha       92ac8aa24fb40628bdbf85531e0b19228986ca68
+ Lanes              new=7, cold=3
```

On the archived one-lane workflow, the exit gate and exact marker both
require 17; its late human-readable footer contains a stale numerator and
is not used as assertion evidence. Lane counts in this dry-run come from
the fixed typed table, not from that footer.

The AST/synthetic job compares both historical exact pairs and keeps the
old negative and quoting assertions. Its output is only a fixed test
summary. This dry-run does not create or run a game job, fetch private
source, request credentials, or alter any live workflow or trigger.
