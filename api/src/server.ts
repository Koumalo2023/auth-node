import Fastify from 'fastify';
import cors from '@fastify/cors';
import helmet from '@fastify/helmet';
import config from './config/env';

// Créer l'instance Fastify
const fastify = Fastify({
  logger: {
    level: config.LOG_LEVEL,
    transport: config.NODE_ENV === 'development' && config.LOG_FORMAT !== 'json'
      ? {
          target: 'pino-pretty',
          options: {
            colorize: true,
            translateTime: 'HH:MM:ss Z',
            ignore: 'pid,hostname',
          }
        }
      : undefined,
  },
});

// Enregistrer les plugins
async function registerPlugins() {
  // CORS
  await fastify.register(cors, {
    origin: config.API_CORS_ORIGIN,
    credentials: true,
  });

  // Helmet pour les headers de sécurité
  await fastify.register(helmet, {
    contentSecurityPolicy: {
      directives: {
        defaultSrc: ["'self'"],
        styleSrc: ["'self'", "'unsafe-inline'"],
        scriptSrc: ["'self'"],
      },
    },
  });

  // Routes de santé
  fastify.get('/health', async () => {
    return { 
      status: 'ok', 
      timestamp: new Date().toISOString(),
      service: 'auth-api',
      environment: config.NODE_ENV,
    };
  });

  fastify.get('/health/db', async () => {
    // Vérifications de base de données (à implémenter)
    return {
      postgres: 'connected', // À vérifier réellement
      redis: 'connected', // À vérifier réellement
      mongodb: 'connected', // À vérifier réellement
      timestamp: new Date().toISOString(),
    };
  });

  // Route racine
  fastify.get('/', async () => {
    return {
      message: 'API d\'authentification',
      version: '0.1.0',
      documentation: '/docs',
      health: '/health',
      environment: config.NODE_ENV,
    };
  });
}

// Démarrer le serveur
async function startServer() {
  try {
    await registerPlugins();
    
    await fastify.listen({
      port: config.API_PORT,
      host: config.API_HOST,
    });

    console.log(`🚀 Serveur API démarré sur ${config.API_BASE_URL}`);
    console.log(`📊 Environnement: ${config.NODE_ENV}`);
    console.log(`🔧 Configuration:`);
    console.log(`   - Port: ${config.API_PORT}`);
    console.log(`   - CORS Origin: ${config.API_CORS_ORIGIN}`);
    console.log(`   - Frontend URL: ${config.FRONTEND_URL}`);
    console.log(`📚 Documentation: ${config.API_BASE_URL}/docs`);
    console.log(`🏥 Health check: ${config.API_BASE_URL}/health`);

  } catch (err) {
    fastify.log.error(err);
    process.exit(1);
  }
}

// Gestion des signaux d'arrêt
process.on('SIGINT', async () => {
  console.log('🛑 Arrêt du serveur...');
  await fastify.close();
  process.exit(0);
});

process.on('SIGTERM', async () => {
  console.log('🛑 Arrêt du serveur...');
  await fastify.close();
  process.exit(0);
});

export { fastify, startServer };