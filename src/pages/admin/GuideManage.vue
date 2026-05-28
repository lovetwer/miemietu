<script setup lang="ts">
import { ref, onMounted, watch } from 'vue'
import { createGuide, updateGuide, deleteGuide, getGuideList } from '@/api/guide'
import type { Yangmao } from '@/types'

const list = ref<Yangmao[]>([])
const total = ref(0)
const page = ref(1)
const loading = ref(false)
const showForm = ref(false)
const isEditing = ref(false)
const currentId = ref(0)
const keyword = ref('')

const title = ref('')
const earnings = ref('')
const content = ref('')
const coverImage = ref('')
const coverPreview = ref('')
const sourceUrl = ref('')
const difficulty = ref('easy')
const errorMsg = ref('')
const saving = ref(false)

const difficultyOptions = [
  { value: 'easy', label: '简单' },
  { value: 'medium', label: '中等' },
  { value: 'hard', label: '困难' },
]

async function loadData() {
  loading.value = true
  try {
    const res = await getGuideList({
      page: page.value,
      size: 20,
      keyword: keyword.value,
    })
    if (res.code === 0) {
      list.value = res.data.list
      total.value = res.data.total
    }
  } finally {
    loading.value = false
  }
}

function resetForm() {
  isEditing.value = false
  currentId.value = 0
  title.value = ''
  earnings.value = ''
  content.value = ''
  coverImage.value = ''
  coverPreview.value = ''
  sourceUrl.value = ''
  difficulty.value = 'easy'
  errorMsg.value = ''
}

function showCreateForm() { resetForm(); showForm.value = true }

function editGuide(item: Yangmao) {
  isEditing.value = true
  currentId.value = item.id
  title.value = item.title
  earnings.value = item.earnings
  content.value = item.content
  coverImage.value = item.cover_image || ''
  coverPreview.value = item.cover_image || ''
  sourceUrl.value = item.source_url || ''
  difficulty.value = item.difficulty || 'easy'
  showForm.value = true
}

async function handleSubmit() {
  errorMsg.value = ''
  if (!title.value.trim()) { errorMsg.value = '请输入标题'; return }
  if (!earnings.value.trim()) { errorMsg.value = '请输入预期收益'; return }
  if (!content.value.trim()) { errorMsg.value = '请输入详细内容'; return }

  saving.value = true
  try {
    let res
    if (isEditing.value) {
      res = await updateGuide(currentId.value, {
        title: title.value.trim(),
        earnings: earnings.value.trim(),
        content: content.value.trim(),
        cover_image: coverImage.value || undefined,
        source_url: sourceUrl.value || undefined,
        difficulty: difficulty.value,
      })
    } else {
      res = await createGuide({
        title: title.value.trim(),
        earnings: earnings.value.trim(),
        content: content.value.trim(),
        cover_image: coverImage.value || undefined,
        source_url: sourceUrl.value || undefined,
        difficulty: difficulty.value,
      })
    }
    if (res.code === 0) {
      showForm.value = false
      resetForm()
      loadData()
    } else {
      errorMsg.value = res.message
    }
  } finally {
    saving.value = false
  }
}

async function handleDelete(id: number) {
  if (!confirm('确定删除该攻略？')) return
  const res = await deleteGuide(id)
  if (res.code === 0) loadData()
}

watch(keyword, () => { page.value = 1; loadData() })
onMounted(loadData)
</script>

