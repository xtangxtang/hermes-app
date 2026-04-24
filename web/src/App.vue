<template>
  <SetupView v-if="!settings.isConfigured || showSetup" @close="showSetup = false" />
  <MainLayout v-else />
</template>

<script setup>
import { ref } from 'vue'
import { useSettingsStore } from './stores/settings'
import SetupView from './views/SetupView.vue'
import MainLayout from './views/MainLayout.vue'

const settings = useSettingsStore()
const showSetup = ref(false)
</script>
