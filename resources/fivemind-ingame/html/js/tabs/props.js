// FiveMind Props Tab
(function () {
  'use strict';

  window.Tabs = window.Tabs || {};

  var panel = null;
  var spawnedProps = [];

  function renderShell() {
    panel.innerHTML =
      '<div class="tab-header">' +
        '<h2>Props</h2>' +
        '<div class="tab-header-actions">' +
          '<button class="btn btn-danger btn-sm" id="props-delete-all">Delete All</button>' +
          '<button class="btn btn-sm" id="props-refresh">Refresh</button>' +
        '</div>' +
      '</div>' +
      '<div class="props-spawn-row">' +
        '<input type="text" class="input input-mono" id="prop-model" placeholder="Model name (e.g. prop_barrier_work05)">' +
        '<button class="btn btn-primary" id="prop-spawn-gizmo">Spawn + Gizmo</button>' +
        '<button class="btn" id="prop-spawn-here">Spawn Here</button>' +
        '<button class="btn" id="prop-spawn-front">Spawn In Front</button>' +
      '</div>' +
      '<div class="table-wrap">' +
        '<table>' +
          '<thead><tr><th>Handle</th><th>Model</th><th>Position</th><th>Actions</th></tr></thead>' +
          '<tbody id="props-tbody"></tbody>' +
        '</table>' +
      '</div>';

    document.getElementById('prop-spawn-gizmo').addEventListener('click', function () {
      var input = document.getElementById('prop-model');
      var model = input.value.trim();
      if (!model) return;
      API.spawnWithGizmo(model);
      input.value = '';
    });
    document.getElementById('prop-spawn-here').addEventListener('click', function () {
      spawnProp(false);
    });
    document.getElementById('prop-spawn-front').addEventListener('click', function () {
      spawnProp(true);
    });
    document.getElementById('props-delete-all').addEventListener('click', function () {
      if (confirm('Delete all spawned props?')) {
        API.deleteAllProps().then(fetchProps);
      }
    });
    document.getElementById('props-refresh').addEventListener('click', fetchProps);
    document.getElementById('prop-model').addEventListener('keydown', function (e) {
      if (e.key === 'Enter') spawnProp(false);
    });
  }

  function spawnProp(inFront) {
    var input = document.getElementById('prop-model');
    var model = input.value.trim();
    if (!model) return;

    API.spawnProp(model, inFront).then(function (resp) {
      if (resp && resp.success) {
        input.value = '';
        fetchProps();
      }
    });
  }

  function renderTable() {
    var tbody = panel.querySelector('#props-tbody');
    if (!tbody) return;

    if (!spawnedProps.length) {
      tbody.innerHTML = '<tr><td colspan="4" class="text-center text-muted" style="padding:30px">No props spawned</td></tr>';
      return;
    }

    tbody.innerHTML = spawnedProps.map(function (p) {
      var pos = p.position
        ? p.position.x.toFixed(2) + ', ' + p.position.y.toFixed(2) + ', ' + p.position.z.toFixed(2)
        : '--';

      return '<tr>' +
        '<td class="text-mono">' + escHtml(String(p.handle || '')) + '</td>' +
        '<td class="text-mono">' + escHtml(p.model || '') + '</td>' +
        '<td class="text-mono text-secondary" style="font-size:11px">' + pos + '</td>' +
        '<td>' +
          '<button class="btn btn-sm prop-edit" data-handle="' + p.handle + '" style="margin-right:4px">Edit</button>' +
          '<button class="btn btn-danger btn-sm prop-delete" data-handle="' + p.handle + '">Delete</button>' +
        '</td>' +
      '</tr>';
    }).join('');

    tbody.querySelectorAll('.prop-edit').forEach(function (btn) {
      btn.addEventListener('click', function () {
        var handle = parseInt(btn.getAttribute('data-handle'));
        API.editWithGizmo(handle);
      });
    });

    tbody.querySelectorAll('.prop-delete').forEach(function (btn) {
      btn.addEventListener('click', function () {
        var handle = parseInt(btn.getAttribute('data-handle'));
        API.deleteProp(handle).then(fetchProps);
      });
    });
  }

  function fetchProps() {
    API.getSpawnedProps().then(function (resp) {
      if (resp && resp.data) {
        spawnedProps = resp.data;
        renderTable();
      }
    });
  }

  function escHtml(str) {
    var div = document.createElement('div');
    div.textContent = str;
    return div.innerHTML;
  }

  window.Tabs.Props = {
    init: function () {
      panel = document.getElementById('tab-props');
      renderShell();
    },

    onShow: function () {
      fetchProps();
    },

    onHide: function () {},

    onGizmoDone: function () {
      fetchProps();
    },

    onData: function (data) {
      spawnedProps = data || [];
      renderTable();
    }
  };
})();
