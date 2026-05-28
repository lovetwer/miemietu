<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'

const router = useRouter()

const faqList = ref([
  {
    id: 1,
    question: '羊毛信息靠谱吗？',
    answer: '平台上的羊毛信息均由用户分享，管理员审核后展示。优惠活动具有时效性，请以官方渠道信息为准，建议参与前自行核实。',
    open: false,
  },
  {
    id: 2,
    question: '如何发布羊毛信息？',
    answer: '登录后点击底部导航栏的发布按钮，填写标题、收益、分类和详细内容即可提交，等待管理员审核通过后即可展示。',
    open: false,
  },
  {
    id: 3,
    question: '发布后多久能审核通过？',
    answer: '审核通常在24小时内完成。如果长时间未通过，可能是内容不符合规范，请检查标题是否清晰、内容是否完整。',
    open: false,
  },
  {
    id: 4,
    question: '如何获得积分？',
    answer: '积分可以通过以下方式获得：每日签到、邀请新用户注册（每位+100积分）、发布优质羊毛内容被管理员推荐等。',
    open: false,
  },
  {
    id: 5,
    question: '积分有什么用？',
    answer: '积分可以兑换现金红包，1000积分可兑换1元。前往"积分兑换"页面即可操作。',
    open: false,
  },
  {
    id: 6,
    question: '如何邀请好友？',
    answer: '登录后进入"新人邀请"页面，复制你的专属邀请链接发给好友，好友通过链接注册成功后你将获得100积分奖励。',
    open: false,
  },
  {
    id: 7,
    question: '忘记密码怎么办？',
    answer: '目前暂不支持自助找回密码，请联系管理员重置。建议使用常用邮箱注册，后续将上线密码找回功能。',
    open: false,
  },
  {
    id: 8,
    question: '平台收费吗？',
    answer: '平台完全免费，不向用户收取任何费用。所有羊毛信息均可免费浏览和使用。',
    open: false,
  },
])

function toggleFaq(id: number) {
  const item = faqList.value.find(f => f.id === id)
  if (item) {
    item.open = !item.open
  }
}
</script>

<template>
  <div class="support-page">
    <!-- Hero -->
    <div class="support-hero">
      <div class="hero-icon">
        <svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="#55BB8A" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
          <path d="M12 2a3 3 0 0 0-3 3v7a3 3 0 0 0 6 0V5a3 3 0 0 0-3-3Z"/>
          <path d="M19 10v2a7 7 0 0 1-14 0v-2"/>
          <line x1="12" x2="12" y1="19" y2="22"/>
        </svg>
      </div>
      <h2>需要帮助吗？</h2>
      <p>我们随时为你解答问题</p>
    </div>

    <!-- FAQ Section -->
    <div class="section-card">
      <div class="section-header">
        <div class="header-icon">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#55BB8A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="12" cy="12" r="10"/>
            <path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3"/>
            <line x1="12" x2="12.01" y1="17" y2="17"/>
          </svg>
        </div>
        <span class="header-title">常见问题</span>
      </div>

      <div class="faq-list">
        <div
          v-for="(faq, index) in faqList"
          :key="faq.id"
          class="faq-item"
          :class="{ open: faq.open }"
          @click="toggleFaq(faq.id)"
        >
          <div v-if="index > 0" class="faq-divider"></div>
          <div class="faq-header">
            <span class="faq-question">{{ faq.question }}</span>
            <svg
              class="faq-arrow"
              width="18" height="18"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              stroke-width="2.5"
              stroke-linecap="round"
              stroke-linejoin="round"
            >
              <polyline points="6 9 12 15 18 9"/>
            </svg>
          </div>
          <transition name="expand">
            <div v-show="faq.open" class="faq-answer">
              <p>{{ faq.answer }}</p>
            </div>
          </transition>
        </div>
      </div>
    </div>

    <!-- Contact Section -->
    <div class="section-card">
      <div class="section-header">
        <div class="header-icon">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#55BB8A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>
          </svg>
        </div>
        <span class="header-title">联系渠道</span>
      </div>

      <div class="contact-list">
        <div class="contact-item" @click="router.push('/feedback')">
          <div class="contact-icon">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>
            </svg>
          </div>
          <div class="contact-info">
            <span class="contact-name">意见反馈</span>
            <span class="contact-desc">提交建议、报告问题或举报内容</span>
          </div>
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#ccc" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <polyline points="9 18 15 12 9 6"/>
          </svg>
        </div>

        <div class="contact-divider"></div>

        <div class="contact-item">
          <div class="contact-icon">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <rect x="2" y="4" width="20" height="16" rx="2"/>
              <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/>
            </svg>
          </div>
          <div class="contact-info">
            <span class="contact-name">邮箱联系</span>
            <span class="contact-desc">miemietu2026@outlook.com</span>
          </div>
        </div>
      </div>
    </div>

    <!-- Tips Section -->
    <div class="section-card">
      <div class="section-header">
        <div class="header-icon">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#55BB8A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M15 14c.2-1 .7-1.7 1.5-2.5 1-.9 1.5-2.2 1.5-3.5A6 6 0 0 0 6 8c0 1 .2 2.2 1.5 3.5.7.7 1.3 1.5 1.5 2.5"/>
            <path d="M9 18h6"/>
            <path d="M10 22h4"/>
          </svg>
        </div>
        <span class="header-title">使用技巧</span>
      </div>

      <div class="tips-list">
        <div class="tip-item">
          <div class="tip-number">1</div>
          <div class="tip-content">
            <h4>关注分类筛选</h4>
            <p>首页顶部有分类标签，可以按"金融薅毛"、"电商优惠"等分类快速找到感兴趣的羊毛。</p>
          </div>
        </div>
        <div class="tip-divider"></div>
        <div class="tip-item">
          <div class="tip-number">2</div>
          <div class="tip-content">
            <h4>善用搜索功能</h4>
            <p>首页搜索框支持关键词搜索，输入关键词即可快速定位相关羊毛信息。</p>
          </div>
        </div>
        <div class="tip-divider"></div>
        <div class="tip-item">
          <div class="tip-number">3</div>
          <div class="tip-content">
            <h4>查看详情和评论</h4>
            <p>点击任意羊毛卡片可以查看详细操作步骤、用户反馈和成功率，帮你判断是否值得参与。</p>
          </div>
        </div>
        <div class="tip-divider"></div>
        <div class="tip-item">
          <div class="tip-number">4</div>
          <div class="tip-content">
            <h4>分享你的经验</h4>
            <p>成功薅到羊毛后，欢迎发布分享让更多人受益，优质内容还会获得额外积分奖励。</p>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.support-page {
  min-height: 100vh;
  background: #f5f5f5;
  padding-bottom: 40px;
}

