<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { showToast, showSuccessToast } from 'vant'
import { useAuthStore } from '@/stores/auth'
import { getMutualHelp, deleteMutualHelp, submitProof, approveProof, rejectProof } from '@/api/mutualHelps'

interface MutualHelp {
  id: number; user_id: number; platform: string; title: string;
  link_url: string; description: string; reward_points: number;
  max_proofs: number; status: string; views: number;
  completed_proofs: number; created_at: string;
  author_name?: string; author_avatar?: string;
}

interface Proof {
  id: number; help_id: number; user_id: number; username?: string;
  proof_image?: string; description: string; status: string;
  reviewed_at?: string; created_at: string;
}

const route = useRoute()
const router = useRouter()
const authStore = useAuthStore()

const help = ref<MutualHelp | null>(null)
const proofs = ref<Proof[]>([])
const loading = ref(true)
const showProofModal = ref(false)
const proofDesc = ref('')
const proofFile = ref<File | null>(null)
const proofImageUrl = ref('')
const uploadingImage = ref(false)
const submittingProof = ref(false)

const helpId = computed(() => Number(route.params.id))
const isOwner = computed(() => help.value && authStore.user?.id === help.value.user_id)
const isOpen = computed(() => help.value?.status === 'open')
const isFree = computed(() => help.value?.reward_points === 0)

const platformColors: Record<string, string> = {
  '拼多多': '#E74C3C', '支付宝': '#1677FF', '京东': '#E53935',
  '美团': '#FFCA28', '其他': '#55BB8A',
}

async function fetchDetail() {
  loading.value = true
  try {
    const res = await getMutualHelp(helpId.value)
    if (res.code === 0 && res.data) {
      const data = res.data as any
      help.value = data
      proofs.value = data.proofs || []
    }
  } finally {
    loading.value = false
  }
}

function copyLink() {
  if (!help.value) return
  const url = help.value.link_url
  try {
    if (navigator.clipboard && typeof navigator.clipboard.writeText === 'function') {
      navigator.clipboard.writeText(url)
    }
  } catch {
    const input = document.createElement('input')
    input.value = url
    document.body.appendChild(input)
    input.select()
    document.execCommand('copy')
    document.body.removeChild(input)
  }
}

function openProofModal() {
  if (!authStore.isLoggedIn) {
    router.push({ name: 'login', query: { redirect: route.fullPath } })
    return
  }
  proofDesc.value = ''
  proofFile.value = null
  proofImageUrl.value = ''
  showProofModal.value = true
}

function onProofFileChange(e: Event) {
  const input = e.target as HTMLInputElement
  if (input.files && input.files[0]) {
    proofFile.value = input.files[0]
    proofImageUrl.value = ''
  }
}

async function uploadProofImage() {
  if (!proofFile.value) return
  uploadingImage.value = true
  try {
    const formData = new FormData()
    formData.append('file', proofFile.value)
    formData.append('type', 'proofimg')
    const res = await fetch('/api/v1/upload', {
      method: 'POST',
      headers: { 'Authorization': `Bearer ${authStore.token}` },
      body: formData,
    })
    const data = await res.json() as { code: number; data?: { url?: string }; message?: string }
    if (data.code === 0 && data.data) {
      proofImageUrl.value = data.data.url || ''
      showSuccessToast('图片已上传')
    } else {
      showToast(data.message || '上传失败')
    }
  } catch {
    showToast('上传失败')
  } finally {
    uploadingImage.value = false
  }
}

async function doSubmitProof() {
  if (!proofDesc.value.trim()) return
  submittingProof.value = true
  try {
    const payload: any = { description: proofDesc.value.trim() }
    if (proofImageUrl.value) payload.proof_image = proofImageUrl.value
    const res = await submitProof(helpId.value, payload)
    if (res.code === 0) {
      showProofModal.value = false
      showSuccessToast(res.message || '证据已提交')
      fetchDetail()
    } else {
      showToast(res.message || '提交失败')
    }
  } catch {
    showToast('网络错误')
  } finally {
    submittingProof.value = false
  }
}

