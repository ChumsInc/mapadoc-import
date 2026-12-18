# WinSCP script for getting and putting EDI files to SPS Commerce
This package utilizes WinSCP for downloading and uploading EDI documnents for Sage 100 MAPADOC
These instructions assume:
- Sage 100 is installed at C:\Sage\Sage 100\ - adjust the paths as needed depending on your actual path.
- Your user name is DOMAIN\Sage100


## Requirements:
- Powershell 7
- Windows Task Scheduler
- WinSCP Program
- WinSCP .NET assembly / COM library
- Tested with WinSCP 6.7

## Download the mapadoc-import repository
- https://github.com/ChumsInc/mapadoc-import
- Save in C:\Sage\ path

## Installation and .NET assemply instrunctions
- https://winscp.net/eng/downloads.php
- Note: The version of the DLL must match the version of WinSCP installed on your system, if you update WinSCP, also update the .NET asssebly
- Donwload the latest WinSCP
- Download the .NET assemply / COM library
- Verify the WinSCP checksums before installing / unzipping
    ```
    PS C:\<downloads-path> > (Get-FileHash <download file>).Hash -eq "<hash>"
    ```
- Install or upgrade WinSCP
- Unzip the WinSCP-version-Automation.zip file
- Copy the extracted folder to C:\Sage\
- I found no need to register the DLL since it is included in the sync-ftp.ps1 script


## Credentials
Credentials need to be created and stored securely. Note that the credential file can only be read by the creator of the credential file.
In my case I found the the Remove-Module PSReadLine was required because the new PS window did not allow input.
```
# 1: Open a powershell terminal as DOMAIN\Sage100:
PS C:\<some-path> runas /user:username@domain 'C:\Program Files\PowerShell\7\pwsh.exe'

# 2: Run the following command to create a credentials file with the encrypted password:
PS C:\<some-path> Read-Host -AsSecureString | ConvertFrom-SecureString | Out-File "C:\<path-to-credentials>\spscommerce-credentials.txt"
enter the password and press enter

# 3: If desired, verify the password
PS C:\<some-path> Get-Content "C:\<path-to-credentials>\spscommerce-credentials.txt" | ConvertTo-SecureString | ConvertFrom-SecureString -AsPlainText
```


## Add paths in the .\MAS90\ folder
Ensure the following directories are created inside of the MAS90 folder:
- `EC-IN\SPS\`
- `EC-IN\SPS Test\`
- `EC-IN\History\`
- `EC-IN\HistoryTesting\`
- `EC-OUT\SPS\`
- `EC-OUT\SPS Test\`
- `EC-OUT\History\`
- `EC-OUT\HistoryTesting\`

## Configure variables and paths
Configure the variables and paths as needed
```
Add-Type -Path "<path-to-automation>\netstandard2.0\WinSCPnet.dll"
$credentialsFilePath - needs match stored credentials
$baseDir - will generally be the C:\Sage\Sage 100\MAS90\
```

## Windows Task
Configure a task in Windows Task Scheduler to run the sync-ftp.ps1 file
- Run As: DOMAIN\Sage100
- Schedule the tasks to run every 20 minutes
- When ready to go live, set ```$removeFilesAfterTransfer = $true``` to delete the EDI files from the remote host and the Sage server after a successful
