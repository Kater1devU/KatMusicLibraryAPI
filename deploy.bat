@echo off
setlocal

cd /d "%~dp0"

echo =====================================
echo       MUSIC API DEPLOYMENT
echo =====================================

echo.
echo [1/3] Pulling latest Docker image...
docker compose pull

if errorlevel 1 goto failed

echo.
echo [2/3] Deploying container...
docker compose up -d

if errorlevel 1 goto failed

echo.
echo [3/3] Checking API health...

set RETRY=0

:healthcheck
curl --fail --silent http://localhost:8080/api/songs >nul

if not errorlevel 1 goto success

set /a RETRY+=1

if %RETRY% GEQ 10 goto failed

echo API is starting... retry %RETRY%/10
timeout /t 2 /nobreak >nul
goto healthcheck

:success
echo.
echo =====================================
echo       DEPLOYMENT SUCCESS!
echo =====================================
echo API is available at:
echo http://localhost:8080/api/songs
echo.
exit /b 0

:failed
echo.
echo =====================================
echo       DEPLOYMENT FAILED!
echo =====================================
echo Please check Docker logs.
docker compose logs --tail=50
exit /b 1