import { defineStore } from 'pinia'

export const useSettingsStore = defineStore('settings', {
  state: () => ({
    serverURL: localStorage.getItem('serverURL') || 'http://localhost:8765',
    apiToken: localStorage.getItem('apiToken') || '',
    testResult: null,
    isTesting: false,
    authError: false,
  }),

  getters: {
    isConfigured: (state) => !state.authError && !!state.serverURL && !!state.apiToken,
  },

  actions: {
    update({ serverURL, apiToken }) {
      if (serverURL !== undefined) {
        this.serverURL = serverURL
        localStorage.setItem('serverURL', serverURL)
      }
      if (apiToken !== undefined) {
        this.apiToken = apiToken
        localStorage.setItem('apiToken', apiToken)
      }
    },

    clearAuth() {
      this.serverURL = ''
      this.apiToken = ''
      this.authError = false
      localStorage.removeItem('serverURL')
      localStorage.removeItem('apiToken')
    },

    async testConnection(api) {
      this.isTesting = true
      this.testResult = null
      try {
        const status = await api.getStatus()
        this.testResult = {
          ok: true,
          message: `Skills: ${status.skillsCount}, Sessions: ${status.sessionsCount}`,
        }
      } catch (e) {
        if (e.message === 'Invalid API token') {
          this.authError = true
        }
        this.testResult = { ok: false, message: e.message }
      }
      this.isTesting = false
    },
  },
})
