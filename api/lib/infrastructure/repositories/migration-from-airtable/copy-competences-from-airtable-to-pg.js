import * as airtable from '../../airtable.js';

export async function copyCompetencesFromAirtableToPg({ knex, logger }) {
  const airtableCompetences = await airtable.findRecords('Competences', {
    fields: ['id persistant', 'Sous-domaine', 'Domaine (id persistant)'],
  });
  logger.info({ count: airtableCompetences.length }, 'Loaded competences from airtable');

  const competences = airtableCompetences.map((record) => ({
    id: record.get('id persistant'),
    index: record.get('Sous-domaine'),
    areaId: record.get('Domaine (id persistant)')[0],
    createdAt: record._rawJson.createdTime,
    updatedAt: knex.fn.now(),
  }));

  await knex.insert(competences).into('competences').onConflict('id').merge();
  logger.info({ count: competences.length }, 'Inserted competences into postgres');
}
