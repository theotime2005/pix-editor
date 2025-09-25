import * as airtable from '../../airtable.js';

export async function copyAreasFromAirtableToPg({ knex, logger }) {
  const airtableAreas = await airtable.findRecords('Domaines', {
    fields: ['id persistant', 'Code', 'Couleur', 'Referentiel'],
  });
  logger.info({ count: airtableAreas.length }, 'Loaded areas from airtable');

  const areas = airtableAreas.map((record) => ({
    id: record.get('id persistant'),
    code: record.get('Code'),
    color: record.get('Couleur'),
    frameworkId: record.get('Referentiel')[0],
    createdAt: record._rawJson.createdTime,
    updatedAt: knex.fn.now(),
  }));

  await knex.insert(areas).into('areas').onConflict('id').merge();
  logger.info({ count: areas.length }, 'Inserted areas into postgres');
}
