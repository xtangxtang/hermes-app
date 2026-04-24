<template>
  <div class="settings-view">
    <div class="settings-container">
      <h2>Settings</h2>

      <div class="form-group">
        <label for="serverURL">Server URL</label>
        <input
          id="serverURL"
          v-model="formURL"
          type="text"
          placeholder="http://192.168.1.100:8765"
        />
      </div>

      <div class="form-group">
        <label for="apiToken">API Token</label>
        <input
          id="apiToken"
          v-model="formToken"
          type="password"
          placeholder="Your API token"
        />
      </div>

      <button
        class="btn btn-primary"
        :disabled="settings.isTesting"
        @click="testConnection"
      >
        <span v-if="settings.isTesting">Testing...</span>
        <span v-else>Test & Save</span>
      </button>

      <div v-if="settings.testResult" class="test-result" :class="{ ok: settings.testResult.ok }">
        {{ settings.testResult.message }}
      </div>

      <button class="btn btn-danger" @click="resetConfig">
        Reset Configuration
      </button>

      <div class="info-section">
        <h3>About</h3>
        <div class="info-row">
          <span>App</span>
          <span>HermesKB Web v1.0</span>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, watch } from 'vue'
import { useSettingsStore } from '../stores/settings'
import API from '../api'

const settings = useSettingsStore()
const formURL = ref(settings.serverURL)
const formToken = ref(settings.apiToken)

const emit = defineEmits(['reconfigure'])

watch(() => settings.serverURL, (v) => { formURL.value = v })
watch(() => settings.apiToken, (v) => { formToken.value = v })

async function testConnection() {
  API.init(formURL.value, formToken.value)
  await settings.testConnection(API)
  if (settings.testResult.ok) {
    settings.update({ serverURL: formURL.value, apiToken: formToken.value })
  }
}

function resetConfig() {
  settings.update({ serverURL: '', apiToken: '' })
  localStorage.removeItem('serverURL')
  localStorage.removeItem('apiToken')
  emit('reconfigure')
}
</script>

<style scoped>
.settings-view {
  display: flex;
  justify-content: center;
  padding: 2rem 1rem;
}

.settings-container {
  width: 100%;
  max-width: 480px;
}

h2 {
  margin-bottom: 1.5rem;
}

.form-group {
  margin-bottom: 1rem;
}

.form-group label {
  display: block;
  font-size: 0.85rem;
  color: var(--text-secondary);
  margin-bottom: 0.4rem;
}

.form-group input {
  width: 100%;
}

.btn-primary {
  width: 100%;
  padding: 12px;
  background: var(--accent);
  color: white;
  border-radius: var(--radius);
  font-size: 1rem;
  font-weight: 500;
}

.btn-primary:hover:not(:disabled) {
  background: var(--accent-hover);
}

.btn-primary:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.test-result {
  margin-top: 1rem;
  padding: 0.75rem 1rem;
  border-radius: var(--radius);
  font-size: 0.9rem;
}

.test-result.ok {
  background: rgba(34, 197, 94, 0.1);
  color: var(--success);
}

.test-result:not(.ok) {
  background: rgba(239, 68, 68, 0.1);
  color: var(--error);
}

.btn-danger {
  width: 100%;
  padding: 10px;
  background: transparent;
  color: var(--error);
  border: 1px solid var(--error);
  border-radius: var(--radius);
  font-size: 0.85rem;
  font-weight: 500;
  margin-top: 0.5rem;
  cursor: pointer;
}

.btn-danger:hover {
  background: rgba(239, 68, 68, 0.1);
}

.info-section {
  margin-top: 2rem;
  padding-top: 1.5rem;
  border-top: 1px solid var(--border);
}

.info-section h3 {
  font-size: 0.9rem;
  color: var(--text-secondary);
  margin-bottom: 0.75rem;
}

.info-row {
  display: flex;
  justify-content: space-between;
  font-size: 0.9rem;
}

.info-row span:last-child {
  color: var(--text-secondary);
}
</style>
