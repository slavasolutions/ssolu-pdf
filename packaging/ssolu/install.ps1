#Requires -Version 5.1
# SSOLU PDF: silent install for NinjaOne (runs as System). UNTESTED ON WINDOWS: pilot on one PC first.
# Script variables: ssoluPdfUrl (https address of "SSOLU PDF.exe"), ssoluPdfSha256 (its fingerprint).
# Exit 0: installed. Exit 1: one line starting "FAILED:".
# ponytail: copies one exe and makes a Start Menu shortcut; no uninstaller entry until there is a real installer.
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
try {
    $url = $env:ssoluPdfUrl; $want = ([string]$env:ssoluPdfSha256).Trim().ToLower()
    if ($url -notmatch '^https://' -or $want -notmatch '^[0-9a-f]{64}$') { throw 'ssoluPdfUrl must be https and ssoluPdfSha256 a 64-character fingerprint.' }
    $dir = Join-Path $env:ProgramFiles 'SSOLU PDF'; $exe = Join-Path $dir 'SSOLU PDF.exe'; $tmp = Join-Path $env:TEMP ('ssolupdf-' + [guid]::NewGuid() + '.exe')
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing
    $got = (Get-FileHash $tmp -Algorithm SHA256).Hash.ToLower()
    if ($got -ne $want) { Remove-Item $tmp -Force; throw "Download is not the file we built (fingerprint $got)." }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Move-Item $tmp $exe -Force
    $lnk = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\SSOLU PDF.lnk'
    $s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk); $s.TargetPath = $exe; $s.WorkingDirectory = $dir; $s.Save()
    Write-Output "Installed SSOLU PDF to $exe (fingerprint ok). Start Menu shortcut made."; exit 0
} catch { Write-Output "FAILED: $($_.Exception.Message)"; exit 1 }
