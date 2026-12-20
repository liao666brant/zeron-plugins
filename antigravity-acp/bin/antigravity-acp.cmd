@echo off
setlocal
node "%~dp0antigravity-acp.mjs" %*
exit /b %errorlevel%
