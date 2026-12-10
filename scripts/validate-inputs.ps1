$ErrorActionPreference = 'Stop'
./scripts/validate-release.ps1
$manifest = Get-Content -Raw config/release-manifest.yml
foreach ($component in @('api', 'frontend')) {
    $requested = [Environment]::GetEnvironmentVariable('INPUT_' + $component.ToUpperInvariant() + '_REF')
    if ([string]::IsNullOrWhiteSpace($requested) -and $component -eq 'frontend') { continue }
    $section = [regex]::Match($manifest, '(?ms)^' + $component + ':\r?\n(?<body>(?:[ \t]+[^\r\n]*\r?\n)+)')
    $approved = [regex]::Match($section.Groups['body'].Value, '(?m)^\s+ref:\s*([0-9a-f]{40})\s*$').Groups[1].Value
    if ($requested -cnotmatch '^[0-9a-f]{40}$' -or $requested -cne $approved) {
        throw "The $component revision must match the reviewed release manifest."
    }
}
'APPROVED_INPUTS_OK'
