const { Sequelize } = require('sequelize');
const { readFileSync } = require('node:fs');

function createDatabase(env = process.env) {
  const { DB_NAME, DB_USER, DB_PASSWORD } = env;
  if (!DB_NAME || !DB_USER || !DB_PASSWORD) {
    throw new Error('Configura DB_NAME, DB_USER y DB_PASSWORD en backend/.env.');
  }

  return new Sequelize(DB_NAME, DB_USER, DB_PASSWORD, {
    dialect: 'mysql',
    host: env.DB_HOST || '127.0.0.1',
    port: Number(env.DB_PORT || 3307),
    dialectOptions: {
      connectTimeout: 25000,
      ...(env.DB_SERVER_PUBLIC_KEY_FILE && {
        serverPublicKey: readFileSync(env.DB_SERVER_PUBLIC_KEY_FILE, 'utf8'),
      }),
    },
    pool: { acquire: 30000 },
    logging: false,
  });
}

module.exports = { createDatabase };
