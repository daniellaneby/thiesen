@echo off
cd /d "%~dp0"
.\amigeconv.exe -f bitplane -d 8 Space6.png space6.raw
.\amigeconv.exe -f palette -p pal8 -c 256 -x Space6.png space.pal
.\amigeconv.exe -f bitplane -d 8 t1wave.png t1wave.raw
.\amigeconv.exe -f palette -p pal8 -c 256 -x t1wave.png t1wave.pal
.\amigeconv.exe -f bitplane -d 8 t1horns.png t1horns.raw
.\amigeconv.exe -f palette -p pal8 -c 256 -x t1horns.png t1horns.pal
.\amigeconv.exe -f bitplane -d 1 AMIGAROM.png amigarom.raw
.\amigeconv.exe -f bitplane -d 3 -l heart-16x16.png heart.raw
.\amigeconv.exe -f bitplane -d 3 -m -l heart-16x16.png heart.mask
