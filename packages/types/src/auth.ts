/**
 * Types pour l'authentification
 * Ces types sont partagés entre le frontend et le backend
 */

import { UserProfile } from './user';

/**
 * Requête de connexion
 */
export interface LoginRequest {
  email: string;
  password: string;
  rememberMe?: boolean;
}

/**
 * Requête d'inscription
 */
export interface RegisterRequest {
  email: string;
  password: string;
  firstName: string;
  lastName: string;
}

/**
 * Réponse d'authentification (login/register/refresh)
 */
export interface AuthResponse {
  accessToken: string;
  expiresIn: number;
  tokenType: 'Bearer';
  refreshToken?: string;
  user: UserProfile;
}

/**
 * Requête de réinitialisation de mot de passe
 */
export interface PasswordResetRequest {
  email: string;
}

/**
 * Confirmation de réinitialisation de mot de passe
 */
export interface PasswordResetConfirm {
  token: string;
  newPassword: string;
}

/**
 * Requête de vérification d'email
 */
export interface EmailVerificationRequest {
  token: string;
}

/**
 * Politique de mot de passe
 */
export interface PasswordPolicy {
  minLength: number;
  requireUppercase: boolean;
  requireLowercase: boolean;
  requireNumbers: boolean;
  requireSpecialChars: boolean;
}

/**
 * Configuration des tokens JWT
 */
export interface JwtConfig {
  accessTokenExpiry: number; // en secondes
  refreshTokenExpiry: number; // en secondes
  issuer: string;
  audience: string;
}

/**
 * Données du token JWT décodé
 */
export interface JwtPayload {
  sub: string; // User ID
  email: string;
  firstName: string;
  lastName: string;
  iat: number; // Issued at
  exp: number; // Expiration
  iss: string; // Issuer
  aud: string; // Audience
  jti?: string; // JWT ID
}

/**
 * État d'authentification côté client
 */
export interface AuthState {
  isAuthenticated: boolean;
  user: UserProfile | null;
  accessToken: string | null;
  isLoading: boolean;
  error: string | null;
}

/**
 * Options de configuration d'authentification
 */
export interface AuthOptions {
  autoRefresh: boolean;
  refreshThreshold: number; // en secondes avant expiration
  storageKey: string;
}

/**
 * Hook d'authentification (pour usage frontend)
 */
export interface UseAuthReturn {
  login: (credentials: LoginRequest) => Promise<AuthResponse>;
  register: (data: RegisterRequest) => Promise<AuthResponse>;
  logout: () => Promise<void>;
  refreshToken: () => Promise<AuthResponse>;
  requestPasswordReset: (email: string) => Promise<void>;
  confirmPasswordReset: (data: PasswordResetConfirm) => Promise<void>;
  verifyEmail: (token: string) => Promise<void>;
  state: AuthState;
}