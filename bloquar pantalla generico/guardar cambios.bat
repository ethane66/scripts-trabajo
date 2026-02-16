@echo off
title Compilador de Bloqueo de Pantalla
echo [1/3] Compilando LockScreen.java...
javac LockScreen.java

if %errorlevel% neq 0 (
    echo.
    echo ERROR: No se pudo compilar el codigo. Revisa si hay errores de sintaxis.
    pause
    exit /b
)

echo [2/3] Creando archivo ejecutable BloqueoPantalla.jar...
:: Cambiamos SeguridadMadrid.jar por BloqueoPantalla.jar
"C:\Program Files\Java\jdk-21\bin\jar.exe" cvfe BloqueoPantalla.jar LockScreen *.class

echo [3/3] Limpiando archivos temporales (.class)...
del *.class

echo.
echo ==========================================
echo   PROCESO TERMINADO CON EXITO
echo   El archivo BloqueoPantalla.jar esta listo.
echo ==========================================
pause