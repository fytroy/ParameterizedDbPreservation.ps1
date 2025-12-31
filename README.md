 Database Preservation Script

A PowerShell script for backing up SQL Server databases from a remote server (laptop) to a local archive location with automated logging.

 Overview

This script connects to a SQL Server instance, backs up all user databases, and logs the preservation details to a tracking database. It's designed for scenarios where you need to preserve databases from one server (e.g., a laptop) to another location for archival purposes.

 Features

- Automated Database Discovery: Automatically finds all user databases (excludes system databases)
- Compressed Backups: Uses SQL Server compression to reduce backup file sizes
- Detailed Logging: Records backup metadata in a tracking database
- Error Handling: Continues processing remaining databases if one fails
- Timestamped Backups: Each backup file includes a timestamp for version tracking
- Configurable Parameters: All key settings can be customized via command-line parameters

 Prerequisites

- PowerShell 5.1 or later
- SQL Server PowerShell module (`SqlServer`)
- Network connectivity to the source SQL Server
- Write permissions to the backup directory
- A logging database (`DatabaseArchive.dbo.PreservedDatabases` table)

 Installing SQL Server Module

```powershell
Install-Module -Name SqlServer -AllowClobber -Force
```

 Required Database Setup

Create the logging database and table on your archive server:

```sql
CREATE DATABASE DatabaseArchive;
GO

USE DatabaseArchive;
GO

CREATE TABLE dbo.PreservedDatabases (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    DatabaseName NVARCHAR(255) NOT NULL,
    BackupPath NVARCHAR(500) NOT NULL,
    BackupSizeMB DECIMAL(10,2),
    PreservedDate DATETIME DEFAULT GETDATE()
);
```

 Usage

 Basic Usage (Default Parameters)

```powershell
.\PreserveDatabases.ps1
```

 Custom Parameters

```powershell
.\PreserveDatabases.ps1 -LaptopServer "192.168.1.50" -BackupPath "D:\Backups\" -ArchiveServer "ARCHIVE-SQL01"
```

 Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `LaptopServer` | String | `192.168.0.101` | IP address or hostname of the source SQL Server |
| `ServerInstance` | String | `localhost` | Local SQL Server instance (currently unused in script) |
| `BackupPath` | String | `C:\DatabasePreservation\` | Directory where backup files will be stored |
| `ArchiveServer` | String | `localhost` | SQL Server instance where preservation logs are stored |

 Example

```powershell
 Preserve databases from a remote laptop to a network share
.\PreserveDatabases.ps1 `
    -LaptopServer "192.168.0.101" `
    -BackupPath "\\NAS\SQLBackups\Laptop\" `
    -ArchiveServer "SQL-ARCHIVE"
```

 Output

The script provides color-coded console output:
- Yellow: Informational messages
- Green: Success messages
- Cyan: Currently processing database
- Red: Error messages

Sample output:
```
Connecting to laptop SQL Server at 192.168.0.101...
Found 3 databases to preserve...
Preserving database: CustomerDB
SUCCESS: Preserved CustomerDB (245.67 MB)
Preserving database: OrderDB
SUCCESS: Preserved OrderDB (512.34 MB)
Database preservation completed!
```

 Backup File Naming

Backup files are named using the pattern:
```
{DatabaseName}_{Timestamp}.bak
```

Example: `CustomerDB_20251231_143025.bak`

 Error Handling

- If the backup directory doesn't exist, it will be created automatically
- If a database backup fails, the script logs the error and continues with remaining databases
- Critical errors (e.g., module not found, connection failures) will stop execution

 Notes

- Only user databases are backed up (system databases are excluded)
- Only online databases (state = 0) are processed
- Backups use SQL Server compression to reduce file size
- The script requires appropriate SQL Server permissions on both source and archive servers

 Troubleshooting

Issue: "Module SqlServer not found"
- Solution: Install the module using `Install-Module -Name SqlServer`

Issue: "Access denied" when creating backup directory
- Solution: Run PowerShell as Administrator or choose a directory with write permissions

Issue: Cannot connect to remote SQL Server
- Solution: Verify network connectivity, SQL Server is running, and firewall allows port 1433

Issue: "Invalid object name 'DatabaseArchive.dbo.PreservedDatabases'"
- Solution: Create the logging database and table (see Required Database Setup above)

 License

Free to use and modify for your database preservation needs.
