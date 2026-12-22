<script setup lang="ts">
defineProps<{
  /** The title of the current screen. */
  title: string
  /** The one-based position of the current screen. */
  position: number
  /** The number of screens. */
  total: number
}>()
/** Emits `-1` for the previous screen or `1` for the next one. */
defineEmits<{ change: [direction: number] }>()
</script>

<template>
  <div class="arrows">
    <button
      class="round"
      aria-label="Capture précédente"
      @click="$emit('change', -1)"
    >
      <Icon
        name="lucide:arrow-left"
        size="22"
      />
    </button>
    <p aria-live="polite">
      {{ title }}
      <small>{{ position }} / {{ total }}</small>
    </p>
    <button
      class="round"
      aria-label="Capture suivante"
      @click="$emit('change', 1)"
    >
      <Icon
        name="lucide:arrow-right"
        size="22"
      />
    </button>
  </div>
</template>

<style scoped lang="scss">
.arrows {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: var(--gap-m);
}

.round {
  background: var(--sun);
}
</style>
