#Requires -Version 5.1
[CmdletBinding()]
param(
    [string[]] $Root = @(
        "$($env:SystemDrive)\",
        $env:ProgramFiles,
        ${env:ProgramFiles(x86)},
        $env:ProgramData,
        $env:USERPROFILE,
        $env:LOCALAPPDATA,
        $env:APPDATA
    ),

    [ValidateRange(0, 1000000)]
    [double] $MinimumGiB = 0.5,

    [string] $OutputPath
)

$Root = $Root | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Container) }

$r = [System.Collections.Generic.List[string]]::new()
$r.Add("========== DEEP CLEAN V6 AUDIT ==========")
$r.Add("Computador: $env:COMPUTERNAME")
$r.Add("Data: $(Get-Date)")
$discos = Get-PSDrive -PSProvider FileSystem |
    Select-Object Name,
    @{N="Livre GB";E={[math]::Round($_.Free/1GB,2)}},
    @{N="Total GB";E={[math]::Round(($_.Used+$_.Free)/1GB,2)}} |
    Format-Table -AutoSize | Out-String
$r.Add($discos)
foreach ($local in $Root) {
    Write-Host "`nAnalisando $local" -ForegroundColor Cyan
    $r.Add("`n===== $local =====")

    $pastas = @(Get-ChildItem -LiteralPath $local -Directory -Force -ErrorAction SilentlyContinue |
        Where-Object {
            -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint)
        })

    $i = 0

    $resultado = foreach ($pasta in $pastas) {
        $i++

        Write-Progress -Activity "Auditando armazenamento" `
            -Status "$i/$($pastas.Count) - $($pasta.Name)" `
            -PercentComplete (100*$i/[math]::Max(1,$pastas.Count))

        $bytes = (
            Get-ChildItem -LiteralPath $pasta.FullName `
                -File -Recurse -Force `
                -ErrorAction SilentlyContinue |
            Where-Object {
                -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint)
            } |
            Measure-Object Length -Sum
        ).Sum

        [PSCustomObject]@{
            Pasta = $pasta.FullName
            GB = [math]::Round($bytes/1GB,2)
        }
    }

    $tabela = $resultado |
        Where-Object { $_.GB -ge $MinimumGiB } |
        Sort-Object GB -Descending |
        Format-Table -AutoSize |
        Out-String -Width 200

    Write-Host $tabela
    $r.Add($tabela)
}
Write-Progress -Activity "Auditando armazenamento" -Completed
$r.Add("`n===== PROGRAMAS INSTALADOS =====")
$programas = Get-ItemProperty @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
) -ErrorAction SilentlyContinue | Where-Object DisplayName |
    Select-Object DisplayName,InstallLocation,
    @{N="GB";E={[math]::Round($_.EstimatedSize/1MB,2)}} |
    Sort-Object GB -Descending |
    Format-Table -AutoSize |
    Out-String -Width 220
$r.Add($programas)
$final = $r -join "`n"

if ($OutputPath) {
    New-Item -Path $OutputPath -ItemType File -Value $final -ErrorAction Stop | Out-Null
}

$final
