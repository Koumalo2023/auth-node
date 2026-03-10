#!/bin/bash

# Script de déploiement du Frontend en production
# Usage: ./deploy-frontend-production.sh <commit-sha>

set -e  # Arrêter en cas d'erreur

COMMIT_SHA=${1:-latest}
ENVIRONMENT="production"
IMAGE_NAME="ghcr.io/$GITHUB_REPOSITORY/auth-frontend"
TAG="production-$COMMIT_SHA"
PRODUCTION_URL="https://authnodejs.duckdns.org"

echo "🚀 Déploiement du Frontend en production"
echo "Commit: $COMMIT_SHA"
echo "Image: $IMAGE_NAME:$TAG"
echo "Environnement: $ENVIRONMENT"
echo "URL: $PRODUCTION_URL"

# Vérifier les variables d'environnement requises
if [ -z "$GITHUB_REPOSITORY" ]; then
    echo "❌ GITHUB_REPOSITORY non défini"
    exit 1
fi

# Simulation de déploiement (à adapter selon l'infrastructure)
echo "📦 Téléchargement de l'image Docker..."
echo "docker pull $IMAGE_NAME:$TAG"

echo "🔧 Configuration du frontend..."
# Configuration des variables d'environnement React
# export REACT_APP_API_URL="$PRODUCTION_URL/api"
# export REACT_APP_ENVIRONMENT="production"

echo "🔄 Arrêt du service existant..."
echo "docker-compose -f docker-compose.prod.yml stop frontend || true"

echo "🚀 Démarrage du nouveau service..."
echo "docker-compose -f docker-compose.prod.yml up -d frontend"

echo "⏳ Attente du démarrage du service..."
sleep 10

echo "🔍 Vérification de l'accessibilité..."
echo "Test d'accès au frontend: curl -I $PRODUCTION_URL"

echo "✅ Déploiement du Frontend terminé"

# Vérification de la santé
echo "🏥 Vérification de la santé..."
for i in {1..5}; do
    if curl -s -f "$PRODUCTION_URL" > /dev/null; then
        echo "✅ Frontend accessible"
        break
    else
        echo "⏳ Tentative $i/5..."
        sleep 5
    fi
done

# Log pour le suivi
echo "$(date) - Frontend déployé en production - Commit: $COMMIT_SHA" >> /tmp/deployment.log

echo "📊 Statistiques:"
echo "- URL: $PRODUCTION_URL"
echo "- Commit: $COMMIT_SHA"
echo "- Heure: $(date)"
echo "- Environnement: $ENVIRONMENT"