import { render } from '@1024pix/ember-testing-library';
import Service from '@ember/service';
import SidebarMain from 'pixeditor/components/sidebar/main';
import { module, test } from 'qunit';
import sinon from 'sinon';

import { setupIntlRenderingTest } from '../../../setup-intl-rendering';

module('Integration | Component | sidebar/main', function(hooks) {
  setupIntlRenderingTest(hooks);

  let openMenu, openLogout, closeMenu;

  hooks.beforeEach(function() {
    openMenu = sinon.stub();
    openLogout = sinon.stub();
    closeMenu = sinon.stub();
    this.owner.register('service:currentData', MockCurrentData);
  });

  test('it renders', async function(assert) {
    // given
    await render(<template>
    <SidebarMain
      @openMenu={{openMenu}}
      @closeMenu={{closeMenu}}
      @openLogout={{openLogout}}
    /></template>);

    // then
    assert.dom('.sidebar').exists();
  });

  module('the pix1d framework is selected', function() {
    test('displays mission tab', async function(assert) {
      // given
      this.owner.register('service:currentData', class extends MockCurrentData {
        getFramework() {
          return { name: 'Pix 1D' };
        }
      });

      // when
      const screen = await render(<template>
        <SidebarMain
          @openMenu={{openMenu}}
          @openLogout={{openLogout}}
          @closeMenu={{closeMenu}}
        /></template>);

      // then
      assert.dom(screen.getByText('Missions Pix 1D')).exists();
    });
  });

  module('the pix1d framework is not selected', function() {
    test('does not display the Mission Pix 1D', async function(assert) {
      // when
      const screen = await render(<template>
        <SidebarMain
          @openMenu={{openMenu}}
          @openLogout={{openLogout}}
          @closeMenu={{closeMenu}}
        /></template>);

      // then
      assert.dom(screen.queryByText('Missions Pix 1D')).doesNotExist();
    });
  });

  module('search', function() {
    module('when user does not have READ_ONLY permission level', function() {
      test('it should not display search bar', async function(assert) {
        // given
        this.owner.register('service:access', MockAccess);

        // when
        await render(<template>
          <SidebarMain
            @openMenu={{openMenu}}
            @openLogout={{openLogout}}
            @closeMenu={{closeMenu}}
          /></template>);

        // then
        assert.dom('.sidebar-search').doesNotExist();
      });
    });

    module('when user has at least READ_ONLY permission level', function() {
      test('it should display search bar', async function(assert) {
        // given
        this.owner.register('service:access', class BetterMockAccess extends MockAccess {
          isReadOnly() {
            return true;
          }
        });

        // when
        await render(<template>
          <SidebarMain
            @openMenu={{openMenu}}
            @openLogout={{openLogout}}
            @closeMenu={{closeMenu}}
          /></template>);

        // then
        assert.dom('.sidebar-search').exists();
      });
    });
  });

  module('synchronize translations', function() {
    module('when user does not have EDITOR permission level', function() {
      test('it should not display synchronize button', async function(assert) {
        // given
        this.owner.register('service:access', MockAccess);

        // when
        const screen = await render(<template>
          <SidebarMain
            @openMenu={{openMenu}}
            @openLogout={{openLogout}}
            @closeMenu={{closeMenu}}
          /></template>);

        // then
        assert.dom(screen.queryByRole('link', { name: 'Récupérer les traductions', exact: false })).doesNotExist();
      });
    });

    module('when user has at least READ_ONLY permission level', function() {
      test('it should display synchronize button', async function(assert) {
        // given
        this.owner.register('service:access', class BetterMockAccess extends MockAccess {
          isEditor() {
            return true;
          }
        });

        // when
        const screen = await render(<template>
          <SidebarMain
            @openMenu={{openMenu}}
            @openLogout={{openLogout}}
            @closeMenu={{closeMenu}}
          /></template>);

        // then
        assert.dom(screen.queryByRole('link', { name: 'Récupérer les traductions', exact: false })).exists();
      });
    });
  });
});

class MockAccess extends Service {
  mayAccessStaticCourses() {
    return false;
  }

  mayAccessWhitelistedUrls() {
    return false;
  }

  isReadOnly() {
    return false;
  }

  isEditor() {
    return false;
  }

  isAdmin() {
    return false;
  }
}

class MockCurrentData extends Service {
  getFramework() {
    return { name: 'Pix+ Droit' };
  }

  getFrameworks() {
    return [];
  }

  getAreas() {
    return [];
  }
}
