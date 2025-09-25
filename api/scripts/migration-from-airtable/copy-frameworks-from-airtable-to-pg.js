import { knex } from '../../db/knex-database-connection.js';
import { ScriptRunner } from '../../lib/application/scripts/script-runner.js';
import { Script } from '../../lib/application/scripts/script.js';
import { copyFrameworksFromAirtableToPg } from '../../lib/infrastructure/repositories/migration-from-airtable/copy-frameworks-from-airtable-to-pg.js';

export class CopyFrameworksFromAirtableToPg extends Script {

  constructor() {
    super({
      description: 'Copie des référentiels de Airtable vers Postgres',
      permanent: false,
      options: {},
    });
  }

  async handle({ logger }) {
    await copyFrameworksFromAirtableToPg({ knex, logger });
  }
}

await ScriptRunner.execute(import.meta.url, CopyFrameworksFromAirtableToPg);
