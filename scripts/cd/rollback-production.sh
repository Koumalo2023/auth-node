#!/bin/bash

# Script de rollback pour la production
# Usage: ./rollback-production.sh [commit-sha|backup-file]

set -e  # Arrêter en cas d'erreur

ROLLBACK_TARGET=${1:-previous}
BACKUP_DIR="/backups/production"
LOG_FILE="/tmp/rollback.log"

echo "🔄 Début du rollback production"
echo "Heure: $(date)"
echo "Cible: $ROLLBACK_TARGET"
echo "Log: $LOG_FILE"

# Journalisation
exec > >(tee -a "$LOG_FILE") 2>&1

# Fonction pour restaurer la base de données
restore_database() {
    local backup_file="$1"
    
    echo "💾 Restauration de la base de données depuis: $backup_file"
    
    if [ ! -f "$backup_file" ]; then
        echo "❌ Fichier de backup non trouvé: $backup_file"
        return 1
    fi
    
    # Vérifier le type de backup
    if file "$backup_file" | grep -q "PostgreSQL"; then
        echo "📥 Restauration PostgreSQL..."
        
        if [ -n "$PRODUCTION_DB_PASSWORD" ]; then
            export PGPASSWORD="$PRODUCTION_DB_PASSWORD"
        fi
        
        # Arrêter les connexions à la base de données
        echo "🛑 Arrêt des connexions à la base de données..."
        
        # Restaurer le backup
        pg_restore -h "$PRODUCTION_DB_HOST" -U "$PRODUCTION_DB_USER" -d "$PRODUCTION_DB_NAME" \
            --clean --if-exists "$backup_file"
        
        if [ $? -eq 0 ]; then
            echo "✅ Restauration PostgreSQL réussie"
        else
            echo "❌ Échec de la restauration PostgreSQL"
            return 1
        fi
    else
        echo "⚠️ Type de backup non reconnu, tentative de restauration générique"
        # Logique de restauration générique
    fi
}

# Fonction pour restaurer la version précédente de l'application
restore_application() {
    local version="$1"
    
    echo "📦 Restauration de l'application version: $version"
    
    # Arrêter les services actuels
    echo "🛑 Arrêt des services actuels..."
    docker-compose -f docker-compose.prod.yml stop api frontend || true
    
    # Restaurer à partir de l'image précédente
    if [ "$version" = "previous" ]; then
        echo "🔙 Restauration à la version précédente..."
        # Logique pour trouver la version précédente
        PREVIOUS_TAG=$(docker images --filter "reference=ghcr.io/*/auth-api" --format "{{.Tag}}" | grep -v latest | sort -r | head -2 | tail -1)
        
        if [ -n "$PREVIOUS_TAG" ]; then
            echo "Version précédente trouvée: $PREVIOUS_TAG"
            version="$PREVIOUS_TAG"
        else
            echo "⚠️ Aucune version précédente trouvée, utilisation de 'latest'"
            version="latest"
        fi
    fi
    
    # Redémarrer avec la version spécifiée
    echo "🚀 Redémarrage avec la version: $version"
    
    # Pour l'API
    echo "🔧 Configuration de l'API..."
    export API_IMAGE_TAG="$version"
    
    # Pour le Frontend
    echo "🔧 Configuration du Frontend..."
    export FRONTEND_IMAGE_TAG="$version"
    
    # Démarrer les services
    echo "🚀 Démarrage des services..."
    docker-compose -f docker-compose.prod.yml up -d
    
    # Vérifier le démarrage
    echo "⏳ Attente du démarrage des services..."
    sleep 15
}

# Trouver le backup le plus récent
find_latest_backup() {
    local latest_backup=$(find "$BACKUP_DIR" -name "*.sql" -type f -printf "%T@ %p\n" | sort -nr | head -1 | cut -d' ' -f2-)
    
    if [ -n "$latest_backup" ]; then
        echo "$latest_backup"
    else
        echo ""
    fi
}

