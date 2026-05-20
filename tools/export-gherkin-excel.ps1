param(
    [Parameter(Mandatory = $true)]
    [string]$InputMarkdownPath,

    [Parameter(Mandatory = $false)]
    [string]$TemplateXlsxPath = "$env:USERPROFILE\Downloads\Gherkin_Cenarios_Next.xlsx",

    [Parameter(Mandatory = $false)]
    [string]$OutputXlsxPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Remove-Diacritics {
    param([string]$Value)
    if ([string]::IsNullOrWhiteSpace($Value)) { return "" }
    $normalized = $Value.Normalize([Text.NormalizationForm]::FormD)
    $builder = New-Object System.Text.StringBuilder
    foreach ($char in $normalized.ToCharArray()) {
        $unicode = [Globalization.CharUnicodeInfo]::GetUnicodeCategory($char)
        if ($unicode -ne [Globalization.UnicodeCategory]::NonSpacingMark) {
            [void]$builder.Append($char)
        }
    }
    return $builder.ToString().Normalize([Text.NormalizationForm]::FormC)
}

function Normalize-Key {
    param([string]$Value)
    $normalized = Remove-Diacritics $Value
    $normalized = $normalized.ToLowerInvariant()
    return ($normalized -replace "[^a-z0-9]+", "")
}

function Get-ValidWorksheetName {
    param(
        [string]$Name,
        [object]$Workbook
    )

    $invalid = '[\\\/\?\*\[\]\:]'
    $base = ($Name -replace $invalid, " ").Trim()
    if ([string]::IsNullOrWhiteSpace($base)) { $base = "Cenarios" }
    if ($base.Length -gt 31) { $base = $base.Substring(0, 31) }

    $candidate = $base
    $suffix = 1
    while ($true) {
        $exists = $false
        foreach ($ws in $Workbook.Worksheets) {
            if ($ws.Name -eq $candidate) {
                $exists = $true
                break
            }
        }
        if (-not $exists) { return $candidate }

        $tail = "_$suffix"
        $maxBase = 31 - $tail.Length
        $candidate = ($base.Substring(0, [Math]::Min($base.Length, $maxBase)) + $tail)
        $suffix++
    }
}

function Parse-GherkinMarkdownTable {
    param([string]$MarkdownPath)

    if (-not (Test-Path -LiteralPath $MarkdownPath)) {
        throw "Arquivo markdown nao encontrado: $MarkdownPath"
    }

    $lines = Get-Content -LiteralPath $MarkdownPath -Encoding UTF8
    $section = "Gherkin"
    $rows = New-Object System.Collections.Generic.List[object]

    foreach ($rawLine in $lines) {
        $line = $rawLine.Trim()
        if ($line -match '^##\s+(.+)$') {
            $section = $Matches[1].Trim()
            continue
        }

        if (-not $line.StartsWith("|")) { continue }
        if ($line -match '^\|\s*---') { continue }

        $cells = @($line.Trim('|').Split('|') | ForEach-Object { $_.Trim() })
        if ($cells.Count -lt 7) { continue }
        if ($cells[0] -eq "#" -or $cells[1] -like "*Funcionalidade*") { continue }

        $id = $cells[0]
        $featureRaw = $cells[1]
        $given = $cells[2]
        $when = $cells[3]
        $then = $cells[4]
        $and = $cells[5]
        $reference = $cells[6]

        $tipo = "Positivo"
        $scenario = $featureRaw
        if ($featureRaw -match '^\[(?<tipo>[^\]]+)\]\s*(?<cenario>.+)$') {
            $tipo = $Matches["tipo"].Trim()
            $scenario = $Matches["cenario"].Trim()
        }

        $steps = New-Object System.Collections.Generic.List[string]
        if (-not [string]::IsNullOrWhiteSpace($given)) { [void]$steps.Add("Dado $given") }
        if (-not [string]::IsNullOrWhiteSpace($when)) { [void]$steps.Add("Quando $when") }
        if (-not [string]::IsNullOrWhiteSpace($then)) { [void]$steps.Add("Entao $then") }
        if (-not [string]::IsNullOrWhiteSpace($and) -and $and -notmatch '^\s*[-]+$') { [void]$steps.Add("E $and") }
        if (-not [string]::IsNullOrWhiteSpace($reference) -and $reference -notmatch '^\s*[-]+$') {
            [void]$steps.Add("Referencia tecnica: $reference")
        }

        $tags = "@$($tipo.ToLowerInvariant()) @$id"
        if ($section) {
            $sectionTag = ($section -replace '\s+', '') -replace '[^A-Za-z0-9\-_]', ''
            if (-not [string]::IsNullOrWhiteSpace($sectionTag)) {
                $tags = "@$sectionTag $tags"
            }
        }

        $rows.Add([PSCustomObject]@{
                Section = $section
                Id = $id
                Funcionalidade = $section
                Cenario = $scenario
                Tipo = $tipo
                Tags = $tags
                Passos = ($steps -join "`r`n")
            })
    }

    if ($rows.Count -eq 0) {
        throw "Nenhuma linha de cenario foi encontrada em tabelas markdown de $MarkdownPath"
    }

    return $rows
}

function Find-WorksheetForSection {
    param(
        [object]$Workbook,
        [string]$SectionName
    )

    $normalizedSection = Normalize-Key $SectionName
    foreach ($sheet in $Workbook.Worksheets) {
        if ($sheet.Name -eq "Resumo") { continue }
        $normalizedSheet = Normalize-Key $sheet.Name
        if ($normalizedSheet.Contains($normalizedSection) -or $normalizedSection.Contains($normalizedSheet)) {
            return $sheet
        }
    }
    return $null
}

if (-not (Test-Path -LiteralPath $TemplateXlsxPath)) {
    throw "Template XLSX nao encontrado: $TemplateXlsxPath"
}

if (-not (Test-Path -LiteralPath $InputMarkdownPath)) {
    throw "Input markdown nao encontrado: $InputMarkdownPath"
}

$InputMarkdownPath = [IO.Path]::GetFullPath($InputMarkdownPath)
$TemplateXlsxPath = [IO.Path]::GetFullPath($TemplateXlsxPath)

if ([string]::IsNullOrWhiteSpace($OutputXlsxPath)) {
    $parent = Split-Path -Path $InputMarkdownPath -Parent
    $stem = [IO.Path]::GetFileNameWithoutExtension($InputMarkdownPath)
    $OutputXlsxPath = Join-Path $parent ($stem + ".xlsx")
}

$OutputXlsxPath = [IO.Path]::GetFullPath($OutputXlsxPath)
$outputParent = Split-Path -Path $OutputXlsxPath -Parent
if (-not (Test-Path -LiteralPath $outputParent)) {
    New-Item -ItemType Directory -Path $outputParent -Force | Out-Null
}

$rows = Parse-GherkinMarkdownTable -MarkdownPath $InputMarkdownPath
$groupedBySection = $rows | Group-Object -Property Section

Copy-Item -LiteralPath $TemplateXlsxPath -Destination $OutputXlsxPath -Force

$excel = $null
$workbook = $null
$summarySheet = $null

try {
    $excel = New-Object -ComObject Excel.Application
    $excel.Visible = $false
    $excel.DisplayAlerts = $false

    $workbook = $excel.Workbooks.Open($OutputXlsxPath)

    $templateDetailSheet = $null
    foreach ($ws in $workbook.Worksheets) {
        if ($ws.Name -ne "Resumo") {
            $templateDetailSheet = $ws
            break
        }
    }
    if ($null -eq $templateDetailSheet) {
        throw "Template invalido: nao ha aba de detalhes alem de 'Resumo'."
    }

    $usedSheets = New-Object System.Collections.Generic.List[object]

    foreach ($group in $groupedBySection) {
        $sectionName = [string]$group.Name
        $sheet = Find-WorksheetForSection -Workbook $workbook -SectionName $sectionName

        if ($null -eq $sheet) {
            $templateDetailSheet.Copy([Type]::Missing, $workbook.Worksheets.Item($workbook.Worksheets.Count))
            $sheet = $workbook.Worksheets.Item($workbook.Worksheets.Count)
            $sheet.Name = Get-ValidWorksheetName -Name $sectionName -Workbook $workbook
        }

        [void]$usedSheets.Add($sheet)

        $lastUsed = [Math]::Max(2, $sheet.UsedRange.Rows.Count)
        $sheet.Range("A2:F$lastUsed").ClearContents() | Out-Null

        $formatSource = $sheet.Range("A2:F2")
        $rowNumber = 2
        foreach ($scenario in $group.Group) {
            if ($rowNumber -gt 2) {
                $formatSource.Copy() | Out-Null
                $sheet.Range("A$rowNumber:F$rowNumber").PasteSpecial(-4122) | Out-Null # xlPasteFormats
            }

            $sheet.Cells.Item($rowNumber, 1).Value2 = [int]($rowNumber - 1)
            $sheet.Cells.Item($rowNumber, 2).Value2 = [string]$scenario.Funcionalidade
            $sheet.Cells.Item($rowNumber, 3).Value2 = [string]$scenario.Cenario
            $sheet.Cells.Item($rowNumber, 4).Value2 = [string]$scenario.Tipo
            $sheet.Cells.Item($rowNumber, 5).Value2 = [string]$scenario.Tags
            $sheet.Cells.Item($rowNumber, 6).Value2 = [string]$scenario.Passos
            $rowNumber++
        }

        if ($rowNumber -gt 2) {
            $sheet.Range("A2:F$($rowNumber - 1)").EntireRow.AutoFit() | Out-Null
        }
    }

    $summarySheet = $workbook.Worksheets.Item("Resumo")
    $summaryLast = [Math]::Max(2, $summarySheet.UsedRange.Rows.Count)
    $summarySheet.Range("A2:G$summaryLast").ClearContents() | Out-Null

    $summaryRow = 2
    $epIndex = 1
    foreach ($group in $groupedBySection) {
        $sectionRows = @($group.Group)
        $positive = @($sectionRows | Where-Object { $_.Tipo -match '^(?i)positivo$' }).Count
        $negative = @($sectionRows | Where-Object { $_.Tipo -match '^(?i)negativo$' }).Count
        $todo = @($sectionRows | Where-Object { $_.Tipo -match '^(?i)(todo|edge)$' }).Count
        $total = $sectionRows.Count

        if ($summaryRow -gt 2) {
            $summarySheet.Range("A2:G2").Copy() | Out-Null
            $summarySheet.Range("A$summaryRow:G$summaryRow").PasteSpecial(-4122) | Out-Null # xlPasteFormats
        }

        $summarySheet.Cells.Item($summaryRow, 1).Value2 = ("EP-{0:00}" -f $epIndex)
        $summarySheet.Cells.Item($summaryRow, 2).Value2 = $group.Name
        $summarySheet.Cells.Item($summaryRow, 3).Value2 = [string]1
        $summarySheet.Cells.Item($summaryRow, 4).Value2 = [string]$positive
        $summarySheet.Cells.Item($summaryRow, 5).Value2 = [string]$negative
        $summarySheet.Cells.Item($summaryRow, 6).Value2 = [string]$todo
        $summarySheet.Cells.Item($summaryRow, 7).Value2 = [string]$total

        $summaryRow++
        $epIndex++
    }

    $totalRow = $summaryRow
    if ($totalRow -gt 2) {
        $summarySheet.Range("A2:G2").Copy() | Out-Null
        $summarySheet.Range("A$totalRow:G$totalRow").PasteSpecial(-4122) | Out-Null # xlPasteFormats
    }
    $summarySheet.Cells.Item($totalRow, 1).Value2 = "TOTAL"
    $summarySheet.Cells.Item($totalRow, 3).Formula = "=SUM(C2:C$($totalRow - 1))"
    $summarySheet.Cells.Item($totalRow, 4).Formula = "=SUM(D2:D$($totalRow - 1))"
    $summarySheet.Cells.Item($totalRow, 5).Formula = "=SUM(E2:E$($totalRow - 1))"
    $summarySheet.Cells.Item($totalRow, 6).Formula = "=SUM(F2:F$($totalRow - 1))"
    $summarySheet.Cells.Item($totalRow, 7).Formula = "=SUM(G2:G$($totalRow - 1))"

    $summarySheet.Range("A1:G$totalRow").EntireRow.AutoFit() | Out-Null
    $workbook.Save() | Out-Null

    Write-Output "Arquivo Excel gerado com sucesso: $OutputXlsxPath"
}
finally {
    if ($null -ne $workbook) {
        $workbook.Close($true)
        [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($workbook)
    }
    if ($null -ne $summarySheet) {
        [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($summarySheet)
    }
    if ($null -ne $excel) {
        $excel.Quit()
        [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($excel)
    }
    [GC]::Collect()
    [GC]::WaitForPendingFinalizers()
}
