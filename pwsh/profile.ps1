################################################################################
#                                                                              #
#                               INFORMATION                                    #
#                                                                              #
################################################################################

# PowerShell Prompt profile for customized prompt.

# There are two PowerShell profile files:
# - profile.ps1
# - Microsoft.PowerShell_profile.ps1
#
# Directories where the PowerShell profile files can reside.
#
# Linux PowerShell 7.x:			/opt/microsoft/powershell/7
# Linux PowerShell 7.x:			/home/<user>/.config/powershell
# Linux PowerShell 7.x:			/root/.config/powershell
#
# Windows PowerShell 5.1:		C:\Windows\System32\WindowsPowerShell\v1.0
# Windows PowerShell 5.1:		C:\Users\<User>\Documents\WindowsPowerShell
#
# Windows PowerShell 7.x MSI/MSIX:	C:\Users\<User>\Documents\PowerShell
# Windows PowerShell 7.x MSI 32-bit:	C:\Program Files (x86)\PowerShell\7
# Windows PowerShell 7.x MSI 64-bit:	C:\Program Files\PowerShell\7
# Windows PowerShell 7.x MSIX 64-bit:	C:\Program Files\WindowsApps\Microsoft.PowerShell_7.x.x.x_x64__8wekyb3d8bbwe

################################################################################
#                                                                              #
#                               INSTALLATION                                   #
#                                                                              #
################################################################################

# Linux.
# mkdir -p /opt/microsoft/powershell/7
# cd       /opt/microsoft/powershell/7
# sudo curl --remote-name --silent https://raw.githubusercontent.com/delta-software-labs/config/refs/heads/main/pwsh/profile.ps1
# sudo cp -a profile.ps1 Microsoft.PowerShell_profile.ps1

# Windows.
# cd "%Temp%"
# curl.exe --remote-name --silent https://raw.githubusercontent.com/delta-software-labs/config/refs/heads/main/pwsh/profile.ps1
# mkdir "%SystemRoot%\System32\WindowsPowerShell\v1.0"
# mkdir "%UserProfile%\Documents\PowerShell"
# Use find.exe to force CRLF line endings.
# type profile.ps1 | find.exe "" /v > "%SystemRoot%\System32\WindowsPowerShell\v1.0\profile.ps1"
# type profile.ps1 | find.exe "" /v > "%SystemRoot%\System32\WindowsPowerShell\v1.0\Microsoft.PowerShell_profile.ps1"
# type profile.ps1 | find.exe "" /v > "%UserProfile%\Documents\PowerShell\profile.ps1"
# type profile.ps1 | find.exe "" /v > "%UserProfile%\Documents\PowerShell\Microsoft.PowerShell_profile.ps1"

################################################################################
#                                                                              #
#                               FUNCTIONS                                      #
#                                                                              #
################################################################################

# Function:     Custom prompt.
# Parameters:   None.
# Remarks:      Use one of the following commands to show the definition
#               of the built-in default PowerShell Prompt function.
#               Get-Content -Path Function:\Prompt
#               (Get-Item Function:Prompt).ScriptBlock
# Remarks:      See https://docs.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_prompts?view=powershell-5.1
# Remarks:      C:\Windows\System32\cmd.exe opens a 64-bit Command Prompt inside 64-bit Windows.
#               C:\Windows\SysWOW64\cmd.exe opens a 32-bit Command Prompt inside 64-bit Windows.
#               32-bit Windows: 32-bit process: PROCESSOR_ARCHITECTURE=x86,   PROCESSOR_ARCHITEW6432=
#               64-bit Windows: 32-bit process: PROCESSOR_ARCHITECTURE=x86,   PROCESSOR_ARCHITEW6432=AMD64
#               64-bit Windows: 64-bit process: PROCESSOR_ARCHITECTURE=AMD64, PROCESSOR_ARCHITEW6432=
# Returns:      None.
function Prompt {
    $DateTime = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $Version = $PSVersionTable.PSVersion.ToString() -replace "(^\d+\.\d+).*$", "`$1"
    Write-Host -ForegroundColor Cyan -NoNewline -Object "PS $Version "
    if (${Env:Processor_Architecture} -eq "x86") {
        if (${Env:Processor_ArchiteW6432} -eq "AMD64") {
            # 32-bit process inside 64-bit Windows.
            Write-Host -ForegroundColor Magenta -NoNewline -Object "32-bit "
        } else {
            # 32-bit process inside 32-bit Windows.
            Write-Host -ForegroundColor Yellow -NoNewline -Object "32-bit "
        }
#   } else {
#       # 64-bit process inside 64-bit Windows.
#       Write-Host -ForegroundColor Green -NoNewline -Object "64-bit "
    }
    Write-Host -ForegroundColor White -NoNewline -Object "$DateTime "
    if ($IsLinux) {
        $UserName = [Environment]::UserName
        $Computername = "$(hostname)"
        $PromptString = "$UserName@$ComputerName "
        # Set PuTTY window title.
        #$Host.UI.RawUI.WindowTitle = $PromptString
        # Check for root privileges.
        if (Test-RootPrivileges) {
            Write-Host -ForegroundColor Red -NoNewline -Object $PromptString
        } else {
            # HTML color: Lime.
            Write-Host -ForegroundColor Green -NoNewline -Object $PromptString
        }
    }
    if ($IsWindows) {
        $PromptString = "${Env:Username}@${Env:ComputerName} "
        # Set PuTTY window title.
        #$Host.UI.RawUI.WindowTitle = $PromptString
        # Check for administrative privileges.
#       $Identity = [System.Security.Principal.WindowsPrincipal] [System.Security.Principal.WindowsIdentity]::GetCurrent()
#       $AdministrativePrivileges = $Identity.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
        if (Test-AdministrativePrivileges) {
<#
            # Check for built-in Administrator.
            $BuiltinAdministrator = $False
            # It is possible to have SID's that have the same user name.
            # This method of matching users to SIDs only shows those users
            # who are logged in or have logged in and switched users.
            $Path = "HKLM:\Software\Microsoft\Windows NT\CurrentVersion\ProfileList\S-1-5-21-*"
            $Entries = Get-ItemProperty -ErrorAction SilentlyContinue -Path $Path |
                Where-Object { $_.PSChildName -match "S-1-5-21-\d+-\d+-\d+-500" }
            if ($Entries) {
                $BuiltinAdministrator = $Entries.ProfileImagePath -eq ${Env:UserProfile}
            }
            if ($BuiltinAdministrator) {
                Write-Host -ForegroundColor Red -NoNewline -Object $PromptString
            } else {
                Write-Host -ForegroundColor Magenta -NoNewline -Object $PromptString
            }
#>
            Write-Host -ForegroundColor Red -NoNewline -Object $PromptString
        } else {
            # HTML color: Lime.
            Write-Host -ForegroundColor Green -NoNewline -Object $PromptString
        }
    }
    $PromptString = "$($ExecutionContext.SessionState.Path.CurrentLocation)"
    Write-Host -ForegroundColor Cyan -NoNewline -Object $PromptString
    $PromptString = "$('>' * ($NestedPromptLevel + 1))"
    Write-Host -ForegroundColor White -NoNewline -Object $PromptString
    # Return a single space to suppress "PS>" from being output.
    return " "
}

