/**
 * Types pour la gestion des utilisateurs
 * Ces types sont partagés entre le frontend et le backend
 */

/**
 * Profil utilisateur complet
 */
export interface UserProfile {
  id: string;
  email: string;
  firstName: string;
  lastName: string;
  isEmailVerified: boolean;
  avatarUrl?: string;
  lastLoginAt?: string;
  createdAt: string;
  updatedAt: string;
}

/**
 * Mise à jour du profil utilisateur
 */
export interface UserUpdate {
  firstName?: string;
  lastName?: string;
  currentPassword?: string;
  newPassword?: string;
  email?: string;
}

/**
 * Session utilisateur
 */
export interface UserSession {
  id: string;
  userAgent: string;
  ipAddress: string;
  location?: string;
  lastActivityAt: string;
  createdAt: string;
  isCurrent: boolean;
}

/**
 * Rôle utilisateur
 */
export type UserRole = 'USER' | 'ADMIN' | 'MODERATOR';

/**
 * Permissions utilisateur
 */
export interface UserPermissions {
  canReadUsers: boolean;
  canWriteUsers: boolean;
  canManageRoles: boolean;
  canViewAuditLogs: boolean;
}

/**
 * Préférences utilisateur
 */
export interface UserPreferences {
  language: string;
  timezone: string;
  theme: 'light' | 'dark' | 'auto';
  emailNotifications: boolean;
  twoFactorEnabled: boolean;
}

/**
 * Statistiques utilisateur
 */
export interface UserStats {
  totalLogins: number;
  failedLogins: number;
  lastFailedLogin?: string;
  accountAgeDays: number;
  sessionsCount: number;
}

/**
 * Données utilisateur pour l'administration
 */
export interface AdminUser extends UserProfile {
  role: UserRole;
  isActive: boolean;
  isLocked: boolean;
  lastPasswordChangeAt?: string;
  stats: UserStats;
}

/**
 * Filtres pour la recherche d'utilisateurs
 */
export interface UserFilters {
  search?: string;
  role?: UserRole;
  isActive?: boolean;
  isEmailVerified?: boolean;
  createdAtFrom?: string;
  createdAtTo?: string;
}

/**
 * Pagination des résultats utilisateur
 */
export interface UserPagination {
  page: number;
  limit: number;
  total: number;
  totalPages: number;
}

/**
 * Réponse paginée d'utilisateurs
 */
export interface UsersResponse {
  users: AdminUser[];
  pagination: UserPagination;
  filters: UserFilters;
}

/**
 * Création d'utilisateur par administrateur
 */
export interface AdminCreateUser {
  email: string;
  firstName: string;
  lastName: string;
  password?: string;
  role: UserRole;
  sendWelcomeEmail: boolean;
}

/**
 * Mise à jour d'utilisateur par administrateur
 */
export interface AdminUpdateUser {
  firstName?: string;
  lastName?: string;
  role?: UserRole;
  isActive?: boolean;
  isLocked?: boolean;
}

/**
 * Audit des actions utilisateur
 */
export interface UserAuditLog {
  id: string;
  userId: string;
  action: string;
  resourceType: string;
  resourceId?: string;
  ipAddress: string;
  userAgent?: string;
  metadata?: Record<string, unknown>;
  createdAt: string;
}

/**
 * Validation des données utilisateur
 */
export interface UserValidationRules {
  firstName: {
    minLength: number;
    maxLength: number;
    pattern?: RegExp;
  };
  lastName: {
    minLength: number;
    maxLength: number;
    pattern?: RegExp;
  };
  email: {
    pattern: RegExp;
  };
  password: {
    minLength: number;
    pattern: RegExp;
  };
}