// FiveMind Players Tab
(function () {
  'use strict';

  window.Tabs = window.Tabs || {};

  var refreshInterval = null;
  var panel = null;
  var players = [];

  function renderTable() {
    var tbody = panel.querySelector('#players-tbody');
    if (!tbody) return;

    if (!players.length) {
      tbody.innerHTML = '<tr><td colspan="4" class="text-center text-muted" style="padding:30px">No players online</td></tr>';
      return;
    }

    tbody.innerHTML = players.map(function (p) {
      return '<tr>' +
        '<td class="text-mono">' + escHtml(String(p.id)) + '</td>' +
        '<td>' + escHtml(p.name || 'Unknown') + '</td>' +
        '<td class="text-mono">' + (p.ping != null ? p.ping + 'ms' : '--') + '</td>' +
        '<td><button class="btn btn-danger btn-sm kick-btn" data-id="' + p.id + '" data-name="' + escAttr(p.name || '') + '">Kick</button></td>' +
      '</tr>';
    }).join('');

    tbody.querySelectorAll('.kick-btn').forEach(function (btn) {
      btn.addEventListener('click', function () {
        var id = parseInt(btn.getAttribute('data-id'));
        var name = btn.getAttribute('data-name');
        if (confirm('Kick player ' + name + ' (ID: ' + id + ')?')) {
          API.kickPlayer(id).then(fetchPlayers);
        }
      });
    });
  }

  function renderShell() {
    panel.innerHTML =
      '<div class="tab-header">' +
        '<h2>Players</h2>' +
        '<div class="tab-header-actions">' +
          '<span class="text-secondary text-sm" id="player-count"></span>' +
          '<button class="btn btn-sm" id="players-refresh">Refresh</button>' +
        '</div>' +
      '</div>' +
      '<div class="table-wrap">' +
        '<table>' +
          '<thead><tr><th>ID</th><th>Name</th><th>Ping</th><th>Actions</th></tr></thead>' +
          '<tbody id="players-tbody"></tbody>' +
        '</table>' +
      '</div>';

    document.getElementById('players-refresh').addEventListener('click', fetchPlayers);
  }

  function fetchPlayers() {
    API.getPlayers().then(function (resp) {
      if (resp && resp.data) {
        players = resp.data;
        updateCount();
        renderTable();
      }
    });
  }

  function updateCount() {
    var el = panel.querySelector('#player-count');
    if (el) el.textContent = players.length + ' player' + (players.length !== 1 ? 's' : '');
  }

  function escHtml(str) {
    var div = document.createElement('div');
    div.textContent = str;
    return div.innerHTML;
  }

  function escAttr(str) {
    return str.replace(/"/g, '&quot;').replace(/'/g, '&#39;');
  }

  window.Tabs.Players = {
    init: function () {
      panel = document.getElementById('tab-players');
      renderShell();
    },

    onShow: function () {
      fetchPlayers();
      refreshInterval = setInterval(fetchPlayers, 10000);
    },

    onHide: function () {
      if (refreshInterval) {
        clearInterval(refreshInterval);
        refreshInterval = null;
      }
    },

    onData: function (data) {
      players = data || [];
      updateCount();
      renderTable();
    }
  };
})();
