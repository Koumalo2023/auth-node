/**
 * Types pour le monitoring et la santé
 * Ces types sont partagés entre le frontend et le backend
 */

/**
 * Statut de santé
 */
export type HealthStatus = 'healthy' | 'degraded' | 'unhealthy';

/**
 * Statut de santé de l'application
 */
export interface ApplicationHealth {
  status: HealthStatus;
  timestamp: string;
  version: string;
  uptime: number;
  environment: string;
  dependencies: DependencyHealth[];
}

/**
 * Santé d'une dépendance
 */
export interface DependencyHealth {
  name: string;
  type: 'database' | 'cache' | 'external_service' | 'internal_service';
  status: HealthStatus;
  responseTime: number;
  error?: string;
  lastChecked: string;
}

/**
 * Santé de la base de données
 */
export interface DatabaseHealth {
  status: HealthStatus;
  databases: DatabaseStatus[];
}

/**
 * Statut d'une base de données spécifique
 */
export interface DatabaseStatus {
  name: 'postgresql' | 'mongodb' | 'redis';
  status: 'connected' | 'disconnected' | 'slow';
  responseTime: number;
  error?: string;
  connections?: number;
  version?: string;
}

/**
 * Santé du cache Redis
 */
export interface CacheHealth {
  status: HealthStatus;
  responseTime: number;
  memoryUsed: number;
  connectedClients: number;
  error?: string;
  keysCount?: number;
  hitRate?: number;
}

/**
 * Métriques de performance
 */
export interface PerformanceMetrics {
  timestamp: string;
  cpuUsage: number;
  memoryUsage: number;
  memoryTotal: number;
  uptime: number;
  activeRequests: number;
  totalRequests: number;
  errorRate: number;
  responseTimeP95: number;
  responseTimeP99: number;
}

/**
 * Métriques d'application
 */
export interface ApplicationMetrics {
  timestamp: string;
  users: {
    total: number;
    active: number;
    newToday: number;
  };
  auth: {
    logins: number;
    failedLogins: number;
    registrations: number;
    passwordResets: number;
  };
  requests: {
    total: number;
    byMethod: Record<string, number>;
    byEndpoint: Record<string, number>;
    byStatus: Record<number, number>;
  };
  errors: {
    total: number;
    byType: Record<string, number>;
  };
}

/**
 * Configuration du monitoring
 */
export interface MonitoringConfig {
  enabled: boolean;
  collectionInterval: number;
  retentionDays: number;
  alertThresholds: AlertThresholds;
  notificationChannels: NotificationChannel[];
}

/**
 * Seuils d'alerte
 */
export interface AlertThresholds {
  cpuUsage: number;
  memoryUsage: number;
  errorRate: number;
  responseTime: number;
  databaseResponseTime: number;
  cacheHitRate: number;
}

/**
 * Canal de notification
 */
export interface NotificationChannel {
  type: 'email' | 'slack' | 'webhook' | 'pagerduty';
  enabled: boolean;
  config: Record<string, unknown>;
}

/**
 * Alerte de monitoring
 */
export interface MonitoringAlert {
  id: string;
  severity: 'info' | 'warning' | 'error' | 'critical';
  title: string;
  message: string;
  source: string;
  metric: string;
  value: number;
  threshold: number;
  timestamp: string;
  acknowledged: boolean;
  acknowledgedBy?: string;
  acknowledgedAt?: string;
}

/**
 * Dashboard de monitoring
 */
export interface MonitoringDashboard {
  health: ApplicationHealth;
  performance: PerformanceMetrics;
  metrics: ApplicationMetrics;
  alerts: MonitoringAlert[];
  lastUpdated: string;
}

/**
 * Requête de métriques
 */
export interface MetricsQuery {
  metric: string;
  timeframe: '1h' | '6h' | '24h' | '7d' | '30d';
  aggregation?: 'avg' | 'sum' | 'min' | 'max' | 'count';
  filters?: Record<string, string>;
}

/**
 * Réponse de métriques
 */
export interface MetricsResponse {
  metric: string;
  timeframe: string;
  data: MetricDataPoint[];
  aggregation: string;
  unit?: string;
}

/**
 * Point de données de métrique
 */
export interface MetricDataPoint {
  timestamp: string;
  value: number;
}

/**
 * Configuration des logs
 */
export interface LoggingConfig {
  level: 'error' | 'warn' | 'info' | 'debug' | 'trace';
  transport: 'console' | 'file' | 'elasticsearch' | 'loki';
  format: 'json' | 'text';
  retention: number;
}

/**
 * Entrée de log
 */
export interface LogEntry {
  timestamp: string;
  level: string;
  message: string;
  context: Record<string, unknown>;
  requestId?: string;
  userId?: string;
  sessionId?: string;
  ipAddress?: string;
  userAgent?: string;
}

/**
 * Audit trail
 */
export interface AuditTrail {
  id: string;
  action: string;
  actor: {
    id: string;
    type: 'user' | 'system' | 'service';
    name?: string;
  };
  resource: {
    type: string;
    id?: string;
  };
  timestamp: string;
  changes?: Record<string, {
    old: unknown;
    new: unknown;
  }>;
  metadata?: Record<string, unknown>;
  ipAddress?: string;
  userAgent?: string;
}