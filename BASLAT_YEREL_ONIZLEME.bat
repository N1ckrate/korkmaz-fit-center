@echo off
title Korkmaz Fit Center - Yerel Web Onizleme
echo ========================================================
echo   Korkmaz Fit Center - Yerel Web Onizleme Baslatiliyor
echo   Adres: http://localhost:8080
echo   Kapatmak icin bu pencereyi kapatabilirsiniz.
echo ========================================================
start "" http://localhost:8080
python -m http.server 8080 --directory build\web
pause
