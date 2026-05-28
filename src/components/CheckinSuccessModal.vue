<script setup lang="ts">
defineProps<{
  show: boolean
  points?: number
  streak?: number
  totalPoints?: number
}>()

const emit = defineEmits<{
  (e: 'update:show', value: boolean): void
}>()

function close() {
  emit('update:show', false)
}
</script>

<template>
  <Teleport to="body">
    <Transition name="fade">
      <div v-if="show" class="overlay" @click.self="close">
        <Transition name="scale">
          <div v-if="show" class="modal">
            <!-- 顶部装饰 -->
            <div class="decoration">
              <div class="circle"></div>
              <div class="icon">
                <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2">
                  <path d="M20 6L9 17l-5-5"></path>
                </svg>
              </div>
            </div>

            <!-- 内容 -->
            <div class="content">
              <h2 class="title">签到成功</h2>
              <p class="subtitle">今日已签到，继续保持~</p>

              <!-- 积分信息 -->
              <div class="stats">
                <div class="stat-item">
                  <div class="stat-value">+{{ points || 1 }}</div>
                  <div class="stat-label">获得积分</div>
                </div>
                <div class="stat-divider"></div>
                <div class="stat-item">
                  <div class="stat-value">{{ streak || 1 }}</div>
                  <div class="stat-label">连续签到</div>
                </div>
                <div class="stat-divider"></div>
                <div class="stat-item">
                  <div class="stat-value">{{ totalPoints || 0 }}</div>
                  <div class="stat-label">总积分</div>
                </div>
              </div>

              <!-- 按钮 -->
              <button class="confirm-btn" @click="close">知道了</button>
            </div>
          </div>
        </Transition>
      </div>
    </Transition>
  </Teleport>
</template>

<style scoped>
.overlay {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 2000;
  padding: 24px;
}

.modal {
  width: 100%;
  max-width: 320px;
  background: #fff;
  border-radius: 20px;
  overflow: hidden;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.2);
}

.decoration {
  height: 120px;
  background: linear-gradient(135deg, #10b981 0%, #059669 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
  overflow: hidden;
}

.decoration::before {
  content: '';
  position: absolute;
  top: -30px;
  right: -30px;
  width: 100px;
  height: 100px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.1);
}

.decoration::after {
  content: '';
  position: absolute;
  bottom: -20px;
  left: -20px;
  width: 80px;
  height: 80px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.08);
}

.icon {
  width: 72px;
  height: 72px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.2);
  display: flex;
  align-items: center;
  justify-content: center;
  backdrop-filter: blur(10px);
}

.content {
  padding: 24px;
  text-align: center;
}

.title {
  font-size: 20px;
  font-weight: 700;
  color: #1a1a1a;
  margin: 0 0 4px;
}

.subtitle {
  font-size: 13px;
  color: #9ca3af;
  margin: 0 0 24px;
}

.stats {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 20px;
  margin-bottom: 24px;
  padding: 16px;
  background: #f9fafb;
  border-radius: 12px;
}

.stat-item {
  flex: 1;
  text-align: center;
}

.stat-value {
  font-size: 22px;
  font-weight: 700;
  color: #10b981;
  margin-bottom: 2px;
}

.stat-label {
  font-size: 11px;
  color: #9ca3af;
}

.stat-divider {
  width: 1px;
  height: 32px;
  background: #e5e7eb;
}

.confirm-btn {
  width: 100%;
  height: 44px;
  background: linear-gradient(135deg, #10b981 0%, #059669 100%);
  color: #fff;
  border: none;
  border-radius: 10px;
  font-size: 15px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s;
}

.confirm-btn:active {
  transform: scale(0.98);
  opacity: 0.9;
}

/* 动画 */
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.3s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}

.scale-enter-active {
  transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.scale-leave-active {
  transition: all 0.2s ease;
}

.scale-enter-from {
  opacity: 0;
  transform: scale(0.8);
}

.scale-leave-to {
  opacity: 0;
  transform: scale(0.9);
}

/* 移动端适配 */
@media (max-width: 767px) {
  .overlay {
    padding: 16px;
  }

  .modal {
    max-width: 280px;
  }

  .decoration {
    height: 100px;
  }

  .icon {
    width: 60px;
    height: 60px;
  }

  .icon svg {
    width: 36px;
    height: 36px;
  }

  .content {
    padding: 20px;
  }

  .title {
    font-size: 18px;
  }

  .stats {
    gap: 16px;
    padding: 12px;
  }

  .stat-value {
    font-size: 18px;
  }
}
</style>