async function doApproveProof(proofId: number) {
  const res = await approveProof(helpId.value, proofId)
  if (res.code === 0) {
    showSuccessToast('审核通过')
    fetchDetail()
  } else {
    showToast(res.message || '操作失败')
  }
}

async function doRejectProof(proofId: number) {
  const res = await rejectProof(helpId.value, proofId)
  if (res.code === 0) {
    showSuccessToast('已拒绝')
    fetchDetail()
  } else {
    showToast(res.message || '操作失败')
  }
}

async function doDelete() {
  if (!confirm('确认删除？删除后将返还悬赏积分')) return
  const res = await deleteMutualHelp(helpId.value)
  if (res.code === 0) {
    showSuccessToast('删除成功')
    router.back()
  } else {
    showToast(res.message || '删除失败')
  }
}

function formatTime(dateStr: string) {
  const date = new Date(dateStr + 'Z')
  const now = new Date()
  const diff = now.getTime() - date.getTime()
  const minutes = Math.floor(diff / 60000)
  if (minutes < 1) return '刚刚'
  if (minutes < 60) return `${minutes}分钟前`
  const hours = Math.floor(minutes / 60)
  if (hours < 24) return `${hours}小时前`
  const days = Math.floor(hours / 24)
  if (days < 30) return `${days}天前`
  return dateStr.slice(0, 10)
}

function statusText(s: string) {
  if (s === 'approved') return '已通过'
  if (s === 'rejected') return '已拒绝'
  return '待审核'
}

function statusClass(s: string) {
  if (s === 'approved') return 'approved'
  if (s === 'rejected') return 'rejected'
  return 'pending'
}

onMounted(fetchDetail)
</script>

