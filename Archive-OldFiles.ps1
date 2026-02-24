param(
    [string]$SourceRoot = "D:\Datos",
    [string]$DestinationRoot = "E:\ArchivoHistorico",
    [int]$YearsOld = 5,
    [string[]]$ExcludeDirs = @(),
    [switch]$Move,
    [switch]$ExportCSV
)

$LimitDate    = (Get-Date).AddYears(-$YearsOld)
$MinValidDate = Get-Date "1990-01-01"

if ($Move) {
    $ModeText = "EJECUCIÓN REAL"
} else {
    $ModeText = "TEST (No se mueve nada)"
}

Write-Host "Modo: $ModeText"
Write-Host "Fecha límite: $LimitDate"
Write-Host ""

if ($ExcludeDirs.Count -gt 0) {
    Write-Host "Directorios excluidos:"
    $ExcludeDirs | ForEach-Object { Write-Host " - $_" }
    Write-Host ""
}

$CandidateCount = 0
$CandidateBytes = 0
$InvalidCount   = 0
$CandidateList  = @()

function Is-Excluded($FilePath, $ExcludedList) {
    foreach ($dir in $ExcludedList) {
        if ($FilePath.StartsWith($dir, [System.StringComparison]::OrdinalIgnoreCase)) {
            return $true
        }
    }
    return $false
}

Get-ChildItem -Path $SourceRoot -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object {

    $file = $_

    # Excluir carpetas
    if (Is-Excluded $file.FullName $ExcludeDirs) {
        return
    }

    if ($file.LastWriteTime -lt $MinValidDate) {
        $InvalidCount++
        return
    }

    if ($file.LastWriteTime -lt $LimitDate) {

        $CandidateCount++
        $CandidateBytes += $file.Length

        if (-not $Move) {
            $CandidateList += $file
        }

        if ($Move) {

            $RelativePath    = $file.FullName.Substring($SourceRoot.Length)
            $DestinationFile = Join-Path $DestinationRoot $RelativePath
            $DestinationDir  = Split-Path $DestinationFile

            if (!(Test-Path $DestinationDir)) {
                New-Item -ItemType Directory -Path $DestinationDir -Force | Out-Null
            }

            try {
                Move-Item -Path $file.FullName -Destination $DestinationFile -Force -ErrorAction Stop
            }
            catch {
                Write-Warning "Error moviendo: $($file.FullName)"
            }
        }
    }
}

$TotalGB = [Math]::Round(($CandidateBytes / 1GB), 2)

Write-Host ""
Write-Host "Archivos candidatos: $CandidateCount"
Write-Host "Espacio potencial: $TotalGB GB"
Write-Host "Archivos con fecha inválida: $InvalidCount"
Write-Host ""

if (-not $Move -and $CandidateList.Count -gt 0) {

    Write-Host "Top 20 más antiguos:"
    $CandidateList |
    Sort-Object LastWriteTime |
    Select-Object -First 20 FullName, LastWriteTime, Length |
    Format-Table -AutoSize

    if ($ExportCSV) {

        $DateStamp = Get-Date -Format "yyyyMMdd_HHmmss"
        $BasePath  = "C:\Temp"

        if (!(Test-Path $BasePath)) {
            New-Item -ItemType Directory -Path $BasePath | Out-Null
        }

        $CsvPath = "$BasePath\Archivos_Candidatos_$DateStamp.csv"

        $CandidateList |
        Select-Object FullName, Length, CreationTime, LastWriteTime |
        Export-Csv $CsvPath -NoTypeInformation -Encoding UTF8

        Write-Host ""
        Write-Host "CSV exportado en: $CsvPath"
    }
}

Write-Host ""
Write-Host "Script terminado."
