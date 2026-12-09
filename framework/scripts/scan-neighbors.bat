@echo off
REM Windows wrapper for scan-neighbors.sh
REM This script calls the bash script via Git Bash
REM Usage: scan-neighbors.bat <phase> <current-ticket-id> [branch-pattern] [output-file]

bash "%~dp0scan-neighbors.sh" %*