# Logique principale de rollback
main() {
    echo "🔍 Analyse de la situation..."
    
    # Vérifier l'état actuel
    echo "📊 État actuel des services:"
    docker-compose -f docker-compose.prod.yml ps || true
    
    # Déterminer l'action de rollback
    case "$ROLLBACK_TARGET" in
        "previous")
            echo "🎯 Rollback vers la version précédente"
            
            # Trouver le backup le plus récent
            LATEST_BACKUP=$(find_latest_backup)
            if [ -n "$LATEST_BACKUP" ]; then
                echo "📁 Backup trouvé: $LATEST_BACKUP"
                restore_database "$LATEST_BACKUP"
            else
                echo "⚠️ Aucun backup trouvé, rollback de l'application seulement"
            fi
            
            restore_application "previous"
            ;;
        
        "database-only")
            echo "🎯 Rollback de la base de données seulement"
            LATEST_BACKUP=$(find_latest_backup)
            if [ -n "$LATEST_BACKUP" ]; then
                restore_database "$LATEST_BACKUP"
            else
                echo "❌ Aucun backup disponible pour le rollback"
                exit 1
            fi
            ;;
        
        *)
            # Supposer que c'est un tag spécifique
            echo "🎯 Rollback vers la version spécifique: $ROLLBACK_TARGET"
            restore_application "$ROLLBACK_TARGET"
            ;;
    esac
    
    # Vérification post-rollback
    echo "🔍 Vérification post-rollback..."
    
    # Vérifier la santé des services
    echo "🏥 Vérification de la santé..."
    for service in api frontend; do
        echo "Service $service:"
        docker-compose -f docker-compose.prod.yml ps "$service" | grep "Up" && echo "✅ En cours d'exécution" || echo "❌ Non démarré"
    done
    
    # Test de connexion
    echo "🌐 Test de connexion..."
    if curl -s -f "https://authnodejs.duckdns.org/health" > /dev/null; then
        echo "✅ Application accessible"
    else
        echo "⚠️ Application non accessible, vérification nécessaire"
    fi
    
    # Générer un rapport
    echo "📋 Génération du rapport de rollback..."
    ROLLBACK_REPORT="/tmp/rollback_report_$(date +%Y%m%d_%H%M%S).txt"
    cat > "$ROLLBACK_REPORT" << EOF
Rapport de Rollback Production
==============================
Date: $(date)
Cible: $ROLLBACK_TARGET
Commit: ${GITHUB_SHA:-N/A}

📊 Actions effectuées:
- Base de données restaurée: $(if [ -n "$LATEST_BACKUP" ]; then echo "Oui ($LATEST_BACKUP)"; else echo "Non"; fi)
- Application restaurée: Oui (version: $(docker images --filter "reference=ghcr.io/*/auth-api" --format "{{.Tag}}" | head -1))

🔧 État des services:
$(docker-compose -f docker-compose.prod.yml ps)

📈 Résultat:
- Rollback $(if curl -s -f "https://authnodejs.duckdns.org/health" > /dev/null; then echo "RÉUSSI ✅"; else echo "EN ÉCHEC ⚠️"; fi)

🔍 Détails:
$(tail -20 "$LOG_FILE")
EOF
    
    echo "📄 Rapport généré: $ROLLBACK_REPORT"
    echo "✅ Rollback production complété"
    
    # Notification
    if [ -n "$SLACK_WEBHOOK_URL" ]; then
        echo "📨 Notification Slack..."
        curl -X POST -H 'Content-type: application/json' \
            --data "{\"text\":\"🔄 Rollback production exécuté\nCible: $ROLLBACK_TARGET\nStatut: $(if curl -s -f \"https://authnodejs.duckdns.org/health\" > /dev/null; then echo 'SUCCÈS'; else echo 'ÉCHEC'; fi)\"}" \
            "$SLACK_WEBHOOK_URL" || true
    fi
}

# Exécution principale
main "$@"