# Database Preservation Script
param(
    [string]$LaptopServer = "192.168.0.101",  # Your laptop IP
    [string]$ServerInstance = "localhost",
    [string]$BackupPath = "C:\DatabasePreservation\",
    [string]$ArchiveServer = "localhost"
)

# Create backup directory
if (!(Test-Path $BackupPath)) { 
    New-Item -ItemType Directory -Path $BackupPath -Force 
}

try {
    # Import SQL Server module
    Import-Module SqlServer -ErrorAction Stop
    
    Write-Host "Connecting to laptop SQL Server at $LaptopServer..." -ForegroundColor Yellow
    
    # Get all user databases from laptop
    $Query = "SELECT name FROM sys.databases WHERE name NOT IN ('master','model','msdb','tempdb') AND state = 0"
    $Databases = Invoke-Sqlcmd -ServerInstance $LaptopServer -Query $Query -ErrorAction Stop
    
    if ($Databases.Count -eq 0) {
        Write-Host "No user databases found on laptop." -ForegroundColor Yellow
        return
    }
    
    Write-Host "Found $($Databases.Count) databases to preserve..." -ForegroundColor Green
    
    foreach ($db in $Databases) {
        $DatabaseName = $db.name
        $Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
        $BackupFile = "$BackupPath$DatabaseName`_$Timestamp.bak"
        
        Write-Host "Preserving database: $DatabaseName" -ForegroundColor Cyan
        
        try {
            # Backup database from laptop
            Backup-SqlDatabase -ServerInstance $LaptopServer -Database $DatabaseName -BackupFile $BackupFile -CompressionOption On
            
            # Get backup file size
            $BackupSize = (Get-Item $BackupFile).Length / 1MB
            $BackupSizeMB = [math]::Round($BackupSize, 2)
            
            # Log the preservation
            $LogQuery = "INSERT INTO DatabaseArchive.dbo.PreservedDatabases (DatabaseName, BackupPath, BackupSizeMB) VALUES ('$DatabaseName', '$BackupFile', $BackupSizeMB)"
            Invoke-Sqlcmd -ServerInstance $ArchiveServer -Query $LogQuery
            
            Write-Host "SUCCESS: Preserved $DatabaseName ($BackupSizeMB MB)" -ForegroundColor Green
        }
        catch {
            Write-Host "FAILED to preserve $DatabaseName : $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    
    Write-Host "Database preservation completed!" -ForegroundColor Green
}
catch {
    Write-Host "Critical error: $($_.Exception.Message)" -ForegroundColor Red
}