<template>
  <div class="page">
    <div class="page-bar">
      <h1 class="page-title">攻略管理</h1>
      <button class="btn btn-dark" @click="showCreateForm">发布新攻略</button>
    </div>

    <div class="toolbar">
      <div class="search-box">
        <svg class="search-icon" width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
        <input v-model="keyword" type="text" placeholder="搜索攻略标题..." @keyup.enter="loadData" />
      </div>
    </div>

    <div v-if="loading" class="loading"><div class="spinner"></div></div>

    <div v-else class="table-card">
      <table class="table">
        <thead>
          <tr>
            <th style="width:56px">ID</th>
            <th>标题</th>
            <th style="width:100px">收益</th>
            <th style="width:70px">难度</th>
            <th style="width:60px">浏览</th>
            <th style="width:130px">时间</th>
            <th style="width:130px">操作</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="item in list" :key="item.id">
            <td class="td-mono">{{ item.id }}</td>
            <td class="td-title">{{ item.title }}</td>
            <td><span class="tag tag-earn">{{ item.earnings }}</span></td>
            <td>{{ { easy: '简单', medium: '中等', hard: '困难' }[item.difficulty] || item.difficulty }}</td>
            <td>{{ item.views }}</td>
            <td class="td-time">{{ item.created_at?.slice(0, 16) }}</td>
            <td class="td-act">
              <button class="btn btn-info" @click="editGuide(item)">编辑</button>
              <button class="btn btn-del" @click="handleDelete(item.id)">删除</button>
            </td>
          </tr>
        </tbody>
      </table>
      <div v-if="list.length === 0" class="empty">暂无攻略</div>
      <div class="pager" v-if="total > 20">
        <button :disabled="page <= 1" @click="page--; loadData()">上一页</button>
        <span class="pager-num">{{ page }} / {{ Math.ceil(total / 20) }}</span>
        <button :disabled="page >= Math.ceil(total / 20)" @click="page++; loadData()">下一页</button>
      </div>
    </div>

    <div v-if="showForm" class="overlay" @click.self="showForm = false">
      <div class="modal-wide">
        <div class="modal-hd">
          <h2>{{ isEditing ? '编辑攻略' : '发布新攻略' }}</h2>
          <button class="close-btn" @click="showForm = false">&times;</button>
        </div>
        <div v-if="errorMsg" class="err">{{ errorMsg }}</div>
        <div class="form-group">
          <label>标题 <span class="req">*</span></label>
          <input v-model="title" type="text" placeholder="攻略标题" maxlength="100" />
        </div>
        <div class="form-row">
          <div class="form-group">
            <label>预期收益 <span class="req">*</span></label>
            <input v-model="earnings" type="text" placeholder="如：5~20元" />
          </div>
          <div class="form-group">
            <label>难度</label>
            <select v-model="difficulty">
              <option v-for="opt in difficultyOptions" :key="opt.value" :value="opt.value">{{ opt.label }}</option>
            </select>
          </div>
        </div>
        <div class="form-group">
          <label>封面图（可选）</label>
          <div v-if="coverPreview" class="cover-preview">
            <img :src="coverPreview" alt="封面预览" />
            <button class="cover-rm" @click="coverPreview = ''; coverImage = ''">&times;</button>
          </div>
          <input v-else v-model="coverImage" type="text" placeholder="输入图片URL" />
        </div>
        <div class="form-group">
          <label>来源链接（可选）</label>
          <input v-model="sourceUrl" type="text" placeholder="https://..." />
        </div>
        <div class="form-group">
          <label>详细内容 <span class="req">*</span></label>
          <textarea v-model="content" rows="10" placeholder="详细描述攻略步骤、注意事项等..."></textarea>
        </div>
        <div class="modal-act">
          <button class="btn btn-ghost" @click="showForm = false">取消</button>
          <button class="btn btn-dark" :disabled="saving" @click="handleSubmit">
            {{ saving ? '保存中...' : (isEditing ? '更新' : '发布') }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.page { min-width: 0; }
.page-bar { display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px; }
.page-title { font-size: 22px; font-weight: 700; color: #1a1a1a; margin: 0; letter-spacing: -.3px; }

.toolbar { display: flex; gap: 12px; margin-bottom: 16px; }
.search-box { flex: 1; max-width: 280px; position: relative; }
.search-box input { width: 100%; padding: 9px 14px 9px 38px; border: 1px solid #e5e5e5; border-radius: 10px; font-size: 13px; outline: none; box-sizing: border-box; background: #fff; }
.search-box input:focus { border-color: #aaa; }
.search-icon { position: absolute; left: 13px; top: 50%; transform: translateY(-50%); color: #bbb; }

.table-card { background: #fff; border-radius: 14px; overflow: hidden; box-shadow: 0 1px 3px rgba(0,0,0,.04); }
.table { width: 100%; border-collapse: collapse; font-size: 13px; }
.table th { padding: 13px 16px; text-align: left; font-size: 11px; font-weight: 600; color: #999; text-transform: uppercase; letter-spacing: .5px; background: #fafafa; border-bottom: 1px solid #f0f0f0; white-space: nowrap; }
.table td { padding: 13px 16px; border-bottom: 1px solid #f5f5f5; color: #444; }
.table tbody tr:hover { background: #fafafa; }
.td-mono { font-family: 'SF Mono', 'Cascadia Code', monospace; font-size: 12px; color: #999; }
.td-title { max-width: 220px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-weight: 500; color: #222; }
.td-time { white-space: nowrap; color: #999; font-size: 12px; }
.td-act { display: flex; gap: 6px; }
.tag { display: inline-block; padding: 3px 10px; border-radius: 6px; font-size: 11px; font-weight: 600; }
.tag-earn { background: #f2f7fc; color: #3b7ddd; }

.btn { padding: 5px 14px; border: none; border-radius: 7px; font-size: 12px; font-weight: 500; cursor: pointer; transition: all .15s; }
.btn-dark { padding: 9px 24px; background: #1a1a1a; color: #fff; border: none; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; }
.btn-dark:hover { background: #333; }
.btn-dark:disabled { opacity: .5; cursor: not-allowed; }
.btn-ghost { padding: 9px 24px; background: #f5f5f5; color: #666; border: none; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; }
.btn-info { background: #f0f4ff; color: #4f6ef7; }
.btn-info:hover { background: #e0e7ff; }
.btn-del { background: #fef2f2; color: #ef4444; }
.btn-del:hover { background: #fce4ec; }

.pager { display: flex; align-items: center; justify-content: center; gap: 16px; padding: 16px; }
.pager button { padding: 7px 16px; border: 1px solid #e5e5e5; border-radius: 8px; background: #fff; cursor: pointer; font-size: 13px; color: #555; }
.pager button:hover:not(:disabled) { border-color: #aaa; }
.pager button:disabled { opacity: .4; cursor: not-allowed; }
.pager-num { font-size: 13px; font-weight: 600; color: #333; }
.empty { padding: 48px; text-align: center; color: #bbb; font-size: 14px; }
.loading { display: flex; justify-content: center; padding: 60px 0; }
.spinner { width: 30px; height: 30px; border: 3px solid #eee; border-top-color: #bbb; border-radius: 50%; animation: spin .6s linear infinite; }
@keyframes spin { to { transform: rotate(360deg); } }

.overlay { position: fixed; inset: 0; background: rgba(0,0,0,.35); display: flex; align-items: center; justify-content: center; z-index: 1000; }
.modal-wide { background: #fff; border-radius: 16px; padding: 24px; width: 90%; max-width: 580px; max-height: 90vh; overflow-y: auto; }
.modal-hd { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
.modal-hd h2 { font-size: 18px; font-weight: 700; color: #1a1a1a; margin: 0; }
.close-btn { width: 32px; height: 32px; border: none; background: #f5f5f5; border-radius: 50%; font-size: 20px; cursor: pointer; display: flex; align-items: center; justify-content: center; color: #666; }
.close-btn:hover { background: #e5e5e5; }
.err { padding: 10px 14px; background: #fef2f2; border: 1px solid #fce4ec; border-radius: 10px; color: #ef4444; font-size: 13px; margin-bottom: 16px; }
.form-group { margin-bottom: 16px; flex: 1; }
.form-group label { display: block; font-size: 13px; font-weight: 600; color: #333; margin-bottom: 6px; }
.req { color: #ef4444; }
.form-group input, .form-group select, .form-group textarea { width: 100%; padding: 10px 14px; border: 1px solid #e5e5e5; border-radius: 10px; font-size: 14px; outline: none; box-sizing: border-box; transition: border-color .2s; }
.form-group input:focus, .form-group select:focus, .form-group textarea:focus { border-color: #aaa; }
.form-group textarea { resize: vertical; line-height: 1.6; min-height: 200px; }
.form-row { display: flex; gap: 16px; }
.cover-preview { position: relative; border-radius: 10px; overflow: hidden; }
.cover-preview img { width: 100%; max-height: 200px; object-fit: cover; display: block; border-radius: 10px; }
.cover-rm { position: absolute; top: 8px; right: 8px; width: 28px; height: 28px; border-radius: 50%; background: rgba(0,0,0,.6); color: #fff; border: none; font-size: 18px; cursor: pointer; display: flex; align-items: center; justify-content: center; }
.modal-act { display: flex; gap: 10px; justify-content: flex-end; margin-top: 20px; }
@media (max-width: 767px) { .form-row { flex-direction: column; gap: 0; } }
</style>