import { module, test } from 'qunit';
import { setupRenderingTest } from 'frontend-open-atlas/tests/helpers';
import { render } from '@ember/test-helpers';
import TasksTable from 'frontend-open-atlas/components/tasks-table';

module('Integration | Component | tasks-table', function (hooks) {
  setupRenderingTest(hooks);

  test('it renders', async function (assert) {
    // Updating values is achieved using autotracking, just like in app code. For example:
    // class State { @tracked myProperty = 0; }; const state = new State();
    // and update using state.myProperty = 1; await rerender();
    // Handle any actions with function myAction(val) { ... };

    await render(<template><TasksTable /></template>);

    assert.dom().hasText('');

    // Template block usage:
    await render(<template>
      <TasksTable>
        template block text
      </TasksTable>
    </template>);

    assert.dom().hasText('template block text');
  });
});
