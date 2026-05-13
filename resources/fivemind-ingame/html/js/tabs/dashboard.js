// FiveMind Dashboard Tab
(function () {
  'use strict';

  window.Tabs = window.Tabs || {};

  var refreshInterval = null;
  var panel = null;

  function render(data) {
    if (!data) data = {};
    panel.innerHTML =
      '<div class="tab-header">' +
        '<h2>Dashboard</h2>' +
        '<div class="tab-header-actions">' +
          '<button class="btn btn-sm" id="dash-refresh">Refresh</button>' +
        '</div>' +
      '</div>' +
      '<div class="stats-grid">' +
        '<div class="stat-card">' +
          '<div class="stat-card-label">Server Name</div>' +
          '<div class="stat-card-value" style="font-size:16px;font-family:var(--font-sans)">' + escHtml(data.serverName || '---') + '</div>' +
        '</div>' +
        '<div class="stat-card">' +
          '<div class="stat-card-label">Players Online</div>' +
          '<div class="stat-card-value red">' + (data.playerCount != null ? data.playerCount : '--') + '<span style="font-size:14px;color:var(--text-secondary)"> / ' + (data.maxClients || '--') + '</span></div>' +
        '</div>' +
        '<div class="stat-card">' +
          '<div class="stat-card-label">Resources</div>' +
          '<div class="stat-card-value">' + (data.resourceCount != null ? data.resourceCount : '--') + '</div>' +
        '</div>' +
        '<div class="stat-card">' +
          '<div class="stat-card-label">Max Clients</div>' +
          '<div class="stat-card-value">' + (data.maxClients || '--') + '</div>' +
        '</div>' +
      '</div>';

    document.getElementById('dash-refresh').addEventListener('click', fetchDashboard);
  }

  function fetchDashboard() {
    API.getDashboard().then(function (resp) {
      if (resp && resp.data) render(resp.data);
    });
  }

  function escHtml(str) {
    var div = document.createElement('div');
    div.textContent = str;
    return div.innerHTML;
  }

  window.Tabs.Dashboard = {
    init: function () {
      panel = document.getElementById('tab-dashboard');
      render({});
    },

    onShow: function () {
      fetchDashboard();
      refreshInterval = setInterval(fetchDashboard, 5000);
    },

    onHide: function () {
      if (refreshInterval) {
        clearInterval(refreshInterval);
        refreshInterval = null;
      }
    },

    onData: function (data) {
      render(data);
    }
  };
})();
