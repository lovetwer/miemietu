<script setup lang="ts">
defineProps<{
  show: boolean
  title?: string
  width?: string
}>()

const emit = defineEmits<{
  (e: 'update:show', value: boolean): void
}>()

function close() {
  emit('update:show', false)
}

function onMaskClick(e: MouseEvent) {
  if ((e.target as HTMLElement).classList.contains('modal-mask')) {
    close()
  }
}
</script>

<template>
  <div v-show="show" class="modal-mask" @click="onMaskClick">
    <div class="modal-panel" :style="width ? { maxWidth: width } : {}" @click.stop>
      <div class="modal-header">
        <h3 class="modal-title">{{ title }}</h3>
        <button class="modal-close" @click="close">×</button>
      </div>
      <div class="modal-body">
        <slot></slot>
      </div>
      <div v-if="$slots.footer" class="modal-footer">
        <slot name="footer"></slot>
      </div>
    </div>
  </div>
</template>

<style scoped>
.modal-mask {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  z-index: 2000;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
  background: rgba(0, 0, 0, 0.5);
}

.modal-panel {
  width: 100%;
  max-width: 400px;
  background: #fff;
  border-radius: 16px;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.15);
  overflow: hidden;
}

.modal-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 20px 20px 0;
}

.modal-title {
  font-size: 17px;
  font-weight: 600;
  color: #1a1a1a;
  margin: 0;
}

.modal-close {
  width: 32px;
  height: 32px;
  border: none;
  background: #f5f5f5;
  border-radius: 50%;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 18px;
  color: #999;
}

.modal-close:hover {
  background: #eee;
  color: #666;
}

.modal-body {
  padding: 16px 20px 20px;
}

.modal-footer {
  display: flex;
  gap: 10px;
  padding: 0 20px 20px;
}

@media (max-width: 767px) {
  .modal-panel {
    max-width: 100%;
  }
}
</style>
