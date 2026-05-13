// FiveMind NUI Main Controller
(function () {
  'use strict';

  window.Tabs = window.Tabs || {};

  var currentTab = 'dashboard';
  var appEl = document.getElementById('app');
  var sidebarBtns = document.querySelectorAll('.sidebar-btn');
  var tabPanels = document.querySelectorAll('.tab-panel');
  var closeBtn = document.getElementById('close-btn');

  // --- Tab switching ---
  function switchTab(tabName) {
    if (tabName === currentTab) return;

    var oldTab = currentTab;
    currentTab = tabName;

    // Update sidebar
    sidebarBtns.forEach(function (btn) {
      btn.classList.toggle('active', btn.getAttribute('data-tab') === tabName);
    });

    // Update panels
    tabPanels.forEach(function (panel) {
      panel.classList.toggle('active', panel.id === 'tab-' + tabName);
    });

    // Lifecycle hooks
    var oldModule = getTabModule(oldTab);
    var newModule = getTabModule(tabName);

    if (oldModule && oldModule.onHide) oldModule.onHide();
    if (newModule && newModule.onShow) newModule.onShow();
  }

  function getTabModule(name) {
    var map = {
      dashboard: 'Dashboard',
      players: 'Players',
      resources: 'Resources',
      console: 'Console',
      chat: 'Chat',
      props: 'Props',
      offset: 'Offset'
    };
    return window.Tabs[map[name]] || null;
  }

  // Sidebar click handlers
  sidebarBtns.forEach(function (btn) {
    btn.addEventListener('click', function () {
      switchTab(btn.getAttribute('data-tab'));
    });
  });

  // Close button
  closeBtn.addEventListener('click', function () {
    hideUI();
    API.closeUI();
  });

  // --- Show / Hide ---
  function showUI() {
    appEl.classList.add('visible');
    document.body.style.display = 'block';
    var mod = getTabModule(currentTab);
    if (mod && mod.onShow) mod.onShow();
  }

  function hideUI() {
    appEl.classList.remove('visible');
    document.body.style.display = 'none';
    var mod = getTabModule(currentTab);
    if (mod && mod.onHide) mod.onHide();
  }

  // --- FiveM Message Listener ---
  window.addEventListener('message', function (event) {
    var data = event.data;
    if (!data || !data.type) return;

    switch (data.type) {
      case 'toggle':
        if (data.open) {
          showUI();
        } else {
          hideUI();
        }
        break;

      case 'authResult':
        // Could display auth status
        break;

      case 'dashboardData':
        if (window.Tabs.Dashboard && window.Tabs.Dashboard.onData) {
          window.Tabs.Dashboard.onData(data.data);
        }
        break;

      case 'playersData':
        if (window.Tabs.Players && window.Tabs.Players.onData) {
          window.Tabs.Players.onData(data.data);
        }
        break;

      case 'resourcesData':
        if (window.Tabs.Resources && window.Tabs.Resources.onData) {
          window.Tabs.Resources.onData(data.data);
        }
        break;

      case 'consoleData':
        if (window.Tabs.Console && window.Tabs.Console.onData) {
          window.Tabs.Console.onData(data.data);
        }
        break;

      case 'aiResponse':
        if (window.Tabs.Chat && window.Tabs.Chat.onData) {
          window.Tabs.Chat.onData(data.data);
        }
        break;

      case 'actionResult':
        // Generic action result - dispatch to relevant tab
        if (data.tab && window.Tabs[data.tab] && window.Tabs[data.tab].onActionResult) {
          window.Tabs[data.tab].onActionResult(data.data);
        }
        break;

      // gizmoToggle and gizmoDone no longer needed (native gizmo, no iframe)

      case 'offsetUpdated':
        if (window.Tabs.Offset && window.Tabs.Offset.onOffsetUpdated) {
          window.Tabs.Offset.onOffsetUpdated(data.data);
        }
        break;

      case 'offsetStopped':
        if (window.Tabs.Offset && window.Tabs.Offset.onStopped) {
          window.Tabs.Offset.onStopped();
        }
        break;

      case 'offsetStepChanged':
        if (window.Tabs.Offset && window.Tabs.Offset.onStepChanged) {
          window.Tabs.Offset.onStepChanged(data.data);
        }
        break;

      case 'propsDone':
        if (window.Tabs.Props && window.Tabs.Props.onGizmoDone) {
          window.Tabs.Props.onGizmoDone();
        }
        break;

      case 'propsData':
        if (window.Tabs.Props && window.Tabs.Props.onData) {
          window.Tabs.Props.onData(data.data);
        }
        break;
    }
  });

  // ESC key
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape' && appEl.classList.contains('visible')) {
      hideUI();
      API.closeUI();
    }
  });

  // --- Init all tabs ---
  function initAllTabs() {
    Object.keys(window.Tabs).forEach(function (key) {
      if (window.Tabs[key].init) window.Tabs[key].init();
    });

    // Show initial tab
    var mod = getTabModule(currentTab);
    if (mod && mod.onShow) mod.onShow();
  }

  // Wait for DOM
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', function() { initAllTabs(); API.nuiReady(); });
  } else {
    initAllTabs();
    API.nuiReady();
  }
})();
