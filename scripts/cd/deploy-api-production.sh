#!/bin/bash

# Script de déploiement de l'API en production
# Usage: ./deploy-api-production.sh <commit-sha>

set -e  # Arrêter en cas d'erreur

COMMIT_SHA=${1:-latest}
ENVIRONMENT="production"
IMAGE_NAME="ghcr.io/$GITHUB_REPOSITORY/auth-api"
TAG="production-$COMMIT_SHA"

echo "🚀 Déploiement de l'API en production"
echo "Commit: $COMMIT_SHA"
echo "Image: $IMAGE_NAME:$TAG"
echo "Environnement: $ENVIRONMENT"

# Vérifier les variables d'environnement requises
if [ -z "$GITHUB_REPOSITORY" ]; then
    echo "❌ GITHUB_REPOSITORY non défini"
    exit 1
fi

# Simulation de déploiement (à adapter selon l'infrastructure)
echo "📦 Téléchargement de l'image Docker..."
echo "docker pull $IMAGE_NAME:$TAG"

echo "🔧 Configuration de l'environnement..."
# Ici, vous configureriez les variables d'environnement pour la production
# export DB_URL="..."
# export JWT_SECRET="..."

echo "🔄 Arrêt du service existant..."
echo "docker-compose -f docker-compose.prod.yml stop api || true"

echo "🚀 Démarrage du nouveau service..."
echo "docker-compose -f docker-compose.prod.yml up -d api"

echo "⏳ Attente du démarrage du service..."
sleep 10

echo "✅ Déploiement de l'API terminé"
echo "📊 Vérification: curl -f https://authnodejs.duckdns.org/api/health || echo 'Service non encore disponible'"

# Log pour le suivi
echo "$(date) - API déployée en production - Commit: $COMMIT_SHA" >> /tmp/deployment.log