import { inject as service } from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import * as Sentry from '@sentry/ember';
import { LinkTo } from '@ember/routing';
import PixSelect from '@1024pix/pix-ui/components/pix-select';
import NewFramework from '../pop-in/new-framework';
import { on } from '@ember/modifier';
import { hash } from '@ember/helper';
import PixAccordions from '@1024pix/pix-ui/components/pix-accordions';
import Component from '@glimmer/component';

export default class Navigation extends Component {
  addFrameworkLabel = 'Créer un nouveau référentiel';

  @service access;
  @service currentData;
  @service loader;
  @service notify;
  @service router;
  @service store;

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
    return this.frameworkList.find((item) => {
      if (this.framework) {
        return item.label === this.currentData.getFramework().name;
      }
    });
  }

  get frameworkList() {
    const frameworkList = this.frameworks.map((framework) => ({
      label: framework.name,
      value: framework,
    }));
    if (this.access.isAdmin()) {
      frameworkList.push({
        label: this.addFrameworkLabel,
        value: 'create',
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
      if (item.value === 'create') {
        this._openNewFrameworkPopIn();
        return;
      }
      this.currentData.setFramework(item);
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
        this.setFramework(this.newFramework);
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
    <div class="pix-accordeon-wrapper">
      {{#if @displayFrameworkList}}
        <PixSelect
          @id="select-framework"
          @options={{this.frameworkList}}
          @value={{this.selectedFramework.label}}
          @onChange={{this.setFramework}}
          @multiple={{false}}
          @ariaLabel="Sélectionner un référentiel"
        />
      {{/if}}
      {{#each this.areas as |area|}}
        <PixAccordions>
          <:title>
            <span>{{area.name}}</span>
          </:title>
          <:content>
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
                  <i class="plus square icon"></i><span class="add-competence">Ajouter une compétence</span>
                </LinkTo>
              {{/if}}
            </div>
          </:content>
        </PixAccordions>
      {{/each}}
    </div>
    {{#if this.mayCreateArea}}
      <LinkTo
        data-test-add-area
        @route="authenticated.area-management.new"
        @model={{this.framework.id}}
        class="item"
        {{on "click" @close}}
      >
        <i class="plus square icon"></i>
        Ajouter un domaine
      </LinkTo>
    {{/if}}
    <NewFramework
      @framework={{this.newFramework}}
      @close={{this.closeNewFrameworkPopIn}}
      @save={{this.saveFramework}}
      @showModal={{this.displayNewFrameworkPopIn}}
    />
  </template>
}
