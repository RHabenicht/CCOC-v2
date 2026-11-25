@echo off
del ..\ccoc.exe
dcc32 ccoc.dpr -b
rem rename ..\ccoc.exe ccoc-%1-xmlpartner.exe
pause