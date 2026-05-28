<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { updateProfile } from '@/api/auth'
import { uploadImage } from '@/api/upload'
import { getLatestAppVersion } from '@/api/app'
import { showToast, showSuccessToast, showDialog } from 'vant'
import AppModal from '@/components/AppModal.vue'

const router = useRouter()
const authStore = useAuthStore()
const user = computed(() => authStore.user)
const isAdmin = computed(() => authStore.isAdmin)

// 个人资料
const avatarUploading = ref(false)
const avatarInput = ref<HTMLInputElement | null>(null)

// 用户名修改
const showUsernameDialog = ref(false)
const editUsername = ref('')
const usernameMsg = ref('')
const updatingUsername = ref(false)

// 邮箱修改
const showEmailDialog = ref(false)
const editEmail = ref('')
const emailMsg = ref('')
const updatingEmail = ref(false)

// 密码修改
const showPasswordDialog = ref(false)
const oldPassword = ref('')
const newPassword = ref('')
const confirmPassword = ref('')
const passwordMsg = ref('')
const changingPassword = ref(false)

// 退出登录弹窗
const showLogoutDialog = ref(false)

// 其他设置
const notificationEnabled = ref(true)
const cacheSize = ref('0 KB')
const showAbout = ref(false)
const showPrivacy = ref(false)
const showTerms = ref(false)
const appDownloadUrl = ref('')

function triggerAvatarInput() {
  avatarInput.value?.click()
}

async function handleAvatarChange(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return

  if (file.size > 2 * 1024 * 1024) {
    showToast('图片大小不能超过 2MB')
    return
  }

  avatarUploading.value = true
  try {
    const res = await uploadImage(file)
    if (res.code === 0 && res.data) {
      const updateRes = await updateProfile({ avatar: res.data.url })
      if (updateRes.code === 0) {
        await authStore.fetchMe()
        showSuccessToast('头像已更新')
      } else {
        showToast(updateRes.message || '更新失败')
      }
    } else {
      showToast(res.message || '上传失败')
    }
  } catch {
    showToast('上传失败')
  } finally {
    avatarUploading.value = false
    if (input) input.value = ''
  }
}

function openUsernameDialog() {
  editUsername.value = user.value?.username || ''
  usernameMsg.value = ''
  showUsernameDialog.value = true
}

async function handleUpdateUsername() {
  usernameMsg.value = ''

  if (!editUsername.value.trim() || editUsername.value.trim().length < 2) {
    usernameMsg.value = '用户名至少2个字符'
    return
  }
  if (editUsername.value.trim() === user.value?.username) {
    showUsernameDialog.value = false
    return
  }

  updatingUsername.value = true
  try {
    const res = await updateProfile({ username: editUsername.value.trim() })
    if (res.code === 0) {
      await authStore.fetchMe()
      showSuccessToast('用户名已更新')
      showUsernameDialog.value = false
    } else {
      usernameMsg.value = res.message || '更新失败'
    }
  } catch {
    usernameMsg.value = '网络错误'
  } finally {
    updatingUsername.value = false
  }
}

async function handleChangePassword() {
  passwordMsg.value = ''

  if (!oldPassword.value) {
    passwordMsg.value = '请输入原密码'
    return
  }
  if (!newPassword.value || newPassword.value.length < 6) {
    passwordMsg.value = '新密码至少6位'
    return
  }
  if (newPassword.value !== confirmPassword.value) {
    passwordMsg.value = '两次密码不一致'
    return
  }

  changingPassword.value = true
  try {
    // 这里需要后端支持修改密码接口
    // const res = await changePassword({ old_password: oldPassword.value, new_password: newPassword.value })
    showToast('功能开发中')
  } finally {
    changingPassword.value = false
  }
}

function handleLogout() {
  showLogoutDialog.value = true
}

function confirmLogout() {
  authStore.logout()
  showLogoutDialog.value = false
  router.push('/')
}

function saveSettings() {
  localStorage.setItem('notification', notificationEnabled.value ? '1' : '0')
  showSuccessToast('设置已保存')
}

function downloadApp() {
  if (appDownloadUrl.value) {
    window.open(appDownloadUrl.value, '_blank')
  } else {
    alert('暂无下载链接，请稍后重试')
  }
}

