################################################################################
#                                                                              #
#                               INFORMATION                                    #
#                                                                              #
################################################################################

# Delta Software Labs, 2026-12-07, v0.0.2

# PowerShell profile for a customized prompt.
# See https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_profiles
# See https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_prompts

# There are two PowerShell profile files:
# - profile.ps1
# - Microsoft.PowerShell_profile.ps1
#
# Directories where the PowerShell profile files can reside.
#
# PowerShell 5.1:               C:\Users\<User>\Documents\WindowsPowerShell
# PowerShell 5.1:               C:\Windows\System32\WindowsPowerShell\v1.0
#
# PowerShell 7.x Linux:         /home/<user>/.config/powershell
# PowerShell 7.x Linux:         /root/.config/powershell
# PowerShell 7.x Linux:         /opt/microsoft/powershell/7
#
# PowerShell 7.x MSI/MSIX:      C:\Users\<User>\Documents\PowerShell
# PowerShell 7.x MSI 32-bit:    C:\Program Files (x86)\PowerShell\7
# PowerShell 7.x MSI 64-bit:    C:\Program Files\PowerShell\7
# PowerShell 7.x MSIX 64-bit:   C:\Program Files\WindowsApps\Microsoft.PowerShell_7.x.x.x_x64__8wekyb3d8bbwe

################################################################################
#                                                                              #
#                               LINUX INSTALLATION                             #
#                                                                              #
################################################################################

# Linux Command Line.
# cd /tmp
# curl --remote-name --silent https://raw.githubusercontent.com/delta-software-labs/config/main/pwsh/profile.ps1

# System-wide, requires root privileges.
# mkdir --parents     /opt/microsoft/powershell/7
# cp /tmp/profile.ps1 /opt/microsoft/powershell/7

# User.
# mkdir --parents     $HOME/.config/powershell
# cp /tmp/profile.ps1 $HOME/.config/powershell

################################################################################
#                                                                              #
#                               WINDOWS INSTALLATION                           #
#                                                                              #
################################################################################

# Windows Command Prompt.
# cd "%Temp%"
# curl.exe --remote-name --silent https://raw.githubusercontent.com/delta-software-labs/config/main/pwsh/profile.ps1

# System-wide, requires administrative privileges.
# if not exist "%SystemRoot%\System32\WindowsPowerShell\v1.0" mkdir "%SystemRoot%\System32\WindowsPowerShell\v1.0"
# if not exist "%ProgramFiles%\PowerShell\7"                  mkdir "%ProgramFiles%\PowerShell\7"
# Use find.exe to force CRLF line endings.
# type "%Temp%\profile.ps1" | find.exe "" /v > "%SystemRoot%\System32\WindowsPowerShell\v1.0\profile.ps1"
# type "%Temp%\profile.ps1" | find.exe "" /v > "%ProgramFiles%\PowerShell\7\profile.ps1"

# User.
# if not exist "%UserProfile%\Documents\WindowsPowerShell" mkdir "%UserProfile%\Documents\WindowsPowerShell"
# if not exist "%UserProfile%\Documents\PowerShell"        mkdir "%UserProfile%\Documents\PowerShell"
# Use find.exe to force CRLF line endings.
# type "%Temp%\profile.ps1" | find.exe "" /v > "%UserProfile%\Documents\WindowsPowerShell\profile.ps1"
# type "%Temp%\profile.ps1" | find.exe "" /v > "%UserProfile%\Documents\PowerShell\profile.ps1"

################################################################################
#                                                                              #
#                               UNINSTALLATION                                 #
#                                                                              #
################################################################################

# PowerShell session with administrative/root privileges.
# Remove-Item -ErrorAction SilentlyContinue -Force -Path $Profile.AllUsersAllHosts -Verbose
# Remove-Item -ErrorAction SilentlyContinue -Force -Path $Profile.AllUsersCurrentHost -Verbose
# Remove-Item -ErrorAction SilentlyContinue -Force -Path $Profile.CurrentUserAllHosts -Verbose
# Remove-Item -ErrorAction SilentlyContinue -Force -Path $Profile.CurrentUserCurrentHost -Verbose

