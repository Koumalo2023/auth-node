# @auth-project/types

Package TypeScript partagé entre le frontend et le backend pour le projet d'authentification.

> **Note** : Ce package est conçu pour une utilisation locale dans le projet. Il n'est pas publié sur le registre npm public.

## Installation locale

Voir le fichier [INSTALLATION.md](./INSTALLATION.md) pour les instructions détaillées d'installation locale.

### Méthode rapide (lien local) :

```bash
# 1. Build le package
cd packages/types
npm install
npm run build

# 2. Créer un lien local
npm link

# 3. Lier dans les projets
cd frontend
npm link @auth-project/types

cd api
npm link @auth-project/types
```

### Méthode via chemin de fichier :

Dans `frontend/package.json` et `api/package.json` :
```json
{
  "dependencies": {
    "@auth-project/types": "file:../packages/types"
  }
}
```

## Utilisation

### Importation des types

```typescript
import {
  // Types d'authentification
  LoginRequest,
  RegisterRequest,
  AuthResponse,
  
  // Types utilisateur
  UserProfile,
  UserUpdate,
  UserSession,
  
  // Types d'erreur
  ApiError,
  ValidationError,
  
  // Types de santé
  ApplicationHealth,
  DatabaseHealth,
  
  // Types d'API
  ApiEndpoints,
  RequestType,
  ResponseType,
  
  // Types utilitaires
  Pagination,
  PaginatedResponse
} from '@auth-project/types';
```

### Utilisation avec TypeScript

```typescript
// Exemple de fonction de login typée
async function login(credentials: LoginRequest): Promise<AuthResponse> {
  const response = await fetch('/api/v1/auth/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(credentials)
  });
  
  if (!response.ok) {
    const error: ApiError = await response.json();
    throw error;
  }
  
  return response.json();
}

// Exemple de gestion d'erreur
try {
  await login({ email: 'user@example.com', password: 'password123' });
} catch (error) {
  if (isValidationError(error)) {
    console.error('Erreurs de validation:', error.details);
  } else if (isAuthError(error)) {
    console.error('Erreur d\'authentification:', error.message);
  }
}

// Utilisation des types d'API
type LoginEndpoint = 'POST /auth/login';
type LoginRequestType = RequestType<LoginEndpoint>; // LoginRequest
type LoginResponseType = ResponseType<LoginEndpoint>; // AuthResponse
```

### Client API typé

```typescript
import { TypedApiClient, ApiRequestOptions } from '@auth-project/types';

class ApiClient implements TypedApiClient {
  async request<T extends keyof ApiEndpoints>(
    options: ApiRequestOptions<T>
  ): Promise<ApiResponse<ResponseType<T>>> {
    // Implémentation du client HTTP
  }
  
  // Implémentation des méthodes helpers...
}

// Utilisation
const client = new ApiClient();
const user = await client.get('GET /users/me');
const authResponse = await client.post('POST /auth/login', {
  email: 'user@example.com',
  password: 'SecurePassword123!'
});
```

## Structure du package

### Fichiers principaux

- `src/auth.ts` - Types d'authentification (login, register, tokens, etc.)
- `src/user.ts` - Types utilisateur (profil, sessions, rôles, etc.)
- `src/errors.ts` - Types d'erreur standardisés
- `src/health.ts` - Types de monitoring et santé
- `src/api.ts` - Types d'API (endpoints, requêtes, réponses)
- `src/common.ts` - Types utilitaires communs
- `src/index.ts` - Point d'entrée principal

### Catégories de types

#### Authentification
- `LoginRequest`, `RegisterRequest`, `AuthResponse`
- `PasswordResetRequest`, `PasswordResetConfirm`
- `JwtPayload`, `AuthState`, `AuthOptions`

#### Utilisateurs
- `UserProfile`, `UserUpdate`, `UserSession`
- `UserRole`, `UserPermissions`, `UserPreferences`
- `AdminUser`, `UserFilters`, `UserPagination`

#### Erreurs
- `ApiError`, `ValidationError`, `AuthError`, `ResourceError`
- `ErrorCode`, `ErrorMessagesConfig`, `ErrorHandler`

#### Santé et Monitoring
- `ApplicationHealth`, `DatabaseHealth`, `CacheHealth`
- `PerformanceMetrics`, `MonitoringAlert`, `AuditTrail`

#### API
- `ApiEndpoints` - Tous les endpoints avec leurs types
- `RequestType<T>`, `ResponseType<T>` - Types génériques
- `TypedApiClient` - Interface pour client API typé

#### Utilitaires
- `Pagination`, `Sort`, `Filters`
- `HttpResponse`, `LoadingState`, `Notification`
- `Environment`, `ApiConfig`, `FeatureConfig`

## Développement

### Build

```bash
cd packages/types
npm run build
```

### Watch mode

```bash
npm run build:watch
```

### Linting

```bash
npm run lint
```

### Formatting

```bash
npm run format
```

## Intégration avec l'OpenAPI

Ce package est généré à partir de la spécification OpenAPI [`openapi.yaml`](../../openapi.yaml). Les types sont synchronisés avec :

1. **Schémas OpenAPI** → Types TypeScript
2. **Paths OpenAPI** → `ApiEndpoints`
3. **Responses OpenAPI** → `ResponseType<T>`
4. **Parameters OpenAPI** → `RequestType<T>`

## Bonnes pratiques

### Validation des données

```typescript
import { LoginRequest } from '@auth-project/types';

function validateLoginRequest(data: unknown): data is LoginRequest {
  // Implémentation de validation
  return typeof data === 'object' && data !== null &&
    'email' in data && 'password' in data;
}
```

### Gestion d'erreur type-safe

```typescript
import { ApiError, ValidationError, isValidationError } from '@auth-project/types';

function handleApiError(error: unknown) {
  if (isValidationError(error)) {
    // Traitement spécifique aux erreurs de validation
    error.details.forEach(detail => {
      console.error(`${detail.field}: ${detail.message}`);
    });
  } else if (error instanceof Error) {
    // Erreur générique
    console.error(error.message);
  }
}
```

### Typage des hooks React

```typescript
import { UseAuthReturn, LoginRequest } from '@auth-project/types';

function useAuth(): UseAuthReturn {
  // Implémentation du hook d'authentification
}

// Utilisation dans un composant
function LoginForm() {
  const { login, state } = useAuth();
  
  const handleSubmit = async (data: LoginRequest) => {
    await login(data);
  };
  
  return (
    // JSX...
  );
}
```

## Contribution

1. Mettre à jour la spécification OpenAPI si nécessaire
2. Régénérer les types si applicable
3. Ajouter des tests pour les nouveaux types
4. Mettre à jour la documentation

## Licence

MIT