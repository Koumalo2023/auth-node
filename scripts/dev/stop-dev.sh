#!/bin/bash

# Script d'arrêt de l'environnement de développement
# Auteur: Projet d'Authentification
# Usage: ./scripts/stop-dev.sh

set -e

echo "🛑 Arrêt de l'environnement de développement..."
echo "=============================================="

# 1. Arrêter les processus Node.js (API et frontend)
echo "🔴 Arrêt des applications Node.js..."

# Trouver et arrêter les processus npm run dev (API)
API_PIDS=$(pgrep -f "npm.*run.*dev" || true)
if [ -n "$API_PIDS" ]; then
    echo "   Arrêt de l'API Node.js (PID: $API_PIDS)..."
    kill $API_PIDS 2>/dev/null || true
    sleep 2
fi

# Trouver et arrêter les processus npm start (frontend)
FRONTEND_PIDS=$(pgrep -f "npm.*start" || true)
if [ -n "$FRONTEND_PIDS" ]; then
    echo "   Arrêt du frontend React (PID: $FRONTEND_PIDS)..."
    kill $FRONTEND_PIDS 2>/dev/null || true
    sleep 2
fi

# Arrêter les processus node directement (au cas où)
NODE_PIDS=$(pgrep -f "node.*(server|start)" || true)
if [ -n "$NODE_PIDS" ]; then
    echo "   Arrêt des processus Node.js restants (PID: $NODE_PIDS)..."
    kill $NODE_PIDS 2>/dev/null || true
    sleep 1
fi

# 2. Arrêter les services Docker
echo "🐳 Arrêt des services Docker..."
if command -v docker-compose &> /dev/null; then
    echo "   Arrêt des conteneurs Docker Compose..."
    docker-compose down 2>/dev/null || true
else
    echo "   ⚠️  Docker Compose non trouvé, arrêt manuel des conteneurs..."
    # Arrêter les conteneurs spécifiques au projet
    docker stop auth-postgres auth-mongodb auth-redis 2>/dev/null || true
    docker rm auth-postgres auth-mongodb auth-redis 2>/dev/null || true
fi

# 3. Nettoyer les ports utilisés
echo "🧹 Nettoyage des ports..."
# Vérifier et libérer les ports 3000 et 3001 si nécessaire
for port in 3000 3001; do
    PID_USING_PORT=$(lsof -ti:$port 2>/dev/null || true)
    if [ -n "$PID_USING_PORT" ]; then
        echo "   Libération du port $port (PID: $PID_USING_PORT)..."
        kill -9 $PID_USING_PORT 2>/dev/null || true
    fi
done

# 4. Vérification finale
echo "🔍 Vérification de l'arrêt..."

# Vérifier les processus Node.js restants
REMAINING_NODE=$(pgrep -f "node" || true)
if [ -n "$REMAINING_NODE" ]; then
    echo "   ⚠️  Certains processus Node.js sont encore en cours d'exécution:"
    ps -p $REMAINING_NODE -o pid,cmd
    echo "   Pour les arrêter manuellement: kill -9 $REMAINING_NODE"
else
    echo "   ✅ Aucun processus Node.js en cours d'exécution"
fi

# Vérifier les conteneurs Docker
if command -v docker &> /dev/null; then
    RUNNING_CONTAINERS=$(docker ps -q --filter "name=auth-" 2>/dev/null || true)
    if [ -n "$RUNNING_CONTAINERS" ]; then
        echo "   ⚠️  Certains conteneurs Docker sont encore en cours d'exécution:"
        docker ps --filter "name=auth-"
        echo "   Pour les arrêter: docker stop $RUNNING_CONTAINERS"
    else
        echo "   ✅ Aucun conteneur Docker du projet en cours d'exécution"
    fi
fi

# 5. Message de confirmation
echo ""
echo "✅ Environnement de développement arrêté avec succès !"
echo ""
echo "📊 État des services:"
echo "   - API Node.js (port 3000): ❌ Arrêté"
echo "   - Frontend React (port 3001): ❌ Arrêté"
echo "   - PostgreSQL (port 5432): ❌ Arrêté"
echo "   - MongoDB (port 27017): ❌ Arrêté"
echo "   - Redis (port 6379): ❌ Arrêté"
echo ""
echo "🚀 Pour redémarrer l'environnement:"
echo "   ./scripts/start-dev.sh"
echo ""
echo "🔧 Pour un arrêt plus agressif (si nécessaire):"
echo "   ./scripts/stop-dev.sh --force"
echo "   (cette commande tuera tous les processus Node.js et Docker)"

# 6. Option --force pour un arrêt plus agressif
if [ "$1" = "--force" ]; then
    echo ""
    echo "💥 Mode force activé..."
    
    # Tuer tous les processus Node.js
    pkill -9 -f "node" 2>/dev/null || true
    echo "   Tous les processus Node.js ont été terminés"
    
    # Arrêter tous les conteneurs Docker du projet
    docker stop $(docker ps -q --filter "name=auth-") 2>/dev/null || true
    docker rm $(docker ps -aq --filter "name=auth-") 2>/dev/null || true
    echo "   Tous les conteneurs Docker du projet ont été arrêtés et supprimés"
    
    # Supprimer le réseau Docker (si existant)
    docker network rm auth-nodejs_auth-network 2>/dev/null || true
    echo "   Réseau Docker supprimé"
fi

echo ""
echo "📝 Note: Les données des bases de données sont conservées dans les volumes Docker."
echo "   Pour supprimer également les données: docker volume rm auth-nodejs_postgres_data auth-nodejs_mongodb_data auth-nodejs_redis_data"