import { ref } from 'vue'

const DEVICE_ID_KEY = 'device_id'

function generateUUID(): string {
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
    const r = (Math.random() * 16) | 0
    const v = c === 'x' ? r : (r & 0x3) | 0x8
    return v.toString(16)
  })
}

export function getDeviceId(): string {
  let deviceId = localStorage.getItem(DEVICE_ID_KEY)
  if (!deviceId) {
    deviceId = generateUUID()
    localStorage.setItem(DEVICE_ID_KEY, deviceId)
  }
  return deviceId
}

export function getDeviceInfo(): {
  device_id: string
  platform: string
  user_agent: string
} {
  return {
    device_id: getDeviceId(),
    platform: navigator.platform || 'unknown',
    user_agent: navigator.userAgent || 'unknown',
  }
}

export function useDevice() {
  const isMobile = ref(window.innerWidth < 768)

  window.addEventListener('resize', () => {
    isMobile.value = window.innerWidth < 768
  })

  return { isMobile }
}
