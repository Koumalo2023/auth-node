import { startServer } from './server-simple';
import config from './config/env';

console.log('🚀 Démarrage de l\'API d\'authentification...');
console.log(`📊 Environnement: ${config.NODE_ENV}`);
console.log(`🔧 Configuration chargée:`);
console.log(`   - Port API: ${config.API_PORT}`);
console.log(`   - Base de données: ${config.POSTGRES_HOST}:${config.POSTGRES_PORT}/${config.POSTGRES_DB}`);
console.log(`   - Frontend: ${config.FRONTEND_URL}`);

// Validation des variables en production
if (config.NODE_ENV === 'production') {
  console.log('⚠️  Mode production - vérification des variables de sécurité...');
  
  if (config.JWT_SECRET.includes('change-in-production')) {
    console.error('❌ ERREUR: JWT_SECRET doit être changé en production!');
    process.exit(1);
  }
  
  console.log('✅ Configuration production valide');
}

// Démarrer le serveur
startServer().catch((error) => {
  console.error('❌ Erreur lors du démarrage du serveur:', error);
  process.exit(1);
});