import { inject as service } from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import * as Sentry from '@sentry/ember';
import { LinkTo } from '@ember/routing';
import Select from 'pixeditor/components/field/select.hbs';
import NewFramework from 'pixeditor/components/popin/new-framework.hbs';
import AccordionList from 'ember-a11y-accordion/addon/components/accordion-list';

export default class Navigation extends Component {
  addFrameworkLabel = 'Créer un nouveau référentiel';

  @service access;
  @service currentData;
  @service loader;
  @service notify;
  @service router;
  @service store;

  @tracked _selectedFramework;
  @tracked newFramework;
  @tracked displayNewFrameworkPopIn;

    get areas() {
      return this.currentData.getAreas();
    }

    get frameworks() {
      return this.currentData.getFrameworks() || [];
    }

    get framework() {
      return this.currentData.getFramework();
    }

    get selectedFramework() {
      if (this._selectedFramework) {
        return this._selectedFramework;
      }
      return this.frameworkList.find((item) => {
        if (this.currentData.getFramework()) {
          return item.label === this.currentData.getFramework().name;
        }
      });
    }

    get frameworkList() {
      const frameworkList = this.frameworks.map((framework) => ({
        label: framework.name,
        data: framework,
      }));
      if (this.access.isAdmin()) {
        frameworkList.push({
          label: this.addFrameworkLabel,
          data: 'create',
        });
      }
      return frameworkList;
    }

    get mayCreateCompetence() {
      return this.access.isAdmin() && !this.currentData.isPixFramework;
    }

    get mayCreateArea() {
      return this.access.isAdmin() && !this.currentData.isPixFramework;
    }

  @action
    setFramework(item) {
      if (item.data === 'create') {
        this._openNewFrameworkPopIn();
        return;
      }
      this.currentData.setFramework(item.data);
      this._selectedFramework = item;
    }

  @action
    _openNewFrameworkPopIn() {
      this.newFramework = this.store.createRecord('framework', {});
      this.displayNewFrameworkPopIn = true;
    }

  @action
    closeNewFrameworkPopIn() {
      this.store.deleteRecord(this.newFramework);
      this.displayNewFrameworkPopIn = false;
    }

  @action
  async saveFramework() {
      try {
        const router = this.router;
        this.loader.start();
        await this.newFramework.save();
        this.setFramework({
          label: this.newFramework.name,
          data: this.newFramework,
        });
        this.notify.message('Référentiel créé');
        this.displayNewFrameworkPopIn = false;
        router.transitionTo('authenticated');
      } catch (error) {
        Sentry.captureException(error);
        console.log(error);
        this.notify.error('Erreur lors de la création du Référentiel');
      } finally {
        this.loader.stop();
      }
    }

  <template>
    {{#if @displayFrameworkList}}
      <Select id="select-framework" @value={{this.selectedFramework}} @options={{this.frameworkList}} @setValue={{this.setFramework}} @edition={{true}} @ariaLabel="Sélectionner un référentiel"/>
    {{/if}}
    <AccordionList as |accordion|>
      {{#each this.areas as |area|}}
        <accordion.item as |accordionItem|>
          <accordionItem.header data-test-area-item @class="title">
            <i class="dropdown icon"></i>
            <span>{{area.name}}</span>
          </accordionItem.header>
          <accordionItem.panel>
            <div class="content">
              {{#each area.sortedCompetences as |competence|}}
                <LinkTo
                  data-test-competence-item
                  @route="authenticated.competence"
                  @model={{competence.id}}
                  class="item"
                  @query={{hash leftMaximized=false}}
                  {{on "click" @close}}
                >
                  {{competence.name}}
                </LinkTo>
              {{/each}}
              {{#if this.mayCreateCompetence}}
                <LinkTo
                  data-test-add-competence
                  @route="authenticated.competence-management.new"
                  @model={{area.id}}
                  class="item"
                  {{on "click" @close}}
                >
                  <i class="plus square icon"></i>Ajouter une compétence
                </LinkTo>
              {{/if}}
            </div>
          </accordionItem.panel>
        </accordion.item>
      {{/each}}
      {{#if this.mayCreateArea}}
        <LinkTo data-test-add-area @route="authenticated.area-management.new" @model={{this.framework.id}} class="item" {{on "click" @close}}><i class="plus square icon"></i>Ajouter un domaine</LinkTo>
      {{/if}}
    </AccordionList>
    <NewFramework
      @framework={{this.newFramework}}
      @close={{this.closeNewFrameworkPopIn}}
      @save={{this.saveFramework}}
      @showModal={{this.displayNewFrameworkPopIn}}
    />
  </template>
}