# Function:     Check for administrative privileges.
# Parameters:   None.
function Test-AdministrativePrivileges {
#   $Identity = [System.Security.Principal.WindowsPrincipal] [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $Identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $Principal = [System.Security.Principal.WindowsPrincipal] $Identity
    $Principal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
}

<#
    # Check for built-in Administrator.
    $BuiltinAdministrator = $False
    # It is possible to have SID's that have the same user name.
    # This method of matching users to SIDs only shows those users
    # who are logged in or have logged in and switched users.
    $Path = "HKLM:\Software\Microsoft\Windows NT\CurrentVersion\ProfileList\S-1-5-21-*"
    $Entries = Get-ItemProperty -ErrorAction SilentlyContinue -Path $Path |
        Where-Object { $_.PSChildName -match "S-1-5-21-\d+-\d+-\d+-500" }
    if ($Entries) {
        $BuiltinAdministrator = $Entries.ProfileImagePath -eq ${Env:UserProfile}
    }

    $Identity.User	S-1-5-21-2464082367-2264600469-965048555-500
#>

# Function:	Check for root privileges.
function Test-RootPrivileges {
    "$(id -u)" -eq 0
}

function Test-SystemPrivileges {
    $Identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $Identity.IsSystem
}

function Test-TrustedInstallerPrivileges {
    $Identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $Groups = whoami.exe /groups
    ($Identity.IsSystem) -and ($Groups -match "TrustedInstaller")
}

# IsAdministrator
# IsBuiltinAdministrator
# IsSystem
# IsTrustedInstaller
# IsStandardUser

# Test-AdministrativePrivileges
# Test-BuiltinAdministrativePrivileges
# Test-SystemPrivileges
# Test-TrustedInstallerPrivileges

################################################################################
#                                                                              #
#                               MAIN                                           #
#                                                                              #
################################################################################

Set-StrictMode -Version Latest

if ($PSVersionTable["PSEdition"] -ne "Core") {
    $IsCoreCLR = $False
    $IsLinux   = $False
    $IsMacOS   = $False
    $IsWindows = $True
}

if ($IsWindows) {
    if ($PSVersionTable.PSVersion -ge [System.Version] "3.0") {
        # See https://learn.microsoft.com/en-us/windows/win32/secauthn/protocols-in-tls-ssl--schannel-ssp-
        if ([System.Environment]::OSVersion.Version -ge [System.Version] "10.0.20000") {
            # Windows 11 and Windows Server 2022/2025.
            # Change PowerShell security protocol from "SystemDefault" to "Tls12, Tls13".
            $TlsProtocol = [System.Net.SecurityProtocolType] 'Tls12, Tls13'
            [System.Net.ServicePointManager]::SecurityProtocol = $TlsProtocol
        } else {
            if ([System.Environment]::OSVersion.Version -ge [System.Version] "6.2") {
                # Windows 8 and later.
                # Change PowerShell security protocol from "SystemDefault" to "Tls12".
                $TlsProtocol = [System.Net.SecurityProtocolType] 'Tls12'
                [System.Net.ServicePointManager]::SecurityProtocol = $TlsProtocol
            }
        }
    }
}

if ($PSVersionTable.PSVersion -ge [System.Version] "3.0") {
    # Windows Vista and later.
    # Setting command-line editing mode to Emacs.
    $Options = Get-PSReadLineOption
    if ($Options.EditMode -ne "Emacs") {
        Set-PSReadLineOption -EditMode Emacs
    }
}