# Test-Path -Path $Profile.AllUsersAllHosts
# Test-Path -Path $Profile.AllUsersCurrentHost
# Test-Path -Path $Profile.CurrentUserAllHosts
# Test-Path -Path $Profile.CurrentUserCurrentHost

################################################################################
#                                                                              #
#                               CUSTOM PROMPT FUNCTION                         #
#                                                                              #
################################################################################

# Function:     Custom prompt.
# Parameters:   None.
# Remarks:      Use one of the following commands to show the definition
#               of the built-in default PowerShell Prompt function.
#               powershell.exe -NoProfile Get-Content -Path Function:\Prompt
#               powershell.exe -NoProfile (Get-Item -Path Function:Prompt).ScriptBlock
# Remarks:      See https://docs.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_prompts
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
        if (Test-AdministrativePrivileges) {
            Write-Host -ForegroundColor Red -NoNewline -Object $PromptString
        } else {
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

################################################################################
#                                                                              #
#                               C# CLASSES                                     #
#                                                                              #
################################################################################

# Class: Spawn a process under a different parent process.
# Usage: [Process32]::CreateProcessFromParent(command>, <params>, <process-id>,<show-window>, <debug>)

$ProcessClass = @"
using System;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;

public class Process32
{
    [DllImport("kernel32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    static extern bool CreateProcess(
        string lpApplicationName, string lpCommandLine, ref SECURITY_ATTRIBUTES lpProcessAttributes,
        ref SECURITY_ATTRIBUTES lpThreadAttributes, bool bInheritHandles, uint dwCreationFlags,
        IntPtr lpEnvironment, string lpCurrentDirectory, [In] ref STARTUPINFOEX lpStartupInfo,
        out PROCESS_INFORMATION lpProcessInformation);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool UpdateProcThreadAttribute(
        IntPtr lpAttributeList, uint dwFlags, IntPtr Attribute, IntPtr lpValue,
        IntPtr cbSize, IntPtr lpPreviousValue, IntPtr lpReturnSize);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool InitializeProcThreadAttributeList(
        IntPtr lpAttributeList, int dwAttributeCount, int dwFlags, ref IntPtr lpSize);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool DeleteProcThreadAttributeList(IntPtr lpAttributeList);

    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool CloseHandle(IntPtr hObject);

    [DllImport("kernel32.dll", SetLastError = true)]
    static extern uint WaitForSingleObject(IntPtr hHandle, uint dwMilliseconds);

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct STARTUPINFOEX
    {
        public STARTUPINFO StartupInfo;
        public IntPtr lpAttributeList;
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct STARTUPINFO
    {
        public Int32 cb;
        public string lpReserved;
        public string lpDesktop;
        public string lpTitle;
        public Int32 dwX;
        public Int32 dwY;
        public Int32 dwXSize;
        public Int32 dwYSize;
        public Int32 dwXCountChars;
        public Int32 dwYCountChars;
        public Int32 dwFillAttribute;
        public Int32 dwFlags;
        public Int16 wShowWindow;
        public Int16 cbReserved2;
        public IntPtr lpReserved2;
        public IntPtr hStdInput;
        public IntPtr hStdOutput;
        public IntPtr hStdError;
    }

    [StructLayout(LayoutKind.Sequential)]
    internal struct PROCESS_INFORMATION
    {
        public IntPtr hProcess;
        public IntPtr hThread;
        public int dwProcessId;
        public int dwThreadId;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct SECURITY_ATTRIBUTES
    {
        public int nLength;
        public IntPtr lpSecurityDescriptor;
        public int bInheritHandle;
    }

    public static void CreateProcessFromParent(string command, string parms, int ppid, string window, bool debug)
    {
        const uint EXTENDED_STARTUPINFO_PRESENT = 0x00080000;
        const uint CREATE_NEW_CONSOLE = 0x00000010;
        const uint CREATE_NO_WINDOW = 0x08000000;
        const uint INFINITE = 0xFFFFFFFF;
        const int PROC_THREAD_ATTRIBUTE_PARENT_PROCESS = 0x00020000;

        var pi = new PROCESS_INFORMATION();
        var si = new STARTUPINFOEX();
        si.StartupInfo.cb = Marshal.SizeOf(si);
        IntPtr lpValue = IntPtr.Zero;

        try
        {
            var lpSize = IntPtr.Zero;
            InitializeProcThreadAttributeList(IntPtr.Zero, 1, 0, ref lpSize);
            si.lpAttributeList = Marshal.AllocHGlobal(lpSize);
            InitializeProcThreadAttributeList(si.lpAttributeList, 1, 0, ref lpSize);
            var phandle = Process.GetProcessById(ppid).Handle;
            lpValue = Marshal.AllocHGlobal(IntPtr.Size);
            Marshal.WriteIntPtr(lpValue, phandle);

            UpdateProcThreadAttribute(
                si.lpAttributeList,
                0,
                (IntPtr)PROC_THREAD_ATTRIBUTE_PARENT_PROCESS,
                lpValue,
                (IntPtr)IntPtr.Size,
                IntPtr.Zero,
                IntPtr.Zero);

            var pattr = new SECURITY_ATTRIBUTES();
            var tattr = new SECURITY_ATTRIBUTES();
            pattr.nLength = Marshal.SizeOf(pattr);
            tattr.nLength = Marshal.SizeOf(tattr);
            if (debug) {
                Console.WriteLine("Starting: " + command + parms);
            }
            if (window == "Hide")
            {
                var b = CreateProcess(command, parms, ref pattr, ref tattr, false, EXTENDED_STARTUPINFO_PRESENT | CREATE_NO_WINDOW,   IntPtr.Zero, null, ref si, out pi);
                // Wait for process to finish.
                WaitForSingleObject(pi.hProcess, INFINITE);
                if (debug) {
                    Console.WriteLine("Returned: " + b);
                }
            }
            if (window == "Show")
            {
                var b = CreateProcess(command, null,  ref pattr, ref tattr, false, EXTENDED_STARTUPINFO_PRESENT | CREATE_NEW_CONSOLE, IntPtr.Zero, null, ref si, out pi);
                if (debug) {
                    Console.WriteLine("Returned: " + b);
                }
            }
        }
        finally
        {
            if (si.lpAttributeList != IntPtr.Zero)
            {
                DeleteProcThreadAttributeList(si.lpAttributeList);
                Marshal.FreeHGlobal(si.lpAttributeList);
            }
            Marshal.FreeHGlobal(lpValue);

            if (pi.hProcess != IntPtr.Zero)
            {
                CloseHandle(pi.hProcess);
            }
            if (pi.hThread != IntPtr.Zero)
            {
                CloseHandle(pi.hThread);
            }
        }
    }
}
"@

################################################################################
#                                                                              #
#                               FUNCTIONS                                      #
#                                                                              #
################################################################################

# Function:     Execute a command with elevated privileges.
# Parameters:   The 1st parameter contains the command to execute.
#               The 2nd parameter contains the command parameters.
#               The 3rd optional parameter contains the privilege.
#               Valid privileges: Administrator, System, TrustedInstaller.
# Returns:      None.
function Invoke-ElevatedCommand {
    param([Parameter(Mandatory = $True)] $Command,
        [Parameter(Mandatory = $True)] $Params,
        [Parameter(Mandatory = $False)] $Privilege = "Administrator")

    if (-not $IsWindows) { return }
    if (-not (Test-AdministrativePrivileges)) {
        Write-Host -ForegroundColor Yellow "You do not have administrative privileges."
        return
    }

    if ($PSVersionTable.PSEdition -eq "Desktop") {
        # Desktop edition.
        $CLRVersion = [String] $PSVersionTable.CLRVersion
        if ($CLRVersion -lt 4.0) {
            $Version = [Version]::New($PSVersionTable.PSVersion.Major, $PSVersionTable.PSVersion.Minor)
            Write-Host -ForegroundColor Yellow "PowerShell $Version is configured to use CLR $CLRVersion."
            Write-Host -ForegroundColor Yellow "CLR 4.0 or later is required."
            return
        }
    }

    Add-Type -TypeDefinition $ProcessClass

    $Command = (Get-Command -ErrorAction SilentlyContinue -Name $Command).Path
    $Debug = $False
    $Window = "Hide"

    if ($Privilege -eq "System") {
        $Process = Get-Process -Name "winlogon"
    } else {
        # Prevent the following error.
        # Start-Service : Failed to start service 'Windows Modules Installer (TrustedInstaller)'.
        try {
            Start-Service -Name "TrustedInstaller"
            $Process = Get-Process -Name "TrustedInstaller"
        }
        catch {
            Write-Host -ForegroundColor Magenta "Failed to start the TrustedInstaller service."
        }
    }

    $Debug = $False
    $UserProfile = ${Env:UserProfile}
    ${Env:UserProfile} = "${Env:SystemRoot}\System32\config\systemprofile"
#   msg.exe * "Started process with system privileges."
    [Process32]::CreateProcessFromParent("$Command", "$Params", "$($Process.Id)", "$Window", $Debug)
#   msg.exe * "Finished process with system privileges."
    ${Env:UserProfile} = $UserProfile
}

# Function:     Start a command with elevated privileges.
# Parameters:   The 1st optional parameter contains the command to execute.
#               Valid commands: cmd.exe, explorer.exe, regedit.exe, wt.exe.
#               The 2nd optional parameter contains the credential.
#               The 3rd optional parameter contains the privilege.
#               Valid privileges: Administrator, System, TrustedInstaller.
# Returns:      None.
function Start-ElevatedCommand {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $False)] $Command = "cmd.exe",
        [Parameter(Mandatory = $False)] $Credential,
        [Parameter(Mandatory = $False)] $Privilege = "Administrator"
    )

    if (-not $IsWindows) { return }
    $Commands = @("cmd.exe", "explorer.exe", "regedit.exe", "wt.exe")
    $Privileges = @("Administrator", "System", "TrustedInstaller")

    if ($Commands -notcontains $Command) {
        Write-Host -ForegroundColor Yellow "Please provide a valid command and try again."
        Write-Host -ForegroundColor Yellow "Valid commands: $($Commands -join ", ")"
        return
    }

    if ($Privileges -notcontains $Privilege) {
        Write-Host -ForegroundColor Yellow "Please provide a valid privilege and try again."
        Write-Host -ForegroundColor Yellow "Valid privileges: $($Privileges -join ", ")"
        return
    }

    if ($Privilege -eq "Administrator") {
        if ($Credential) {
            if ($Command -eq "cmd.exe") {
                # Note: Start-Process with -Credential parameter prevents interactive input in both caller and new window.
                # See https://github.com/PowerShell/PowerShell/issues/12129
                $ArgumentList = "/c start cmd.exe"
                $WorkingDirectory = Get-AdministratorHomeFolder
                Start-Process -ArgumentList $ArgumentList -Credential $Credential -FilePath $Command -WindowStyle Hidden -WorkingDirectory $WorkingDirectory
            } else {
                Start-Process -Credential $Credential -FilePath $Command
            }
        } else {
            # Start with administrative privileges.
            runas.exe /user:${Env:ComputerName}\Administrator $Command
        }
        return
    }

    if (-not (Test-AdministrativePrivileges)) {
        Write-Host -ForegroundColor Yellow "You do not have administrative privileges."
        return
    }

    if ($PSVersionTable.PSEdition -eq "Desktop") {
        # Desktop edition.
        $CLRVersion = [String] $PSVersionTable.CLRVersion
        if ($CLRVersion -lt 4.0) {
            $Version = [Version]::New($PSVersionTable.PSVersion.Major, $PSVersionTable.PSVersion.Minor)
            Write-Host -ForegroundColor Yellow "PowerShell $Version is configured to use CLR $CLRVersion."
            Write-Host -ForegroundColor Yellow "CLR 4.0 or later is required."
        }
    }

    Add-Type -TypeDefinition $ProcessClass

    $Application = $Command
    $Command = (Get-Command -ErrorAction SilentlyContinue -Name $Command).Path
    $Debug = $False
    $Params = ""
    $Window = "Show"
    if ($Privilege -eq "System") {
        $Process = Get-Process -Name "winlogon"
    } else {
        Start-Service -Name "TrustedInstaller"
        $Process = Get-Process -Name "TrustedInstaller"
    }

    if ($Application -eq "cmd.exe") { $UserProfile = ${Env:UserProfile} }
    if ($Application -eq "cmd.exe") { ${Env:UserProfile} = "${Env:SystemRoot}\System32\config\systemprofile" }
    [Process32]::CreateProcessFromParent("$Command", "$Params", "$($Process.Id)", "$Window", $Debug)
    if ($Application -eq "cmd.exe") { ${Env:UserProfile} = $UserProfile }
}

function Invoke-TrustedInstaller {
    param([Parameter(Mandatory = $True)] $Command,
        [Parameter(Mandatory = $True)] $Params,
        [Parameter(Mandatory = $False)] $Window = "Hide")
    if (-not $IsWindows) { return }
    Invoke-ElevatedCommand $Command $Params TrustedInstaller
}

function Open-TrustedInstaller {
    param([Parameter(Mandatory = $False)] $Command = "cmd.exe")
    if (-not $IsWindows) { return }
    Start-ElevatedCommand -Command $Command -Privilege TrustedInstaller
}

# Function:     Check for administrative privileges.
# Parameters:   None.
# Returns:      True or false.
function Test-AdministrativePrivileges {
    if (-not $IsWindows) { return }
    $Identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $Principal = [System.Security.Principal.WindowsPrincipal] $Identity
    $Principal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Function:     Check for system privileges.
# Parameters:   None.
# Remarks:      Command Prompt with the "psexec.exe -hsi cmd.exe" command:
#               UserProfile = "C:\Documents and Settings\LocalService"
#               UserProfile = "C:\WINDOWS\System32\config\systemprofile"
#               Task running as "System", scheduled in the Task Scheduler:
#               UserProfile = "C:\Documents and Settings\NetworkService"
#               UserProfile = "C:\WINDOWS\System32\config\systemprofile"
# Returns:      The privilege level.
#               Standard, Administrator, System, or TrustedInstaller.
function Test-Privileges {
    if (-not $IsWindows) { return }
    $Groups = whoami.exe /groups
    if ($Groups -match "TrustedInstaller") { return "TrustedInstaller" }
    if ($Groups -match "System")           { return "System" }
    if ($Groups -match "Administrator")    { return "Administrator" }
    return "Standard"
}

# Function:     Check for root privileges.
# Parameters:   None.
# Returns:      True or false.
function Test-RootPrivileges {
    if (-not $IsLinux) { return }
    "$(id -u)" -eq 0
}

# Function:     Check for system privileges.
# Parameters:   None.
# Returns:      True or false.
function Test-SystemPrivileges {
    if (-not $IsWindows) { return }
    $Identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $Identity.IsSystem
}

# Function:     Check for trusted installer privileges.
# Parameters:   None.
# Returns:      True or false.
function Test-TrustedInstallerPrivileges {
    if (-not $IsWindows) { return }
    $Identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $Groups = whoami.exe /groups
    ($Identity.IsSystem) -and ($Groups -match "TrustedInstaller")
}

################################################################################
#                                                                              #
#                               WINDOWS SECURITY                               #
#                                                                              #
################################################################################

# Remarks:      Disabling Virtualization-based Security (VBS), will automatically disable Credential Guard and other features that rely on VBS.
# Remarks:      See https://learn.microsoft.com/en-us/windows/security/identity-protection/credential-guard/configure
function Disable-VirtualizationBasedSecurity {
    if (-not $IsWindows) { return }
    if (-not (Test-AdministrativePrivileges)) {
        Write-Host -ForegroundColor Yellow "You do not have administrative privileges."
        return
    }
    Write-Host "Disabling Virtualization Based Security."
#   $Null = Dism.exe /Online /Disable-Feature /FeatureName:Microsoft-Hyper-V-All /NoRestart
    $Path = "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard"
    # Create registry key if it does not exist.
    if (-not (Test-Path -Path $Path)) { $Null = New-Item -Force -Path $Path }
    $Null = New-ItemProperty -Force -Name "EnableVirtualizationBasedSecurity" -Path $Path -PropertyType "DWord" -Value "0"
    $Null = New-ItemProperty -Force -Name "RequirePlatformSecurityFeatures" -Path $Path -PropertyType "DWord" -Value "0"
#   $Null = Remove-ItemProperty -ErrorAction SilentlyContinue -Force -Name "EnableVirtualizationBasedSecurity" -Path $Path
#   $Null = Remove-ItemProperty -ErrorAction SilentlyContinue -Force -Name "RequirePlatformSecurityFeatures" -Path $Path
    $Path = "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa"
    # Create registry key if it does not exist.
    if (-not (Test-Path -Path $Path)) { $Null = New-Item -Force -Path $Path }
    $Null = New-ItemProperty -Force -Name "LsaCfgFlags" -Path $Path -PropertyType "DWord" -Value "0"
#   $Null = Remove-ItemProperty -ErrorAction SilentlyContinue -Force -Name "LsaCfgFlags" -Path $Path
    $Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard"
    # Create registry key if it does not exist.
    if (-not (Test-Path -Path $Path)) { $Null = New-Item -Force -Path $Path }
    $Null = New-ItemProperty -Force -Name "LsaCfgFlags" -Path $Path -PropertyType "DWord" -Value "0"
<#
    $Path = "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\EnableVirtualizationBasedSecurity"
    Remove-Item -ErrorAction SilentlyContinue -Force -Path $Path -Recurse
    $Path = "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\RequirePlatformSecurityFeatures"
    Remove-Item -ErrorAction SilentlyContinue -Force -Path $Path -Recurse
#>
<#
    $Path = "HKLM:\System\CurrentControlSet\Control\LSA\LsaCfgFlags"
    Remove-Item -ErrorAction SilentlyContinue -Force -Path $Path -Recurse
    $Path = "HKLM:\Software\Policies\Microsoft\Windows\DeviceGuard\EnableVirtualizationBasedSecurity"
    Remove-Item -ErrorAction SilentlyContinue -Force -Path $Path -Recurse
    $Path = "HKLM:\Software\Policies\Microsoft\Windows\DeviceGuard\RequirePlatformSecurityFeatures"
    Remove-Item -ErrorAction SilentlyContinue -Force -Path $Path -Recurse
    $Null = Dism.exe /Online /Disable-Feature /FeatureName:Microsoft-Hyper-V-All /NoRestart
    $Null = reg.exe add "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Control\LSA" /v LsaCfgFlags /t REG_DWORD /d 0 /f
    $Null = reg.exe add "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Control\DeviceGuard" /v EnableVirtualizationBasedSecurity /t REG_DWORD /d 0 /f
#>
    mountvol.exe X: /s
    Copy-Item -Force -Path "${Env:SystemRoot}\System32\SecConfig.efi" -Destination "X:\EFI\Microsoft\Boot\SecConfig.efi"
    $Null = bcdedit.exe /create "{0cb3b571-2f2e-4343-a879-d86a476d7215}" /d "DebugTool" /application osloader
    $Null = bcdedit.exe /set "{0cb3b571-2f2e-4343-a879-d86a476d7215}" path "\EFI\Microsoft\Boot\SecConfig.efi"
    $Null = bcdedit.exe /set "{bootmgr}" bootsequence "{0cb3b571-2f2e-4343-a879-d86a476d7215}"
    $Null = bcdedit.exe /set "{0cb3b571-2f2e-4343-a879-d86a476d7215}" loadoptions DISABLE-LSA-ISO,DISABLE-VBS
    $Null = bcdedit.exe /set "{0cb3b571-2f2e-4343-a879-d86a476d7215}" device partition=X:
    mountvol.exe X: /d
    $Null = bcdedit.exe /set hypervisorlaunchtype off
    $Null = bcdedit.exe /set vsmlaunchtype off
    Write-Host "Restart the computer."
    Write-Host "Press F3 to disable Device Guard."
    Write-Host "Press F3 to disable Virtualization Based Security."
}

# Remarks:      See https://learn.microsoft.com/en-us/windows/security/identity-protection/credential-guard/configure
function Enable-VirtualizationBasedSecurity {
    if (-not $IsWindows) { return }
    if (-not (Test-AdministrativePrivileges)) {
        Write-Host -ForegroundColor Yellow "You do not have administrative privileges."
        return
    }
    Write-Host "Enabling Virtualization Based Security."
    $Path = "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard"
    # Create registry key if it does not exist.
    if (-not (Test-Path -Path $Path)) { $Null = New-Item -Force -Path $Path }
    $Null = New-ItemProperty -Force -Name "EnableVirtualizationBasedSecurity" -Path $Path -PropertyType "DWord" -Value "1"
#   $Null = New-ItemProperty -Force -Name "RequirePlatformSecurityFeatures" -Path $Path -PropertyType "DWord" -Value "1" # Use Secure Boot.
    $Null = New-ItemProperty -Force -Name "RequirePlatformSecurityFeatures" -Path $Path -PropertyType "DWord" -Value "3" # Use Secure Boot and DMA protection.
    $Path = "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa"
    # Create registry key if it does not exist.
    if (-not (Test-Path -Path $Path)) { $Null = New-Item -Force -Path $Path }
    $Null = New-ItemProperty -Force -Name "LsaCfgFlags" -Path $Path -PropertyType "DWord" -Value "1" # Enable Credential Guard with UEFI lock.
#   $Null = New-ItemProperty -Force -Name "LsaCfgFlags" -Path $Path -PropertyType "DWord" -Value "2" # Enable Credential Guard without lock.
    mountvol.exe X: /s
    Copy-Item -Force -Path "${Env:SystemRoot}\System32\SecConfig.efi" -Destination "X:\EFI\Microsoft\Boot\SecConfig.efi"
    $Null = bcdedit.exe /create "{0cb3b571-2f2e-4343-a879-d86a476d7215}" /d "DebugTool" /application osloader
    $Null = bcdedit.exe /set    "{0cb3b571-2f2e-4343-a879-d86a476d7215}" path "\EFI\Microsoft\Boot\SecConfig.efi"
    $Null = bcdedit.exe /set    "{bootmgr}" bootsequence "{0cb3b571-2f2e-4343-a879-d86a476d7215}"
    $Null = bcdedit.exe /set    "{0cb3b571-2f2e-4343-a879-d86a476d7215}" loadoptions ENABLE-LSA-ISO,ENABLE-VBS
    $Null = bcdedit.exe /set    "{0cb3b571-2f2e-4343-a879-d86a476d7215}" device partition=X:
    mountvol.exe X: /d
    $Null = bcdedit.exe /set hypervisorlaunchtype auto
    $Null = bcdedit.exe /set vsmlaunchtype auto
    Write-Host "Restart the computer."
}

function Show-VirtualizationBasedSecurity {
    if (-not $IsWindows) { return }
    if ([System.Environment]::OSVersion.Version -ge [System.Version] "10.0.26100") {
        # Windows 11 24H2 or later.
        if (Test-AdministrativePrivileges) {
            $Info = bcdedit.exe /enum "{0cb3b571-2f2e-4343-a879-d86a476d7215}"
            if (($Info -match "{0cb3b571-2f2e-4343-a879-d86a476d7215}") -and
                ($Info -match "loadoptions.*DISABLE-LSA-ISO.*DISABLE-VBS"))
            {
                 Write-Host -ForegroundColor Yellow "Disabled"
            } else {
                 Write-Host -ForegroundColor Lime "Disabled"
            }
        } else {
             Write-Host -ForegroundColor Yellow "Unknown. You do not have administrative privileges."
        }
    } else {
        Write-Host -ForegroundColor Yellow "Disabled"
    }
}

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

# Set command-line editing mode to Emacs.
if ($PSVersionTable.PSVersion -ge [System.Version] "3.0") {
    # Windows Vista and later.
    $Options = Get-PSReadLineOption
    if ($Options.EditMode -ne "Emacs") {
        Set-PSReadLineOption -EditMode Emacs
    }
}

