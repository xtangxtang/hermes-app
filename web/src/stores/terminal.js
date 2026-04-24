import { defineStore } from 'pinia'
import { useSettingsStore } from './settings'

export const useTerminalStore = defineStore('terminal', {
  state: () => ({
    output: '',
    command: '',
    isLoading: false,
    error: null,
  }),

  actions: {
    async execute(api, cmd) {
      if (!cmd) return
      this.isLoading = true
      this.error = null
      try {
        const res = await api.executeCommand(cmd)
        this.output += `$ ${cmd}\n`
        if (res.output) this.output += res.output
        if (res.error) this.output += res.error
        this.output += '\n'
      } catch (e) {
        if (e.message === 'Invalid API token') useSettingsStore().authError = true
        this.error = e.message
        this.output += `$ ${cmd}\nError: ${e.message}\n\n`
      }
      this.isLoading = false
    },

    clear() {
      this.output = ''
    },
  },
})
