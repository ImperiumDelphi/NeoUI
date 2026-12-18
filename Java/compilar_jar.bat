@echo off
setlocal
echo Compilando classes Java NeoUI...

SET JAVABIN=
if exist "C:\Program Files\Eclipse Adoptium\jdk-17*\bin\javac.exe" (
  for /d %%D in ("C:\Program Files\Eclipse Adoptium\jdk-17*") do SET JAVABIN=%%D\bin
)
if "%JAVABIN%"=="" if exist "C:\Program Files\AdoptOpenJDK\jdk-8.0.242.08-hotspot\bin\javac.exe" (
  SET JAVABIN=C:\Program Files\AdoptOpenJDK\jdk-8.0.242.08-hotspot\bin
)
if "%JAVABIN%"=="" (
  where javac >nul 2>&1 && SET JAVABIN=
)

SET ANDROIDJAR=
for /d %%D in ("C:\Users\Public\Documents\Embarcadero\Studio\*\CatalogRepository\AndroidSDK-*\platforms\android-*\android.jar") do (
  SET ANDROIDJAR=%%D
)

if "%ANDROIDJAR%"=="" (
  echo ERRO: android.jar nao encontrado.
  exit /b 1
)

echo Usando android.jar:
echo   %ANDROIDJAR%

if not "%JAVABIN%"=="" (
  SET PATH=%JAVABIN%;%PATH%
)

javac -cp "%ANDROIDJAR%" -d . NeoUIBiometricsCallback.java
if errorlevel 1 exit /b 1
javac -cp "%ANDROIDJAR%" -d . NeoUINetworkCallback.java
if errorlevel 1 exit /b 1

jar cvf NeoUIBiometrics.jar com\imperium\neoui\biometrics\*.class
jar cvf NeoUIInternet.jar com\imperium\neoui\internet\*.class
copy /Y NeoUIBiometrics.jar ..\Jars\NeoUIBiometrics.jar
copy /Y NeoUIInternet.jar ..\Jars\NeoUIInternet.jar

echo.
echo Pronto: Jars\NeoUIBiometrics.jar e Jars\NeoUIInternet.jar
endlocal
