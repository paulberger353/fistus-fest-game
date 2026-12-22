@echo off
rem Nur zum Testen auf PCs und virtuellen Maschinen ohne Grafikkarte
cd /d "%~dp0"
start "" FistusFest.exe --rendering-method gl_compatibility
