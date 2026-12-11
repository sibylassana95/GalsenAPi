#!/bin/bash
# Pivot — script de déploiement pour galsenapi.lassanasiby.com
# Placé dans deploy/cpanel_deploy.sh du dépôt. Lancé par cPanel via .cpanel.yml.
set -e

REPO="/home/mivo8940/repositories/galsenapi"
SRC="$REPO/"                       # sous-dossier Django dans le dépôt (vide = racine)
APP_DIR="/home/mivo8940/galsenapi"   # dossier de l'app dans « Setup Python App »
VENV="/home/mivo8940/virtualenv/galsenapi/3.12/bin/activate"
MEDIA_SRC="media"                      # dossier des médias dans le dépôt (vide = aucun)

echo "== [$(date '+%F %T')] Déploiement de galsenapi.lassanasiby.com"
cd "$REPO" && echo "Commit : $(git log -1 --pretty='%h %s')"

# PIVOT_RETOUR : retour arrière demandé par Pivot. Le fichier contient un commit ;
# on déploie ce commit (extrait dans un dossier temporaire) sans toucher à la branche du dépôt.
RETOUR_FILE="/home/mivo8940/.pivot_retour_galsenapi"
REF=""
[ -f "$RETOUR_FILE" ] && REF=$(tr -cd '0-9a-f' < "$RETOUR_FILE" | cut -c1-40)
[ -f "$RETOUR_FILE" ] && : > "$RETOUR_FILE"   # vidé (pas supprimé) : le prochain déploiement sera normal
if [ -n "$REF" ]; then
  echo "== Retour arrière vers le commit $REF : $(git log -1 --pretty='%h %s' "$REF")"
  EXTRAIT=$(mktemp -d)
  git archive "$REF" | tar -x -C "$EXTRAIT"
  SRC="$EXTRAIT/"
fi

echo "== Copie du code vers $APP_DIR"
# Jamais écrasés : secrets, médias, base locale, logs, fichiers Passenger
EXCLUDES=(.git .cpanel.yml deploy .env media staticfiles static_root db.sqlite3 tmp stderr.log passenger_wsgi.py .htaccess public)
if command -v rsync >/dev/null 2>&1; then
  ARGS=()
  for e in "${EXCLUDES[@]}"; do ARGS+=(--exclude "$e"); done
  # Les médias du dépôt ne vont pas dans l'app mais dans MEDIA_ROOT (voir plus bas).
  # "/" = seulement à la racine : static/images, etc. restent copiés avec le code.
  [ -n "$MEDIA_SRC" ] && ARGS+=(--exclude "/$MEDIA_SRC")
  # static/ du dépôt est COPIÉ : c'est la source de STATICFILES_DIRS que collectstatic
  # rassemble ensuite dans le dossier du domaine (l'exclure = site sans CSS).
  # -rlt et pas -a : on ne recopie PAS les droits du clone cPanel (dossier en 0700),
  # sinon Apache/Passenger ne peut plus lire l'app (erreur 500 « Permission denied »).
  rsync -rlt "${ARGS[@]}" "$SRC/" "$APP_DIR/"
else
  TAR_EX=$(printf -- '--exclude=./%s ' "${EXCLUDES[@]}")
  [ -n "$MEDIA_SRC" ] && TAR_EX="$TAR_EX --exclude=./$MEDIA_SRC"
  tar -C "$SRC" $TAR_EX -cf - . | tar -C "$APP_DIR" --no-same-permissions -xf -
fi
# Garde-fou : le dossier de l'app doit rester lisible par Apache/Passenger
chmod 755 "$APP_DIR"

echo "== Environnement Python"
source "$VENV"
cd "$APP_DIR"

# Mêmes réglages que le site en ligne : module de settings lu dans passenger_wsgi.py
# (ex. coterya : manage.py -> development, mais le site tourne en production)
SETTINGS=$(sed -nE "s/.*DJANGO_SETTINGS_MODULE[^,]*, *.([A-Za-z0-9_.]+).*/\1/p" passenger_wsgi.py 2>/dev/null | head -1)
if [ -n "$SETTINGS" ]; then
  export DJANGO_SETTINGS_MODULE="$SETTINGS"
  echo "Settings : $SETTINGS"
fi

if [ -f requirements.txt ]; then
  echo "== pip install"
  pip install -q -r requirements.txt
fi

echo "== migrate"
python manage.py migrate --noinput

echo "== collectstatic"
# STATIC_ROOT doit être /home/<user>/<domaine>/static (dossier du domaine, hors de l'app)
echo "STATIC_ROOT : $(python manage.py shell -c 'from django.conf import settings; print("@@STATIC_ROOT@@" + str(settings.STATIC_ROOT))' 2>/dev/null | grep '^@@STATIC_ROOT@@' | tail -1 | sed 's/^@@STATIC_ROOT@@//')"
python manage.py collectstatic --noinput -v 0 || echo "⚠ collectstatic a échoué : le site risque de s'afficher sans CSS"

if [ -n "$MEDIA_SRC" ] && [ -d "$SRC/$MEDIA_SRC" ]; then
  echo "== Médias du dépôt ($MEDIA_SRC) : ajout seul, rien n'est remplacé ni supprimé"
  # Destination = MEDIA_ROOT réel de Django (en général /home/<user>/<domaine>/<media>)
  MEDIA_ROOT=$(python manage.py shell -c 'from django.conf import settings; print(settings.MEDIA_ROOT)' 2>/dev/null | tail -1)
  case "$MEDIA_ROOT" in
    /home/*/?*)
      echo "MEDIA_ROOT : $MEDIA_ROOT"
      mkdir -p "$MEDIA_ROOT"
      if command -v rsync >/dev/null 2>&1; then
        rsync -rlt --ignore-existing "$SRC/$MEDIA_SRC/" "$MEDIA_ROOT/"
      else
        cp -Rn "$SRC/$MEDIA_SRC/." "$MEDIA_ROOT/"
      fi ;;
    *) echo "⚠ MEDIA_ROOT inattendu (« $MEDIA_ROOT ») : médias non copiés" ;;
  esac
fi

echo "== Redémarrage Passenger"
mkdir -p tmp && touch tmp/restart.txt
echo "== Terminé ✔"
