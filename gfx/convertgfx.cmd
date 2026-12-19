@echo off
cd /d "%~dp0"
"%~dp0amigeconv.exe" -f bitplane -d 8 Space6.png space6.raw
"%~dp0amigeconv.exe" -f palette -p pal8 -c 256 -x Space6.png space.pal
rem t1wave.png comes from the video: python tools\mpg2strip.py gfx\t1.mpg 241 259 2 gfx\t1wave.png
"%~dp0amigeconv.exe" -f bitplane -d 8 t1wave.png t1wave.raw
"%~dp0amigeconv.exe" -f palette -p pal8 -c 256 -x t1wave.png t1wave.pal
rem t1horns.png comes from the video: python tools\mpg2strip.py gfx\t1.mpg 327 343 2 gfx\t1horns.png
"%~dp0amigeconv.exe" -f bitplane -d 8 t1horns.png t1horns.raw
"%~dp0amigeconv.exe" -f palette -p pal8 -c 256 -x t1horns.png t1horns.pal
