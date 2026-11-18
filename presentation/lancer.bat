@echo off
rem Sert le dossier presentation/ en local (le micro ne marche pas en file://)
rem puis ouvre le deck dans Chrome. Fermer cette fenetre arrete le serveur.
cd /d "%~dp0"
start "" chrome "http://localhost:8000/"
python -m http.server 8000
