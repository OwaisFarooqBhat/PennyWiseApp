# PennyWise Project Cleanup Automation Script
# This script automatically identifies and archives unused files

param(
    [switch]$DryRun = $false,
    [switch]$Verbose = $false
)

$ErrorActionPreference = "Stop"
$ProjectRoot = $PSScriptRoot
$BackupFolder = Join-Path $ProjectRoot "cleanup_backup"
$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"

Write-Host "🧹 PennyWise Project Cleanup Automation" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Create backup structure
function Initialize-BackupFolders {
    $folders = @(
        "cleanup_backup",
        "cleanup_backup\markdown_docs_$Timestamp",
        "cleanup_backup\sql_old_$Timestamp",
        "cleanup_backup\dart_unused_$Timestamp",
        "cleanup_backup\logs"
    )
    
    foreach ($folder in $folders) {
        $path = Join-Path $ProjectRoot $folder
        if (-not (Test-Path $path)) {
            New-Item -ItemType Directory -Path $path -Force | Out-Null
            Write-Host "✅ Created: $folder" -ForegroundColor Green
        }
    }
}

# Find unreferenced Dart files
function Find-UnreferencedDartFiles {
    Write-Host "`n🔍 Scanning for unreferenced Dart files..." -ForegroundColor Yellow
    
    $dartFiles = Get-ChildItem -Path (Join-Path $ProjectRoot "Frontend\lib") -Filter "*.dart" -Recurse
    $unreferenced = @()
    
    foreach ($file in $dartFiles) {
        $fileName = $file.Name
        $relativePath = $file.FullName.Replace((Join-Path $ProjectRoot "Frontend\lib\"), "")
        
        # Skip main.dart and test files
        if ($fileName -eq "main.dart" -or $relativePath -like "*test*") {
            continue
        }
        
        # Search for imports of this file
        $searchPattern = $fileName.Replace(".dart", "")
        $references = Get-ChildItem -Path (Join-Path $ProjectRoot "Frontend\lib") -Filter "*.dart" -Recurse | 
            Select-String -Pattern "import.*$searchPattern" -SimpleMatch
        
        if ($references.Count -eq 0) {
            $unreferenced += $file
            Write-Host "  ⚠️  Unreferenced: $relativePath" -ForegroundColor Yellow
        }
    }
    
    return $unreferenced
}

# Find old SQL files
function Find-OldSQLFiles {
    Write-Host "`n🔍 Scanning for old SQL files..." -ForegroundColor Yellow
    
    $sqlFiles = Get-ChildItem -Path (Join-Path $ProjectRoot "Backend") -Filter "*.sql"
    $oldFiles = @()
    
    # Keep only the most recent schema file
    $schemaFiles = $sqlFiles | Where-Object { $_.Name -like "*database_setup*" }
    $latestSchema = $schemaFiles | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    
    foreach ($file in $sqlFiles) {
        # Keep the latest schema and cleanup_policies
        if ($file.Name -eq $latestSchema.Name -or $file.Name -eq "cleanup_policies.sql") {
            Write-Host "  ✅ Keeping: $($file.Name)" -ForegroundColor Green
        } else {
            $oldFiles += $file
            Write-Host "  📦 Archiving: $($file.Name)" -ForegroundColor Cyan
        }
    }
    
    return $oldFiles
}

# Find redundant markdown files
function Find-RedundantMarkdownFiles {
    Write-Host "`n🔍 Scanning for redundant markdown files..." -ForegroundColor Yellow
    
    $mdFiles = Get-ChildItem -Path $ProjectRoot -Filter "*.md" -Exclude "README.md"
    $redundant = @()
    
    # Keep only essential docs
    $keepFiles = @("README.md", "COMPLETE_MODERNIZATION_DONE.md", "QUICK_REFERENCE.md")
    
    foreach ($file in $mdFiles) {
        if ($keepFiles -notcontains $file.Name) {
            $redundant += $file
            Write-Host "  📦 Archiving: $($file.Name)" -ForegroundColor Cyan
        } else {
            Write-Host "  ✅ Keeping: $($file.Name)" -ForegroundColor Green
        }
    }
    
    return $redundant
}

# Move files to backup
function Move-ToBackup {
    param(
        [array]$Files,
        [string]$DestinationFolder
    )
    
    if ($Files.Count -eq 0) {
        return
    }
    
    $destination = Join-Path $BackupFolder $DestinationFolder
    
    foreach ($file in $Files) {
        if ($DryRun) {
            Write-Host "  [DRY RUN] Would move: $($file.Name)" -ForegroundColor Gray
        } else {
            Move-Item -Path $file.FullName -Destination $destination -Force
            Write-Host "  ✅ Moved: $($file.Name)" -ForegroundColor Green
        }
    }
}

# Generate cleanup report
function Generate-CleanupReport {
    param(
        [int]$DartFiles,
        [int]$SQLFiles,
        [int]$MarkdownFiles
    )
    
    $reportPath = Join-Path $BackupFolder "logs\cleanup_report_$Timestamp.txt"
    
    $report = @"
PennyWise Project Cleanup Report
Generated: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
================================================

Files Archived:
- Dart files: $DartFiles
- SQL files: $SQLFiles
- Markdown files: $MarkdownFiles

Total files archived: $($DartFiles + $SQLFiles + $MarkdownFiles)

Backup Location: $BackupFolder

Project Structure Optimized:
✅ /Frontend/lib/ - Clean Dart code structure
✅ /Backend/ - Latest SQL schema only
✅ Root - Essential documentation only

All archived files are safely stored in cleanup_backup/
and can be restored if needed.
"@
    
    $report | Out-File -FilePath $reportPath -Encoding UTF8
    Write-Host "`n📄 Report saved: $reportPath" -ForegroundColor Green
    
    return $report
}

# Main execution
try {
    Write-Host "Mode: $(if ($DryRun) { 'DRY RUN (no changes)' } else { 'LIVE' })" -ForegroundColor $(if ($DryRun) { 'Yellow' } else { 'Red' })
    Write-Host ""
    
    # Initialize
    Initialize-BackupFolders
    
    # Find files
    $unreferencedDart = Find-UnreferencedDartFiles
    $oldSQL = Find-OldSQLFiles
    $redundantMD = Find-RedundantMarkdownFiles
    
    # Move files
    Write-Host "`n📦 Moving files to backup..." -ForegroundColor Yellow
    Move-ToBackup -Files $unreferencedDart -DestinationFolder "dart_unused_$Timestamp"
    Move-ToBackup -Files $oldSQL -DestinationFolder "sql_old_$Timestamp"
    Move-ToBackup -Files $redundantMD -DestinationFolder "markdown_docs_$Timestamp"
    
    # Generate report
    $report = Generate-CleanupReport -DartFiles $unreferencedDart.Count -SQLFiles $oldSQL.Count -MarkdownFiles $redundantMD.Count
    
    Write-Host "`n" -NoNewline
    Write-Host $report -ForegroundColor Cyan
    
    Write-Host "`n✅ Cleanup completed successfully!" -ForegroundColor Green
    
    if (-not $DryRun) {
        Write-Host "`n💡 Tip: Run 'flutter analyze' to verify no broken imports" -ForegroundColor Yellow
    }
    
} catch {
    Write-Host "`n❌ Error during cleanup: $_" -ForegroundColor Red
    exit 1
}
