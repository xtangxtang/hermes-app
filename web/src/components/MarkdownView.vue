<template>
  <div class="markdown-view">
    <div class="markdown-content" v-html="rendered"></div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { marked } from 'marked'

const props = defineProps({
  content: { type: String, required: true },
})

marked.setOptions({
  breaks: true,
  gfm: true,
})

const rendered = computed(() => {
  // Strip YAML frontmatter if present
  let text = props.content
  if (text.startsWith('---')) {
    const end = text.indexOf('---', 3)
    if (end > 0) text = text.slice(end + 3).trim()
  }
  return marked.parse(text)
})
</script>
