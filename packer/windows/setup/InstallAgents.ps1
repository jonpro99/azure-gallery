configuration InstallAgents {
    
    Import-DscResource -ModuleName PSDesiredStateConfiguration

    node localhost {
        # Ensure that the directory for downloading agent installers exists
        File AgentDirectory {
            Ensure          = 'Present'
            Type            = 'Directory'
            DestinationPath = 'C:\Temp\Agents\'
        }

        # Downloads the BigFix Agent executable if it does not exist
        Script DownloadBigFix {
            DependsOn = "[File]AgentDirectory"
            GetScript = { 
                return @{
                    'GetScript'    = $GetScript
                    'SetScript'    = $SetScript
                    'TestScript'   = $TestScript
                }
            }
            TestScript = {
                Test-Path 'C:\Temp\Agents\BigFix-BES-Client-10.0.9.21.exe'
            }
            SetScript = {
                Invoke-WebRequest -Uri 'https://software.bigfix.com/download/bes/100/BigFix-BES-Client-10.0.9.21.exe' -OutFile 'C:\Temp\Agents\BigFix-BES-Client-10.0.9.21.exe'
            }
        }

        # Downloads the actionsite.afxm if it doesn't exist
        Script DownloadActionSite {
            DependsOn = "[File]AgentDirectory"
            GetScript = { 
                return @{
                    'GetScript'    = $GetScript
                    'SetScript'    = $SetScript
                    'TestScript'   = $TestScript
                }
            }
            TestScript = {
                Test-Path 'C:\Temp\Agents\actionsite.afxm'
            }
            SetScript = {
                Invoke-WebRequest -Uri 'http://vwp-bigfix01.dhe.duke.edu:52311/masthead/actionsite.afxm' -OutFile 'C:\Temp\Agents\actionsite.afxm'
            }
        }

        # Installs BigFix Agent and ensures it's running
        Script InstallBigFix {
            DependsOn = "[Script]DownloadBigFix"
            GetScript = { 
                return @{
                    'GetScript'    = $GetScript
                    'SetScript'    = $SetScript
                    'TestScript'   = $TestScript
                }
            }
            TestScript = {
                $service = Get-Service -Name BESClient -ErrorAction SilentlyContinue
                $service -ne $null -and $service.Status -eq 'Running'
            }
            SetScript = {
                Start-Process 'C:\Temp\Agents\BigFix-BES-Client-10.0.9.21.exe' -ArgumentList '/S', '/v"/qn"' -Wait
            }
        }

        # Health check for BigFix to verify log presence
        Script CheckLogs {
            DependsOn = "[Script]InstallBigFix"
            GetScript = { 
                return @{
                    
                    'Result' = (Test-Path "C:\Program Files (x86)\BigFix Enterprise\BES Client\__BESData\__Global\Logs" -and (Get-ChildItem -Path "C:\Program Files (x86)\BigFix Enterprise\BES Client\__BESData\__Global\Logs").Count -gt 0)
                }
            }
            TestScript = {
                $logFolderPath = "C:\Program Files (x86)\BigFix Enterprise\BES Client\__BESData\__Global\Logs"
                if (Test-Path $logFolderPath) {
                    $logFiles = Get-ChildItem -Path $logFolderPath
                    return $logFiles.Count -gt 0
                }
                return $false
            }
            SetScript = {
                # Check if the BESClient service exists before trying to restart it
                $service = Get-Service -Name BESClient -ErrorAction SilentlyContinue
                if ($service) {
                    Restart-Service -Name BESClient
                }
            }
        }

        # Ensure that Nessus Installer and its configuration exists
        Script EnsureNessusInstaller {
            GetScript = {
                return @{
                    'InstallerExists' = (Test-Path "C:\Temp\Agents\NessusAgent-10.4.2-x64.msi")
                    'ConfigExists' = (Test-Path "C:\Temp\Agents\Nessus.conf")
                }
            }
            TestScript = {
                $installerExists = Test-Path "C:\Temp\Agents\NessusAgent-10.4.2-x64.msi"
                $configExists = Test-Path "C:\Temp\Agents\Nessus.conf"
                return ($installerExists -and $configExists)
            }
            SetScript = {
                if (-not (Test-Path "C:\Temp\Agents\NessusAgent-10.4.2-x64.msi")) {
                    Invoke-WebRequest -Uri "https://scripts.azure.dhe.duke.edu/in/win/NessusAgent-10.4.2-x64.msi" -OutFile "C:\Temp\Agents\NessusAgent-10.4.2-x64.msi"
                }
                if (-not (Test-Path "C:\Temp\Agents\Nessus.conf")) {
                    Invoke-WebRequest -Uri "https://scripts.azure.dhe.duke.edu/in/win/Nessus.conf" -OutFile "C:\Temp\Agents\Nessus.conf"
                }
            }
        }

        # Install Nessus agent and ensure it's running
        Script InstallNessusAgent {
        DependsOn = "[Script]EnsureNessusInstaller"
            GetScript = {
                $service = Get-Service -Name 'Tenable Nessus Agent' -ErrorAction SilentlyContinue
                return @{
                    'ServiceStatus' = $service.Status
                }
            }
            TestScript = {
                $service = Get-Service -Name 'Tenable Nessus Agent' -ErrorAction SilentlyContinue
                return ($service -and $service.Status -eq 'Running')
            }
            SetScript = {
                Start-Process -FilePath "msiexec.exe" -ArgumentList "/i `"C:\Temp\Agents\NessusAgent-10.4.2-x64.msi`" /qn" -Wait
            }
        }

        # Links Nessus agent to management server
        Script LinkNessusAgent {
            DependsOn = "[Script]InstallNessusAgent" # Ensure this step runs after the install
            GetScript = {
                $output = & "C:\Program Files\Tenable\Nessus Agent\nessuscli.exe" agent status
                return @{
                    'StatusOutput' = $output
                }
            }
            TestScript = {
                $output = & "C:\Program Files\Tenable\Nessus Agent\nessuscli.exe" agent status
                $isRunning = $output -match "Running: Yes"
                $isLinked = $output -match "Linked to: sensor.cloud.tenable.com:443"
                $isConnected = $output -match "Link status: Connected to sensor.cloud.tenable.com:443"
                return ($isRunning -and $isLinked -and $isConnected)
            }
            SetScript = {
                # Read the Nessus.conf content
                $nessusContent = Get-Content "C:\Temp\Agents\Nessus.conf" -Raw

                # Extract NessusGroup, NessusServer, NessusKey, and NessusServerPort using regex from Nessus.conf
                $NessusGroup = if ($nessusContent -match "NessusGroup\s*=\s*(\S+)") { $matches[1] } else { $null }
                $NessusServer = if ($nessusContent -match "NessusServer\s*=\s*(\S+)") { $matches[1] } else { $null }
                $NessusKey = if ($nessusContent -match "NessusKey\s*=\s*(\S+)") { $matches[1] } else { $null }
                $NessusServerPort = if ($nessusContent -match "NessusServerPort\s*=\s*(\S+)") { $matches[1] } else { $null }

                & "C:\Program Files\Tenable\Nessus Agent\nessuscli.exe" agent link --key=$NessusKey --host=$NessusServer --port=$NessusServerPort --groups=$NessusGroup
            }
        }

        # Downloads the CrowdStrike Agent executable if it does not exist
        Script EnsureInstaller {
            GetScript = {
                return @{
                    'Exists' = Test-Path "C:\Temp\Agents\WindowsSensor.exe"
                }
            }
            TestScript = {
                Test-Path "C:\Temp\Agents\WindowsSensor.exe"
            }
            SetScript = {
                Invoke-WebRequest -Uri "https://scripts.azure.dhe.duke.edu/in/win/WindowsSensor.exe" -OutFile "C:\Temp\Agents\WindowsSensor.exe"
            }
        }

        # Installs CrowdStrike Agent and ensures it's running
        Script InstallCrowdStrike {
            DependsOn = "[Script]EnsureInstaller" # Make sure we have the installer first
            GetScript = {
                $service = Get-Service -Name "CSFalconService" -ErrorAction SilentlyContinue
                return @{
                    'ServiceStatus' = $service?.Status
                }
            }
            TestScript = {
                $service = Get-Service -Name "CSFalconService" -ErrorAction SilentlyContinue
                return ($service -and $service.Status -eq 'Running')
            }
            SetScript = {
                Start-Process 'C:\Temp\Agents\WindowsSensor.exe' -ArgumentList '/install', '/quiet', '/norestart', 'CID=EE32C7BED3B54410968BD186D55AEE25-C5' -Wait
            }
        }

        # Verifies CrowdStrike Agent is running
        Script HealthCheckCrowdStrike {
            DependsOn = "[Script]InstallCrowdStrike"
            GetScript = {
                $output = & sc.exe query csagent
                $stateLine = $output | Where-Object { $_ -match "STATE" }
                return @{
                    'ServiceState' = $stateLine.Trim()
                }
            }
            TestScript = {
                $output = & sc.exe query csagent
                $stateLine = $output | Where-Object { $_ -match "STATE" }
                return $stateLine.Trim() -eq 'STATE              : 4  RUNNING'
            }
            SetScript = {
                # Check if the CrowdStrike service exists before trying to restart it
                $service = Get-Service -Name CSFalconService -ErrorAction SilentlyContinue
                if ($service) {
                    Restart-Service -Name CSFalconService
                }
            }
        }

        # Downloads the Splunk Forwarder package if it does not exist
        Script EnsureSplunkFiles {
            DependsOn = "[File]AgentDirectory"
            GetScript = {
                return @{
                    'InstallerExists' = Test-Path "C:\Temp\Agents\splunkforwarder-9.0.2-17e00c557dc1-x64-release.msi"
                    'UserSeedExists'  = Test-Path "C:\Temp\Agents\user-seed.conf"
                    'DeploymentExists' = Test-Path "C:\Temp\Agents\deploymentclient.conf"
                }
            }
            TestScript = {
                $installerExists = Test-Path "C:\Temp\Agents\splunkforwarder-9.0.2-17e00c557dc1-x64-release.msi"
                $userSeedExists = Test-Path "C:\Temp\Agents\user-seed.conf"
                $deploymentExists = Test-Path "C:\Temp\Agents\deploymentclient.conf"
    
                return ($installerExists -and $userSeedExists -and $deploymentExists)
            }
            SetScript = {
                if (-not (Test-Path "C:\Temp\Agents\splunkforwarder-9.0.2-17e00c557dc1-x64-release.msi")) {
                    Invoke-WebRequest -Uri "https://scripts.azure.dhe.duke.edu/in/win/splunkforwarder-9.0.2-17e00c557dc1-x64-release.msi" -OutFile "C:\Temp\Agents\splunkforwarder-9.0.2-17e00c557dc1-x64-release.msi"
                }
                if (-not (Test-Path "C:\Temp\Agents\user-seed.conf")) {
                    Invoke-WebRequest -Uri "https://scripts.azure.dhe.duke.edu/in/win/user-seed.conf" -OutFile "C:\Temp\Agents\user-seed.conf"
                }
                if (-not (Test-Path "C:\Temp\Agents\deploymentclient.conf")) {
                    Invoke-WebRequest -Uri "https://scripts.azure.dhe.duke.edu/in/win/deploymentclient.conf" -OutFile "C:\Temp\Agents\deploymentclient.conf"
                }
            }
        }

        # Installs Splunk Forwarder and ensures it's running
        Script InstallSplunkForwarder {
            DependsOn = "[Script]EnsureSplunkFiles"
            GetScript = {
                $service = Get-Service -Name "SplunkForwarder" -ErrorAction SilentlyContinue
                return @{
                    'ServiceStatus' = $service?.Status
                }
            }
            TestScript = {
                $service = Get-Service -Name "SplunkForwarder" -ErrorAction SilentlyContinue
                return ($service -and $service.Status -eq 'Running')
            }
            SetScript = {
                # Read the user-seed.conf and deploymentclient.conf content
                $userSeedContent = Get-Content "C:\Temp\Agents\user-seed.conf" -Raw
                $deploymentContent = Get-Content "C:\Temp\Agents\deploymentclient.conf" -Raw

                # Extract USERNAME and PASSWORD using regex from user-seed.conf
                $userName = if ($userSeedContent -match "USERNAME\s*=\s*(\S+)") { $matches[1] } else { $null }
                $password = if ($userSeedContent -match "PASSWORD\s*=\s*(\S+)") { $matches[1] } else { $null }

                # Extract targetUri from deploymentclient.conf
                $targetUri = if ($deploymentContent -match "targetUri\s*=\s*(\S+)") { $matches[1] } else { $null }

                if ($userName -and $password -and $targetUri) {
                    # Run the installer with the extracted values
                    Start-Process 'C:\Temp\Agents\splunkforwarder-9.0.2-17e00c557dc1-x64-release.msi' -ArgumentList '/quiet', 'AGREETOLICENSE=Yes', ("SPLUNKUSERNAME=" + $userName), ("SPLUNKPASSWORD=" + $password), ("DEPLOYMENT_SERVER=" + $targetUri) -Wait
                } else {
                    Write-Error "Failed to extract USERNAME, PASSWORD or targetUri from configuration files."
                }
            }
        }

  
    }
}

# Generate the MOF files
InstallAgents

# Apply the DSC Configuration
Start-DscConfiguration -Path .\InstallAgents -Wait -Verbose -Force

try {
    # Try to retrieve the task named "FirstBootTask"
    $task = Get-ScheduledTask -TaskName "FirstBootTask" -ErrorAction Stop

    # If the task exists, proceed with deletion
    if ($task) {
        schtasks /delete /tn "FirstBootTask" /f
        Write-Host "Task FirstBootTask deleted successfully."
    }
} catch {
    # Catch any errors, like the task not being present, and display a message
    Write-Host "The scheduled task 'FirstBootTask' does not exist."
}