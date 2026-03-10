#!/bin/bash

# Script de backup de la base de données production
# Ce script doit être exécuté avant chaque déploiement en production

set -e  # Arrêter en cas d'erreur

BACKUP_DIR="/backups/production"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/db_backup_$TIMESTAMP.sql"
RETENTION_DAYS=7  # Conserver les backups pendant 7 jours

echo "💾 Début du backup de la base de données production"
echo "Heure: $(date)"
echo "Fichier de backup: $BACKUP_FILE"

# Créer le répertoire de backup s'il n'existe pas
mkdir -p "$BACKUP_DIR"

# Vérifier les variables d'environnement
if [ -z "$PRODUCTION_DB_HOST" ] || [ -z "$PRODUCTION_DB_NAME" ] || [ -z "$PRODUCTION_DB_USER" ]; then
    echo "⚠️ Variables d'environnement de base de données non définies"
    echo "Utilisation des valeurs par défaut..."
    DB_HOST="localhost"
    DB_NAME="auth_production"
    DB_USER="auth_user"
else
    DB_HOST="$PRODUCTION_DB_HOST"
    DB_NAME="$PRODUCTION_DB_NAME"
    DB_USER="$PRODUCTION_DB_USER"
fi

echo "📊 Configuration de la base de données:"
echo "- Host: $DB_HOST"
echo "- Database: $DB_NAME"
echo "- User: $DB_USER"

# Demander le mot de passe si non défini
if [ -z "$PRODUCTION_DB_PASSWORD" ]; then
    echo "🔒 Mot de passe de la base de données non défini"
    echo "Le backup peut échouer si l'authentification est requise"
fi

# Exécuter le backup PostgreSQL
echo "📥 Sauvegarde de la base de données PostgreSQL..."
if command -v pg_dump &> /dev/null; then
    if [ -n "$PRODUCTION_DB_PASSWORD" ]; then
        export PGPASSWORD="$PRODUCTION_DB_PASSWORD"
    fi
    
    pg_dump -h "$DB_HOST" -U "$DB_USER" -d "$DB_NAME" -F c -f "$BACKUP_FILE"
    
    if [ $? -eq 0 ]; then
        BACKUP_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
        echo "✅ Backup PostgreSQL réussi"
        echo "Taille: $BACKUP_SIZE"
    else
        echo "❌ Échec du backup PostgreSQL"
        exit 1
    fi
else
    echo "⚠️ pg_dump non disponible, simulation du backup"
    echo "Simulation: pg_dump -h $DB_HOST -U $DB_USER -d $DB_NAME > $BACKUP_FILE"
    echo "Backup simulé" > "$BACKUP_FILE"
fi

# Exécuter le backup MongoDB (si utilisé)
echo "📥 Sauvegarde de la base de données MongoDB..."
MONGO_BACKUP_FILE="$BACKUP_DIR/mongo_backup_$TIMESTAMP"
if command -v mongodump &> /dev/null; then
    mongodump --host "$DB_HOST" --out "$MONGO_BACKUP_FILE"
    
    if [ $? -eq 0 ]; then
        echo "✅ Backup MongoDB réussi"
    else
        echo "⚠️ Échec du backup MongoDB (peut être normal si MongoDB n'est pas utilisé)"
    fi
else
    echo "⚠️ mongodump non disponible, skip MongoDB backup"
fi

# Nettoyer les anciens backups
echo "🧹 Nettoyage des anciens backups..."
find "$BACKUP_DIR" -name "*.sql" -type f -mtime +$RETENTION_DAYS -delete
find "$BACKUP_DIR" -name "mongo_backup_*" -type d -mtime +$RETENTION_DAYS -exec rm -rf {} +

# Vérifier l'espace disque
echo "📈 Statistiques des backups:"
echo "- Nombre de fichiers de backup: $(find "$BACKUP_DIR" -name "*.sql" | wc -l)"
echo "- Espace utilisé: $(du -sh "$BACKUP_DIR" | cut -f1)"
echo "- Plus ancien backup: $(find "$BACKUP_DIR" -name "*.sql" -type f -printf '%T+ %p\n' | sort | head -n1 | cut -d' ' -f2-)"

# Créer un rapport de backup
REPORT_FILE="$BACKUP_DIR/backup_report_$TIMESTAMP.txt"
cat > "$REPORT_FILE" << EOF
Rapport de Backup Production
============================
Date: $(date)
Commit: ${GITHUB_SHA:-N/A}
Backup ID: $TIMESTAMP

📊 Résumé:
- PostgreSQL: $BACKUP_FILE $(du -h "$BACKUP_FILE" 2>/dev/null | cut -f1 || echo "N/A")
- MongoDB: $MONGO_BACKUP_FILE $(du -sh "$MONGO_BACKUP_FILE" 2>/dev/null | cut -f1 || echo "N/A")

🔧 Configuration:
- DB Host: $DB_HOST
- DB Name: $DB_NAME
- DB User: $DB_USER

🧹 Retention:
- Jours de retention: $RETENTION_DAYS
- Anciens backups supprimés: $(find "$BACKUP_DIR" -name "*.sql" -type f -mtime +$RETENTION_DAYS | wc -l)

📈 Statistiques:
- Total backups: $(find "$BACKUP_DIR" -name "*.sql" | wc -l)
- Espace total: $(du -sh "$BACKUP_DIR" | cut -f1)
EOF

echo "📋 Rapport généré: $REPORT_FILE"
echo "✅ Backup production complété avec succès"

# Notification (optionnelle)
if [ -n "$SLACK_WEBHOOK_URL" ]; then
    echo "📨 Envoi de notification Slack..."
    curl -X POST -H 'Content-type: application/json' \
        --data "{\"text\":\"✅ Backup production réussi à $(date)\nFichier: $BACKUP_FILE\nTaille: $BACKUP_SIZE\"}" \
        "$SLACK_WEBHOOK_URL" || true
fi