async function loadAppVersion() {
  try {
    const res = await getLatestAppVersion()
    if (res.code === 0 && res.data) {
      appDownloadUrl.value = res.data.apk_url
    }
  } catch {
    // 忽略错误
  }
}

function handleClearCache() {
  showDialog({
    title: '清除缓存',
    message: '确定要清除本地缓存吗？',
    confirmButtonColor: '#333',
  }).then(() => {
    localStorage.clear()
    cacheSize.value = '0 KB'
    showSuccessToast('缓存已清除')
  }).catch(() => {})
}

function loadSettings() {
  notificationEnabled.value = localStorage.getItem('notification') !== '0'
  
  // 计算缓存大小
  let total = 0
  for (let i = 0; i < localStorage.length; i++) {
    const key = localStorage.key(i)
    if (key) {
      total += (localStorage.getItem(key) || '').length * 2
    }
  }
  if (total > 1024 * 1024) {
    cacheSize.value = (total / 1024 / 1024).toFixed(1) + ' MB'
  } else if (total > 1024) {
    cacheSize.value = (total / 1024).toFixed(1) + ' KB'
  } else {
    cacheSize.value = total + ' B'
  }
}

onMounted(() => {
  loadSettings()
  loadAppVersion()
})

function openEmailDialog() {
  editEmail.value = user.value?.email || ''
  emailMsg.value = ''
  showEmailDialog.value = true
}

async function handleUpdateEmail() {
  emailMsg.value = ''

  if (!editEmail.value.trim()) {
    emailMsg.value = '请输入邮箱'
    return
  }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(editEmail.value)) {
    emailMsg.value = '邮箱格式不正确'
    return
  }
  if (editEmail.value === user.value?.email) {
    showEmailDialog.value = false
    return
  }

  updatingEmail.value = true
  try {
    const res = await updateProfile({ email: editEmail.value.trim() })
    if (res.code === 0) {
      await authStore.fetchMe()
      showSuccessToast('邮箱已更新')
      showEmailDialog.value = false
    } else {
      emailMsg.value = res.message || '更新失败'
    }
  } catch {
    emailMsg.value = '网络错误'
  } finally {
    updatingEmail.value = false
  }
}
</script>

