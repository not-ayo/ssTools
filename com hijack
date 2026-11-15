$OutDir  = 'C:\ss1'
$OutFile = Join-Path $OutDir 'clsid_paths.csv'

if (-not (Test-Path $OutDir)) {
    New-Item -Path $OutDir -ItemType Directory -Force | Out-Null
}

function Get-CleanPath {
    param([string]$Raw)

    if ([string]::IsNullOrWhiteSpace($Raw)) { return $null }

    $p = [Environment]::ExpandEnvironmentVariables($Raw.Trim())

    if ($p.StartsWith('"')) {
        $end = $p.IndexOf('"', 1)
        if ($end -gt 1) { return $p.Substring(1, $end - 1) }
        return $p.Trim('"')
    }

    if ($p -match '^(.+?\.(dll|exe|ocx|cpl|drv|sys|scr))(\s|$)') { return $Matches[1] }

    return $p
}

$hives = @(
    @{ Name = 'HKLM'; Hive = [Microsoft.Win32.RegistryHive]::LocalMachine },
    @{ Name = 'HKCU'; Hive = [Microsoft.Win32.RegistryHive]::CurrentUser  }
)
$views = @(
    @{ Name = '64-bit'; View = [Microsoft.Win32.RegistryView]::Registry64 },
    @{ Name = '32-bit'; View = [Microsoft.Win32.RegistryView]::Registry32 }
)
$serverTypes = 'InprocServer32', 'InprocServer', 'LocalServer32', 'LocalServer', 'InprocHandler32'

$results = [System.Collections.Generic.List[object]]::new()

foreach ($h in $hives) {
    foreach ($v in $views) {
        $base = $null
        $clsidRoot = $null
        try {
            $base      = [Microsoft.Win32.RegistryKey]::OpenBaseKey($h.Hive, $v.View)
            $clsidRoot = $base.OpenSubKey('SOFTWARE\Classes\CLSID')
        } catch {
            Write-Warning "Could not open $($h.Name) ($($v.Name)): $($_.Exception.Message)"
            continue
        }
        if (-not $clsidRoot) { continue }

        Write-Host "Scanning $($h.Name) [$($v.Name)] ..." -ForegroundColor Cyan

        foreach ($clsid in $clsidRoot.GetSubKeyNames()) {
            $key = $null
            try { $key = $clsidRoot.OpenSubKey($clsid) } catch { continue }
            if (-not $key) { continue }

            $friendlyName = $key.GetValue('')
            $foundServer  = $false

            foreach ($type in $serverTypes) {
                $sub = $null
                try { $sub = $key.OpenSubKey($type) } catch { }
                if (-not $sub) { continue }

                $foundServer = $true
                $rawPath = $sub.GetValue('', $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
                $clean   = Get-CleanPath $rawPath
                $exists  = if ($clean) { Test-Path -LiteralPath $clean -PathType Leaf -ErrorAction SilentlyContinue } else { $false }

                $results.Add([pscustomobject]@{
                    Hive           = $h.Name
                    RegistryView   = $v.Name
                    CLSID          = $clsid
                    Name           = $friendlyName
                    ServerType     = $type
                    RawPath        = $rawPath
                    ResolvedPath   = $clean
                    FileExists     = $exists
                    ThreadingModel = $sub.GetValue('ThreadingModel')
                })
                $sub.Close()
            }

            if (-not $foundServer) {
                $results.Add([pscustomobject]@{
                    Hive           = $h.Name
                    RegistryView   = $v.Name
                    CLSID          = $clsid
                    Name           = $friendlyName
                    ServerType     = $null
                    RawPath        = $null
                    ResolvedPath   = $null
                    FileExists     = $null
                    ThreadingModel = $null
                })
            }
            $key.Close()
        }
        $clsidRoot.Close()
        $base.Close()
    }
}

$results | Export-Csv -Path $OutFile -NoTypeInformation -Encoding UTF8

Write-Host ""
Write-Host "Done. $($results.Count) rows written to $OutFile" -ForegroundColor Green
