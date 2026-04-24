<template>
  <div class="tree-node">
    <button
      :class="['node-button', { 'is-dir': node.type === 'directory' }]"
      :style="{ paddingLeft: `${indent}px` }"
      @click="handleClick"
    >
      <span :class="['icon', iconClass]" v-html="icon"></span>
      <span class="node-name">{{ node.name }}</span>
      <span v-if="node.type === 'directory' && node.children" class="child-count">
        {{ node.children.length }}
      </span>
    </button>

    <div v-if="isExpanded && node.children" class="children">
      <FileTreeNode
        v-for="child in node.children"
        :key="child.path"
        :node="child"
        @open-file="$emit('openFile', $event)"
      />
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useKBStore } from '../stores/kb'

const props = defineProps({
  node: { type: Object, required: true },
})

const emit = defineEmits(['openFile'])

const kb = useKBStore()

const isExpanded = computed(() => kb.expandedDirs.has(props.node.path))

const indent = computed(() => {
  const depth = props.node.path.split('/').length
  return (depth - 1) * 16 + 12
})

const icon = computed(() => {
  if (props.node.type === 'directory') {
    return isExpanded.value ? '&#128194;' : '&#128193;'
  }
  return '&#128196;'
})

const iconClass = computed(() => props.node.type === 'directory' ? 'icon-dir' : 'icon-file')

function handleClick() {
  if (props.node.type === 'directory') {
    kb.toggleDir(props.node.path)
  } else {
    emit('openFile', props.node.path)
  }
}
</script>

<style scoped>
.tree-node {
  user-select: none;
}

.node-button {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  width: 100%;
  padding: 0.35rem 0.5rem;
  border: none;
  background: none;
  color: var(--text);
  cursor: pointer;
  border-radius: 4px;
  text-align: left;
  font-size: 0.9rem;
}

.node-button:hover {
  background: var(--bg-tertiary);
}

.icon {
  font-size: 1rem;
  flex-shrink: 0;
  width: 20px;
  text-align: center;
}

.icon-dir {
  color: var(--accent);
}

.icon-file {
  color: var(--warning);
}

.node-name {
  flex: 1;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.child-count {
  font-size: 0.75rem;
  color: var(--text-secondary);
}

.children {
  padding-left: 0;
}
</style>
