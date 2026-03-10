#!/bin/bash

# Script de configuration des variables d'environnement
# Usage: ./scripts/setup-env.sh [environment]

set -e

ENV=${1:-development}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "🔧 Configuration de l'environnement: $ENV"
echo "📁 Répertoire du projet: $PROJECT_ROOT"

# Vérifier si l'environnement est valide
if [[ ! "$ENV" =~ ^(development|staging|production)$ ]]; then
    echo "❌ Environnement invalide: $ENV"
    echo "Usage: $0 [development|staging|production]"
    exit 1
fi

# Créer le fichier .env.local à partir du template approprié
if [[ "$ENV" == "development" ]]; then
    SOURCE_FILE=".env.development"
    TARGET_FILE=".env.local"
elif [[ "$ENV" == "staging" ]]; then
    SOURCE_FILE=".env.staging"
    TARGET_FILE=".env.staging.local"
else
    SOURCE_FILE=".env.production"
    TARGET_FILE=".env.production.local"
fi

if [[ -f "$PROJECT_ROOT/$SOURCE_FILE" ]]; then
    echo "📄 Copie de $SOURCE_FILE vers $TARGET_FILE"
    cp "$PROJECT_ROOT/$SOURCE_FILE" "$PROJECT_ROOT/$TARGET_FILE"
    
    if [[ "$ENV" == "development" ]]; then
        echo "✅ Fichier .env.local créé pour le développement"
        echo "📝 Vous pouvez maintenant modifier .env.local selon vos besoins"
    else
        echo "✅ Fichier $TARGET_FILE créé"
        echo "⚠️  N'oubliez pas de remplacer les variables entre \${} par les valeurs réelles"
    fi
else
    echo "❌ Fichier source $SOURCE_FILE non trouvé"
    exit 1
fi

# Configuration pour le frontend
if [[ "$ENV" == "development" ]]; then
    FRONTEND_ENV_FILE="$PROJECT_ROOT/frontend/.env.local"
    if [[ ! -f "$FRONTEND_ENV_FILE" ]]; then
        echo "📄 Création du fichier .env.local pour le frontend"
        cp "$PROJECT_ROOT/frontend/.env.example" "$FRONTEND_ENV_FILE"
        echo "✅ Fichier .env.local créé dans frontend/"
    fi
fi

# Afficher les instructions
echo ""
echo "========================================="
echo "✅ Configuration terminée pour $ENV"
echo "========================================="
echo ""
echo "Prochaines étapes:"
echo "1. Vérifiez le fichier $TARGET_FILE"
echo "2. Modifiez les valeurs si nécessaire"
echo "3. Pour le développement, lancez les services:"
echo "   docker-compose up -d"
echo "4. Pour les autres environnements, configurez les secrets dans votre CI/CD"
echo ""
echo "Variables importantes à vérifier:"
echo "  - JWT_SECRET (doit être unique et sécurisé)"
echo "  - POSTGRES_PASSWORD"
echo "  - REDIS_PASSWORD"
echo "  - SENDGRID_API_KEY (pour staging/production)"
echo ""

if [[ "$ENV" == "development" ]]; then
    echo "🚀 Pour démarrer les services de base de données:"
    echo "   cd $PROJECT_ROOT && docker-compose up -d postgres mongodb redis"
    echo ""
    echo "🌐 Interfaces d'administration:"
    echo "   PostgreSQL: http://localhost:8080"
    echo "   MongoDB: http://localhost:8081"
    echo "   Redis: http://localhost:8082"
fi