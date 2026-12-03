@echo off
rem Run from any directory: the script changes to the project root.
cd /d "%~dp0\.."
set "MODELSIM_DIR=C:\altera\13.0\modelsim_ase\win32aloem"
if not exist "%MODELSIM_DIR%\vsim.exe" set "MODELSIM_DIR="
if defined MODELSIM_DIR set "PATH=%MODELSIM_DIR%;%PATH%"
vsim -c -do scripts/run.do
