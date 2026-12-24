@echo off
setlocal
title Build AutoPause

echo.
echo ==========================================
echo        AutoPause - Fabric 26.3
echo ==========================================
echo.

REM Prefer the installed Eclipse Adoptium JDK 25 over Oracle Java 8.
set "JDK_FOUND="
for /d %%D in ("%LOCALAPPDATA%\Programs\Eclipse Adoptium\jdk-25*") do (
    if exist "%%~fD\bin\java.exe" (
        set "JAVA_HOME=%%~fD"
        set "JDK_FOUND=1"
    )
)

if defined JDK_FOUND (
    set "PATH=%JAVA_HOME%\bin;%PATH%"
    echo Using Java: %JAVA_HOME%
) else (
    echo WARNING: Could not auto-detect Adoptium JDK 25.
    echo Using the Java currently on PATH.
)

where java
java -version
echo.

set "GRADLE_VERSION=9.7.1"
set "GRADLE_HOME=%USERPROFILE%\.autopause-gradle\gradle-%GRADLE_VERSION%"
set "GRADLE_ZIP=%TEMP%\gradle-%GRADLE_VERSION%-bin.zip"

if not exist "%GRADLE_HOME%\bin\gradle.bat" (
    if not exist "%USERPROFILE%\.autopause-gradle" mkdir "%USERPROFILE%\.autopause-gradle"
    echo Downloading Gradle %GRADLE_VERSION%...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; Invoke-WebRequest 'https://services.gradle.org/distributions/gradle-%GRADLE_VERSION%-bin.zip' -OutFile '%GRADLE_ZIP%'; Expand-Archive -LiteralPath '%GRADLE_ZIP%' -DestinationPath '%USERPROFILE%\.autopause-gradle' -Force"
    if errorlevel 1 (
        echo ERROR: Could not download Gradle.
        pause
        exit /b 1
    )
    del "%GRADLE_ZIP%" >nul 2>nul
)

echo.
echo Building AutoPause...
call "%GRADLE_HOME%\bin\gradle.bat" build --no-daemon
if errorlevel 1 (
    echo.
    echo BUILD FAILED. Copy the error text above and send it to ChatGPT.
    pause
    exit /b 1
)

echo.
echo ==========================================
echo BUILD SUCCESSFUL!
echo Your mod is in: build\libs\
echo Copy autopause-1.0.0.jar into your Minecraft mods folder.
echo ==========================================
pause
