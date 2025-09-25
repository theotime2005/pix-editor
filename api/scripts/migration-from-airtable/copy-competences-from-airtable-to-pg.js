import { knex } from '../../db/knex-database-connection.js';
import { ScriptRunner } from '../../lib/application/scripts/script-runner.js';
import { Script } from '../../lib/application/scripts/script.js';
import { copyCompetencesFromAirtableToPg } from '../../lib/infrastructure/repositories/migration-from-airtable/copy-competences-from-airtable-to-pg.js';

export class CopyCompetencesFromAirtableToPg extends Script {

  constructor() {
    super({
      description: 'Copie des compétences de Airtable vers Postgres',
      permanent: false,
      options: {},
    });
  }

  async handle({ logger }) {
    await copyCompetencesFromAirtableToPg({ knex, logger });
  }
}

await ScriptRunner.execute(import.meta.url, CopyCompetencesFromAirtableToPg);
