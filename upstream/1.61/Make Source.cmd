REM COMPILING SOURCE
del ccoc-source.zip
cd Source
del *.dcu
del *.~*
cd ..
"c:\Program Files\7-zip\7z.exe" a -mx -tzip ccoc-source.zip Source\*.* *.xml *.cmd pics\*.* lib\readme.txt *.txt
pause