<template>
  <div class="sessions-view">
    <div v-if="sessions.isLoading && !sessions.sessions.length" class="center-state">
      <div class="spinner"></div>
      <p>Loading sessions...</p>
    </div>

    <div v-else-if="!sessions.sessions.length" class="center-state">
      <p>No sessions found</p>
    </div>

    <div v-else class="sessions-list">
      <div
        v-for="session in sessions.sessions"
        :key="session.path"
        class="session-item"
        @click="sessions.selectSession(session)"
      >
        <div class="session-name">{{ session.filename }}</div>
        <div class="session-meta">
          <span>{{ formatDate(session.modified) }}</span>
          <span class="dot">&middot;</span>
          <span>{{ formatSize(session.size) }}</span>
        </div>
      </div>
    </div>

    <!-- Session detail overlay -->
    <div v-if="sessions.selectedSession" class="detail-overlay" @click.self="sessions.clearSelection()">
      <div class="detail-content">
        <header class="detail-header">
          <button class="back-btn" @click="sessions.clearSelection()">&#8592; Back</button>
          <h2>{{ sessions.selectedSession.filename }}</h2>
        </header>
        <div class="detail-body">
          <p><strong>Size:</strong> {{ formatSize(sessions.selectedSession.size) }}</p>
          <p><strong>Modified:</strong> {{ formatDate(sessions.selectedSession.modified) }}</p>
          <p><strong>Path:</strong> {{ sessions.selectedSession.path }}</p>
          <p class="note">Session content loading requires backend support.</p>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { onMounted } from 'vue'
import { useSessionsStore } from '../stores/sessions'
import API from '../api'

const sessions = useSessionsStore()

onMounted(async () => {
  await sessions.loadSessions(API)
})

function formatDate(ts) {
  return new Date(ts * 1000).toLocaleString()
}

function formatSize(bytes) {
  if (bytes >= 1000000) return `${(bytes / 1000000).toFixed(1)} MB`
  if (bytes >= 1000) return `${(bytes / 1000).toFixed(1)} KB`
  return `${bytes} B`
}
</script>

<style scoped>
.sessions-view {
  height: 100%;
  position: relative;
}

.center-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 3rem;
  text-align: center;
  color: var(--text-secondary);
}

.spinner {
  width: 32px;
  height: 32px;
  border: 3px solid var(--border);
  border-top-color: var(--accent);
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
  margin-bottom: 1rem;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.sessions-list {
  padding: 0.5rem 0;
}

.session-item {
  padding: 1rem;
  border-bottom: 1px solid var(--border);
  cursor: pointer;
}

.session-item:hover {
  background: var(--bg-tertiary);
}

.session-name {
  font-weight: 500;
  margin-bottom: 0.25rem;
}

.session-meta {
  font-size: 0.8rem;
  color: var(--text-secondary);
  display: flex;
  align-items: center;
  gap: 0.5rem;
}

.dot {
  opacity: 0.5;
}

.detail-overlay {
  position: fixed;
  inset: 0;
  background: var(--bg);
  z-index: 200;
  overflow: auto;
}

@media (min-width: 768px) {
  .detail-overlay {
    position: fixed;
    top: 0;
    right: 0;
    bottom: 0;
    left: 280px;
  }
}

.detail-content {
  max-width: 700px;
  margin: 0 auto;
  padding: 2rem;
}

.detail-header {
  margin-bottom: 1.5rem;
}

.back-btn {
  color: var(--accent);
  font-size: 0.9rem;
  margin-bottom: 0.75rem;
}

.back-btn:hover {
  text-decoration: underline;
}

.detail-header h2 {
  font-size: 1.3rem;
}

.detail-body p {
  margin: 0.5rem 0;
  color: var(--text-secondary);
}

.detail-body strong {
  color: var(--text);
}

.note {
  margin-top: 2rem;
  padding: 1rem;
  background: var(--surface);
  border-radius: var(--radius);
  font-size: 0.9rem;
}
</style>
