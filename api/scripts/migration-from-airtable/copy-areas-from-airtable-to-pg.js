import { knex } from '../../db/knex-database-connection.js';
import { ScriptRunner } from '../../lib/application/scripts/script-runner.js';
import { Script } from '../../lib/application/scripts/script.js';
import { copyAreasFromAirtableToPg } from '../../lib/infrastructure/repositories/migration-from-airtable/copy-areas-from-airtable-to-pg.js';

export class CopyAreasFromAirtableToPg extends Script {

  constructor() {
    super({
      description: 'Copie des domaines de Airtable vers Postgres',
      permanent: false,
      options: {},
    });
  }

  async handle({ logger }) {
    await copyAreasFromAirtableToPg({ knex, logger });
  }
}

await ScriptRunner.execute(import.meta.url, CopyAreasFromAirtableToPg);
