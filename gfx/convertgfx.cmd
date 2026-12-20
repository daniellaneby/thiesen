@echo off
cd /d "%~dp0"
.\amigeconv.exe -f bitplane -d 8 Space6.png space6.raw
.\amigeconv.exe -f palette -p pal8 -c 256 -x Space6.png space.pal
.\amigeconv.exe -f bitplane -d 6 t1wave.png t1wave.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t1wave.png t1wave.pal
.\amigeconv.exe -f bitplane -d 6 t1horns.png t1horns.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t1horns.png t1horns.pal
.\amigeconv.exe -f bitplane -d 1 AMIGAROM.png amigarom.raw
.\amigeconv.exe -f bitplane -d 3 -l heart-16x16.png heart.raw
.\amigeconv.exe -f bitplane -d 3 -m -l heart-16x16.png heart.mask
.\amigeconv.exe -f bitplane -d 6 t1finger.png t1finger.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t1finger.png t1finger.pal
.\amigeconv.exe -f bitplane -d 6 t1veyes.png t1veyes.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t1veyes.png t1veyes.pal
.\amigeconv.exe -f bitplane -d 6 t1claw.png t1claw.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t1claw.png t1claw.pal
.\amigeconv.exe -f bitplane -d 6 t1claw2.png t1claw2.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t1claw2.png t1claw2.pal
.\amigeconv.exe -f bitplane -d 6 t1point.png t1point.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t1point.png t1point.pal
.\amigeconv.exe -f bitplane -d 6 t1peace.png t1peace.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t1peace.png t1peace.pal
.\amigeconv.exe -f bitplane -d 6 t1lunge.png t1lunge.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t1lunge.png t1lunge.pal
.\amigeconv.exe -f bitplane -d 6 t1eye.png t1eye.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t1eye.png t1eye.pal
.\amigeconv.exe -f bitplane -d 6 t1grin.png t1grin.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t1grin.png t1grin.pal
.\amigeconv.exe -f bitplane -d 6 t1tongue.png t1tongue.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t1tongue.png t1tongue.pal
.\amigeconv.exe -f bitplane -d 6 t2tongue.png t2tongue.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t2tongue.png t2tongue.pal
.\amigeconv.exe -f bitplane -d 6 t2jazz.png t2jazz.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t2jazz.png t2jazz.pal
.\amigeconv.exe -f bitplane -d 6 t2spread.png t2spread.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t2spread.png t2spread.pal
.\amigeconv.exe -f bitplane -d 6 t2arm.png t2arm.raw
.\amigeconv.exe -f palette -p pal8 -c 64 -x t2arm.png t2arm.pal
rem kfc.iff is 7 bitplanes / 128 colours; kfc_idx.png is an indexed PNG made from it (amigeconv cannot read the IFF or an RGBA PNG)
.\amigeconv.exe -f bitplane -d 7 kfc_idx.png kfc.raw
.\amigeconv.exe -f palette -p pal8 -c 128 -x kfc_idx.png kfc.pal
rem amiga1.iff is 5 bitplanes / 32 colours; amiga1.png is an indexed PNG made from it (colour index = IFF colour index, 1-20 are the letters)
.\amigeconv.exe -f bitplane -d 5 amiga1.png amiga1.raw
rem lag.iff is 5 bitplanes / 32 colours; lag.png is an indexed PNG made from it (colour index = IFF colour index, 1-19 are the letters)
.\amigeconv.exe -f bitplane -d 5 lag.png lag.raw
