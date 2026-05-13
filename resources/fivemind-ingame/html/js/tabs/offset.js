// FiveMind Offset Finder Tab - Gizmo-based offset finding
(function () {
  'use strict';

  window.Tabs = window.Tabs || {};

  var panel = null;
  var isActive = false;
  var offset = { x: 0, y: 0, z: 0 };
  var spawnedProps = [];

  function renderShell() {
    panel.innerHTML =
      '<div class="tab-header">' +
        '<h2>Offset Finder</h2>' +
        '<div class="tab-header-actions">' +
          '<span class="text-secondary text-sm" id="offset-status"></span>' +
        '</div>' +
      '</div>' +

      // Anchor section
      '<div class="offset-section">' +
        '<div class="offset-section-title">Anchor</div>' +
        '<div class="anchor-row">' +
          '<button class="btn btn-sm active" id="anchor-ped">My Ped</button>' +
          '<button class="btn btn-sm" id="anchor-pick">Pick (Crosshair)</button>' +
          '<select id="anchor-prop"><option value="">-- Select Prop --</option></select>' +
        '</div>' +
      '</div>' +

      // Target section
      '<div class="offset-section">' +
        '<div class="offset-section-title">Target</div>' +
        '<div class="flex gap-8">' +
          '<input type="text" class="input input-mono flex-1" id="offset-target" placeholder="Target model name...">' +
          '<button class="btn btn-primary" id="offset-start">Start</button>' +
        '</div>' +
      '</div>' +

      // Result (hidden until we have an offset)
      '<div id="offset-result" style="display:none">' +
        '<div class="offset-section">' +
          '<div class="offset-section-title">Current Offset</div>' +
          '<div class="flex gap-8" style="margin-bottom:10px">' +
            '<span class="text-mono" id="offset-current">0.0000, 0.0000, 0.0000</span>' +
          '</div>' +
          '<div class="flex gap-8">' +
            '<button class="btn btn-primary" id="offset-reopen-gizmo">Adjust with Gizmo</button>' +
            '<button class="btn" id="offset-reset">Reset</button>' +
            '<button class="btn btn-danger" id="offset-stop">Stop</button>' +
          '</div>' +
        '</div>' +

        '<div class="divider"></div>' +

        // Output
        '<div class="offset-section">' +
          '<div class="offset-section-title">Output</div>' +
          '<div id="offset-output"></div>' +
        '</div>' +
      '</div>';

    bindEvents();
    updateStatus();
  }

  function bindEvents() {
    // Start
    document.getElementById('offset-start').addEventListener('click', startFinder);
    document.getElementById('offset-stop').addEventListener('click', stopFinder);

    // Anchor - My Ped
    document.getElementById('anchor-ped').addEventListener('click', function () {
      document.getElementById('anchor-ped').classList.add('active');
      document.getElementById('anchor-prop').value = '';
      if (isActive) API.setAnchor('ped', null);
    });

    // Anchor - Pick with crosshair
    document.getElementById('anchor-pick').addEventListener('click', function () {
      var btn = this;
      btn.textContent = 'Look at prop...';
      btn.classList.add('active');
      API.raycastSelect().then(function (resp) {
        btn.textContent = 'Pick (Crosshair)';
        btn.classList.remove('active');
        if (resp && resp.ok && resp.handle) {
          var select = document.getElementById('anchor-prop');
          var optVal = String(resp.handle);
          var found = false;
          for (var i = 0; i < select.options.length; i++) {
            if (select.options[i].value === optVal) { found = true; break; }
          }
          if (!found) {
            var opt = document.createElement('option');
            opt.value = optVal;
            opt.textContent = 'Picked #' + resp.handle + ' (' + (resp.model || '?') + ')';
            select.appendChild(opt);
          }
          select.value = optVal;
          document.getElementById('anchor-ped').classList.remove('active');
          if (isActive) API.setAnchor('prop', resp.handle);
        }
      });
    });

    // Anchor - Dropdown
    document.getElementById('anchor-prop').addEventListener('change', function () {
      var val = this.value;
      if (val) {
        document.getElementById('anchor-ped').classList.remove('active');
        if (isActive) API.setAnchor('prop', parseInt(val));
      } else {
        document.getElementById('anchor-ped').classList.add('active');
        if (isActive) API.setAnchor('ped', null);
      }
    });

    // Reopen gizmo on existing target
    document.getElementById('offset-reopen-gizmo').addEventListener('click', function () {
      API.offsetUseGizmo();
    });

    // Reset offset
    document.getElementById('offset-reset').addEventListener('click', function () {
      offset = { x: 0, y: 0, z: 0 };
      API.resetOffset();
      updateOffsetDisplay();
      // Reopen gizmo immediately after reset
      API.offsetUseGizmo();
    });

    // Target input enter key
    document.getElementById('offset-target').addEventListener('keydown', function (e) {
      if (e.key === 'Enter') startFinder();
    });
  }

  function startFinder() {
    var targetModel = document.getElementById('offset-target').value.trim();
    if (!targetModel) return;

    var propSelect = document.getElementById('anchor-prop');
    var anchorType = propSelect.value ? 'prop' : 'ped';
    var anchorHandle = propSelect.value ? parseInt(propSelect.value) : null;

    offset = { x: 0, y: 0, z: 0 };

    API.startOffsetFinder(anchorType, anchorHandle, targetModel).then(function (resp) {
      if (resp && resp.success !== false && resp.ok !== false) {
        isActive = true;
        updateVisibility();
        updateStatus();
        updateOffsetDisplay();
        // Immediately open gizmo on the target
        API.offsetUseGizmo();
      }
    });
  }

  function stopFinder() {
    API.stopOffsetFinder().then(function () {
      isActive = false;
      offset = { x: 0, y: 0, z: 0 };
      updateVisibility();
      updateStatus();
    });
  }

  function updateOffsetDisplay() {
    var el = document.getElementById('offset-current');
    if (el) {
      el.textContent = offset.x.toFixed(4) + ', ' + offset.y.toFixed(4) + ', ' + offset.z.toFixed(4);
    }
    renderOutput();
  }

  function renderOutput() {
    var container = document.getElementById('offset-output');
    if (!container) return;

    var x = offset.x.toFixed(4);
    var y = offset.y.toFixed(4);
    var z = offset.z.toFixed(4);

    var formats = [
      { label: 'Vector3', value: 'vector3(' + x + ', ' + y + ', ' + z + ')' },
      { label: 'Table', value: '{x = ' + x + ', y = ' + y + ', z = ' + z + '}' },
      { label: 'CSV', value: x + ', ' + y + ', ' + z },
      { label: 'JSON', value: '{"x": ' + x + ', "y": ' + y + ', "z": ' + z + '}' }
    ];

    container.innerHTML = formats.map(function (f) {
      return '<div class="offset-output-row">' +
        '<span class="offset-output-label">' + f.label + '</span>' +
        '<span class="offset-output-value">' + f.value + '</span>' +
        '<button class="copy-btn" data-copy="' + escAttr(f.value) + '">Copy</button>' +
      '</div>';
    }).join('');

    container.querySelectorAll('.copy-btn').forEach(function (btn) {
      btn.addEventListener('click', function () {
        var text = btn.getAttribute('data-copy');
        copyText(text);
        btn.textContent = 'Copied!';
        btn.classList.add('copied');
        setTimeout(function () {
          btn.textContent = 'Copy';
          btn.classList.remove('copied');
        }, 1500);
      });
    });
  }

  function updateVisibility() {
    var startSection = document.getElementById('offset-start');
    var resultSection = document.getElementById('offset-result');

    if (startSection) startSection.style.display = isActive ? 'none' : '';
    if (resultSection) resultSection.style.display = isActive ? 'block' : 'none';
  }

  function updateStatus() {
    var el = document.getElementById('offset-status');
    if (el) {
      el.textContent = isActive ? 'Active' : 'Inactive';
      el.style.color = isActive ? 'var(--green)' : 'var(--text-muted)';
    }
  }

  function updatePropSelect(nearbyProps) {
    var select = document.getElementById('anchor-prop');
    if (!select) return;
    var current = select.value;

    var options = '<option value="">-- Select Prop --</option>';

    if (spawnedProps.length > 0) {
      options += '<optgroup label="Spawned Props">';
      spawnedProps.forEach(function (p) {
        options += '<option value="' + p.handle + '">' + escHtml(p.model || 'Prop') + ' (spawned #' + p.handle + ')</option>';
      });
      options += '</optgroup>';
    }

    if (nearbyProps && nearbyProps.length > 0) {
      options += '<optgroup label="Nearby World Props">';
      nearbyProps.forEach(function (p) {
        options += '<option value="' + p.handle + '">' + p.model + ' — ' + p.distance + 'm (#' + p.handle + ')</option>';
      });
      options += '</optgroup>';
    }

    select.innerHTML = options;
    if (current) select.value = current;
  }

  function fetchNearbyProps() {
    API.getNearbyProps(25).then(function (resp) {
      var nearby = Array.isArray(resp) ? resp : (resp && resp.data ? resp.data : []);
      API.getSpawnedProps().then(function (spResp) {
        spawnedProps = Array.isArray(spResp) ? spResp : (spResp && spResp.data ? spResp.data : []);
        updatePropSelect(nearby);
      });
    });
  }

  function copyText(text) {
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(text);
    } else {
      var ta = document.createElement('textarea');
      ta.value = text;
      ta.style.position = 'fixed';
      ta.style.left = '-9999px';
      document.body.appendChild(ta);
      ta.select();
      document.execCommand('copy');
      document.body.removeChild(ta);
    }
  }

  function escHtml(str) {
    var div = document.createElement('div');
    div.textContent = str;
    return div.innerHTML;
  }

  function escAttr(str) {
    return String(str).replace(/"/g, '&quot;').replace(/'/g, '&#39;');
  }

  window.Tabs.Offset = {
    init: function () {
      panel = document.getElementById('tab-offset');
      renderShell();
    },

    onShow: function () {
      fetchNearbyProps();
      var select = document.getElementById('anchor-prop');
      if (select && !select._bound) {
        select.addEventListener('mousedown', fetchNearbyProps);
        select._bound = true;
      }
    },

    onHide: function () {},

    onStopped: function () {
      // Gizmo was cancelled — reset UI
      isActive = false;
      offset = { x: 0, y: 0, z: 0 };
      updateVisibility();
      updateStatus();
    },

    onGizmoDone: function () {
      // Gizmo finished — fetch the calculated offset from Lua
      API.getOffsetResult().then(function (resp) {
        if (resp && resp.offset) {
          offset.x = resp.offset.x;
          offset.y = resp.offset.y;
          offset.z = resp.offset.z;
          updateOffsetDisplay();
        }
      });
    },

    onData: function () {},

    onOffsetUpdated: function (data) {
      if (data) {
        if (data.x != null) offset.x = data.x;
        if (data.y != null) offset.y = data.y;
        if (data.z != null) offset.z = data.z;
        updateOffsetDisplay();
      }
    },

    onStepChanged: function () {}
  };
})();