<template>
  <div class="detail-page">
    <div v-if="loading" class="loading"><div class="spinner"></div></div>

    <template v-else-if="help">
      <div class="info-card">
        <div class="tag-row">
          <span class="platform-tag" :style="{ color: platformColors[help.platform] || '#55BB8A', background: (platformColors[help.platform] || '#55BB8A') + '18' }">
            {{ help.platform }}
          </span>
          <div class="tag-right">
            <span class="status-tag" :class="{ open: isOpen }">
              {{ isOpen ? '进行中' : (help.status === 'completed' ? '已完成' : '已取消') }}
            </span>
            <button v-if="isOwner" class="delete-text-btn" @click="doDelete">删除</button>
          </div>
        </div>
        <h2 class="title">{{ help.title }}</h2>
        <p v-if="help.description" class="desc">{{ help.description }}</p>
        <div class="meta-row">
          <span class="reward" :class="{ free: isFree }">
            {{ isFree ? '免费互助' : '悬赏 ' + help.reward_points + ' 积分' }}
          </span>
          <span class="proof-count">{{ help.completed_proofs }}/{{ help.max_proofs }}人已完成</span>
        </div>
      </div>

      <div class="link-card">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#55BB8A" stroke-width="2"><path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/></svg>
        <span class="link-text">{{ help.link_url }}</span>
        <button class="copy-btn" @click="copyLink">复制</button>
      </div>

      <button v-if="!isOwner && isOpen" class="submit-proof-btn" @click="openProofModal">
        我已完成，提交证据
      </button>

      <div class="proofs-section">
        <h3>完成证据 ({{ proofs.length }})</h3>
        <div v-if="proofs.length === 0" class="empty-proofs">暂无证据提交</div>
        <div v-for="proof in proofs" :key="proof.id" class="proof-card">
          <div class="proof-header">
            <span class="avatar">{{ (proof.username || '?')[0].toUpperCase() }}</span>
            <span class="username">{{ proof.username || '匿名' }}</span>
            <span class="proof-status" :class="statusClass(proof.status)">{{ statusText(proof.status) }}</span>
          </div>
          <p v-if="proof.description" class="proof-desc">{{ proof.description }}</p>
          <img v-if="proof.proof_image" :src="proof.proof_image" class="proof-image" />
          <div v-if="isOwner && proof.status === 'pending'" class="proof-actions">
            <button class="reject-btn" @click="doRejectProof(proof.id)">拒绝</button>
            <button class="approve-btn" @click="doApproveProof(proof.id)">通过</button>
          </div>
        </div>
      </div>
    </template>

    <div v-if="showProofModal" class="modal-overlay" @click.self="showProofModal = false">
      <div class="modal">
        <h3>提交完成证据</h3>
        <p class="modal-hint">请描述您已完成互助的情况</p>
        <textarea v-model="proofDesc" placeholder="例如：已完成助力，请查看..." rows="4"></textarea>
        <div class="image-upload-area">
          <label class="image-upload-label">
            <input type="file" accept="image/*" @change="onProofFileChange" style="display:none" />
            <div v-if="proofImageUrl" class="preview-wrap">
              <img :src="proofImageUrl" class="preview-img" />
              <span class="uploaded-tag">已上传</span>
            </div>
            <div v-else-if="proofFile" class="preview-wrap">
              <div class="file-selected">{{ proofFile.name }}</div>
              <button class="upload-img-btn" :disabled="uploadingImage" @click.prevent="uploadProofImage">
                {{ uploadingImage ? '上传中...' : '上传图片' }}
              </button>
            </div>
            <div v-else class="upload-placeholder">
              <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="#999" stroke-width="1.5"><rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><path d="m21 15-5-5L5 21"/></svg>
              <span>添加截图（选填）</span>
            </div>
          </label>
        </div>
        <div class="modal-actions">
          <button class="modal-cancel" @click="showProofModal = false">取消</button>
          <button class="modal-submit" :disabled="submittingProof || !proofDesc.trim()" @click="doSubmitProof">
            {{ submittingProof ? '提交中...' : '提交' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.detail-page {
  background: #f5f5f5;
  min-height: 100vh;
  padding-bottom: 30px;
}

.loading {
  display: flex;
  justify-content: center;
  padding: 80px 0;
}

.spinner {
  width: 28px;
  height: 28px;
  border: 3px solid #eee;
  border-top-color: #55BB8A;
  border-radius: 50%;
  animation: spin 0.6s linear infinite;
}

@keyframes spin { to { transform: rotate(360deg); } }

.info-card, .link-card, .proof-card {
  background: #fff;
  border-radius: 12px;
  padding: 16px;
  margin: 12px;
  box-shadow: 0 1px 4px rgba(0,0,0,0.04);
}

.tag-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.tag-right {
  display: flex;
  align-items: center;
  gap: 8px;
}

.platform-tag, .status-tag {
  padding: 3px 10px;
  border-radius: 6px;
  font-size: 12px;
  font-weight: 600;
}

.status-tag {
  color: #999;
  background: #f0f0f0;
}

.status-tag.open {
  color: #55BB8A;
  background: #55BB8A18;
}

.delete-text-btn {
  padding: 3px 10px;
  border: none;
  background: #ff444418;
  color: #ff4444;
  border-radius: 6px;
  font-size: 12px;
  font-weight: 600;
  cursor: pointer;
}

.title {
  font-size: 18px;
  font-weight: 700;
  margin: 0 0 8px;
}

.desc {
  font-size: 14px;
  color: #666;
  margin: 0 0 12px;
  line-height: 1.5;
}

.meta-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.reward {
  font-size: 15px;
  font-weight: 600;
  color: #FF9800;
}

.reward.free {
  color: #55BB8A;
}

.proof-count {
  font-size: 13px;
  color: #999;
}

.link-card {
  display: flex;
  align-items: center;
  gap: 10px;
  background: #55BB8A08;
  border: 1px solid #55BB8A20;
}

.link-text {
  flex: 1;
  font-size: 13px;
  color: #55BB8A;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.copy-btn {
  background: #55BB8A;
  color: #fff;
  border: none;
  padding: 6px 14px;
  border-radius: 6px;
  font-size: 12px;
  cursor: pointer;
  flex-shrink: 0;
}

.submit-proof-btn {
  display: block;
  width: calc(100% - 24px);
  margin: 12px;
  padding: 14px;
  background: #55BB8A;
  color: #fff;
  border: none;
  border-radius: 10px;
  font-size: 15px;
  font-weight: 600;
  cursor: pointer;
}

.proofs-section {
  margin: 16px 12px 0;
}

.proofs-section h3 {
  font-size: 16px;
  font-weight: 600;
  margin: 0 0 10px;
}

.empty-proofs {
  text-align: center;
  padding: 30px;
  color: #999;
  font-size: 13px;
}

.proof-card {
  margin: 0 0 10px;
  padding: 14px;
}

.proof-header {
  display: flex;
  align-items: center;
  gap: 8px;
}

.avatar {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  background: #55BB8A18;
  color: #55BB8A;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 11px;
  font-weight: bold;
  flex-shrink: 0;
}

.username {
  flex: 1;
  font-size: 13px;
  font-weight: 500;
}

.proof-status {
  padding: 3px 8px;
  border-radius: 4px;
  font-size: 11px;
  font-weight: 600;
}

.proof-status.approved {
  color: #55BB8A;
  background: #55BB8A18;
}

.proof-status.rejected {
  color: red;
  background: #ff000018;
}

.proof-status.pending {
  color: #FF9800;
  background: #FF980018;
}

.proof-desc {
  font-size: 13px;
  color: #666;
  margin: 10px 0 0;
}

.proof-image {
  width: 100%;
  max-height: 200px;
  object-fit: cover;
  border-radius: 8px;
  margin-top: 10px;
}

.image-upload-area {
  margin-top: 12px;
}

.image-upload-label {
  display: block;
  cursor: pointer;
}

.upload-placeholder {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 6px;
  height: 90px;
  border: 1px dashed #ddd;
  border-radius: 10px;
  background: #f5f5f5;
  color: #999;
  font-size: 12px;
}

.preview-wrap {
  position: relative;
}

.preview-img {
  width: 100%;
  max-height: 150px;
  object-fit: cover;
  border-radius: 10px;
}

.uploaded-tag {
  position: absolute;
  top: 6px;
  right: 6px;
  background: #55BB8A;
  color: #fff;
  font-size: 10px;
  padding: 2px 8px;
  border-radius: 4px;
}

.file-selected {
  font-size: 12px;
  color: #666;
  margin-bottom: 6px;
  word-break: break-all;
}

.upload-img-btn {
  background: #55BB8A;
  color: #fff;
  border: none;
  padding: 6px 16px;
  border-radius: 6px;
  font-size: 12px;
  cursor: pointer;
}

.upload-img-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.proof-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  margin-top: 12px;
}

.reject-btn {
  background: none;
  border: 1px solid red;
  color: red;
  padding: 6px 16px;
  border-radius: 6px;
  font-size: 12px;
  cursor: pointer;
}

.approve-btn {
  background: #55BB8A;
  border: none;
  color: #fff;
  padding: 6px 16px;
  border-radius: 6px;
  font-size: 12px;
  cursor: pointer;
}

.modal-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0,0,0,0.5);
  display: flex;
  align-items: flex-end;
  justify-content: center;
  z-index: 1000;
}

.modal {
  background: #fff;
  width: 100%;
  max-width: 500px;
  border-radius: 16px 16px 0 0;
  padding: 20px;
}

.modal h3 {
  margin: 0 0 4px;
  font-size: 16px;
}

.modal-hint {
  font-size: 13px;
  color: #666;
  margin: 0 0 12px;
}

.modal textarea {
  width: 100%;
  border: none;
  background: #f5f5f5;
  border-radius: 10px;
  padding: 14px;
  font-size: 14px;
  resize: none;
  box-sizing: border-box;
}

.modal-actions {
  display: flex;
  gap: 12px;
  margin-top: 16px;
}

.modal-cancel, .modal-submit {
  flex: 1;
  padding: 14px;
  border-radius: 10px;
  font-size: 14px;
  cursor: pointer;
}

.modal-cancel {
  background: none;
  border: 1px solid #e2e8f0;
  color: #64748B;
}

.modal-submit {
  background: #55BB8A;
  border: none;
  color: #fff;
  font-weight: 600;
}

.modal-submit:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

@media (min-width: 768px) {
  .detail-page {
    max-width: 600px;
    margin: 0 auto;
    background: transparent;
  }
  .nav-bar { display: none; }
}
</style>
