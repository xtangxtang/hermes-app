<template>
  <SetupView v-if="!settings.isConfigured || showSetup" @close="showSetup = false" />
  <MainLayout v-else @reconfigure="reconfigure" />
</template>

<script setup>
import { ref, onMounted, watch } from 'vue'
import { useSettingsStore } from './stores/settings'
import SetupView from './views/SetupView.vue'
import MainLayout from './views/MainLayout.vue'
import API from './api'

const settings = useSettingsStore()
const showSetup = ref(false)

// Initialize API with stored settings on mount
onMounted(() => {
  if (settings.isConfigured) {
    API.init(settings.serverURL, settings.apiToken)
  }
})

// Re-init API when settings change
watch(() => [settings.serverURL, settings.apiToken], ([url, token]) => {
  if (url && token) {
    API.init(url, token)
  }
})

// Auto-reconfigure on 401
watch(() => settings.authError, (val) => {
  if (val) {
    settings.clearAuth()
    showSetup.value = true
  }
})

function reconfigure() {
  showSetup.value = true
}
</script>
