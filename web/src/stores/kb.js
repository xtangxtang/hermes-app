import { defineStore } from 'pinia'
import { useSettingsStore } from './settings'

export const useKBStore = defineStore('kb', {
  state: () => ({
    tree: [],
    isLoading: false,
    error: null,
    selectedFile: null,
    searchResults: [],
    isSearching: false,
    searchTerm: '',
    expandedDirs: new Set(),
  }),

  actions: {
    async loadTree(api) {
      this.isLoading = true
      this.error = null
      try {
        this.tree = await api.getTree()
      } catch (e) {
        if (e.message === 'Invalid API token') useSettingsStore().authError = true
        this.error = e.message
      }
      this.isLoading = false
    },

    async loadFile(api, path) {
      this.isLoading = true
      this.error = null
      try {
        this.selectedFile = await api.getFile(path)
      } catch (e) {
        if (e.message === 'Invalid API token') useSettingsStore().authError = true
        this.error = e.message
        this.selectedFile = null
      }
      this.isLoading = false
    },

    async search(api, query) {
      if (!query) {
        this.searchResults = []
        this.searchTerm = ''
        return
      }
      this.isSearching = true
      this.searchTerm = query
      this.error = null
      try {
        this.searchResults = await api.search(query)
      } catch (e) {
        if (e.message === 'Invalid API token') useSettingsStore().authError = true
        this.error = e.message
      }
      this.isSearching = false
    },

    toggleDir(path) {
      if (this.expandedDirs.has(path)) {
        this.expandedDirs.delete(path)
      } else {
        this.expandedDirs.add(path)
      }
    },

    clearSelection() {
      this.selectedFile = null
    },
  },
})
