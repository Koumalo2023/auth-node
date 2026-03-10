#!/bin/bash

# Script de démarrage de l'environnement de développement
# Auteur: Projet d'Authentification
# Usage: ./scripts/start-dev.sh

set -e

echo "🚀 Démarrage de l'environnement de développement..."
echo "================================================"

# Vérifier que Docker est installé
if ! command -v docker &> /dev/null; then
    echo "❌ Docker n'est pas installé. Veuillez installer Docker."
    exit 1
fi

# Vérifier que Docker Compose est installé
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose n'est pas installé. Veuillez installer Docker Compose."
    exit 1
fi

# Arrêter les services existants (optionnel)
echo "🛑 Arrêt des services Docker existants..."
docker-compose down 2>/dev/null || true

# Démarrer les bases de données
echo "🐘 Démarrage des bases de données (PostgreSQL, MongoDB, Redis)..."
docker-compose up -d postgres mongodb redis

# Attendre que les bases de données soient prêtes
echo "⏳ Attente du démarrage des bases de données..."
sleep 5

# Vérifier l'état des services
echo "🔍 Vérification des services Docker..."
docker-compose ps

# Démarrer l'API
echo "⚡ Démarrage de l'API Node.js..."
cd api
if [ ! -d "node_modules" ]; then
    echo "📦 Installation des dépendances de l'API..."
    npm install
fi

# Démarrer l'API en arrière-plan
echo "🌐 Lancement du serveur API sur http://localhost:3000..."
npm run dev &
API_PID=$!
cd ..

# Attendre que l'API soit prête
echo "⏳ Attente du démarrage de l'API..."
sleep 3

# Vérifier que l'API répond
echo "🔍 Vérification de l'API..."
if curl -s http://localhost:3000/health > /dev/null; then
    echo "✅ API accessible sur http://localhost:3000"
else
    echo "❌ L'API ne répond pas. Vérifiez les logs."
fi

# Démarrer le frontend
echo "🎨 Démarrage du frontend React sur le port 3001..."
cd frontend
if [ ! -d "node_modules" ]; then
    echo "📦 Installation des dépendances du frontend..."
    npm install
fi

# Vérifier si le fichier .env.local existe, sinon le créer
if [ ! -f ".env.local" ]; then
    echo "⚙️  Création du fichier .env.local pour le frontend..."
    cat > .env.local << EOF
# Configuration frontend - Environnement local
REACT_APP_API_BASE_URL=http://localhost:3000/api
REACT_APP_FRONTEND_URL=http://localhost:3001
PORT=3001
NODE_ENV=development
EOF
fi

# Démarrer le frontend en arrière-plan
echo "🌐 Lancement du frontend sur http://localhost:3001..."
npm start &
FRONTEND_PID=$!
cd ..

# Attendre que le frontend soit prêt
echo "⏳ Attente du démarrage du frontend..."
sleep 5

# Vérifier que le frontend répond
echo "🔍 Vérification du frontend..."
if curl -s http://localhost:3001 > /dev/null; then
    echo "✅ Frontend accessible sur http://localhost:3001"
else
    echo "⚠️  Le frontend peut mettre plus de temps à démarrer. Vérifiez manuellement."
fi

echo ""
echo "📊 Interfaces d'administration disponibles:"
echo "   - PostgreSQL (Adminer): http://localhost:8080"
echo "   - MongoDB (Mongo Express): http://localhost:8081"
echo "   - Redis (Redis Commander): http://localhost:8082"
echo ""
echo "🔧 Pour tester l'environnement complet:"
echo "   ./scripts/test-environment.sh"
echo ""
echo "✅ Environnement de développement démarré avec succès !"
echo "   API: http://localhost:3000"
echo "   Frontend: http://localhost:3001"
echo "   Documentation API: http://localhost:3000/docs"
echo ""
echo "📝 PIDs des processus:"
echo "   - API: $API_PID"
echo "   - Frontend: $FRONTEND_PID"
echo ""
echo "🛑 Pour arrêter l'environnement:"
echo "   kill $API_PID $FRONTEND_PID && docker-compose down"