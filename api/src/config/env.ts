/**
 * Configuration des environnements
 * Ce fichier centralise toutes les variables d'environnement
 * avec des valeurs par défaut et validation basique.
 */

import dotenv from 'dotenv';
import path from 'path';

// Charger les variables d'environnement selon NODE_ENV
const envFile = process.env.NODE_ENV === 'test' 
  ? '.env.test' 
  : process.env.NODE_ENV === 'production' 
    ? '.env.production' 
    : '.env.local';

dotenv.config({ path: path.resolve(process.cwd(), envFile) });

// Interface pour la configuration typée
export interface EnvConfig {
  // Environnement
  NODE_ENV: 'development' | 'production' | 'test';
  
  // API
  API_PORT: number;
  API_HOST: string;
  API_BASE_URL: string;
  API_CORS_ORIGIN: string;
  
  // JWT
  JWT_SECRET: string;
  JWT_ACCESS_TOKEN_EXPIRY: string;
  JWT_REFRESH_TOKEN_EXPIRY: string;
  JWT_ISSUER: string;
  
  // Base de données
  POSTGRES_HOST: string;
  POSTGRES_PORT: number;
  POSTGRES_DB: string;
  POSTGRES_USER: string;
  POSTGRES_PASSWORD: string;
  
  MONGODB_URI: string;
  MONGODB_DB: string;
  
  REDIS_HOST: string;
  REDIS_PORT: number;
  REDIS_PASSWORD: string;
  REDIS_DB: number;
  
  // Sécurité
  BCRYPT_SALT_ROUNDS: number;
  RATE_LIMIT_WINDOW_MS: number;
  RATE_LIMIT_MAX_REQUESTS: number;
  
  // Email
  EMAIL_PROVIDER: 'mock' | 'sendgrid' | 'ses';
  SENDGRID_API_KEY: string;
  EMAIL_FROM: string;
  EMAIL_VERIFICATION_URL: string;
  PASSWORD_RESET_URL: string;
  
  // Frontend
  FRONTEND_URL: string;
  FRONTEND_API_BASE_URL: string;
  
  // Logging
  LOG_LEVEL: 'error' | 'warn' | 'info' | 'debug' | 'trace';
  LOG_FORMAT: 'json' | 'simple';
  
  // Monitoring
  PROMETHEUS_METRICS_ENABLED: boolean;
  HEALTH_CHECK_ENDPOINTS_ENABLED: boolean;
}

// Configuration avec valeurs par défaut
const config: EnvConfig = {
  // Environnement
  NODE_ENV: (process.env.NODE_ENV as 'development' | 'production' | 'test') || 'development',
  
  // API
  API_PORT: parseInt(process.env.API_PORT || '3000', 10),
  API_HOST: process.env.API_HOST || '0.0.0.0',
  API_BASE_URL: process.env.API_BASE_URL || 'http://localhost:3000',
  API_CORS_ORIGIN: process.env.API_CORS_ORIGIN || 'http://localhost:3001',
  
  // JWT
  JWT_SECRET: process.env.JWT_SECRET || 'your-super-secret-jwt-key-change-in-production',
  JWT_ACCESS_TOKEN_EXPIRY: process.env.JWT_ACCESS_TOKEN_EXPIRY || '15m',
  JWT_REFRESH_TOKEN_EXPIRY: process.env.JWT_REFRESH_TOKEN_EXPIRY || '7d',
  JWT_ISSUER: process.env.JWT_ISSUER || 'auth-api',
  
  // Base de données
  POSTGRES_HOST: process.env.POSTGRES_HOST || 'localhost',
  POSTGRES_PORT: parseInt(process.env.POSTGRES_PORT || '5432', 10),
  POSTGRES_DB: process.env.POSTGRES_DB || 'auth_db',
  POSTGRES_USER: process.env.POSTGRES_USER || 'auth_user',
  POSTGRES_PASSWORD: process.env.POSTGRES_PASSWORD || 'auth_password',
  
  MONGODB_URI: process.env.MONGODB_URI || 'mongodb://localhost:27017/auth_logs',
  MONGODB_DB: process.env.MONGODB_DB || 'auth_logs',
  
  REDIS_HOST: process.env.REDIS_HOST || 'localhost',
  REDIS_PORT: parseInt(process.env.REDIS_PORT || '6379', 10),
  REDIS_PASSWORD: process.env.REDIS_PASSWORD || '',
  REDIS_DB: parseInt(process.env.REDIS_DB || '0', 10),
  
  // Sécurité
  BCRYPT_SALT_ROUNDS: parseInt(process.env.BCRYPT_SALT_ROUNDS || '12', 10),
  RATE_LIMIT_WINDOW_MS: parseInt(process.env.RATE_LIMIT_WINDOW_MS || '900000', 10),
  RATE_LIMIT_MAX_REQUESTS: parseInt(process.env.RATE_LIMIT_MAX_REQUESTS || '100', 10),
  
  // Email
  EMAIL_PROVIDER: (process.env.EMAIL_PROVIDER as 'mock' | 'sendgrid' | 'ses') || 'mock',
  SENDGRID_API_KEY: process.env.SENDGRID_API_KEY || '',
  EMAIL_FROM: process.env.EMAIL_FROM || 'noreply@auth-project.com',
  EMAIL_VERIFICATION_URL: process.env.EMAIL_VERIFICATION_URL || 'http://localhost:3001/verify-email',
  PASSWORD_RESET_URL: process.env.PASSWORD_RESET_URL || 'http://localhost:3001/reset-password',
  
  // Frontend
  FRONTEND_URL: process.env.FRONTEND_URL || 'http://localhost:3001',
  FRONTEND_API_BASE_URL: process.env.FRONTEND_API_BASE_URL || 'http://localhost:3000/api',
  
  // Logging
  LOG_LEVEL: (process.env.LOG_LEVEL as 'error' | 'warn' | 'info' | 'debug' | 'trace') || 'debug',
  LOG_FORMAT: (process.env.LOG_FORMAT as 'json' | 'simple') || 'json',
  
  // Monitoring
  PROMETHEUS_METRICS_ENABLED: process.env.PROMETHEUS_METRICS_ENABLED === 'true',
  HEALTH_CHECK_ENDPOINTS_ENABLED: process.env.HEALTH_CHECK_ENDPOINTS_ENABLED === 'true',
};

// Validation basique pour la production
if (config.NODE_ENV === 'production') {
  const required = ['JWT_SECRET', 'POSTGRES_PASSWORD'];
  const missing = required.filter(key => !process.env[key]);
  
  if (missing.length > 0) {
    throw new Error(`Variables d'environnement manquantes en production: ${missing.join(', ')}`);
  }
  
  if (config.JWT_SECRET === 'your-super-secret-jwt-key-change-in-production') {
    throw new Error('JWT_SECRET doit être changé en production');
  }
}

export default config;