<template>
  <div class="cr" @click="handleClick">
    <div class="cr-hd">
      <span class="cr-en">{{ mEN }}</span>
    </div>
    <div class="cr-nums">
      <div class="cr-cell">
        <Transition name="dt">
          <span class="cr-d" :key="tens">{{ tens }}</span>
        </Transition>
      </div>
      <div class="cr-cell">
        <Transition name="do">
          <span class="cr-d" :key="ones">{{ ones }}</span>
        </Transition>
      </div>
    </div>
    <div class="cr-sep"></div>
    <div class="cr-dots">
      <i v-for="i in 7" :key="i" class="cr-dot" :class="{ on: i === dow + 1 }"></i>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'

const MCN = ['一月','二月','三月','四月','五月','六月',
             '七月','八月','九月','十月','十一月','十二月']
const MEN = ['JAN','FEB','MAR','APR','MAY','JUN',
             'JUL','AUG','SEP','OCT','NOV','DEC']

const emit = defineEmits(['click'])

const today = new Date()
today.setHours(0,0,0,0)
const off = ref(0)
const lock = ref(false)
let timer: ReturnType<typeof setInterval> | null = null

const date = computed(() => {
  const d = new Date(today)
  d.setDate(d.getDate() + off.value)
  return d
})

const mCN = computed(() => MCN[date.value.getMonth()])
const mEN = computed(() => MEN[date.value.getMonth()])
const yr = computed(() => date.value.getFullYear())
const tens = computed(() => Math.floor(date.value.getDate() / 10))
const ones = computed(() => date.value.getDate() % 10)
const dow = computed(() => date.value.getDay())

function handleClick() {
  emit('click')
}

onMounted(() => {
  timer = setInterval(() => {
    if (lock.value) return
    lock.value = true
    off.value++
    setTimeout(() => lock.value = false, 800)
  }, 3000)
})

onUnmounted(() => {
  if (timer) clearInterval(timer)
})
</script>

<style scoped>
.cr {
  width: 24px;
  height: 24px;
  padding: 2px;
  background: #fff;
  border: 1px solid #e5e7eb;
  border-radius: 4px;
  cursor: pointer;
  transition: all 0.2s;
  text-align: center;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
}

.cr:hover {
  border-color: #d1d5db;
  box-shadow: 0 2px 8px rgba(0,0,0,0.06);
}

.cr-hd {
  display: none;
}

.cr-nums {
  display: flex;
  justify-content: center;
  gap: 0;
  margin-bottom: 0;
}

.cr-cell {
  width: 8px;
  height: 10px;
  overflow: hidden;
  position: relative;
  border-radius: 1px;
  background: #f2f5fa;
  box-shadow: inset 0 1px 2px rgba(0,0,0,.04);
}

.cr-d {
  position: absolute;
  inset: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  font-family: 'DM Mono', monospace;
  font-size: 7px;
  font-weight: 500;
  color: #1e293b;
  line-height: 1;
  will-change: transform;
}

.do-leave-active {
  position: absolute;
  inset: 0;
  animation: dOut .3s ease-in forwards;
}
.do-enter-active {
  animation: dIn .5s cubic-bezier(.1,.85,.15,1.06) forwards;
}

.dt-leave-active {
  position: absolute;
  inset: 0;
  animation: dOut .3s ease-in 50ms forwards;
}
.dt-enter-active {
  animation: dIn .5s cubic-bezier(.1,.85,.15,1.06) 50ms both;
}

@keyframes dOut {
  to { transform: translateY(-100%); opacity: 0; }
}
@keyframes dIn {
  from { transform: translateY(100%); opacity: 0; }
  to   { transform: translateY(0);    opacity: 1; }
}

.cr-sep {
  display: none;
}

.cr-dots {
  display: none;
}
</style>
