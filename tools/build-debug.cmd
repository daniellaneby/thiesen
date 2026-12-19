@echo off
rem Restore the boot binary to the uncompressed debug build.
rem Ensure the boot directory exists, then write the startup-sequence.
if not exist "uae\dh0\s" mkdir "uae\dh0\s"
rem Written with no trailing CR/LF to match AmigaDOS expectations.
<nul set /p "=SYS:debug"> uae\dh0\s\startup-sequence
exit /b 0
