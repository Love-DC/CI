Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'uf-native-request.ps1')

$approval = @{
    drill_release = @{ SourceSha = 'a' * 40; ProbeBlobSha = 'b' * 40 }
    circuit_isolator = @{ SourceSha = 'c' * 40; ProbeBlobSha = 'd' * 40 }
}
$passed = 0
function Test-Case([bool] $Condition) {
    if (!$Condition) { throw 'UF_NATIVE_METADATA synthetic assertion failed' }
    $script:passed = $script:passed + 1
}
function To-Request([string] $profile,[string] $source,[string] $probe) {
    return [ordered]@{ profile = $profile; source_sha = $source; probe_blob_sha = $probe }
}
function Rejected([string] $json) {
    try { $null = ConvertFrom-UFNativeEvidenceRequest $json $approval; return $false }
    catch { return $_.Exception.Message -ceq 'UF_NATIVE_REQUEST rejected' }
}
function AstErrorCount([string] $code) {
    $tokens = $null
    $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseInput($code,[ref]$tokens,[ref]$errors)
    return @($errors).Count
}

$drill = To-Request 'drill_release' ('a' * 40) ('b' * 40)
$circuit = To-Request 'circuit_isolator' ('c' * 40) ('d' * 40)
$d = ConvertFrom-UFNativeEvidenceRequest ($drill | ConvertTo-Json -Compress) $approval
$c = ConvertFrom-UFNativeEvidenceRequest ($circuit | ConvertTo-Json -Compress) $approval
Test-Case ($d.Lanes.Count -eq 1 -and $d.Lanes[0].Name -ceq 'new' -and $d.Lanes[0].Expected -eq 17)
Test-Case ($c.Lanes.Count -eq 2 -and $c.Lanes[0].Name -ceq 'new' -and $c.Lanes[1].Name -ceq 'cold' -and $c.Lanes[0].Expected -eq 7 -and $c.Lanes[1].Expected -eq 3)
Test-Case ($d.EngineUri -ceq 'https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_win64.exe.zip' -and $c.EngineUri -ceq $d.EngineUri)
Test-Case ($d.EngineSha256 -ceq '731980f9608d61333e5baf54a2ef17210acc7a538446c0cb9969f002aca1e953' -and $c.SourceRepository -ceq 'Love-DC/Unbroken-Frontier')

Test-Case (Rejected ((To-Request 'drill_release' ('a' * 39) ('b' * 40)) | ConvertTo-Json -Compress))
Test-Case (Rejected ((To-Request 'drill_release' ('e' * 40) ('b' * 40)) | ConvertTo-Json -Compress))
Test-Case (Rejected ((To-Request 'drill_release' ('a' * 40) ('d' * 40)) | ConvertTo-Json -Compress))
Test-Case (Rejected ((To-Request 'DRILL_RELEASE' ('a' * 40) ('b' * 40)) | ConvertTo-Json -Compress))
Test-Case (Rejected ((To-Request 'autonomous' ('a' * 40) ('b' * 40)) | ConvertTo-Json -Compress))
Test-Case (Rejected ('{"source_sha":"' + ('a' * 40) + '","profile":"drill_release","profile":"drill_release","probe_blob_sha":"' + ('b' * 40) + '"}'))
Test-Case (Rejected ('{"Source_sha":"' + ('a' * 40) + '","profile":"drill_release","probe_blob_sha":"' + ('b' * 40) + '"}'))
Test-Case (Rejected ('{"source_sha":7,"profile":"drill_release","probe_blob_sha":"' + ('b' * 40) + '"}'))
Test-Case (Rejected '[]')
Test-Case (Rejected '{"source_sha":"incomplete"}')
foreach ($field in @('args','script','log','engine_url','output_pattern','fixture_path')) {
    $extra = To-Request 'drill_release' ('a' * 40) ('b' * 40)
    $extra[$field] = 'not part of the contract'
    Test-Case (Rejected ($extra | ConvertTo-Json -Compress))
}
# Catch the specific JS replacement metasyntax error without running a game or
# allowing any arbitrary workflow script as request data.
$knownGood = @'
$pattern = '^UF_FLAG [01]$'
if ('UF_FLAG 1' -cmatch $pattern) { Write-Output 'synthetic' }
'@
$broken = @'
$pattern = '^UF_FLAG [01]
if ('UF_FLAG 1' -cmatch $pattern) { Write-Output 'synthetic' }
'@
Test-Case ((AstErrorCount $knownGood) -eq 0)
Test-Case ((AstErrorCount $broken) -gt 0)
# Immutable public workflow examples only; they do not authorize a future fetch.
$reviewed = @{
    drill_release = @{ SourceSha = 'dbbed52cb2418272b5e3dc551e8b78943638accc'; ProbeBlobSha = 'bd0d9618446822ab214854b7594d4dcb8af9d129' }
    circuit_isolator = @{ SourceSha = 'a017deb1e7398f610b24f04682e18ef197ad2ab9'; ProbeBlobSha = '92ac8aa24fb40628bdbf85531e0b19228986ca68' }
}
$liveShape = To-Request 'drill_release' $reviewed.drill_release.SourceSha $reviewed.drill_release.ProbeBlobSha
$coldShape = To-Request 'circuit_isolator' $reviewed.circuit_isolator.SourceSha $reviewed.circuit_isolator.ProbeBlobSha
$livePlan = ConvertFrom-UFNativeEvidenceRequest ($liveShape | ConvertTo-Json -Compress) $reviewed
$coldPlan = ConvertFrom-UFNativeEvidenceRequest ($coldShape | ConvertTo-Json -Compress) $reviewed
Test-Case ($livePlan.SourceSha -ceq $liveShape.source_sha -and $livePlan.ProbeBlobSha -ceq $liveShape.probe_blob_sha -and
    $livePlan.Lanes.Count -eq 1 -and $livePlan.Lanes[0].Expected -eq 17 -and
    $livePlan.EngineUri -ceq 'https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_win64.exe.zip')
Test-Case ($coldPlan.SourceSha -ceq $coldShape.source_sha -and $coldPlan.ProbeBlobSha -ceq $coldShape.probe_blob_sha -and
    $coldPlan.Lanes.Count -eq 2 -and $coldPlan.Lanes[0].Expected -eq 7 -and $coldPlan.Lanes[1].Expected -eq 3 -and
    $coldPlan.EngineSha256 -ceq '731980f9608d61333e5baf54a2ef17210acc7a538446c0cb9969f002aca1e953')
if ($passed -ne 24) { throw 'UF_NATIVE_METADATA suite count changed' }
Write-Output 'UF_NATIVE_METADATA synthetic=24/24'
