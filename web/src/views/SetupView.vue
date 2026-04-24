<template>
  <div class="setup-container">
    <h1>HermesKB</h1>
    <p class="subtitle">Configure your Hermes server connection</p>

    <div class="form-group">
      <label for="serverURL">Server URL</label>
      <input
        id="serverURL"
        v-model="formURL"
        type="text"
        placeholder="http://192.168.1.100:8765"
        autocomplete="off"
      />
    </div>

    <div class="form-group">
      <label for="apiToken">API Token</label>
      <input
        id="apiToken"
        v-model="formToken"
        type="password"
        placeholder="Your API token"
        autocomplete="off"
      />
    </div>

    <button
      class="btn btn-primary"
      :disabled="settings.isTesting"
      @click="testAndSave"
    >
      <span v-if="settings.isTesting">Testing...</span>
      <span v-else>Test & Save</span>
    </button>

    <div v-if="settings.testResult" class="test-result" :class="{ ok: settings.testResult.ok }">
      {{ settings.testResult.message }}
    </div>

    <p class="hint">
      Your server should be running the FastAPI KB server on port 8765.
    </p>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useSettingsStore } from '../stores/settings'
import API from '../api'

const settings = useSettingsStore()
const formURL = ref(settings.serverURL)
const formToken = ref(settings.apiToken)
const emit = defineEmits(['close'])

async function testAndSave() {
  API.init(formURL.value, formToken.value)
  await settings.testConnection(API)
  if (settings.testResult.ok) {
    settings.update({ serverURL: formURL.value, apiToken: formToken.value })
    emit('close')
  }
}
</script>

<style scoped>
.setup-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  min-height: 100vh;
  padding: 2rem;
  max-width: 420px;
  margin: 0 auto;
}

h1 {
  font-size: 2rem;
  margin-bottom: 0.5rem;
}

.subtitle {
  color: var(--text-secondary);
  margin-bottom: 2rem;
}

.form-group {
  width: 100%;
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
  padding: 10px 14px;
  font-size: 1rem;
}

.btn-primary {
  width: 100%;
  padding: 12px;
  background: var(--accent);
  color: white;
  border-radius: var(--radius);
  font-size: 1rem;
  font-weight: 500;
  margin-top: 0.5rem;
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

.hint {
  margin-top: 1.5rem;
  font-size: 0.8rem;
  color: var(--text-secondary);
  text-align: center;
}
</style>
