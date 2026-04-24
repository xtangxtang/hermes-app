<template>
  <div class="kb-view">
    <!-- Loading / Error states -->
    <div v-if="kb.isLoading && !kb.tree.length" class="center-state">
      <div class="spinner"></div>
      <p>Loading knowledge base...</p>
    </div>

    <div v-else-if="kb.error" class="center-state error">
      <p>{{ kb.error }}</p>
      <button class="btn btn-secondary" @click="kb.loadTree(API)">Retry</button>
    </div>

    <!-- Main content -->
    <template v-else>
      <!-- Search bar -->
      <div class="search-bar">
        <span class="search-icon">&#128269;</span>
        <input
          v-model="searchInput"
          type="text"
          placeholder="Search knowledge base..."
          @keydown.enter="kb.search(API, searchInput)"
        />
        <button v-if="searchInput" class="clear-btn" @click="clearSearch">&#10005;</button>
      </div>

      <!-- Search results -->
      <div v-if="kb.searchResults.length" class="search-results">
        <div
          v-for="result in kb.searchResults"
          :key="result.path"
          class="search-item"
          @click="openFile(result.path)"
        >
          <div class="search-item-name">{{ result.name }}</div>
          <div class="search-item-path">{{ result.path }}</div>
          <div v-if="result.snippet" class="search-item-snippet">{{ result.snippet }}</div>
        </div>
      </div>

      <!-- File tree -->
      <div v-else class="tree-container">
        <FileTreeNode
          v-for="node in kb.tree"
          :key="node.path"
          :node="node"
          @open-file="openFile"
        />
      </div>
    </template>

    <!-- File detail overlay -->
    <div v-if="kb.selectedFile" class="file-detail-overlay" @click.self="kb.clearSelection()">
      <FileDetail
        :file="kb.selectedFile"
        @close="kb.clearSelection()"
      />
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useKBStore } from '../stores/kb'
import API from '../api'
import FileTreeNode from '../components/FileTreeNode.vue'
import FileDetail from '../components/FileDetail.vue'

const kb = useKBStore()
const searchInput = ref('')

onMounted(async () => {
  await kb.loadTree(API)
})

async function openFile(path) {
  await kb.loadFile(API, path)
}

function clearSearch() {
  searchInput.value = ''
  kb.searchResults = []
  kb.searchTerm = ''
}
</script>

<style scoped>
.kb-view {
  height: 100%;
  position: relative;
}

.center-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 3rem;
  text-align: center;
  color: var(--text-secondary);
}

.center-state.error {
  color: var(--error);
}

.spinner {
  width: 32px;
  height: 32px;
  border: 3px solid var(--border);
  border-top-color: var(--accent);
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
  margin-bottom: 1rem;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.btn-secondary {
  padding: 8px 16px;
  border: 1px solid var(--border);
  border-radius: var(--radius);
  margin-top: 1rem;
}

.search-bar {
  position: relative;
  padding: 0.75rem 1rem;
}

.search-bar input {
  width: 100%;
  padding: 10px 36px;
  border-radius: var(--radius);
}

.search-icon {
  position: absolute;
  left: 1.5rem;
  top: 50%;
  transform: translateY(-50%);
  color: var(--text-secondary);
  pointer-events: none;
}

.clear-btn {
  position: absolute;
  right: 1.5rem;
  top: 50%;
  transform: translateY(-50%);
  color: var(--text-secondary);
  font-size: 1.1rem;
}

.search-results {
  padding: 0 1rem;
}

.search-item {
  padding: 0.75rem;
  border-bottom: 1px solid var(--border);
  cursor: pointer;
  border-radius: var(--radius);
}

.search-item:hover {
  background: var(--bg-tertiary);
}

.search-item-name {
  font-weight: 500;
}

.search-item-path {
  font-size: 0.8rem;
  color: var(--text-secondary);
}

.search-item-snippet {
  font-size: 0.8rem;
  color: var(--text-secondary);
  margin-top: 0.25rem;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.tree-container {
  padding: 0.5rem 0;
}

.file-detail-overlay {
  position: fixed;
  inset: 0;
  background: var(--bg);
  z-index: 200;
  overflow: auto;
}

@media (min-width: 768px) {
  .file-detail-overlay {
    position: fixed;
    top: 0;
    right: 0;
    bottom: 0;
    left: 280px;
    background: var(--bg);
  }
}
</style>
