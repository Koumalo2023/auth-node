# Installation locale du package @auth-project/types

Ce package est conçu pour être utilisé localement dans le projet d'authentification. Il n'est pas publié sur le registre npm public.

## Méthodes d'installation

### 1. Installation via lien local (recommandé)

```bash
# Dans le répertoire du package types
cd packages/types
npm link

# Dans le projet frontend
cd frontend
npm link @auth-project/types

# Dans le projet backend
cd api
npm link @auth-project/types
```

### 2. Installation via chemin de fichier

Dans les fichiers `package.json` du frontend et backend :

```json
{
  "dependencies": {
    "@auth-project/types": "file:../packages/types"
  }
}
```

Puis exécuter :
```bash
npm install
```

### 3. Installation via workspace (si configuré)

Si vous utilisez npm/yarn/pnpm workspaces :

```json
// package.json à la racine
{
  "workspaces": ["packages/*"]
}
```

### 4. Build et utilisation directe

```bash
# Build du package
cd packages/types
npm run build

# Les types compilés sont dans dist/
# Vous pouvez les référencer directement dans tsconfig.json
```

## Configuration TypeScript

### Frontend (React)

Dans `frontend/tsconfig.json` :

```json
{
  "compilerOptions": {
    "paths": {
      "@auth-project/types": ["../packages/types/src"]
    }
  }
}
```

### Backend (Node.js)

Dans `api/tsconfig.json` :

```json
{
  "compilerOptions": {
    "paths": {
      "@auth-project/types": ["../packages/types/src"]
    }
  }
}
```

## Vérification de l'installation

```bash
# Vérifier que les types sont accessibles
cd frontend
npx tsc --noEmit --project .

# Tester l'import
cat > test-types.ts << 'EOF'
import { LoginRequest, UserProfile } from '@auth-project/types';
const login: LoginRequest = { email: 'test@example.com', password: 'password123' };
console.log('Types fonctionnels !');
EOF
npx tsc test-types.ts --noEmit
```

## Développement avec watch mode

Pour développer les types en parallèle :

```bash
# Terminal 1: Watch les types
cd packages/types
npm run build:watch

# Terminal 2: Développement frontend
cd frontend
npm start

# Terminal 3: Développement backend  
cd api
npm run dev
```

## Mise à jour des types

1. Modifier les fichiers dans `packages/types/src/`
2. Build automatique avec watch mode ou exécuter `npm run build`
3. Les projets frontend/backend détecteront les changements

## Résolution des problèmes

### "Cannot find module '@auth-project/types'"

```bash
# Rebuild le package
cd packages/types
npm run build

# Reinstaller les dépendances
cd ../frontend
npm install
```

### Types obsolètes

```bash
# Nettoyer et rebuild
cd packages/types
npm run clean
npm run build
```

### Erreurs de compilation TypeScript

Vérifier que les chemins dans tsconfig.json sont corrects :

```json
{
  "compilerOptions": {
    "baseUrl": ".",
    "paths": {
      "@auth-project/types": ["../packages/types/src"],
      "@auth-project/types/*": ["../packages/types/src/*"]
    }
  }
}
```

## Intégration avec CI/CD

Ajouter dans le pipeline :

```yaml
steps:
  - name: Build shared types
    run: |
      cd packages/types
      npm ci
      npm run build
  
  - name: Install in frontend
    run: |
      cd frontend
      npm install ../packages/types
  
  - name: Install in backend
    run: |
      cd api  
      npm install ../packages/types