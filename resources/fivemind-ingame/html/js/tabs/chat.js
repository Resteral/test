// FiveMind AI Chat Tab
(function () {
  'use strict';

  window.Tabs = window.Tabs || {};

  var panel = null;
  var messages = [];
  var isThinking = false;
  var messagesEl = null;

  function renderShell() {
    panel.innerHTML =
      '<div class="tab-header">' +
        '<h2>AI Chat</h2>' +
        '<div class="tab-header-actions">' +
          '<button class="btn btn-sm" id="chat-clear">Clear</button>' +
        '</div>' +
      '</div>' +
      '<div class="chat-messages" id="chat-messages"></div>' +
      '<div class="chat-input-row">' +
        '<input type="text" class="input" id="chat-input" placeholder="Ask AI anything...">' +
        '<button class="btn btn-primary" id="chat-send">Send</button>' +
      '</div>' +
      '<div class="chat-options">' +
        '<label><input type="checkbox" id="chat-context" checked> Include game context</label>' +
      '</div>';

    messagesEl = document.getElementById('chat-messages');

    document.getElementById('chat-send').addEventListener('click', sendMessage);
    document.getElementById('chat-input').addEventListener('keydown', function (e) {
      if (e.key === 'Enter') sendMessage();
    });
    document.getElementById('chat-clear').addEventListener('click', function () {
      messages = [];
      isThinking = false;
      renderMessages();
    });
  }

  function sendMessage() {
    if (isThinking) return;

    var input = document.getElementById('chat-input');
    var text = input.value.trim();
    if (!text) return;

    var includeContext = document.getElementById('chat-context').checked;

    messages.push({ role: 'user', content: text });
    input.value = '';
    isThinking = true;
    renderMessages();

    API.aiMessage(text, includeContext).then(function (resp) {
      isThinking = false;
      if (resp && resp.response) {
        messages.push({ role: 'ai', content: resp.response });
      } else if (resp && resp.error) {
        messages.push({ role: 'ai', content: 'Error: ' + resp.error });
      }
      renderMessages();
    }).catch(function () {
      isThinking = false;
      messages.push({ role: 'ai', content: 'Failed to get response.' });
      renderMessages();
    });
  }

  function renderMessages() {
    if (!messagesEl) return;

    var html = messages.map(function (msg) {
      var cls = msg.role === 'user' ? 'user' : 'ai';
      return '<div class="chat-msg ' + cls + '">' + escHtml(msg.content) + '</div>';
    }).join('');

    if (isThinking) {
      html += '<div class="chat-msg ai thinking">Thinking...</div>';
    }

    if (!messages.length && !isThinking) {
      html = '<div class="empty-state">Ask the AI assistant anything about your server, scripting, or FiveM development.</div>';
    }

    messagesEl.innerHTML = html;
    messagesEl.scrollTop = messagesEl.scrollHeight;
  }

  function escHtml(str) {
    var div = document.createElement('div');
    div.textContent = str;
    return div.innerHTML;
  }

  window.Tabs.Chat = {
    init: function () {
      panel = document.getElementById('tab-chat');
      renderShell();
    },

    onShow: function () {
      renderMessages();
    },

    onHide: function () {},

    onData: function (data) {
      isThinking = false;
      if (data && data.response) {
        messages.push({ role: 'ai', content: data.response });
      } else if (data && data.error) {
        messages.push({ role: 'ai', content: 'Error: ' + data.error });
      }
      renderMessages();
    }
  };
})();