<template>
  <div class="setting-page">
    <!-- 个人资料 -->
    <div class="section">
      <div class="section-title">个人资料</div>
      <div class="card">
        <!-- 头像 -->
        <div class="item" @click="triggerAvatarInput">
          <span class="item-label">头像</span>
          <div class="item-value">
            <div class="avatar-small">
              <img v-if="user?.avatar" :src="user.avatar" />
              <div v-else class="avatar-placeholder">{{ user?.username?.charAt(0) || '?' }}</div>
            </div>
            <svg v-if="avatarUploading" class="spin" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 12a9 9 0 1 1-6.219-8.56"/></svg>
            <svg v-else width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"/></svg>
          </div>
          <input ref="avatarInput" type="file" accept="image/jpeg,image/png,image/webp" hidden @change="handleAvatarChange" />
        </div>

        <!-- 用户名 -->
        <div class="item" @click="showUsernameDialog = true">
          <span class="item-label">用户名</span>
          <div class="item-value">
            <span>{{ user?.username }}</span>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"/></svg>
          </div>
        </div>

        <!-- 邮箱 -->
        <div class="item" @click="openEmailDialog">
          <span class="item-label">邮箱</span>
          <div class="item-value">
            <span>{{ user?.email }}</span>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"/></svg>
          </div>
        </div>

        <!-- 角色 -->
        <div class="item">
          <span class="item-label">身份</span>
          <div class="item-value disabled">
            <span class="role-tag">{{ user?.role === 'admin' ? '管理员' : '普通用户' }}</span>
          </div>
        </div>
      </div>
    </div>

    <!-- 账号设置 -->
    <div class="section">
      <div class="section-title">账号设置</div>
      <div class="card">
        <div class="item" @click="showPasswordDialog = true">
          <span class="item-label">修改密码</span>
          <div class="item-value">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"/></svg>
          </div>
        </div>
        <div class="item">
          <span class="item-label">消息通知</span>
          <div class="item-value">
            <label class="switch">
              <input type="checkbox" v-model="notificationEnabled" @change="saveSettings" />
              <span class="slider"></span>
            </label>
          </div>
        </div>
      </div>
    </div>

    <!-- 通用设置 -->
    <div class="section">
      <div class="section-title">通用设置</div>
      <div class="card">
        <div class="item" @click="handleClearCache">
          <span class="item-label">清除缓存</span>
          <div class="item-value">
            <span class="cache-size">{{ cacheSize }}</span>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"/></svg>
          </div>
        </div>
      </div>
    </div>

    <!-- 管理功能 -->
    <div v-if="isAdmin" class="section">
      <div class="section-title">管理功能</div>
      <div class="card">
        <div class="item" @click="router.push('/admin')">
          <span class="item-label">后台管理</span>
          <div class="item-value">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"/></svg>
          </div>
        </div>
      </div>
    </div>

    <!-- 关于 -->
    <div class="section">
      <div class="section-title">关于</div>
      <div class="card">
        <div class="item" @click="showAbout = true">
          <span class="item-label">关于我们</span>
          <div class="item-value">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"/></svg>
          </div>
        </div>
        <div class="item" @click="downloadApp">
          <span class="item-label">下载APP</span>
          <div class="item-value">
            <span v-if="appDownloadUrl" class="download-tag">Android</span>
            <span v-else class="download-tag disabled">暂无链接</span>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"/></svg>
          </div>
        </div>
        <div class="item" @click="router.push('/feedback')">
          <span class="item-label">意见反馈</span>
          <div class="item-value">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"/></svg>
          </div>
        </div>
        <div class="item" @click="showPrivacy = true">
          <span class="item-label">隐私政策</span>
          <div class="item-value">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"/></svg>
          </div>
        </div>
        <div class="item" @click="showTerms = true">
          <span class="item-label">用户协议</span>
          <div class="item-value">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"/></svg>
          </div>
        </div>
      </div>
    </div>

    <!-- 退出登录 -->
    <div class="logout-section">
      <button class="logout-btn" @click="handleLogout">退出登录</button>
    </div>

    <!-- 法律声明 -->
    <div class="legal-notice">
      <p>本平台仅提供信息分享服务，所有优惠信息来源于用户分享，不代表本平台立场。</p>
      <p>本平台提及的第三方品牌名称、商标等均属于其各自所有者，仅用于信息描述，不构成任何商业关联。</p>
      <p>使用本平台即表示您同意我们的用户协议和隐私政策。</p>
    </div>

    <!-- 修改密码弹窗 -->
    <AppModal v-model:show="showPasswordDialog" title="修改密码">
      <div class="form-group">
        <input v-model="oldPassword" type="password" placeholder="原密码" class="form-input" />
        <input v-model="newPassword" type="password" placeholder="新密码（至少6位）" class="form-input" />
        <input v-model="confirmPassword" type="password" placeholder="确认新密码" class="form-input" />
        <p v-if="passwordMsg" class="error-msg">{{ passwordMsg }}</p>
      </div>
      <template #footer>
        <button class="btn btn-cancel" @click="showPasswordDialog = false">取消</button>
        <button class="btn btn-confirm" :disabled="changingPassword" @click="handleChangePassword">
          {{ changingPassword ? '修改中...' : '确认修改' }}
        </button>
      </template>
    </AppModal>

    <!-- 修改用户名弹窗 -->
    <AppModal v-model:show="showUsernameDialog" title="修改用户名">
      <div class="form-group">
        <input v-model="editUsername" type="text" placeholder="请输入新用户名" class="form-input" />
        <p v-if="usernameMsg" class="error-msg">{{ usernameMsg }}</p>
      </div>
      <template #footer>
        <button class="btn btn-cancel" @click="showUsernameDialog = false">取消</button>
        <button class="btn btn-confirm" :disabled="updatingUsername" @click="handleUpdateUsername">
          {{ updatingUsername ? '修改中...' : '确认修改' }}
        </button>
      </template>
    </AppModal>

    <!-- 修改邮箱弹窗 -->
    <AppModal v-model:show="showEmailDialog" title="修改邮箱">
      <div class="form-group">
        <input v-model="editEmail" type="email" placeholder="请输入新邮箱" class="form-input" />
        <p v-if="emailMsg" class="error-msg">{{ emailMsg }}</p>
      </div>
      <template #footer>
        <button class="btn btn-cancel" @click="showEmailDialog = false">取消</button>
        <button class="btn btn-confirm" :disabled="updatingEmail" @click="handleUpdateEmail">
          {{ updatingEmail ? '修改中...' : '确认修改' }}
        </button>
      </template>
    </AppModal>

    <!-- 关于我们弹窗 -->
    <AppModal v-model:show="showAbout" title="关于我们">
      <div class="about-content">
        <div class="app-brand">
          <img src="/icon/logo.png" alt="咩咩兔" class="about-logo" />
          <h3>咩咩兔</h3>
          <p class="about-slogan">薅羊毛攻略平台</p>
        </div>
        <div class="about-info">
          <p>咩咩兔是一个专注于分享各类优惠活动、薅羊毛攻略的社区平台。</p>
          <p>在这里，你可以发现最新的优惠信息、省钱技巧，也可以分享自己的薅羊毛经验，帮助更多人省钱。</p>
        </div>
        <div class="about-meta">
          <div class="meta-item">
            <span class="meta-label">版本</span>
            <span class="meta-value">v1.0.0</span>
          </div>
          <div class="meta-item">
            <span class="meta-label">官网</span>
            <a href="https://miemietu.800820882.xyz" target="_blank" class="meta-link">miemietu.800820882.xyz</a>
          </div>
          <div class="meta-item">
            <span class="meta-label">联系邮箱</span>
            <a href="mailto:miemietu2026@outlook.com" class="meta-link">miemietu2026@outlook.com</a>
          </div>
        </div>
      </div>
    </AppModal>

    <!-- 隐私政策弹窗 -->
    <AppModal v-model:show="showPrivacy" title="隐私政策">
      <div class="policy-content">
        <p class="update-time">更新日期：2024年1月1日</p>
        
        <h4>一、信息收集</h4>
        <p>我们仅收集您主动提供的信息，包括：</p>
        <ul>
          <li>注册信息：用户名、邮箱</li>
          <li>发布内容：您分享的优惠信息、邀请码</li>
          <li>设备信息：浏览器类型、操作系统（用于优化服务）</li>
        </ul>

        <h4>二、信息使用</h4>
        <p>您的信息仅用于以下用途：</p>
        <ul>
          <li>提供和维护平台服务</li>
          <li>处理您的反馈和投诉</li>
          <li>发送服务相关通知</li>
        </ul>

        <h4>三、信息保护</h4>
        <p>我们采用行业标准的安全措施保护您的个人信息，包括数据加密、访问控制等。但请理解，互联网传输无法保证绝对安全。</p>

        <h4>四、信息共享</h4>
        <p>未经您同意，我们不会向第三方共享您的个人信息，但以下情况除外：</p>
        <ul>
          <li>法律法规要求</li>
          <li>保护平台及用户权益</li>
        </ul>

        <h4>五、Cookie使用</h4>
        <p>我们使用Cookie来维持登录状态和优化用户体验，您可以通过浏览器设置管理Cookie。</p>
      </div>
    </AppModal>

    <!-- 退出登录弹窗 -->
    <AppModal v-model:show="showLogoutDialog" title="提示">
      <p class="logout-msg">确定要退出登录吗？</p>
      <template #footer>
        <button class="btn btn-cancel" @click="showLogoutDialog = false">取消</button>
        <button class="btn btn-confirm" @click="confirmLogout">确认退出</button>
      </template>
    </AppModal>

    <!-- 用户协议弹窗 -->
    <AppModal v-model:show="showTerms" title="用户协议">
      <div class="policy-content">
        <p class="update-time">更新日期：2024年1月1日</p>

        <h4>一、服务说明</h4>
        <p>咩咩图（以下简称"本平台"）是一个信息分享平台，用户可在本平台分享优惠活动、薅羊毛攻略等内容。本平台仅提供信息发布服务，不参与任何交易行为。</p>

        <h4>二、用户责任</h4>
        <p>用户在使用本平台时应遵守以下规范：</p>
        <ul>
          <li>遵守中华人民共和国相关法律法规</li>
          <li>不得发布虚假、误导性信息</li>
          <li>不得发布违法违规内容</li>
          <li>不得侵犯他人合法权益</li>
        </ul>

        <h4>三、内容规范</h4>
        <p>用户发布的内容应：</p>
        <ul>
          <li>真实有效，不得恶意编造</li>
          <li>尊重原创，不得抄袭他人内容</li>
          <li>文明用语，不得含有侮辱、诽谤等内容</li>
        </ul>

        <h4>四、知识产权声明</h4>
        <p>本平台提及的第三方品牌名称、商标、产品名称等均属于其各自所有者，本平台仅用于信息描述和参考，不构成任何商业关联或授权。</p>

        <h4>五、免责声明</h4>
        <ul>
          <li>本平台发布的优惠信息来源于用户分享，平台不对信息的真实性、有效性做担保</li>
          <li>用户应自行判断优惠活动的风险，平台不承担因使用优惠信息产生的任何损失</li>
          <li>优惠活动可能随时调整或失效，请以官方渠道信息为准</li>
          <li>本平台不对用户之间的互动行为负责</li>
        </ul>

        <h4>六、违规处理</h4>
        <p>对于违反本协议的用户，平台有权采取以下措施：</p>
        <ul>
          <li>删除违规内容</li>
          <li>暂时或永久封禁账号</li>
          <li>向有关部门举报</li>
        </ul>

        <h4>七、协议变更</h4>
        <p>平台有权根据需要修改本协议，修改后的协议将在平台公布。继续使用本平台即表示您同意修改后的协议。</p>
      </div>
    </AppModal>

    <!-- vant Dialog 函数式调用需要此组件 -->
    <van-dialog />
  </div>
