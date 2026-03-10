/**
 * Types utilitaires communs
 * Ces types sont partagés entre le frontend et le backend
 */

/**
 * Pagination
 */
export interface Pagination {
  page: number;
  limit: number;
  total: number;
  totalPages: number;
}

/**
 * Tri
 */
export interface Sort {
  field: string;
  direction: 'asc' | 'desc';
}

/**
 * Filtres génériques
 */
export interface Filters {
  [key: string]: unknown;
}

/**
 * Réponse paginée
 */
export interface PaginatedResponse<T> {
  data: T[];
  pagination: Pagination;
  sort?: Sort;
  filters?: Filters;
}

/**
 * Environnement d'exécution
 */
export type Environment = 'development' | 'staging' | 'production' | 'test';

/**
 * Configuration d'API
 */
export interface ApiConfig {
  baseUrl: string;
  timeout: number;
  headers: Record<string, string>;
  withCredentials: boolean;
}

/**
 * Options de requête HTTP
 */
export interface RequestOptions {
  method: 'GET' | 'POST' | 'PUT' | 'DELETE' | 'PATCH';
  headers?: Record<string, string>;
  params?: Record<string, unknown>;
  data?: unknown;
  timeout?: number;
  withCredentials?: boolean;
}

/**
 * Réponse HTTP standard
 */
export interface HttpResponse<T = unknown> {
  status: number;
  statusText: string;
  data: T;
  headers: Record<string, string>;
  config: RequestOptions;
}

/**
 * Événement de chargement
 */
export interface LoadingEvent {
  isLoading: boolean;
  progress?: number;
  estimatedTime?: number;
}

/**
 * Notification
 */
export interface Notification {
  id: string;
  type: 'success' | 'error' | 'warning' | 'info';
  title: string;
  message: string;
  duration?: number;
  action?: {
    label: string;
    onClick: () => void;
  };
  timestamp: string;
}

/**
 * Validation de formulaire
 */
export interface FormValidation {
  isValid: boolean;
  errors: Record<string, string[]>;
  touched: Record<string, boolean>;
  dirty: boolean;
}

/**
 * État de chargement
 */
export interface LoadingState {
  isLoading: boolean;
  error: string | null;
  progress: number;
  loaded: number;
  total: number;
}

/**
 * Cache
 */
export interface CacheEntry<T> {
  data: T;
  timestamp: number;
  expiresAt: number;
  hits: number;
}

/**
 * Configuration de cache
 */
export interface CacheConfig {
  ttl: number;
  maxSize: number;
  strategy: 'lru' | 'fifo' | 'lfu';
}

/**
 * Métadonnées
 */
export interface Metadata {
  createdAt: string;
  updatedAt: string;
  createdBy?: string;
  updatedBy?: string;
  version: number;
}

/**
 * Localisation
 */
export interface Localization {
  language: string;
  timezone: string;
  currency: string;
  dateFormat: string;
  timeFormat: string;
}

/**
 * Thème
 */
export interface Theme {
  mode: 'light' | 'dark' | 'auto';
  primaryColor: string;
  secondaryColor: string;
  backgroundColor: string;
  textColor: string;
  borderRadius: number;
  spacing: number;
}

/**
 * Configuration d'accessibilité
 */
export interface AccessibilityConfig {
  reducedMotion: boolean;
  highContrast: boolean;
  fontSize: number;
  screenReader: boolean;
}

/**
 * Préférences d'application utilisateur
 */
export interface AppUserPreferences {
  language: string;
  timezone: string;
  theme: Theme;
  notifications: {
    email: boolean;
    push: boolean;
    inApp: boolean;
  };
  accessibility: AccessibilityConfig;
}

/**
 * Configuration de fonctionnalité
 */
export interface FeatureConfig {
  enabled: boolean;
  permissions: string[];
  limits: Record<string, number>;
  settings: Record<string, unknown>;
}

/**
 * Version
 */
export interface Version {
  major: number;
  minor: number;
  patch: number;
  build?: string;
  prerelease?: string;
}

/**
 * Comparaison de versions
 */
export interface VersionComparison {
  current: Version;
  latest: Version;
  isUpToDate: boolean;
  updateAvailable: boolean;
  breakingChanges: boolean;
  changelog: string;
}

/**
 * Audit
 */
export interface Audit {
  action: string;
  actor: string;
  timestamp: string;
  ipAddress?: string;
  userAgent?: string;
  resource?: string;
  resourceId?: string;
  changes?: Record<string, {
    old: unknown;
    new: unknown;
  }>;
  metadata?: Record<string, unknown>;
}