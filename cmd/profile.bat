@echo off

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
::                                                                            ::
::                              INFORMATION                                   ::
::                                                                            ::
::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::

:: Delta Software Labs, 2026-12-06, v0.0.1

:: Command Prompt profile for a customized prompt.

:: Requires Windows 10 version 1909 or later that supports ANSI color codes
:: natively. See https://github.com/adoxa/ansicon for prior Windows versions.

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
::                                                                            ::
::                              INSTALLATION                                  ::
::                                                                            ::
::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::

:: Windows Command Prompt with administrative privileges.
:: cd %SystemRoot%
:: curl.exe --remote-name --silent https://raw.githubusercontent.com/delta-software-labs/config/main/cmd/macros.txt
:: curl.exe --remote-name --silent https://raw.githubusercontent.com/delta-software-labs/config/main/cmd/profile.bat

:: System-wide, requires administrative privileges.
:: reg.exe query "HKLM\Software\Microsoft\Command Processor" /v "AutoRun"
:: reg.exe add   "HKLM\Software\Microsoft\Command Processor" /v "AutoRun" /t REG_SZ /d "if exist %SystemRoot%\profile.bat %SystemRoot%\profile.bat"
:: reg.exe query "HKLM\Software\Microsoft\Command Processor" /v "AutoRun"

:: User.
:: reg.exe query "HKCU\Software\Microsoft\Command Processor" /v "AutoRun"
:: reg.exe add   "HKCU\Software\Microsoft\Command Processor" /v "AutoRun" /t REG_SZ /d "if exist %SystemRoot%\profile.bat %SystemRoot%\profile.bat"
:: reg.exe query "HKCU\Software\Microsoft\Command Processor" /v "AutoRun"

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
::                                                                            ::
::                              UNINSTALLATION                                ::
::                                                                            ::
::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::

:: Windows Command Prompt with administrative privileges.
:: del "%SystemRoot%\profile.bat"

:: System-wide, requires administrative privileges.
:: reg.exe query  "HKLM\Software\Microsoft\Command Processor" /v "AutoRun"
:: reg.exe delete "HKLM\Software\Microsoft\Command Processor" /v "AutoRun" /f
:: reg.exe query  "HKLM\Software\Microsoft\Command Processor" /v "AutoRun"

:: User.
:: reg.exe query  "HKCU\Software\Microsoft\Command Processor" /v "AutoRun"
:: reg.exe delete "HKCU\Software\Microsoft\Command Processor" /v "AutoRun" /f
:: reg.exe query  "HKCU\Software\Microsoft\Command Processor" /v "AutoRun"

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
::                                                                            ::
::                              ENVIRONMENT VARIABLES                         ::
::                                                                            ::
::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::

:: if not defined ProgramFiles(x86) echo 32-bit Windows
:: if not defined ProgramW6432      echo 32-bit Windows

:: C:\Windows\System32\cmd.exe opens a 64-bit Command Prompt inside 64-bit Windows.
:: C:\Windows\SysWOW64\cmd.exe opens a 32-bit Command Prompt inside 64-bit Windows.

:: Prevent Windows from evaluating the variable by using delayed expansion
:: with the "/v:on" flag and using exclamation marks instead of percent signs.

:: Interactive on 64-bit Windows.

:: Environment Variable         %WinDir%\System32\cmd.exe /v:on %WinDir%\SysWOW64\cmd.exe /v:on %WinDir%\System32\cmd.exe /v:on /k      %WinDir%\SysWOW64\cmd.exe /v:on /k
:: ----------------------       ------------------------------- ------------------------------- ----------------------------------      ----------------------------------
:: CmdCmdLine                   C:\WINDOWS\System32\cmd.exe     C:\WINDOWS\SysWOW64\cmd.exe     C:\WINDOWS\System32\cmd.exe             C:\WINDOWS\SysWOW64\cmd.exe
:: ComSpec                      C:\WINDOWS\system32\cmd.exe     C:\WINDOWS\system32\cmd.exe     C:\WINDOWS\system32\cmd.exe             C:\WINDOWS\system32\cmd.exe
:: ProgramFiles                 C:\Program Files                C:\Program Files (x86)          C:\Program Files                        C:\Program Files (x86)
:: ProgramFiles(x86)            C:\Program Files (x86)          C:\Program Files (x86)          C:\Program Files (x86)                  C:\Program Files (x86)
:: ProgramW6432                 C:\Program Files                C:\Program Files                C:\Program Files                        C:\Program Files
:: Processor_ArchiteW6432       -                               AMD64                           -                                       AMD64
:: Processor_Architecture       AMD64                           x86                             AMD64                                   x86
:: %WinDir%\SysNative           Missing                         Present                         Missing                                 Present
:: %WinDir%\SysWOW64            Present                         Present                         Present                                 Present

