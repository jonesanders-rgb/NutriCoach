import EmbeddedPostgres from 'embedded-postgres';

const pg = new EmbeddedPostgres({
  databaseDir: './data/pg',
  user: 'nutricoach',
  password: 'nutricoach',
  port: 5432,
  persistent: true,
});

console.log('Starting embedded PostgreSQL...');
await pg.initialise();
await pg.start();
console.log('PostgreSQL running on port 5432');

// Create the database
try {
  await pg.createDatabase('nutricoach');
  console.log('Database "nutricoach" created');
} catch (e) {
  console.log('Database "nutricoach" already exists or:', e.message);
}

// Install extensions
const client = pg.getPgClient();
await client.connect();
try {
  await client.query('CREATE EXTENSION IF NOT EXISTS "uuid-ossp"');
  console.log('Extensions installed');
} catch (e) {
  console.log('Extension note:', e.message);
}
await client.end();

console.log('\nPostgreSQL is ready!');
console.log('Connection: postgresql://nutricoach:nutricoach@localhost:5432/nutricoach');
console.log('\nPress Ctrl+C to stop...');

// Keep running
process.on('SIGINT', async () => {
  console.log('\nStopping PostgreSQL...');
  await pg.stop();
  process.exit(0);
});

setInterval(() => {}, 1000 * 60);
