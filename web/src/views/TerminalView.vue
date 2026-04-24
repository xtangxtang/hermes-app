<template>
  <div class="terminal-view">
    <div class="terminal-output" ref="outputRef">
      <pre v-if="terminal.output">{{ terminal.output }}</pre>
      <div v-else class="welcome">
        <p>Terminal connected to Hermes server</p>
        <p>Enter a command below to begin</p>
      </div>
    </div>

    <div class="terminal-input">
      <span class="prompt">$</span>
      <input
        v-model="commandInput"
        type="text"
        placeholder="Enter command..."
        @keydown.enter="runCommand"
        autofocus
      />
      <button
        :class="['run-btn', { loading: terminal.isLoading }]"
        :disabled="terminal.isLoading"
        @click="runCommand"
      >
        <span v-if="terminal.isLoading">&#8987;</span>
        <span v-else>&#9654;</span>
      </button>
    </div>
  </div>
</template>

<script setup>
import { ref, nextTick } from 'vue'
import { useTerminalStore } from '../stores/terminal'
import API from '../api'

const terminal = useTerminalStore()
const commandInput = ref('')
const outputRef = ref(null)

async function runCommand() {
  if (!commandInput.value.trim()) return
  const cmd = commandInput.value
  commandInput.value = ''
  await terminal.execute(API, cmd)
  await nextTick()
  scrollToBottom()
}

function scrollToBottom() {
  if (outputRef.value) {
    outputRef.value.scrollTop = outputRef.value.scrollHeight
  }
}
</script>

<style scoped>
.terminal-view {
  display: flex;
  flex-direction: column;
  height: calc(100vh - 120px);
}

@media (min-width: 768px) {
  .terminal-view {
    height: calc(100vh - 50px);
  }
}

.terminal-output {
  flex: 1;
  overflow-y: auto;
  padding: 1rem;
  background: #000;
  color: #22c55e;
  font-family: var(--font-mono);
  font-size: 0.9rem;
  line-height: 1.5;
}

.terminal-output pre {
  white-space: pre-wrap;
  word-break: break-all;
  margin: 0;
}

.welcome {
  color: var(--text-secondary);
  text-align: center;
  padding: 3rem;
}

.terminal-input {
  display: flex;
  align-items: center;
  padding: 0.75rem;
  background: var(--surface);
  border-top: 1px solid var(--border);
  gap: 0.5rem;
}

.prompt {
  font-family: var(--font-mono);
  color: #22c55e;
  font-weight: bold;
}

.terminal-input input {
  flex: 1;
  background: transparent;
  border: none;
  color: white;
  font-family: var(--font-mono);
  font-size: 0.95rem;
}

.terminal-input input:focus {
  border-color: transparent;
}

.run-btn {
  color: #22c55e;
  font-size: 1.3rem;
  padding: 0.3rem;
}

.run-btn.loading {
  color: var(--text-secondary);
}
</style>
