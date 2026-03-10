/**
 * Types d'erreur standardisés
 * Ces types sont partagés entre le frontend et le backend
 */

/**
 * Code d'erreur standard
 */
export type ErrorCode =
  // Erreurs d'authentification (1000-1099)
  | 'AUTH_INVALID_CREDENTIALS'
  | 'AUTH_USER_NOT_FOUND'
  | 'AUTH_ACCOUNT_LOCKED'
  | 'AUTH_ACCOUNT_INACTIVE'
  | 'AUTH_TOKEN_EXPIRED'
  | 'AUTH_TOKEN_INVALID'
  | 'AUTH_TOKEN_REVOKED'
  | 'AUTH_REFRESH_TOKEN_INVALID'
  | 'AUTH_INSUFFICIENT_PERMISSIONS'
  | 'AUTH_RATE_LIMIT_EXCEEDED'
  | 'AUTH_EMAIL_NOT_VERIFIED'
  | 'AUTH_PASSWORD_RESET_EXPIRED'
  | 'AUTH_PASSWORD_RESET_INVALID'
  
  // Erreurs de validation (1100-1199)
  | 'VALIDATION_FAILED'
  | 'VALIDATION_EMAIL_INVALID'
  | 'VALIDATION_EMAIL_ALREADY_EXISTS'
  | 'VALIDATION_PASSWORD_TOO_WEAK'
  | 'VALIDATION_PASSWORD_MISMATCH'
  | 'VALIDATION_FIELD_REQUIRED'
  | 'VALIDATION_FIELD_TOO_SHORT'
  | 'VALIDATION_FIELD_TOO_LONG'
  | 'VALIDATION_FIELD_INVALID_FORMAT'
  
  // Erreurs de ressources (1200-1299)
  | 'RESOURCE_NOT_FOUND'
  | 'RESOURCE_ALREADY_EXISTS'
  | 'RESOURCE_CONFLICT'
  | 'RESOURCE_FORBIDDEN'
  | 'RESOURCE_UNAUTHORIZED'
  
  // Erreurs système (1300-1399)
  | 'INTERNAL_SERVER_ERROR'
  | 'DATABASE_ERROR'
  | 'CACHE_ERROR'
  | 'EXTERNAL_SERVICE_ERROR'
  | 'NETWORK_ERROR'
  | 'TIMEOUT_ERROR'
  
  // Erreurs de requête (1400-1499)
  | 'BAD_REQUEST'
  | 'METHOD_NOT_ALLOWED'
  | 'NOT_ACCEPTABLE'
  | 'UNSUPPORTED_MEDIA_TYPE'
  | 'REQUEST_TOO_LARGE'
  | 'TOO_MANY_REQUESTS';

/**
 * Structure d'erreur standard
 */
export interface ApiError {
  error: string;
  message: string;
  statusCode: number;
  timestamp: string;
  path: string;
  requestId: string;
  code?: ErrorCode;
  details?: ValidationErrorDetail[];
}

/**
 * Détail d'erreur de validation
 */
export interface ValidationErrorDetail {
  field: string;
  message: string;
  code: string;
  value?: unknown;
}

/**
 * Erreur de validation
 */
export interface ValidationError extends ApiError {
  code: 'VALIDATION_FAILED';
  details: ValidationErrorDetail[];
}

/**
 * Erreur d'authentification
 */
export interface AuthError extends ApiError {
  code: 
    | 'AUTH_INVALID_CREDENTIALS'
    | 'AUTH_USER_NOT_FOUND'
    | 'AUTH_ACCOUNT_LOCKED'
    | 'AUTH_ACCOUNT_INACTIVE'
    | 'AUTH_TOKEN_EXPIRED'
    | 'AUTH_TOKEN_INVALID'
    | 'AUTH_TOKEN_REVOKED'
    | 'AUTH_REFRESH_TOKEN_INVALID'
    | 'AUTH_INSUFFICIENT_PERMISSIONS'
    | 'AUTH_RATE_LIMIT_EXCEEDED'
    | 'AUTH_EMAIL_NOT_VERIFIED'
    | 'AUTH_PASSWORD_RESET_EXPIRED'
    | 'AUTH_PASSWORD_RESET_INVALID';
}

/**
 * Erreur de ressource
 */
export interface ResourceError extends ApiError {
  code: 
    | 'RESOURCE_NOT_FOUND'
    | 'RESOURCE_ALREADY_EXISTS'
    | 'RESOURCE_CONFLICT'
    | 'RESOURCE_FORBIDDEN'
    | 'RESOURCE_UNAUTHORIZED';
}

/**
 * Erreur système
 */
export interface SystemError extends ApiError {
  code: 
    | 'INTERNAL_SERVER_ERROR'
    | 'DATABASE_ERROR'
    | 'CACHE_ERROR'
    | 'EXTERNAL_SERVICE_ERROR'
    | 'NETWORK_ERROR'
    | 'TIMEOUT_ERROR';
}

/**
 * Configuration des messages d'erreur
 */
export type ErrorMessagesConfig = Record<ErrorCode, string>;

/**
 * Options de gestion d'erreur
 */
export interface ErrorHandlingOptions {
  showToast: boolean;
  logToConsole: boolean;
  sendToSentry: boolean;
  retryCount: number;
  retryDelay: number;
}

/**
 * Handler d'erreur
 */
export interface ErrorHandler {
  handle(error: unknown): Promise<void>;
  transform(error: unknown): ApiError;
  shouldRetry(error: ApiError): boolean;
}

/**
 * Contexte d'erreur pour le logging
 */
export interface ErrorContext {
  userId?: string;
  sessionId?: string;
  ipAddress?: string;
  userAgent?: string;
  requestBody?: unknown;
  queryParams?: Record<string, unknown>;
  headers?: Record<string, string>;
}

/**
 * Statistiques d'erreur
 */
export interface ErrorStats {
  totalErrors: number;
  errorsByCode: Record<ErrorCode, number>;
  errorsByPath: Record<string, number>;
  lastErrorAt: string;
  mostCommonError?: ErrorCode;
}

/**
 * Factory pour créer des erreurs API
 */
export interface ErrorFactory {
  createValidationError(
    details: ValidationErrorDetail[],
    context?: Partial<ApiError>
  ): ValidationError;
  
  createAuthError(
    code: AuthError['code'],
    message?: string,
    context?: Partial<ApiError>
  ): AuthError;
  
  createResourceError(
    code: ResourceError['code'],
    message?: string,
    context?: Partial<ApiError>
  ): ResourceError;
  
  createSystemError(
    code: SystemError['code'],
    message?: string,
    context?: Partial<ApiError>
  ): SystemError;
}