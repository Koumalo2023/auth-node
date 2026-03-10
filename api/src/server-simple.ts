import Fastify from 'fastify';
import config from './config/env';

// Créer l'instance Fastify simple
const fastify = Fastify({
  logger: true,
});

// Routes de base
fastify.get('/health', async () => {
  return { 
    status: 'ok', 
    timestamp: new Date().toISOString(),
    service: 'auth-api',
    environment: config.NODE_ENV,
  };
});

fastify.get('/', async () => {
  return {
    message: 'API d\'authentification',
    version: '0.1.0',
    documentation: 'À venir',
    health: '/health',
    environment: config.NODE_ENV,
  };
});

// Démarrer le serveur
async function startServer() {
  try {
    await fastify.listen({
      port: config.API_PORT,
      host: config.API_HOST,
    });

    console.log(`🚀 Serveur API démarré sur http://${config.API_HOST}:${config.API_PORT}`);
    console.log(`📊 Environnement: ${config.NODE_ENV}`);
    console.log(`🏥 Health check: http://${config.API_HOST}:${config.API_PORT}/health`);

  } catch (err) {
    console.error('Erreur lors du démarrage du serveur:', err);
    process.exit(1);
  }
}

export { fastify, startServer };