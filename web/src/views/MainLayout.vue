<template>
  <div class="main-layout">
    <!-- Desktop: sidebar tabs -->
    <header class="desktop-header">
      <nav class="nav-tabs">
        <button
          v-for="tab in tabs"
          :key="tab.id"
          :class="['nav-tab', { active: activeTab === tab.id }]"
          @click="activeTab = tab.id"
        >
          <span class="tab-icon">{{ tab.icon }}</span>
          {{ tab.label }}
        </button>
      </nav>
      <button class="nav-tab settings-tab" @click="activeTab = 'settings'">
        <span class="tab-icon">&#9881;</span>
      </button>
    </header>

    <!-- Mobile: bottom tab bar -->
    <nav class="mobile-tabs">
      <button
        v-for="tab in tabs"
        :key="tab.id"
        :class="['mobile-tab', { active: activeTab === tab.id }]"
        @click="activeTab = tab.id"
      >
        <span class="tab-icon">{{ tab.icon }}</span>
        <span class="tab-label">{{ tab.label }}</span>
      </button>
      <button class="mobile-tab" @click="activeTab = 'settings'">
        <span class="tab-icon">&#9881;</span>
        <span class="tab-label">Settings</span>
      </button>
    </nav>

    <!-- Content -->
    <main class="main-content">
      <KnowledgeView v-if="activeTab === 'knowledge'" />
      <TerminalView v-if="activeTab === 'terminal'" />
      <SessionsView v-if="activeTab === 'sessions'" />
      <SettingsView v-if="activeTab === 'settings'" @reconfigure="emit('reconfigure')" />
    </main>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import KnowledgeView from './KBView.vue'
import TerminalView from './TerminalView.vue'
import SessionsView from './SessionsView.vue'
import SettingsView from './SettingsView.vue'

const emit = defineEmits(['reconfigure'])

const tabs = [
  { id: 'knowledge', icon: '&#128218;', label: 'Knowledge' },
  { id: 'terminal', icon: '&#128435;', label: 'Terminal' },
  { id: 'sessions', icon: '&#128338;', label: 'Sessions' },
]

const activeTab = ref('knowledge')
</script>

<style scoped>
.main-layout {
  display: flex;
  flex-direction: column;
  min-height: 100vh;
}

.desktop-header {
  display: none;
  background: var(--surface);
  border-bottom: 1px solid var(--border);
  padding: 0 1rem;
  align-items: center;
  height: 50px;
}

.nav-tabs {
  display: flex;
  gap: 0.25rem;
  flex: 1;
}

.nav-tab {
  padding: 0.6rem 1rem;
  border-radius: var(--radius);
  font-size: 0.9rem;
  display: flex;
  align-items: center;
  gap: 0.5rem;
  transition: background 0.2s;
  color: var(--text-secondary);
}

.nav-tab:hover {
  background: var(--bg-tertiary);
  color: var(--text);
}

.nav-tab.active {
  background: var(--accent);
  color: white;
}

.settings-tab {
  margin-left: auto;
}

.tab-icon {
  font-size: 1.1rem;
  line-height: 1;
}

.main-content {
  flex: 1;
  padding-bottom: 60px;
}

/* Mobile bottom tabs */
.mobile-tabs {
  display: flex;
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  background: var(--surface);
  border-top: 1px solid var(--border);
  z-index: 100;
}

.mobile-tab {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 0.4rem 0;
  gap: 0.2rem;
  color: var(--text-secondary);
  transition: color 0.2s;
}

.mobile-tab.active {
  color: var(--accent);
}

.tab-label {
  font-size: 0.7rem;
}

/* Responsive */
@media (min-width: 768px) {
  .mobile-tabs {
    display: none;
  }

  .desktop-header {
    display: flex;
  }

  .main-content {
    padding-bottom: 0;
  }
}
</style>
