# API d'Authentification Node.js

API REST sécurisée pour l'authentification des utilisateurs, construite avec Fastify, TypeScript et une architecture Clean Architecture.

## 🚀 Démarrage Rapide

### Prérequis
- Node.js 20+
- Docker et Docker Compose
- PostgreSQL, MongoDB, Redis (via Docker)

### Installation

1. **Cloner le projet**
   ```bash
   git clone <repository>
   cd auth-nodejs/api
   ```

2. **Installer les dépendances**
   ```bash
   npm install
   ```

3. **Configurer l'environnement**
   ```bash
   # Copier la configuration de développement
   cp ../.env.development ../.env.local
   
   # Ou utiliser le script
   ../scripts/setup-env.sh development
   ```

4. **Démarrer les services de base de données**
   ```bash
   npm run docker:dev
   ```

5. **Démarrer l'API en mode développement**
   ```bash
   npm run dev
   ```

L'API sera accessible à l'adresse : `http://localhost:3000`

## 📁 Structure du Projet

```
api/
├── src/
│   ├── config/           # Configuration (variables d'environnement)
│   ├── domain/           # Couche domaine (entités, règles métier)
│   ├── application/      # Couche application (use cases)
│   ├── infrastructure/   # Couche infrastructure (bases de données, HTTP)
│   ├── shared/          # Code partagé (utils, erreurs, types)
│   └── index.ts         # Point d'entrée
├── tests/               # Tests
├── config/              # Configuration TypeScript
└── package.json         # Dépendances et scripts
```

## 🔧 Configuration

### Variables d'Environnement

Le projet utilise des variables d'environnement pour la configuration. Voir le fichier `../.env.example` pour la liste complète.

Fichiers de configuration :
- `../.env.local` - Développement local (ne pas commiter)
- `../.env.staging` - Staging
- `../.env.production` - Production

### Configuration TypeScript

La configuration TypeScript est centralisée dans `src/config/env.ts` :
```typescript
import config from './config/env';

console.log(config.API_PORT); // 3000
console.log(config.NODE_ENV); // 'development'
```

## 🐳 Docker

### Services Disponibles
- **PostgreSQL** : Base de données principale (`localhost:5432`)
- **MongoDB** : Base de données pour les logs (`localhost:27017`)
- **Redis** : Cache et sessions (`localhost:6379`)
- **Adminer** : Interface web PostgreSQL (`localhost:8080`)
- **Mongo Express** : Interface web MongoDB (`localhost:8081`)
- **Redis Commander** : Interface web Redis (`localhost:8082`)

### Commandes Docker
```bash
# Démarrer tous les services
docker-compose up -d

# Démarrer uniquement les bases de données
npm run docker:dev

# Arrêter les services
npm run docker:down

# Voir les logs
docker-compose logs -f postgres
```

## 📚 API Endpoints

### Authentification
- `POST /auth/login` - Connexion utilisateur
- `POST /auth/register` - Inscription utilisateur
- `POST /auth/refresh` - Rafraîchir le token
- `POST /auth/logout` - Déconnexion

### Utilisateurs
- `GET /users/me` - Récupérer le profil utilisateur
- `PUT /users/me` - Mettre à jour le profil

### Santé
- `GET /health` - Vérifier la santé de l'API
- `GET /health/db` - Vérifier la connexion à la base de données

## 🧪 Tests

```bash
# Exécuter tous les tests
npm test

# Exécuter les tests en mode watch
npm run test:watch

# Générer un rapport de couverture
npm run test:coverage
```

## 🛠️ Développement

### Scripts NPM
- `npm run dev` - Démarrer en mode développement avec hot-reload
- `npm run build` - Compiler TypeScript
- `npm start` - Démarrer la version compilée
- `npm run lint` - Vérifier le code avec ESLint
- `npm run lint:fix` - Corriger automatiquement les problèmes de linting
- `npm run format` - Formater le code avec Prettier
- `npm run type-check` - Vérifier les types TypeScript

### Standards de Code
- **TypeScript** : Strict mode activé
- **ESLint** : Configuration Airbnb avec règles de sécurité
- **Prettier** : Formatage automatique
- **Tests** : Vitest avec React Testing Library

## 🔒 Sécurité

### JWT (JSON Web Tokens)
- Tokens d'accès avec expiration courte (15 minutes)
- Tokens de rafraîchissement avec expiration longue (7 jours)
- Rotation automatique des tokens
- Stockage sécurisé des tokens de rafraîchissement

### Protection
- Rate limiting par IP et utilisateur
- Headers de sécurité (Helmet)
- Validation des inputs avec Zod
- Hash des mots de passe avec bcrypt (12 rounds)

## 📊 Monitoring

### Métriques
- Prometheus metrics sur `/metrics`
- Health checks sur `/health` et `/health/db`
- Logging structuré avec Winston

### Logging
- Niveaux : error, warn, info, debug
- Format : JSON en production, simple en développement
- Transport : Console et fichiers

## 🚀 Déploiement

### Environnements
1. **Développement** : Local avec Docker
2. **Staging** : Pré-production avec services cloud
3. **Production** : Services cloud haute disponibilité

### CI/CD
- GitHub Actions pour les tests et le déploiement
- Docker images avec multi-stage builds
- Rolling deployments avec health checks

## 📄 Documentation

- **OpenAPI** : Spécification complète dans `../openapi.yaml`
- **Swagger UI** : Documentation interactive sur `/docs`
- **Postman** : Collection disponible dans `docs/postman/`

## 🤝 Contribution

1. Fork le projet
2. Créer une branche feature (`git checkout -b feature/amazing-feature`)
3. Commit les changements (`git commit -m 'Add amazing feature'`)
4. Push vers la branche (`git push origin feature/amazing-feature`)
5. Ouvrir une Pull Request

## 📝 Licence

MIT License - voir le fichier LICENSE pour plus de détails.

## 🙏 Remerciements

- [Fastify](https://fastify.io/) - Framework web rapide et low-overhead
- [TypeScript](https://www.typescriptlang.org/) - JavaScript avec syntaxe de types
- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html) - Architecture logicielle
- [Vitest](https://vitest.dev/) - Framework de tests rapide