import * as airtable from '../../airtable.js';

export async function copyFrameworksFromAirtableToPg({ knex, logger }) {
  const airtableFrameworks = await airtable.findRecords('Referentiel', {
    fields: ['Nom'],
  });
  logger.info({ count: airtableFrameworks.length }, 'Loaded frameworks from airtable');

  const frameworks = airtableFrameworks.map((record) => ({
    id: record.id,
    name: record.get('Nom'),
    createdAt: record._rawJson.createdTime,
    updatedAt: knex.fn.now(),
  }));

  await knex.insert(frameworks).into('frameworks').onConflict('id').merge();
  logger.info({ count: frameworks.length }, 'Inserted frameworks into postgres');
}
