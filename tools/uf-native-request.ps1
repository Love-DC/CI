Set-StrictMode -Version Latest

# Offline contract only. Do not use as a new permission grant: the caller's approval
# is trusted checked-in code, never read from the request or an Actions input.
function ConvertFrom-UFNativeEvidenceRequest {
    param(
        [Parameter(Mandatory)][string] $Json,
        [Parameter(Mandatory)][System.Collections.IDictionary] $Approval
    )
    $doc = $null
    try {
        $doc = [System.Text.Json.JsonDocument]::Parse($Json, [System.Text.Json.JsonDocumentOptions]::new())
        if ($doc.RootElement.ValueKind -ne [System.Text.Json.JsonValueKind]::Object) { throw 'request' }
        $fields = [System.Collections.Generic.Dictionary[string,string]]::new([StringComparer]::Ordinal)
        foreach ($prop in $doc.RootElement.EnumerateObject()) {
            if (@('source_sha','profile','probe_blob_sha') -cnotcontains $prop.Name -or
                $prop.Value.ValueKind -ne [System.Text.Json.JsonValueKind]::String -or
                !$fields.TryAdd($prop.Name, $prop.Value.GetString())) { throw 'request' }
        }
        if ($fields.Count -ne 3) { throw 'request' }
        if ($fields['source_sha'] -cnotmatch '\A[0-9a-f]{40}\z' -or $fields['probe_blob_sha'] -cnotmatch '\A[0-9a-f]{40}\z') {
            throw 'identity'
        }
        $profile = $fields['profile']
        $lanes = switch -CaseSensitive ($profile) {
            'drill_release' { @{ Name = 'new'; Expected = 17 } }
            'circuit_isolator' { @{ Name = 'new'; Expected = 7 }; @{ Name = 'cold'; Expected = 3 } }
            default { throw 'profile' }
        }
        if (!$Approval.Contains($profile)) { throw 'approval' }
        $approved = $Approval[$profile]
        if ($approved.SourceSha -cne $fields['source_sha'] -or $approved.ProbeBlobSha -cne $fields['probe_blob_sha']) {
            throw 'approval'
        }
        $version = '4.7.2-stable'
        $asset = 'Godot_v4.7.2-stable_win64.exe.zip'
        return [ordered]@{
            Profile = $profile
            SourceSha = $fields['source_sha']
            ProbeBlobSha = $fields['probe_blob_sha']
            SourceRepository = 'Love-DC/Unbroken-Frontier'
            EngineVersion = $version
            EngineUri = 'https://github.com/godotengine/godot/releases/download/' + $version + '/' + $asset
            EngineSha256 = '731980f9608d61333e5baf54a2ef17210acc7a538446c0cb9969f002aca1e953'
            Lanes = @($lanes)
        }
    } catch {
        # Do not echo malformed input, paths, arbitrary values, or parser output.
        throw 'UF_NATIVE_REQUEST rejected'
    } finally {
        if ($null -ne $doc) { $doc.Dispose() }
    }
}
