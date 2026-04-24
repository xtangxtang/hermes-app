import { defineStore } from 'pinia'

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
