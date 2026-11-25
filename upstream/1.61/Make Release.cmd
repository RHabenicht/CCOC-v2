@echo off
cd Source
Call "Build - XMLPartner.cmd"
cd ..
Call "E:\Carmi's stuff\Upx\upx-best.bat" ccoc.exe
"c:\Program Files\7-zip\7z.exe" a -mx -tzip ccoc.zip *.txt *.xml *.cmd ccoc.exe Transformations\*.*

call "Make Source.cmd"