:: Non-interactive on 64-bit Windows.

:: Environment Variable         C:\Windows\System32\cmd.exe /v:on /c "echo !var!"       C:\Windows\SysWOW64\cmd.exe /v:on /c "echo !var!"
:: ----------------------       -------------------------------------------------       -------------------------------------------------
:: CmdCmdLine                   C:\Windows\System32\cmd.exe                             C:\Windows\SysWOW64\cmd.exe
:: ComSpec                      C:\WINDOWS\system32\cmd.exe                             C:\WINDOWS\system32\cmd.exe
:: ProgramFiles                 C:\Program Files                                        C:\Program Files (x86)
:: ProgramFiles(x86)            C:\Program Files (x86)                                  C:\Program Files (x86)
:: ProgramW6432                 C:\Program Files                                        C:\Program Files
:: Processor_ArchiteW6432       -                                                       AMD64
:: Processor_Architecture       AMD64                                                   x86
:: %WinDir%\SysNative           Missing                                                 Present
:: %WinDir%\SysWOW64            Present                                                 Present

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
::                                                                            ::
::                              MAIN                                          ::
::                                                                            ::
::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::

:: Use variables locally.
:: Enable delayed expansion.
setlocal EnableDelayedExpansion

:: Enable macros, if present.
:: Remove comments (lines starting with #) and empty lines.
if exist "%SystemRoot%\macros.txt" type "%SystemRoot%\macros.txt" | findstr.exe /vric:"^#" | findstr.exe /vric:"^$" > "%Temp%\macros.txt"
if exist "%SystemRoot%\macros.txt" doskey.exe /macrofile="%Temp%\macros.txt"

:: %CMDCMDLINE% expands to the original command line that invoked the Command Processor.
(echo "%CmdCmdLine%") | findstr.exe /i "\/c" > nul
set "Interactive=%ErrorLevel%"'

:: Show only in interactive command prompt.
:: Use Esc character for ANSI color codes.
:: 30=Black, 31=Red, 32=Green, 33=Yellow, 34=Blue, 35=Purple, 36=Cyan, 37=White.
:: EQU/NEQ performs a numeric comparison where possible, for string comparisons use the == comparison operator.
:: Note: The ASCII Esc character (code 27 or 0x1b) is embedded/hardcoded in the following lines.
:: if %Interactive% equ 1 if /i "%PROCESSOR_ARCHITECTURE%" == "x86"   if not defined PROCESSOR_ARCHITEW6432 echo [1;33m32-bit Command Prompt inside 32-bit Windows[1;0m
:: if %Interactive% equ 1 if /i "%PROCESSOR_ARCHITECTURE%" == "x86"   if     defined PROCESSOR_ARCHITEW6432 echo [1;35m32-bit Command Prompt inside 64-bit Windows[1;0m
:: if %Interactive% equ 1 if /i "%PROCESSOR_ARCHITECTURE%" == "AMD64"                                       echo [1;32m64-bit Command Prompt inside 64-bit Windows[1;0m

:: Stop using variables locally to allow prompt to be adjusted.
endlocal

:: 32-bit Windows: 32-bit process: PROCESSOR_ARCHITECTURE=x86,   PROCESSOR_ARCHITEW6432=
:: 64-bit Windows: 32-bit process: PROCESSOR_ARCHITECTURE=x86,   PROCESSOR_ARCHITEW6432=AMD64
:: 64-bit Windows: 64-bit process: PROCESSOR_ARCHITECTURE=AMD64, PROCESSOR_ARCHITEW6432=

:: The $E token represents the ASCII escape character (ASCII code 27) when configuring the prompt variable.
set "Bitness="
if /i "%PROCESSOR_ARCHITECTURE%" == "x86"   if not defined PROCESSOR_ARCHITEW6432 set "Bitness=$E[1;33m32-bit$S"
if /i "%PROCESSOR_ARCHITECTURE%" == "x86"   if     defined PROCESSOR_ARCHITEW6432 set "Bitness=$E[1;35m32-bit$S"
REM if /i "%PROCESSOR_ARCHITECTURE%" == "AMD64"                                       set "Bitness=$E[1;32m64-bit$S"

:: In Windows Terminal the value of the %UserName% environment variable can erroneously
:: be SYSTEM instead of Administrator when elevating to administrator privileges.
call :Env.UserName
REM :: Use %UserProfile% (C:\Users\Administrator) to fix %UserName% variable.
REM :: Note: %variable:*\=% removes everything up to and including the first backslash.
REM set "UserName=%UserProfile%"
REM set "UserName=%UserName:*\=%"
REM set "UserName=%UserName:*\=%"

:: Set color to bright white.
:: Use 3 times $H (backspace, erase previous character), to remove milliseconds from $T (current time).
set "DateTime=$E[1;37m$D$S$T$H$H$H$S"

:: Set color to bright green.
set "Privileges=$E[1;32m[STD]$S"

:: Set prompt to date, time, user name and computer name with current drive and path.
:: Set user name and computer name to bright green.
:: Set current drive and path to bright blue.
:: Set greater-than sign to bright white.
REM set "Prompt=%Bitness%$E[1;37m$D$S$T$H$H$H$S$E[1;32m%UserName%@%ComputerName%$S$E[1;36m$P$E[1;37m$G$E[1;0m$S"
REM set "Prompt=%Privileges%%Bitness%%DateTime%$E[1;32m%UserName%@%ComputerName%$S$E[1;36m$P$E[1;37m$G$E[1;0m$S"
set "Prompt=%Bitness%%DateTime%$E[1;32m%UserName%@%ComputerName%$S%Privileges%$E[1;36m$P$E[1;37m$G$E[1;0m$S"

:: Check for administrative privileges.
call :Win.Privileges.Administrator
if not defined Administrator goto :eof

REM :: Check for built-in Administrator.
REM call :Win.Administrator.Builtin
REM :: Set prompt colors to bright white, bright red, bright blue and bright white.
REM if     defined Builtin set "Prompt=%Bitness%$E[1;37m$D$S$T$H$H$H$S$E[1;31m%UserName%@%ComputerName%$S$E[1;36m$P$E[1;37m$G$E[1;0m$S"
REM :: Set prompt colors to bright white, bright magenta, bright blue and bright white.
REM if not defined Builtin set "Prompt=%Bitness%$E[1;37m$D$S$T$H$H$H$S$E[1;35m%UserName%@%ComputerName%$S$E[1;36m$P$E[1;37m$G$E[1;0m$S"

:: Set color to bright red.
set "Privileges=$E[1;31m[ADM]$S"

:: Set prompt to date, time, user name and computer name with current drive and path.
:: Set user name and computer name to bright red.
:: Set current drive and path to bright blue.
:: Set greater-than sign to bright white.
REM set "Prompt=%Bitness%$E[1;37m$D$S$T$H$H$H$S$E[1;31m%UserName%@%ComputerName%$S$E[1;36m$P$E[1;37m$G$E[1;0m$S"
REM set "Prompt=%Privileges%%Bitness%%DateTime%$E[1;32m%UserName%@%ComputerName%$S$E[1;36m$P$E[1;37m$G$E[1;0m$S"
set "Prompt=%Bitness%%DateTime%$E[1;31m%UserName%@%ComputerName%$S%Privileges%$E[1;36m$P$E[1;37m$G$E[1;0m$S"

:: Check for system privileges.
call :Win.Privileges.System
if not defined System goto :eof

:: Set color to bright red.
set "Privileges=$E[1;31m[SYS]$S"

:: Set prompt to date, time, user name and computer name with current drive and path.
:: Set user name and computer name to bright red.
:: Set current drive and path to bright blue.
:: Set greater-than sign to bright white.
REM set "Prompt=SYS$S%Bitness%$E[1;37m$D$S$T$H$H$H$S$E[1;31m%UserName%@%ComputerName%$S$E[1;36m$P$E[1;37m$G$E[1;0m$S"
REM set "Prompt=%Privileges%%Bitness%%DateTime%$E[1;32m%UserName%@%ComputerName%$S$E[1;36m$P$E[1;37m$G$E[1;0m$S"
set "Prompt=%Bitness%%DateTime%$E[1;31m%UserName%@%ComputerName%$S%Privileges%$E[1;36m$P$E[1;37m$G$E[1;0m$S"

:: Check for trusted installer privileges.
call :Win.Privileges.TrustedInstaller
if not defined TrustedInstaller goto :eof

:: Set color to bright red.
set "Privileges=$E[1;31m[TI]$S"

:: Set prompt to date, time, user name and computer name with current drive and path.
:: Set user name and computer name to bright red.
:: Set current drive and path to bright blue.
:: Set greater-than sign to bright white.
REM set "Prompt=TI$S%Bitness%$E[1;37m$D$S$T$H$H$H$S$E[1;31m%UserName%@%ComputerName%$S$E[1;36m$P$E[1;37m$G$E[1;0m$S"
REM set "Prompt=%Privileges%%Bitness%%DateTime%$E[1;32m%UserName%@%ComputerName%$S$E[1;36m$P$E[1;37m$G$E[1;0m$S"
set "Prompt=%Bitness%%DateTime%$E[1;31m%UserName%@%ComputerName%$S%Privileges%$E[1;36m$P$E[1;37m$G$E[1;0m$S"

:: Undefine temporary variables, to not make it show up in environment variables.
set "Administrator="
set "Bitness="
set "DateTime="
set "Privileges="
REM set "System="
REM set "TrustedInstaller="

:: Change to home directory.
cd %UserProfile%

goto :eof

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
::                                                                            ::
::                              SUBROUTINES                                   ::
::                                                                            ::
::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::

REM :: Function:    Get the file name with extension from the specified string.
REM :: Parameters:  The 1st parameter contains the string.
REM :: Remarks:     %~nx1 expands the %1 parameter to a file name and extension.
REM :: Returns:     The FileName variable.
REM :Dir.FileName
REM   set "FileName=%~nx1"
REM goto :eof

:: Function:    Get the user name.
:: Parameters:  None.
:: Remarks:     In Windows Terminal the value of the %UserName% environment
::              variable can erroneously be SYSTEM instead of Administrator
::              when elevating to administrator privileges.
::              Use %AppData% (C:\Users\<User>\AppData\Roaming) instead.
:: Remarks:     Windows XP does not have an %AppData% environment variable.
:: Returns:     The UserName variable.
:Env.UserName
  :: Microsoft Windows XP 32-bit (RTM/SP1/SP2/SP3).
  ver | findstr.exe /ric:"5.1.2600" > nul && goto :eof
  :: Microsoft Windows XP 64-bit (AMD64/EM64T).
  ver | findstr.exe /ric:"5.2.3790" > nul && goto :eof
  set "UserName=%AppData%"
  :: Remove everything up to and including the first backslash.
  set "UserName=%UserName:*\=%"
  :: Remove everything up to and including the first backslash.
  set "UserName=%UserName:*\=%"
  :: Remove everything after and including the first backslash.
  for /f "tokens=1 delims=\" %%a in ("%UserName%") do @set "UserName=%%a"
goto :eof

REM :: Function:    Get current user name (with dot separated computer/domain suffix).
REM :: Parameters:  None.
REM :: Returns:     The Profile variable.
REM :Env.Users.Profile
REM   setlocal
REM   :: Get current user name (with dot separated computer/domain suffixes).
REM   call :Dir.FileName "%UserProfile%"
REM   endlocal & set "Profile=%FileName%"
REM goto :eof

REM :: Function:    Get current 8.3 user name (with dot separated computer/domain suffix).
REM :: Parameters:  None.
REM :: Returns:     The ShortProfile variable.
REM :Env.Users.ShortProfile
REM   setlocal
REM   :: Get current 8.3 user name (with dot separated computer/domain suffixes).
REM   for %%a in ("%UserProfile%") do @set "ShortProfile=%%~sa"
REM   call :Dir.FileName "%ShortProfile%"
REM   endlocal & set "ShortProfile=%FileName%"
REM goto :eof

REM :: Function:    Check for built-in Administrator.
REM :: Parameters:  None.
REM :: Returns:     The Built-in variable.
REM :Win.Administrator.Builtin
REM   set "Builtin="
REM   setlocal
REM   :: Get current user name (with dot separated computer/domain suffix).
REM   call :Env.Users.Profile
REM   :: Get current 8.3 user name (with dot separated computer/domain suffix).
REM   call :Env.Users.ShortProfile
REM   :: Test if SID matches "S-1-5-21-\d+-\d+-\d+-500" pattern.
REM   set "Key=HKLM\SYSTEM\CurrentControlSet\Control\hivelist"
REM   reg.exe query "%Key%" | findstr.exe /ric:"^.*\\REGISTRY\\USER\\S-1-5-21-[0-9]*-[0-9]*-[0-9]*-500.*REG_SZ.*\\Device\\.*\\%Profile%\\NTUSER.DAT$" > nul && set "Builtin=True"
REM   reg.exe query "%Key%" | findstr.exe /ric:"^.*\\REGISTRY\\USER\\S-1-5-21-[0-9]*-[0-9]*-[0-9]*-500.*REG_SZ.*\\Device\\.*\\%ShortProfile%\\NTUSER.DAT$" > nul && set "Builtin=True"
REM   endlocal & set "Builtin=%Builtin%"
REM goto :eof

:: Function:    Check for administrative privileges.
:: Parameters:  None.
:: Remarks:     Starting with Windows 8, sfc.exe outputs single characters.
:: Returns:     The Administrator variable.
:Win.Privileges.Administrator
  set "Administrator="
  :: Clear error level.
  ver > nul
  :: Redirect error output to standard output, then pipe to findstr.exe command.
  sfc.exe 2>&1 | findstr.exe /ric:"\/.*S.*C.*A.*N.*N.*O.*W" > nul && set "Administrator=True"
goto :eof

:: Function:    Check for system privileges.
:: Parameters:  None.
:: Returns:     The System variable.
:Win.Privileges.System
  set "System="
  echo %UserProfile% | findstr.exe /ric:"systemprofile" > nul && set "System=True"
  REM whoami.exe /groups | findstr.exe /ric:"System Mandatory Level" > nul && set "System=True"
goto :eof

:: Function:    Check for trusted installer privileges.
:: Parameters:  None.
:: Remarks:     Windows XP does not have a trusted installer account.
::              Windows XP does not have a whoami.exe command.
:: Returns:     The TrustedInstaller variable.
:Win.Privileges.TrustedInstaller
  set "TrustedInstaller="
  :: Microsoft Windows XP 32-bit (RTM/SP1/SP2/SP3).
  ver | findstr.exe /ric:"5.1.2600" > nul && goto :eof
  :: Microsoft Windows XP 64-bit (AMD64/EM64T).
  ver | findstr.exe /ric:"5.2.3790" > nul && goto :eof
  whoami.exe /groups | findstr.exe /ric:"S-1-5-80-956008885-3418522649-1831038044-1853292631-2271478464" > nul && set "TrustedInstaller=True"
  REM whoami.exe /groups | findstr.exe /ric:"TrustedInstaller" > nul && set "TrustedInstaller=True"
goto :eof

