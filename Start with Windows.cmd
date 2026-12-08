@echo off
setlocal
pushd "%~dp0" || exit /b 1
set "SAKA_ROOT=%CD%"
echo SMSL M300 Keep Alive - start at sign-in for this Windows account
choice /c EDC /n /m "[E]nable, [D]isable, or [C]ancel? "
if errorlevel 4 goto failed
if errorlevel 3 goto done
if errorlevel 2 goto disable
if not errorlevel 1 goto done

call Start.cmd --setup-only
if errorlevel 1 goto failed
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $root=$env:SAKA_ROOT; $path=Join-Path ([Environment]::GetFolderPath('Startup')) 'SMSL M300 Keep Alive.lnk'; $link=(New-Object -ComObject WScript.Shell).CreateShortcut($path); $link.TargetPath=Join-Path $root '.venv\Scripts\python.exe'; $link.Arguments=[char]34 + (Join-Path $root 'SAKA_V5.py') + [char]34; $link.WorkingDirectory=$root; $link.WindowStyle=7; $link.Save()"
if errorlevel 1 goto failed
echo Enabled. Playback will start minimized the next time you sign in.
goto confirm

:disable
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $path=Join-Path ([Environment]::GetFolderPath('Startup')) 'SMSL M300 Keep Alive.lnk'; if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path }"
if errorlevel 1 goto failed
echo Disabled for future sign-ins.

:confirm
pause
:done
popd
exit /b 0

:failed
echo Could not update the sign-in setting.
pause
popd
exit /b 1
