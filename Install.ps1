# Importing neccassery modules
import-Module ActiveDirectory



#|==========================================|
#|   Creation of role capabilities file     |
#|==========================================|



cd "C:\Program Files\WindowsPowerShell\Modules"
New-Item -ItemType Directory -Path .\MyJeaProject

New-Item -ItemType Directory -Path .\RoleCapabilities
New-PSRoleCapabilityFile -Path .\RoleCapabilities\HelpDeskEndpoint.psrc



#|============================================|
#| Defining Cmdlets our role will able to use |
#|============================================|



# Path to your file
$file = 'HelpDeskEndpoint.psrc'

# Read the content of the file
$content = Get-Content $file

# New block to insert
$newBlock = @'
VisibleCmdlets = @(
    @{Name = 'GetCommand'; Parameters = @()},
    @{Name = 'Invoke-Command'; Parameters = @()},
    @{Name = 'Invoke-Expression'; Parameters = @()},
    @{Name = 'Start-Process'; Parameters = @()},
    @{Name = 'New-Item'; Parameters = @()},
    @{Name = 'Add-Content'; Parameters = @()},
    @{Name = 'Get-Content'; Parameters = @()}
)
'@ -split "`r?`n"

# Replace the line that starts with '#VisibleCmdlets' or 'VisibleCmdlets'
$updatedContent = foreach ($line in $content) {
    if ($line -match '^\s*#?\s*VisibleCmdlets\s*=') {
        $newBlock
    } else {
        $line
    }
}

# Write the updated content back to the file
$updatedContent | Set-Content $file



#|=================================================|
#| Defining binary files our role will able to use |
#|=================================================|


$configPath = "HelpDeskEndpoint.psrc"

(Get-Content $configPath) `
| ForEach-Object {
    if ($_ -match '^\s*#?\s*VisibleExternalCommands\s*=') {
        "VisibleExternalCommands = 'C:\Windows\System32\whoami.exe', 'C:\Windows\System32\ping.exe', 'C:\Windows\System32\mshta.exe'"
    } else {
        $_
    }
} | Set-Content $configPath



#|==========================================|
#|   Creation of congiguration file         |
#|==========================================|


New-PSSessionConfigurationFile -SessionType RestrictedRemoteServer -Path .\HelpDeskEndpoint.pssc -Full
New-Item -ItemType Directory -Path 'C:\Transcripts\'



$configPath = "HelpDeskEndpoint.pssc"

(Get-Content $configPath) | ForEach-Object {
    if ($_ -match '^\s*#\s*TranscriptDirectory\s*=') {
        "TranscriptDirectory = 'C:\Transcripts\'"
    }
    elseif ($_ -match '^\s*#\s*SessionType\s*=') {
        "SessionType = 'RestrictedRemoteServer'"
    }
    elseif ($_ -match '^\s*#\s*RunAsVirtualAccount\s*=') {
        "RunAsVirtualAccount = \$true"
    }
    elseif ($_ -match '^\s*#\s*RoleDefinitions\s*=') {
        "RoleDefinitions = @{`n    'Domain\HelpDeskGroup' = @{ RoleCapabilities = 'HelpDeskEndpoint' }`n}"
    }
    else {
        $_
    }
} | Set-Content $configPath



#|====================================================================================|
#|  Registtration of files, restart winrm, check wether everything configured well    |
#|====================================================================================|



Register-PSSessionConfiguration -Path .\HelpDeskEndpoint.pssc -Name 'JEAHelpDesk' -Force
Restart-Service -Name WinRM
Get-PSSessionConfiguration | Select-Object Name | Format-List