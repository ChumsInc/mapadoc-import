try {

    # The WinSCP .NET assembly must be loaded before using WinSCP classes.
    # Download from https://winscp.net/eng/downloads.php and install it, then reference the DLL below
    # Note: The version of the DLL must match the version of WinSCP installed on your system

    Add-Type -Path "C:\Sage\mapadoc-import\WinSCP-6.7.2-Automation\netstandard2.0\WinSCPnet.dll"

    # Define the path to the credentials file and check if it exists
    # 1: Open a powershell terminal as CHISCO-HAWAII\Sage100
    # -- PS C:\<some-path> Remove-Module PSReadLine
    # -- PS C:\<some-path> Start-Process powershell -Credential (Get-Credential)
    # 2: Run the following command to create a credentials file with the encrypted password:
    # -- PS C:\<some-path> Read-Host -AsSecureString | ConvertFrom-SecureString | Out-File "C:\<path-to-credentials>\spscommerce-credentials.txt"

    $credentialsFilePath = "C:\Sage\mapadoc-import\spscommerce-credentials.txt"
    if (-not (Test-Path $credentialsFilePath)) {
        Write-Error "Credentials file not found: $credentialsFilePath"
        exit 1
    }

    # Configure local directories for input and output files.
    # The $baseDir is typically C:\Sage\Sage100\MAS90\
    $baseDir = "C:\Sage\Sage 100 2026\MAS90\"
    
    $localInDir = Join-Path $baseDir "EC-IN\SPS\"
    $localTestInDir = Join-Path $baseDir "EC-IN\SPS Test\"

    $localOutDir = Join-Path $baseDir "EC-OUT\SPS\"
    $localTestOutDir = Join-Path $baseDir "EC-OUT\SPS Test\"

    $logDir = "C:\Sage\mapadoc-import\logs\"
    $logDate = Get-Date -Format "yyyy-MM"
    $logFile = Join-Path $logDir "spscommerce-ftp-$logDate.log"



    # Set to $true if you want to delete local files after successful transfer, should be true for production, false for testing
    $removeFilesAfterTransfer = $false  


    # Load the DPAPI-encrypted password
    $securePass = Get-Content $credentialsFilePath | ConvertTo-SecureString | ConvertFrom-SecureString -AsPlainText
    Write-Host "Loaded encrypted password successfully."


    $sessionOptions = New-Object WinSCP.SessionOptions -Property @{
        Protocol = [WinSCP.Protocol]::Ftp
        HostName = "ftp.spscommerce.com"
        UserName = "chumsinter"
        Password = $securePass
    }

    $session = New-Object WinSCP.Session
    $session.ExecutablePath = "C:\Program Files (x86)\WinSCP\WinSCP.exe"
    $session.SessionLogPath = $logFile

    try {
        $session.Open($sessionOptions)
        Write-Host "FTP session opened successfully."

        # Download documents from remote /out/ to local folder
        $downloadResult = $session.GetFiles("/out/*", $localInDir, $removeFilesAfterTransfer);
        $downloadResult.Check()
        
        Write-Host "GET $($downloadResult.Transfers.Count) files."
        foreach ($transfer in $downloadResult.Transfers) {
            Write-Host "Downloaded file: $($transfer.FileName) succeeded."
        }

        # Download documents from remote /testout/ to local Test folder
        $downloadTestResult = $session.GetFiles("/testout/*", $localTestInDir, $removeFilesAfterTransfer);
        $downloadTestResult.Check()

        Write-Host "GET $($downloadTestResult.Transfers.Count) test files."
        foreach ($transfer in $downloadTestResult.Transfers) {
            Write-Host "Downloaded Test file: $($transfer.FileName) succeeded."
        }


        # 2. Upload documents from local folder to remote /in/
        $uploadResult = $session.PutFiles($localOutDir + "*", "/in/", $removeFilesAfterTransfer)
        $uploadResult.Check()

        Write-Host "PUT $($uploadResult.Transfers.Count) files."
        foreach ($transfer in $uploadResult.Transfers) {
            Write-Host "Uploaded file: $($transfer.FileName) succeeded."
        }

        # Upload documents from local Test folder to remote /testin/
        $uploadTestResult = $session.PutFiles($localTestOutDir + "*", "/testin/", $removeFilesAfterTransfer)
        $uploadTestResult.Check()
        
        Write-Host "PUT $($uploadTestResult.Transfers.Count) test files."
        foreach ($transfer in $uploadTestResult.Transfers) {
            Write-Host "Uploaded Test file: $($transfer.FileName) succeeded."
        }

    } catch {
        Write-Error "FTP Transfer Failed: $($_.Exception.Message)"
        exit 1
    }
    finally {
        $session.Dispose()
        Write-Host "FTP session closed."
    }
} catch {
    Write-Error "Error: $($_.Exception.Message)"
    exit 1
}

