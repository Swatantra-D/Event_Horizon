# PowerShell Script to copy and move excluded subjects from one folder to another
# Usage: .\move_excluded_subjects.ps1 -SourceDir "C:\path\to\source" -DestDir "C:\path\to\dest" -ExcludedListFile "C:\path\to\excluded_subjects.csv"

param(
    [Parameter(Mandatory=$true, HelpMessage="Source directory containing subject folders")]
    [string]$SourceDir,
    
    [Parameter(Mandatory=$true, HelpMessage="Destination directory where subjects will be moved")]
    [string]$DestDir,
    
    [Parameter(Mandatory=$false, HelpMessage="Path to excluded subjects list file")]
    [string]$ExcludedListFile = "C:\Datasets\Main\time_series_data\excluded_subjects.csv"
)

# Verify source directory exists
if (-not (Test-Path $SourceDir)) {
    Write-Host "Error: Source directory does not exist: $SourceDir" -ForegroundColor Red
    exit 1
}

# Create destination directory if it doesn't exist
if (-not (Test-Path $DestDir)) {
    Write-Host "Creating destination directory: $DestDir" -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $DestDir -Force | Out-Null
}

# Verify excluded list file exists
if (-not (Test-Path $ExcludedListFile)) {
    Write-Host "Error: Excluded list file does not exist: $ExcludedListFile" -ForegroundColor Red
    exit 1
}

Write-Host "Starting to move excluded subjects..." -ForegroundColor Green
Write-Host "Source: $SourceDir"
Write-Host "Destination: $DestDir"
Write-Host "Excluded list: $ExcludedListFile"
Write-Host ""

# Initialize counters
$movedCount = 0
$skippedCount = 0
$errorCount = 0

# Read excluded subjects and process
$excludedSubjects = Import-Csv -Path $ExcludedListFile

foreach ($row in $excludedSubjects) {
    # Get the subject ID (adjust the property name if needed)
    $subject = $row.excluded_subjects
    
    # Skip empty entries
    if ([string]::IsNullOrWhiteSpace($subject)) {
        continue
    }
    
    $sourcePath = Join-Path $SourceDir $subject
    $destPath = Join-Path $DestDir $subject
    
    # Check if source exists
    if (Test-Path $sourcePath) {
        try {
            # Copy the item
            Copy-Item -Path $sourcePath -Destination $destPath -Recurse -Force -ErrorAction Stop
            
            # Remove the source (move operation)
            Remove-Item -Path $sourcePath -Recurse -Force -ErrorAction Stop
            
            Write-Host "✓ Moved: $subject" -ForegroundColor Green
            $movedCount++
        }
        catch {
            Write-Host "✗ Error moving $subject : $_" -ForegroundColor Red
            $errorCount++
        }
    }
    else {
        Write-Host "⊘ Skipped (not found): $subject" -ForegroundColor Yellow
        $skippedCount++
    }
}

Write-Host ""
Write-Host "Summary:" -ForegroundColor Green
Write-Host "Moved: $movedCount"
Write-Host "Skipped: $skippedCount"
Write-Host "Errors: $errorCount"

if ($errorCount -eq 0) {
    Write-Host "Operation completed successfully!" -ForegroundColor Green
    exit 0
}
else {
    Write-Host "Operation completed with errors!" -ForegroundColor Red
    exit 1
}