.support-hero {
  text-align: center;
  padding: 32px 20px 32px;
  background: linear-gradient(135deg, #EFF6FF 0%, #F0FDF4 100%);
}

.hero-icon {
  width: 64px;
  height: 64px;
  margin: 0 auto 16px;
  background: rgba(255,255,255,0.7);
  border-radius: 20px;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 4px 16px rgba(85,187,138,0.1);
}

.support-hero h2 {
  font-size: 20px;
  font-weight: 700;
  color: #1a1a1a;
  margin: 0 0 6px;
}

.support-hero p {
  font-size: 14px;
  color: #888;
  margin: 0;
}

.section-card {
  margin: 12px 16px 0;
  background: #fff;
  border-radius: 16px;
  padding: 20px;
  box-shadow: 0 2px 12px rgba(0,0,0,0.04);
}

.section-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 16px;
}

.header-icon {
  width: 36px;
  height: 36px;
  background: #E8F5E9;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.header-title {
  font-size: 15px;
  font-weight: 600;
  color: #1a1a1a;
}

.faq-list {
  display: flex;
  flex-direction: column;
}

.faq-item {
  cursor: pointer;
}

.faq-divider {
  height: 1px;
  background: #f0f0f0;
  margin: 0;
}

.faq-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 16px 0;
  gap: 12px;
}

.faq-question {
  font-size: 15px;
  font-weight: 500;
  color: #333;
  flex: 1;
}

.faq-arrow {
  color: #999;
  flex-shrink: 0;
  transition: transform 0.25s ease;
}

.faq-item.open .faq-arrow {
  transform: rotate(180deg);
}

.faq-answer {
  padding-bottom: 16px;
}

.faq-answer p {
  font-size: 14px;
  color: #666;
  line-height: 1.7;
  margin: 0;
}

/* Expand transition */
.expand-enter-active,
.expand-leave-active {
  transition: all 0.25s ease;
  overflow: hidden;
}

.expand-enter-from,
.expand-leave-to {
  opacity: 0;
  max-height: 0;
  padding-bottom: 0;
}

.expand-enter-to,
.expand-leave-from {
  opacity: 1;
  max-height: 200px;
}

.contact-list {
  display: flex;
  flex-direction: column;
}

.contact-item {
  display: flex;
  align-items: center;
  padding: 12px 0;
  gap: 14px;
  cursor: pointer;
  transition: background 0.15s;
}

.contact-divider {
  height: 1px;
  background: #f5f5f5;
  margin-left: 54px;
}

.contact-icon {
  width: 40px;
  height: 40px;
  border-radius: 10px;
  background: #f5f5f5;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #666;
  flex-shrink: 0;
}

.contact-info {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.contact-name {
  font-size: 15px;
  font-weight: 500;
  color: #333;
}

.contact-desc {
  font-size: 13px;
  color: #999;
}

.tips-list {
  display: flex;
  flex-direction: column;
}

.tip-item {
  display: flex;
  padding: 14px 0;
  gap: 14px;
}

.tip-divider {
  height: 1px;
  background: #f5f5f5;
  margin-left: 40px;
}

.tip-number {
  width: 26px;
  height: 26px;
  border-radius: 8px;
  background: #E8F5E9;
  color: #55BB8A;
  font-size: 13px;
  font-weight: 700;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.tip-content h4 {
  font-size: 15px;
  font-weight: 500;
  color: #333;
  margin: 0 0 4px;
}

.tip-content p {
  font-size: 13px;
  color: #888;
  line-height: 1.6;
  margin: 0;
}

@media (min-width: 768px) {
  .support-page {
    background: transparent;
    max-width: 700px;
    margin: 0 auto;
    padding: 0;
  }
}
</style>