</template>

<style scoped>
.setting-page {
  min-height: 100vh;
  background: #f5f5f5;
}

.section {
  margin-top: 12px;
}

.section-title {
  font-size: 13px;
  color: #999;
  padding: 8px 16px 4px;
}

.card {
  background: #fff;
  margin: 0 16px;
  border-radius: 10px;
  overflow: hidden;
}

.item {
  display: flex;
  align-items: center;
  padding: 14px 16px;
  cursor: pointer;
}

.item + .item {
  border-top: 1px solid #f5f5f5;
}

.item-label {
  font-size: 15px;
  color: #333;
  width: 80px;
  flex-shrink: 0;
}

.item-value {
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: flex-end;
  gap: 8px;
  color: #666;
  font-size: 14px;
}

.item-value.disabled {
  color: #999;
}

.avatar-small {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  overflow: hidden;
  background: #f0f0f0;
}

.avatar-small img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.avatar-placeholder {
  width: 100%;
  height: 100%;
  background: linear-gradient(135deg, #e0e0e0, #bdbdbd);
  color: #fff;
  font-size: 14px;
  font-weight: 600;
  display: flex;
  align-items: center;
  justify-content: center;
}

.edit-input {
  width: 100%;
  text-align: right;
  border: none;
  outline: none;
  font-size: 14px;
  color: #333;
  background: transparent;
}

.edit-input::placeholder {
  color: #999;
}

.role-tag {
  font-size: 12px;
  padding: 3px 10px;
  background: #f0f0f0;
  border-radius: 6px;
  color: #666;
}

.error-msg {
  font-size: 12px;
  color: #e53935;
  padding: 4px 16px 8px;
  margin: 0;
}

.spin {
  animation: spin 0.7s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.logout-section {
  padding: 24px 16px;
}

.logout-btn {
  width: 100%;
  height: 48px;
  background: #fff;
  color: #e53935;
  border: 1px solid #e53935;
  border-radius: 10px;
  font-size: 15px;
  font-weight: 500;
  cursor: pointer;
}

.logout-btn:active {
  background: #fce4ec;
}

/* 法律声明 */
.legal-notice {
  padding: 16px 16px 24px;
}

.legal-notice p {
  font-size: 11px;
  color: #999;
  line-height: 1.6;
  margin: 0 0 4px;
}

/* 表单 */
.form-group {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.form-input {
  width: 100%;
  padding: 12px 14px;
  border: 1px solid #e8e8e8;
  border-radius: 10px;
  font-size: 14px;
  outline: none;
  background: #fafafa;
  transition: all 0.2s;
  box-sizing: border-box;
}

.form-input:focus {
  border-color: #333;
  background: #fff;
}

.error-msg {
  font-size: 12px;
  color: #e53935;
  margin: 0;
}

/* 退出登录消息 */
.logout-msg {
  font-size: 15px;
  color: #333;
  margin: 0;
  text-align: center;
  padding: 10px 0;
}

/* 按钮 */
.btn {
  flex: 1;
  height: 44px;
  border: none;
  border-radius: 10px;
  font-size: 15px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s;
}

.btn-cancel {
  background: #f5f5f5;
  color: #666;
}

.btn-cancel:hover {
  background: #eee;
}

.btn-confirm {
  background: #10B981;
  color: #fff;
}

.btn-confirm:hover {
  background: #34D399;
}

.btn-confirm:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

/* 开关 */
.switch {
  position: relative;
  display: inline-block;
  width: 44px;
  height: 24px;
}

.switch input {
  opacity: 0;
  width: 0;
  height: 0;
}

.slider {
  position: absolute;
  cursor: pointer;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background-color: #e0e0e0;
  transition: 0.3s;
  border-radius: 24px;
}

.slider:before {
  position: absolute;
  content: "";
  height: 18px;
  width: 18px;
  left: 3px;
  bottom: 3px;
  background-color: white;
  transition: 0.3s;
  border-radius: 50%;
  box-shadow: 0 1px 3px rgba(0,0,0,0.1);
}

input:checked + .slider {
  background-color: #1a1a1a;
}

input:checked + .slider:before {
  transform: translateX(20px);
}

/* 缓存大小 */
.cache-size {
  color: #999;
  font-size: 13px;
}

.download-tag {
  font-size: 11px;
  padding: 2px 8px;
  background: #e8f5e9;
  color: #2e7d32;
  border-radius: 6px;
  font-weight: 500;
}

.download-tag.disabled {
  background: #f5f5f5;
  color: #999;
}

/* 关于内容 */
.about-content {
  text-align: center;
  padding: 10px 0;
}

.app-brand {
  margin-bottom: 20px;
}

.about-logo {
  width: 64px;
  height: 64px;
  border-radius: 16px;
  margin-bottom: 12px;
  box-shadow: 0 4px 12px rgba(85, 187, 138, 0.2);
}

.app-brand h3 {
  font-size: 20px;
  font-weight: 700;
  color: #1a1a1a;
  margin: 0 0 4px;
}

.about-slogan {
  font-size: 13px;
  color: #55BB8A;
  font-weight: 500;
  margin: 0;
}

.about-info {
  text-align: left;
  background: linear-gradient(135deg, #f0fdf4 0%, #ecfdf5 100%);
  border-radius: 12px;
  padding: 16px;
  margin-bottom: 16px;
  border: 1px solid #d1fae5;
}

.about-info p {
  font-size: 13px;
  color: #374151;
  line-height: 1.7;
  margin: 0 0 8px;
}

.about-info p:last-child {
  margin-bottom: 0;
}

.about-meta {
  display: flex;
  flex-direction: column;
  gap: 10px;
  text-align: left;
}

.meta-item {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 10px 14px;
  background: #f9fafb;
  border-radius: 8px;
}

.meta-label {
  font-size: 13px;
  color: #6b7280;
  font-weight: 500;
}

.meta-value {
  font-size: 13px;
  color: #1f2937;
  font-weight: 600;
}

.meta-link {
  font-size: 13px;
  color: #55BB8A;
  text-decoration: none;
  font-weight: 500;
}

.meta-link:hover {
  text-decoration: underline;
}

/* 政策内容 */
.policy-content {
  max-height: 400px;
  overflow-y: auto;
  padding-right: 4px;
}

.policy-content .update-time {
  font-size: 12px;
  color: #999;
  margin: 0 0 16px;
  padding-bottom: 12px;
  border-bottom: 1px solid #f0f0f0;
}

.policy-content h4 {
  font-size: 15px;
  font-weight: 600;
  color: #1a1a1a;
  margin: 16px 0 8px;
}

.policy-content h4:first-of-type {
  margin-top: 0;
}

.policy-content p {
  font-size: 13px;
  color: #666;
  line-height: 1.6;
  margin: 0 0 8px;
}

.policy-content ul {
  margin: 0 0 8px;
  padding-left: 20px;
}

.policy-content li {
  font-size: 13px;
  color: #666;
  line-height: 1.6;
  margin-bottom: 4px;
}

@media (min-width: 768px) {
  .setting-page {
    background: transparent;
    max-width: 700px;
    margin: 0;
  }

  .card {
    margin: 0;
    border-radius: 12px;
  }

  .section-title {
    padding: 8px 0 6px;
    font-size: 14px;
    font-weight: 600;
    color: #888;
  }

  .section {
    margin-top: 16px;
  }

  .item {
    padding: 16px;
  }

  .logout-section {
    padding: 28px 0;
  }

  .legal-notice {
    padding: 16px 0 24px;
  }
}
</style>
