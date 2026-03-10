/**
 * Package @auth-project/types
 * Types TypeScript partagés entre le frontend et le backend
 * 
 * Ce package contient tous les contrats de type pour l'API d'authentification
 * Il sert de source de vérité pour le développement frontend et backend
 */

// Ré-exporter tous les types
export * from './auth';
export * from './user';
export * from './errors';
export * from './health';

// Types utilitaires communs
export * from './common';

// Types d'API (requêtes/réponses)
export * from './api';