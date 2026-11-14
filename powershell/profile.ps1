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
    } else {
        # 64-bit process inside 64-bit Windows.
        Write-Host -ForegroundColor Green -NoNewline -Object "64-bit "
    }
    Write-Host -ForegroundColor White -NoNewline -Object "$DateTime "
    if ($IsLinux) {
        $UserName = [Environment]::UserName
        $Computername = "$(hostname)"
        $PromptString = "$UserName@$ComputerName "
        # Set PuTTY window title.
        #$Host.UI.RawUI.WindowTitle = $PromptString
        # Check for root privileges.
        $RootPrivileges = "$(id -u)"
        if ($RootPrivileges -eq 0) {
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
        $Identity = [System.Security.Principal.WindowsPrincipal] [System.Security.Principal.WindowsIdentity]::GetCurrent()
        $AdministrativePrivileges = $Identity.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
        if ($AdministrativePrivileges) {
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
