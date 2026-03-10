/**
 * Types d'API (endpoints, requêtes, réponses)
 * Ces types sont partagés entre le frontend et le backend
 */

import { LoginRequest, RegisterRequest, AuthResponse, PasswordResetRequest, PasswordResetConfirm, EmailVerificationRequest } from './auth';
import { UserProfile, UserUpdate, UserSession } from './user';
import { ApiError, ValidationError } from './errors';
import { ApplicationHealth, DatabaseHealth, CacheHealth } from './health';

/**
 * Endpoints de l'API
 */
export interface ApiEndpoints {
  // Authentification
  'POST /auth/login': {
    request: LoginRequest;
    response: AuthResponse;
    errors: ApiError | ValidationError;
  };
  'POST /auth/register': {
    request: RegisterRequest;
    response: AuthResponse;
    errors: ApiError | ValidationError;
  };
  'POST /auth/refresh': {
    request: {};
    response: AuthResponse;
    errors: ApiError;
  };
  'POST /auth/logout': {
    request: {};
    response: {};
    errors: ApiError;
  };
  'POST /auth/reset-password/request': {
    request: PasswordResetRequest;
    response: { message: string };
    errors: ApiError | ValidationError;
  };
  'POST /auth/reset-password/confirm': {
    request: PasswordResetConfirm;
    response: { message: string };
    errors: ApiError | ValidationError;
  };
  'POST /auth/verify-email': {
    request: EmailVerificationRequest;
    response: { message: string; verified: boolean };
    errors: ApiError;
  };
  
  // Utilisateurs
  'GET /users/me': {
    request: {};
    response: UserProfile;
    errors: ApiError;
  };
  'PUT /users/me': {
    request: UserUpdate;
    response: UserProfile;
    errors: ApiError | ValidationError;
  };
  'GET /users/me/sessions': {
    request: {};
    response: UserSession[];
    errors: ApiError;
  };
  'DELETE /users/me/sessions/{sessionId}': {
    request: {};
    response: {};
    errors: ApiError;
  };
  
  // Santé
  'GET /health': {
    request: {};
    response: ApplicationHealth;
    errors: never;
  };
  'GET /health/db': {
    request: {};
    response: DatabaseHealth;
    errors: ApiError;
  };
  'GET /health/cache': {
    request: {};
    response: CacheHealth;
    errors: ApiError;
  };
  'GET /metrics': {
    request: {};
    response: string;
    errors: ApiError;
  };
}

/**
 * Type utilitaire pour extraire le type de requête d'un endpoint
 */
export type RequestType<T extends keyof ApiEndpoints> = ApiEndpoints[T]['request'];

/**
 * Type utilitaire pour extraire le type de réponse d'un endpoint
 */
export type ResponseType<T extends keyof ApiEndpoints> = ApiEndpoints[T]['response'];

/**
 * Type utilitaire pour extraire le type d'erreur d'un endpoint
 */
export type ErrorType<T extends keyof ApiEndpoints> = ApiEndpoints[T]['errors'];

/**
 * Méthode HTTP
 */
export type HttpMethod = 'GET' | 'POST' | 'PUT' | 'DELETE' | 'PATCH' | 'HEAD' | 'OPTIONS';

/**
 * Chemin d'API avec paramètres
 */
export type ApiPath = keyof ApiEndpoints;

/**
 * Paramètres de chemin
 */
export type PathParams<T extends string> =
  T extends `${string}/{${infer Param}}${infer Rest}`
    ? Param extends string
      ? { [K in Param]: string } & PathParams<Rest>
      : never
    : {};

/**
 * Options de requête d'API
 */
export interface ApiRequestOptions<T extends ApiPath> {
  method: HttpMethod;
  path: T;
  params?: PathParams<T>;
  query?: Record<string, unknown>;
  body?: RequestType<T>;
  headers?: Record<string, string>;
  timeout?: number;
  retries?: number;
  retryDelay?: number;
}

/**
 * Réponse d'API
 */
export interface ApiResponse<T> {
  data: T;
  status: number;
  statusText: string;
  headers: Record<string, string>;
  requestId: string;
  timestamp: string;
}

/**
 * Client API typé
 */
export interface TypedApiClient {
  request<T extends ApiPath>(options: ApiRequestOptions<T>): Promise<ApiResponse<ResponseType<T>>>;
  
  // Méthodes helpers
  get<T extends ApiPath>(path: T, options?: Omit<ApiRequestOptions<T>, 'method' | 'path'>): Promise<ApiResponse<ResponseType<T>>>;
  post<T extends ApiPath>(path: T, body: RequestType<T>, options?: Omit<ApiRequestOptions<T>, 'method' | 'path' | 'body'>): Promise<ApiResponse<ResponseType<T>>>;
  put<T extends ApiPath>(path: T, body: RequestType<T>, options?: Omit<ApiRequestOptions<T>, 'method' | 'path' | 'body'>): Promise<ApiResponse<ResponseType<T>>>;
  delete<T extends ApiPath>(path: T, options?: Omit<ApiRequestOptions<T>, 'method' | 'path'>): Promise<ApiResponse<ResponseType<T>>>;
  patch<T extends ApiPath>(path: T, body: Partial<RequestType<T>>, options?: Omit<ApiRequestOptions<T>, 'method' | 'path' | 'body'>): Promise<ApiResponse<ResponseType<T>>>;
}

/**
 * Configuration du client API
 */
export interface ApiClientConfig {
  baseUrl: string;
  timeout: number;
  defaultHeaders: Record<string, string>;
  withCredentials: boolean;
  interceptors: {
    request?: Array<(config: ApiRequestOptions<any>) => ApiRequestOptions<any> | Promise<ApiRequestOptions<any>>>;
    response?: Array<(response: ApiResponse<any>) => ApiResponse<any> | Promise<ApiResponse<any>>>;
    error?: Array<(error: unknown) => unknown | Promise<unknown>>;
  };
  retryConfig: {
    maxRetries: number;
    retryDelay: number;
    retryOn: number[];
  };
}

/**
 * Hook d'API React
 */
export interface UseApiReturn {
  isLoading: boolean;
  error: ApiError | null;
  data: unknown | null;
  execute: (options: ApiRequestOptions<any>) => Promise<void>;
  reset: () => void;
}

/**
 * Mutation d'API
 */
export interface ApiMutation<T extends ApiPath> {
  mutate: (variables: RequestType<T>) => Promise<ResponseType<T>>;
  isLoading: boolean;
  error: ApiError | null;
  data: ResponseType<T> | null;
  reset: () => void;
}

/**
 * Query d'API
 */
export interface ApiQuery<T extends ApiPath> {
  refetch: () => Promise<void>;
  isLoading: boolean;
  isFetching: boolean;
  error: ApiError | null;
  data: ResponseType<T> | null;
  isStale: boolean;
}

/**
 * Cache d'API
 */
export interface ApiCache {
  get<T>(key: string): T | null;
  set<T>(key: string, value: T, ttl?: number): void;
  delete(key: string): void;
  clear(): void;
  has(key: string): boolean;
}

/**
 * Gestionnaire d'erreurs d'API
 */
export interface ApiErrorHandler {
  handle(error: unknown): Promise<void>;
  isApiError(error: unknown): error is ApiError;
  isValidationError(error: unknown): error is ValidationError;
  extractErrorMessage(error: unknown): string;
}