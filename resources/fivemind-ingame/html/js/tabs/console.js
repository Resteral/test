// FiveMind Console Tab
(function () {
  'use strict';

  window.Tabs = window.Tabs || {};

  var panel = null;
  var consoleBuffer = [];
  var outputEl = null;

  function renderShell() {
    panel.innerHTML =
      '<div class="tab-header">' +
        '<h2>Console</h2>' +
        '<div class="tab-header-actions">' +
          '<button class="btn btn-sm" id="console-clear">Clear</button>' +
        '</div>' +
      '</div>' +
      '<div class="console-output" id="console-output"></div>' +
      '<div class="console-input-row">' +
        '<input type="text" class="input input-mono" id="console-input" placeholder="Enter command...">' +
        '<button class="btn btn-primary" id="console-send">Send</button>' +
      '</div>';

    outputEl = document.getElementById('console-output');

    document.getElementById('console-send').addEventListener('click', sendCommand);
    document.getElementById('console-input').addEventListener('keydown', function (e) {
      if (e.key === 'Enter') sendCommand();
    });
    document.getElementById('console-clear').addEventListener('click', function () {
      consoleBuffer = [];
      renderOutput();
    });
  }

  function sendCommand() {
    var input = document.getElementById('console-input');
    var cmd = input.value.trim();
    if (!cmd) return;

    consoleBuffer.push({ text: '> ' + cmd, type: 'command' });
    renderOutput();
    input.value = '';

    API.sendCommand(cmd).then(function (resp) {
      if (resp && resp.output) {
        consoleBuffer.push({ text: resp.output, type: 'output' });
        renderOutput();
      }
    });
  }

  function renderOutput() {
    if (!outputEl) return;

    outputEl.innerHTML = consoleBuffer.map(function (entry) {
      var cls = entry.type === 'command' ? 'color:var(--red-bright)' : '';
      return '<div class="line" style="' + cls + '">' + escHtml(entry.text || '') + '</div>';
    }).join('');

    outputEl.scrollTop = outputEl.scrollHeight;
  }

  function fetchConsole() {
    API.getConsole().then(function (resp) {
      if (resp && resp.data) {
        consoleBuffer = (resp.data || []).map(function (line) {
          if (typeof line === 'string') return { text: line, type: 'output' };
          return line;
        });
        renderOutput();
      }
    });
  }

  function escHtml(str) {
    var div = document.createElement('div');
    div.textContent = str;
    return div.innerHTML;
  }

  window.Tabs.Console = {
    init: function () {
      panel = document.getElementById('tab-console');
      renderShell();
    },

    onShow: function () {
      fetchConsole();
    },

    onHide: function () {},

    onData: function (data) {
      if (Array.isArray(data)) {
        data.forEach(function (line) {
          if (typeof line === 'string') {
            consoleBuffer.push({ text: line, type: 'output' });
          } else {
            consoleBuffer.push(line);
          }
        });
      } else if (data && data.text) {
        consoleBuffer.push(data);
      }
      renderOutput();
    }
  };
})();
