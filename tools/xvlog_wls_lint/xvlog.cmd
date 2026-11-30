@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0xvlog_wls_lint.ps1" %*
exit /b %ERRORLEVEL%