#!/bin/bash

# Script de test de l'environnement de développement
# Vérifie que tous les services sont opérationnels

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}🔍 Test de l'environnement de développement${NC}"
echo "========================================="

# Fonction pour afficher les résultats
print_result() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✅ $2${NC}"
    else
        echo -e "${RED}❌ $2${NC}"
    fi
}

# 1. Vérifier les variables d'environnement
echo -e "\n1. ${YELLOW}Vérification des variables d'environnement${NC}"
if [ -f "$PROJECT_ROOT/.env.local" ]; then
    echo "   Fichier .env.local trouvé"
    
    # Vérifier les variables essentielles
    if grep -q "JWT_SECRET" "$PROJECT_ROOT/.env.local"; then
        jwt_secret=$(grep "JWT_SECRET" "$PROJECT_ROOT/.env.local" | cut -d '=' -f2)
        if [[ "$jwt_secret" == *"change-in-production"* ]]; then
            echo -e "   ${GREEN}✅ JWT_SECRET configuré (valeur de développement)${NC}"
        else
            echo -e "   ${GREEN}✅ JWT_SECRET configuré${NC}"
        fi
    else
        echo -e "   ${RED}❌ JWT_SECRET non trouvé${NC}"
    fi
    
    print_result 0 "Variables d'environnement chargées"
else
    print_result 1 "Fichier .env.local non trouvé"
    echo "   Exécutez: ./scripts/setup-env.sh development"
fi

# 2. Vérifier les services Docker
echo -e "\n2. ${YELLOW}Vérification des services Docker${NC}"

check_docker_service() {
    service_name=$1
    port=$2
    
    if docker ps --format '{{.Names}}' | grep -q "$service_name"; then
        echo -e "   ${GREEN}✅ $service_name en cours d'exécution${NC}"
        
        # Vérifier la connexion au port
        if nc -z localhost "$port" 2>/dev/null; then
            echo -e "   ${GREEN}   Port $port accessible${NC}"
            return 0
        else
            echo -e "   ${YELLOW}   ⚠️  Port $port non accessible${NC}"
            return 1
        fi
    else
        echo -e "   ${RED}❌ $service_name non démarré${NC}"
        return 1
    fi
}

# Vérifier chaque service
services=("postgres:5432" "mongodb:27017" "redis:6379")
all_services_ok=true

for service in "${services[@]}"; do
    name=$(echo "$service" | cut -d ':' -f1)
    port=$(echo "$service" | cut -d ':' -f2)
    
    if ! check_docker_service "$name" "$port"; then
        all_services_ok=false
    fi
done

if $all_services_ok; then
    print_result 0 "Tous les services Docker sont opérationnels"
else
    print_result 1 "Certains services Docker ont des problèmes"
    echo "   Démarrer les services: docker-compose up -d"
fi

# 3. Vérifier l'API
echo -e "\n3. ${YELLOW}Vérification de l'API${NC}"

check_api() {
    echo "   Test de connexion à l'API..."
    
    # Vérifier si l'API est en cours d'exécution
    if curl -s -f "http://localhost:3000/health" > /dev/null 2>&1; then
        echo -e "   ${GREEN}✅ API accessible sur http://localhost:3000${NC}"
        
        # Tester l'endpoint health
        response=$(curl -s "http://localhost:3000/health")
        status=$(echo "$response" | grep -o '"status":"[^"]*"' | cut -d'"' -f4)
        
        if [ "$status" = "ok" ]; then
            echo -e "   ${GREEN}✅ Health check OK${NC}"
            return 0
        else
            echo -e "   ${YELLOW}⚠️  Health check anormal${NC}"
            return 1
        fi
    else
        echo -e "   ${RED}❌ API non accessible${NC}"
        echo "   Démarrer l'API: cd api && npm run dev"
        return 1
    fi
}

if check_api; then
    print_result 0 "API opérationnelle"
else
    print_result 1 "API non disponible"
fi

# 4. Vérifier le frontend
echo -e "\n4. ${YELLOW}Vérification du frontend${NC}"

check_frontend() {
    echo "   Vérification de la configuration frontend..."
    
    if [ -f "$PROJECT_ROOT/frontend/.env.local" ]; then
        echo -e "   ${GREEN}✅ Fichier .env.local trouvé${NC}"
        
        # Vérifier la variable API_BASE_URL
        if grep -q "REACT_APP_API_BASE_URL" "$PROJECT_ROOT/frontend/.env.local"; then
            api_url=$(grep "REACT_APP_API_BASE_URL" "$PROJECT_ROOT/frontend/.env.local" | cut -d '=' -f2)
            echo -e "   ${GREEN}✅ API URL configurée: $api_url${NC}"
            return 0
        else
            echo -e "   ${YELLOW}⚠️  REACT_APP_API_BASE_URL non configurée${NC}"
            return 1
        fi
    else
        echo -e "   ${YELLOW}⚠️  Fichier .env.local non trouvé${NC}"
        echo "   Créer: cp frontend/.env.example frontend/.env.local"
        return 1
    fi
}

if check_frontend; then
    print_result 0 "Configuration frontend OK"
else
    print_result 1 "Configuration frontend incomplète"
fi

# 5. Vérifier les dépendances
echo -e "\n5. ${YELLOW}Vérification des dépendances${NC}"

check_dependencies() {
    echo "   Vérification des dépendances Node.js..."
    
    # Vérifier API
    if [ -f "$PROJECT_ROOT/api/package.json" ]; then
        echo -e "   ${GREEN}✅ package.json de l'API trouvé${NC}"
        
        if [ -d "$PROJECT_ROOT/api/node_modules" ]; then
            echo -e "   ${GREEN}✅ node_modules de l'API installés${NC}"
        else
            echo -e "   ${RED}❌ node_modules de l'API manquants${NC}"
            echo "   Installer: cd api && npm install"
            return 1
        fi
    fi
    
    # Vérifier Frontend
    if [ -f "$PROJECT_ROOT/frontend/package.json" ]; then
        echo -e "   ${GREEN}✅ package.json du frontend trouvé${NC}"
    fi
    
    return 0
}

if check_dependencies; then
    print_result 0 "Dépendances vérifiées"
else
    print_result 1 "Problèmes avec les dépendances"
fi

# Résumé
echo -e "\n${YELLOW}=========================================${NC}"
echo -e "${YELLOW}📊 RÉSUMÉ DU TEST D'ENVIRONNEMENT${NC}"
echo -e "${YELLOW}=========================================${NC}"

if $all_services_ok && check_api && check_frontend && check_dependencies; then
    echo -e "${GREEN}🎉 L'environnement de développement est complètement opérationnel !${NC}"
    echo ""
    echo "Prochaines étapes:"
    echo "1. Accéder à l'API: http://localhost:3000"
    echo "2. Démarrer le frontend: cd frontend && npm start"
    echo "3. Interfaces d'administration:"
    echo "   - PostgreSQL: http://localhost:8080"
    echo "   - MongoDB: http://localhost:8081"
    echo "   - Redis: http://localhost:8082"
    exit 0
else
    echo -e "${YELLOW}⚠️  L'environnement nécessite des ajustements${NC}"
    echo ""
    echo "Problèmes détectés:"
    echo "1. Vérifiez que Docker est installé et démarré"
    echo "2. Exécutez: docker-compose up -d"
    echo "3. Configurez les variables: ./scripts/setup-env.sh development"
    echo "4. Installez les dépendances: cd api && npm install"
    echo "5. Démarrez l'API: cd api && npm run dev"
    exit 1
fi