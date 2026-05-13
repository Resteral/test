// FiveMind Resources Tab
(function () {
  'use strict';

  window.Tabs = window.Tabs || {};

  var panel = null;
  var resources = [];
  var filterText = '';

  function renderShell() {
    panel.innerHTML =
      '<div class="tab-header">' +
        '<h2>Resources</h2>' +
        '<div class="tab-header-actions">' +
          '<span class="text-secondary text-sm" id="res-count"></span>' +
          '<button class="btn btn-sm" id="res-refresh">Refresh</button>' +
        '</div>' +
      '</div>' +
      '<div class="search-bar">' +
        '<input type="text" class="input" id="res-search" placeholder="Filter resources...">' +
      '</div>' +
      '<div class="table-wrap">' +
        '<table>' +
          '<thead><tr><th>Name</th><th>State</th><th>Author</th><th>Version</th><th>Actions</th></tr></thead>' +
          '<tbody id="res-tbody"></tbody>' +
        '</table>' +
      '</div>';

    document.getElementById('res-refresh').addEventListener('click', fetchResources);
    document.getElementById('res-search').addEventListener('input', function (e) {
      filterText = e.target.value.toLowerCase();
      renderTable();
    });
  }

  function renderTable() {
    var tbody = panel.querySelector('#res-tbody');
    if (!tbody) return;

    var filtered = resources.filter(function (r) {
      if (!filterText) return true;
      return (r.name || '').toLowerCase().indexOf(filterText) !== -1;
    });

    if (!filtered.length) {
      tbody.innerHTML = '<tr><td colspan="5" class="text-center text-muted" style="padding:30px">' +
        (filterText ? 'No matching resources' : 'No resources loaded') + '</td></tr>';
      updateCount(0);
      return;
    }

    updateCount(filtered.length);

    tbody.innerHTML = filtered.map(function (r) {
      var isStarted = r.state === 'started';
      var badge = isStarted
        ? '<span class="badge badge-green">Started</span>'
        : '<span class="badge badge-red">Stopped</span>';

      return '<tr>' +
        '<td class="text-mono">' + escHtml(r.name || '') + '</td>' +
        '<td>' + badge + '</td>' +
        '<td class="text-secondary">' + escHtml(r.author || '--') + '</td>' +
        '<td class="text-mono text-secondary">' + escHtml(r.version || '--') + '</td>' +
        '<td>' +
          '<div class="btn-group">' +
            '<button class="btn btn-sm res-action" data-name="' + escAttr(r.name) + '" data-action="ensure">Ensure</button>' +
            '<button class="btn btn-sm res-action" data-name="' + escAttr(r.name) + '" data-action="stop">Stop</button>' +
            '<button class="btn btn-sm res-action" data-name="' + escAttr(r.name) + '" data-action="restart">Restart</button>' +
          '</div>' +
        '</td>' +
      '</tr>';
    }).join('');

    tbody.querySelectorAll('.res-action').forEach(function (btn) {
      btn.addEventListener('click', function () {
        var name = btn.getAttribute('data-name');
        var action = btn.getAttribute('data-action');
        btn.disabled = true;
        btn.textContent = '...';
        API.resourceAction(name, action).then(function () {
          setTimeout(fetchResources, 500);
        });
      });
    });
  }

  function fetchResources() {
    API.getResources().then(function (resp) {
      if (resp && resp.data) {
        resources = resp.data;
        renderTable();
      }
    });
  }

  function updateCount(n) {
    var el = panel.querySelector('#res-count');
    if (el) {
      var count = n != null ? n : resources.length;
      el.textContent = count + ' resource' + (count !== 1 ? 's' : '');
    }
  }

  function escHtml(str) {
    var div = document.createElement('div');
    div.textContent = str;
    return div.innerHTML;
  }

  function escAttr(str) {
    return str.replace(/"/g, '&quot;').replace(/'/g, '&#39;');
  }

  window.Tabs.Resources = {
    init: function () {
      panel = document.getElementById('tab-resources');
      renderShell();
    },

    onShow: function () {
      fetchResources();
    },

    onHide: function () {},

    onData: function (data) {
      resources = data || [];
      renderTable();
    }
  };
})();
