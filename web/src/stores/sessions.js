import { defineStore } from 'pinia'
import { useSettingsStore } from './settings'

export const useSessionsStore = defineStore('sessions', {
  state: () => ({
    sessions: [],
    isLoading: false,
    error: null,
    selectedSession: null,
  }),

  actions: {
    async loadSessions(api) {
      this.isLoading = true
      this.error = null
      try {
        this.sessions = await api.getSessions()
      } catch (e) {
        if (e.message === 'Invalid API token') useSettingsStore().authError = true
        this.error = e.message
      }
      this.isLoading = false
    },

    selectSession(session) {
      this.selectedSession = session
    },

    clearSelection() {
      this.selectedSession = null
    },
  },
})
