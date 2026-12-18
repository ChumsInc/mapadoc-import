# This package utilizes WinSCP for downloading and uploading EDI documnents for Sage 100 MAPADOC

The "WinSCP .NET assembly / COM library" must be loaded before using WinSCP classes.
- Download from https://winscp.net/eng/downloads.php and install it, then reference the DLL in sync-ftp.ps1
- Note: The version of the DLL must match the version of WinSCP installed on your system

Credentials need to be created and stored securely. Note that the credential file can only be read by the creator of the credential file.
```
# 1: Open a powershell terminal as CHISCO-HAWAII\Sage100
PS C:\<some-path> Remove-Module PSReadLine
PS C:\<some-path> Start-Process powershell -Credential (Get-Credential)

# 2: Run the following command to create a credentials file with the encrypted password:
PS C:\<some-path> Read-Host -AsSecureString | ConvertFrom-SecureString | Out-File "C:\<path-to-credentials>\spscommerce-credentials.txt"
```

Configure the variables as needed
```
$credentialsFilePath - should match stored credentials
$baseDir - will generally be the C:\Sage\Sage 100\MAS90\
```

Ensure the following directories are created inside of the MAS90 folder:
- EC-IN\SPS\
- EC-IN\SPS Test\
- EC-OUT\SPS\
- EC-OUT\SPS Test\

Configure a task in Windows Task Scheduler to run the sync-ftp.ps1 file
- Run As: CHISCO-HAWAII\Sage100
- Schedule the tasks to run every 20 minutes
