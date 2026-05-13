// FiveMind NUI API Wrapper
(function () {
  'use strict';

  function nuiCallback(name, data) {
    return fetch('https://fivemind-ingame/' + name, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data || {})
    })
      .then(function (resp) { return resp.json(); })
      .catch(function () { return {}; });
  }

  window.API = {
    nuiReady: function () {
      return nuiCallback('nuiReady');
    },

    closeUI: function () {
      return nuiCallback('closeUI');
    },

    getDashboard: function () {
      return nuiCallback('getDashboard');
    },

    getPlayers: function () {
      return nuiCallback('getPlayers');
    },

    kickPlayer: function (id, reason) {
      return nuiCallback('kickPlayer', { id: id, reason: reason || '' });
    },

    getResources: function () {
      return nuiCallback('getResources');
    },

    resourceAction: function (name, action) {
      return nuiCallback('resourceAction', { name: name, action: action });
    },

    sendCommand: function (command) {
      return nuiCallback('sendCommand', { command: command });
    },

    getConsole: function () {
      return nuiCallback('getConsole');
    },

    aiMessage: function (message, includeContext) {
      return nuiCallback('aiMessage', { message: message, includeContext: !!includeContext });
    },

    spawnProp: function (model, inFront) {
      return nuiCallback('spawnProp', { model: model, inFront: !!inFront });
    },

    deleteProp: function (handle) {
      return nuiCallback('deleteProp', { handle: handle });
    },

    deleteAllProps: function () {
      return nuiCallback('deleteAllProps');
    },

    getSpawnedProps: function () {
      return nuiCallback('getSpawnedProps');
    },

    startOffsetFinder: function (anchorType, anchorHandle, targetModel) {
      return nuiCallback('startOffsetFinder', {
        anchorType: anchorType,
        anchorHandle: anchorHandle,
        targetModel: targetModel
      });
    },

    updateOffset: function (x, y, z) {
      return nuiCallback('updateOffset', { x: x, y: y, z: z });
    },

    setStepSize: function (step) {
      return nuiCallback('setStepSize', { step: step });
    },

    setControlMode: function (mode) {
      return nuiCallback('setControlMode', { mode: mode });
    },

    setAnchor: function (anchorType, anchorHandle) {
      return nuiCallback('setAnchor', { anchorType: anchorType, anchorHandle: anchorHandle });
    },

    getOffsetResult: function () {
      return nuiCallback('getOffsetResult');
    },

    resetOffset: function () {
      return nuiCallback('resetOffset');
    },

    stopOffsetFinder: function () {
      return nuiCallback('stopOffsetFinder');
    },

    snapToGround: function () {
      return nuiCallback('snapToGround');
    },

    offsetUseGizmo: function () {
      return nuiCallback('offsetUseGizmo');
    },

    getGameState: function () {
      return nuiCallback('getGameState');
    },

    getNearbyProps: function (radius) {
      return nuiCallback('getNearbyProps', { radius: radius || 25 });
    },

    spawnWithGizmo: function (model) {
      return nuiCallback('spawnWithGizmo', { model: model });
    },

    editWithGizmo: function (handle) {
      return nuiCallback('editWithGizmo', { handle: handle });
    },

    highlightProp: function (handle) {
      return nuiCallback('highlightProp', { handle: handle });
    },

    stopHighlight: function () {
      return nuiCallback('stopHighlight');
    },

    raycastSelect: function () {
      return nuiCallback('raycastSelect');
    }
  };

  // Export nuiCallback for app.js
  window.nuiCallback = nuiCallback;
})();
