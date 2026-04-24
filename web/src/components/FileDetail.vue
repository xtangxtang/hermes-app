<template>
  <div class="file-detail">
    <header class="detail-header">
      <button class="back-btn" @click="$emit('close')">&#8592; Back</button>
      <h2 class="file-name">{{ file.name }}</h2>
      <div class="toggle-row">
        <button
          :class="['toggle', { active: !showRaw }]"
          @click="showRaw = false"
        >
          Preview
        </button>
        <button
          :class="['toggle', { active: showRaw }]"
          @click="showRaw = true"
        >
          Raw
        </button>
      </div>
    </header>

    <div class="detail-body">
      <!-- Metadata -->
      <div v-if="file.description" class="description">{{ file.description }}</div>

      <div v-if="file.tags && file.tags.length" class="tags">
        <span v-for="tag in file.tags" :key="tag" class="tag">{{ tag }}</span>
      </div>

      <!-- Content -->
      <MarkdownView
        v-if="!showRaw"
        :content="file.content"
        class="content"
      />
      <pre v-else class="raw-content">{{ file.content }}</pre>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import MarkdownView from './MarkdownView.vue'

const props = defineProps({
  file: { type: Object, required: true },
})

defineEmits(['close'])

const showRaw = ref(false)
const file = computed(() => {
  const f = props.file
  return {
    ...f,
    description: extractFrontmatter(f, 'description'),
    tags: extractFrontmatter(f, 'tags'),
  }
})

function extractFrontmatter(f, key) {
  if (!f.frontmatter || !f.frontmatter[key]) return null
  return f.frontmatter[key].value || f.frontmatter[key]
}
</script>

<style scoped>
.file-detail {
  max-width: 800px;
  margin: 0 auto;
  padding: 1rem;
}

.detail-header {
  position: sticky;
  top: 0;
  background: var(--bg);
  padding: 0.75rem 0;
  z-index: 10;
}

.back-btn {
  color: var(--accent);
  font-size: 0.9rem;
  margin-bottom: 0.5rem;
}

.back-btn:hover {
  text-decoration: underline;
}

.file-name {
  font-size: 1.3rem;
  margin-bottom: 0.5rem;
}

.toggle-row {
  display: flex;
  gap: 0.5rem;
  margin-bottom: 0.5rem;
}

.toggle {
  padding: 0.3rem 0.8rem;
  border-radius: var(--radius);
  font-size: 0.8rem;
  color: var(--text-secondary);
  border: 1px solid var(--border);
}

.toggle.active {
  background: var(--accent);
  color: white;
  border-color: var(--accent);
}

.description {
  padding: 0.75rem;
  background: var(--surface);
  border-radius: var(--radius);
  color: var(--text-secondary);
  font-size: 0.9rem;
  margin-bottom: 0.75rem;
}

.tags {
  display: flex;
  flex-wrap: wrap;
  gap: 0.4rem;
  margin-bottom: 1rem;
}

.tag {
  padding: 0.25rem 0.6rem;
  background: rgba(74, 158, 255, 0.15);
  color: var(--accent);
  border-radius: 4px;
  font-size: 0.8rem;
}

.content {
  margin-top: 1rem;
}

.raw-content {
  white-space: pre-wrap;
  word-break: break-word;
  font-family: var(--font-mono);
  font-size: 0.9rem;
  line-height: 1.6;
  color: var(--text);
  padding: 1rem;
  background: var(--bg-tertiary);
  border-radius: var(--radius);
}
</style>
