@echo off
cd /d "%~dp0"
"%~dp0amigeconv.exe" -f bitplane -d 8 Space6.png space6.raw
"%~dp0amigeconv.exe" -f palette -p pal8 -c 256 -x Space6.png space.pal
