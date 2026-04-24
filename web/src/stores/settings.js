import { defineStore } from 'pinia'

export const useSettingsStore = defineStore('settings', {
  state: () => ({
    serverURL: localStorage.getItem('serverURL') || 'http://localhost:8765',
    apiToken: localStorage.getItem('apiToken') || '',
    testResult: null,
    isTesting: false,
  }),

  getters: {
    isConfigured: (state) => !!state.serverURL && !!state.apiToken,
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
        this.testResult = { ok: false, message: e.message }
      }
      this.isTesting = false
    },
  },
})
