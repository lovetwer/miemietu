<script setup lang="ts">
const ssqBalls = ['03', '11', '18', '22', '26', '31']
const ssqBlue = '09'
const dltBalls = ['05', '12', '19', '25', '33']
const dltBlue = ['04', '11']

const steps = [
  { num: '01', title: '注册账号', desc: '访问网站注册并登录' },
  { num: '02', title: '录入彩票', desc: '添加你的双色球或大乐透号码' },
  { num: '03', title: '坐等开奖', desc: '开奖日系统自动比对号码' },
  { num: '04', title: '收到通知', desc: '中奖结果即刻邮件送达' },
]

function openSite() {
  window.open('https://cpcx.800820882.xyz', '_blank')
}
</script>

<template>
  <div class="page">
    <!-- Hero -->
    <header class="hero">
      <div class="hero-bg">
        <span class="float-ball fb1"></span>
        <span class="float-ball fb2"></span>
        <span class="float-ball fb3"></span>
        <span class="float-ball fb4"></span>
        <span class="float-ball fb5"></span>
      </div>
      <div class="hero-content">
        <div class="hero-badge">&#9679; 免费通知服务</div>
        <h1 class="hero-title">彩票开奖<br/><span>通知助手</span></h1>
        <p class="hero-desc">不再手动查彩票，开奖即刻收到邮件通知</p>
        <button class="hero-cta" @click="openSite">
          立即体验 <span class="arrow-right">&rarr;</span>
        </button>
      </div>
    </header>

    <!-- Pain point -->
    <section class="pain-section">
      <div class="pain-row">
        <div class="pain-face">
          <div class="face-circle">
            <span class="eye eye-l"></span>
            <span class="eye eye-r"></span>
            <span class="mouth-sad"></span>
          </div>
        </div>
        <div class="pain-text">
          <h3>你是不是也这样？</h3>
          <p>买了彩票，开奖后忘查看，错过兑奖时间。每次都要打开网页手动输入号码对比…</p>
        </div>
      </div>
    </section>

    <!-- Features -->
    <section class="features-section">
      <div class="sec-header">
        <span class="sec-tag">核心功能</span>
        <h2>为什么选择我们</h2>
      </div>
      <div class="feat-list">
        <div class="feat-item">
          <div class="feat-icon feat-icon-bell"><div class="icon-img"></div></div>
          <div class="feat-content">
            <h4>自动开奖通知</h4>
            <p>开奖后系统自动比对号码，第一时间推送</p>
          </div>
        </div>
        <div class="feat-item">
          <div class="feat-icon feat-icon-mail"><div class="icon-img"></div></div>
          <div class="feat-content">
            <h4>邮件直达</h4>
            <p>中奖结果直达邮箱，无需手动查询</p>
          </div>
        </div>
        <div class="feat-item">
          <div class="feat-icon feat-icon-target"><div class="icon-img"></div></div>
          <div class="feat-content">
            <h4>精准匹配</h4>
            <p>智能比对中奖等级与金额，不错过奖金</p>
          </div>
        </div>
        <div class="feat-item">
          <div class="feat-icon feat-icon-shield"><div class="icon-img"></div></div>
          <div class="feat-content">
            <h4>隐私安全</h4>
            <p>彩票信息严格保密，仅用于开奖通知</p>
          </div>
        </div>
      </div>
    </section>

    <!-- Supported lotteries -->
    <section class="lottery-section">
      <div class="sec-header">
        <span class="sec-tag">支持彩种</span>
        <h2>全覆盖主流彩票</h2>
      </div>
      <div class="lottery-cards">
        <div class="lottery-card ssq-card">
          <div class="lc-header">
            <span class="lc-badge lc-badge-r">SSQ</span>
            <div>
              <h4>双色球</h4>
              <p>每周二 / 四 / 日开奖</p>
            </div>
          </div>
          <div class="lc-balls">
            <span v-for="b in ssqBalls" :key="b" class="mini-ball red">{{ b }}</span>
            <span class="mini-sep">+</span>
            <span class="mini-ball blue">{{ ssqBlue }}</span>
          </div>
          <div class="lc-rule">6红 + 1蓝</div>
        </div>
        <div class="lottery-card dlt-card">
          <div class="lc-header">
            <span class="lc-badge lc-badge-y">DLT</span>
            <div>
              <h4>大乐透</h4>
              <p>每周一 / 三 / 六开奖</p>
            </div>
          </div>
          <div class="lc-balls">
            <span v-for="b in dltBalls" :key="b" class="mini-ball red">{{ b }}</span>
            <span class="mini-sep">+</span>
            <span v-for="b in dltBlue" :key="b" class="mini-ball blue">{{ b }}</span>
          </div>
          <div class="lc-rule">5前区 + 2后区</div>
        </div>
      </div>
    </section>

    <!-- Steps -->
    <section class="steps-section">
      <div class="sec-header">
        <span class="sec-tag">如何使用</span>
        <h2>四步搞定</h2>
      </div>
      <div class="step-cards">
        <div v-for="s in steps" :key="s.num" class="step-card">
          <div class="step-num">{{ s.num }}</div>
          <h4>{{ s.title }}</h4>
          <p>{{ s.desc }}</p>
        </div>
      </div>
    </section>
  </div>
</template>

<style scoped>
.page {
  min-height: 100vh;
  background: #FAFCFE;
}

/* ===== Hero ===== */
.hero {
  position: relative;
  padding: 28px 24px 24px;
  background: linear-gradient(160deg, #E0F7FA 0%, #E8F5E9 40%, #FFF8E1 100%);
  overflow: hidden;
}

.hero-bg { position: absolute; inset: 0; pointer-events: none; }
.float-ball {
  position: absolute;
  border-radius: 50%;
  opacity: 0.12;
}
.fb1 { width: 80px; height: 80px; background: #EF4444; top: -20px; right: -10px; animation: float1 6s ease-in-out infinite; }
.fb2 { width: 50px; height: 50px; background: #3B82F6; top: 60%; right: 10%; animation: float2 8s ease-in-out infinite; }
.fb3 { width: 36px; height: 36px; background: #F59E0B; top: 30%; left: -8px; animation: float1 7s ease-in-out infinite reverse; }
.fb4 { width: 28px; height: 28px; background: #10B981; bottom: 20%; left: 15%; animation: float2 5s ease-in-out infinite; }
.fb5 { width: 60px; height: 60px; background: #8B5CF6; bottom: -15px; right: 25%; animation: float1 9s ease-in-out infinite; }

@keyframes float1 {
  0%, 100% { transform: translateY(0) scale(1); }
  50% { transform: translateY(-18px) scale(1.06); }
}
@keyframes float2 {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-14px); }
}

.hero-content { position: relative; z-index: 1; text-align: center; }
.hero-badge {
  display: inline-block;
  padding: 4px 12px;
  background: rgba(255,255,255,0.7);
  border-radius: 20px;
  font-size: 11px;
  font-weight: 600;
  color: #047857;
  margin-bottom: 14px;
}
.hero-title {
  font-size: 26px;
  font-weight: 800;
  color: #1a1a2e;
  margin: 0 0 6px;
  line-height: 1.3;
}
.hero-title span { color: #059669; }
.hero-desc {
  font-size: 13px;
  color: #6b7280;
  margin: 0 0 18px;
}
.hero-cta {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 10px 24px;
  background: linear-gradient(135deg, #10B981, #059669);
  color: #fff;
  border-radius: 24px;
  font-size: 14px;
  font-weight: 600;
  font-family: inherit;
  border: none;
  cursor: pointer;
  box-shadow: 0 8px 24px rgba(16,185,129,0.3);
}
.hero-cta:active { transform: scale(0.97); }
.arrow-right { font-size: 16px; }

/* ===== Pain ===== */
.pain-section { padding: 28px 16px; }
.pain-row {
  display: flex;
  align-items: center;
  gap: 16px;
  background: #fff;
  border-radius: 14px;
  padding: 20px;
  border: 1px solid #FEF2F2;
}
.pain-face { flex-shrink: 0; }
.face-circle {
  width: 44px;
  height: 44px;
  border: 2px solid #FCA5A5;
  border-radius: 50%;
  position: relative;
}
.eye {
  position: absolute;
  width: 4px;
  height: 4px;
  background: #EF4444;
  border-radius: 50%;
  top: 14px;
}
.eye-l { left: 11px; }
.eye-r { right: 11px; }
.mouth-sad {
  position: absolute;
  width: 14px;
  height: 7px;
  border: 2px solid #EF4444;
  border-top: none;
  border-radius: 0 0 14px 14px;
  bottom: 9px;
  left: 50%;
  transform: translateX(-50%) rotate(180deg);
}
.pain-text h3 {
  font-size: 15px;
  font-weight: 700;
  color: #991B1B;
  margin: 0 0 6px;
}
.pain-text p {
  font-size: 13px;
  color: #888;
  line-height: 1.7;
  margin: 0;
}

/* ===== Section header ===== */
.sec-header { text-align: center; margin-bottom: 22px; }
.sec-tag {
  display: inline-block;
  padding: 4px 12px;
  background: #ECFDF5;
  color: #059669;
  border-radius: 12px;
  font-size: 11px;
  font-weight: 600;
  margin-bottom: 10px;
}
.sec-header h2 {
  font-size: 20px;
  font-weight: 800;
  color: #1a1a2e;
  margin: 0;
}

/* ===== Features ===== */
.features-section { padding: 12px 16px 28px; }
.feat-list { display: flex; flex-direction: column; gap: 12px; }
.feat-item {
  display: flex;
  align-items: center;
  gap: 16px;
  background: #fff;
  border-radius: 14px;
  padding: 18px 20px;
  box-shadow: 0 1px 3px rgba(0,0,0,0.03);
  border: 1px solid #f3f4f6;
}
.feat-icon {
  width: 48px;
  height: 48px;
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}
.icon-img {
  width: 24px;
  height: 24px;
  background-size: contain;
  background-position: center;
  background-repeat: no-repeat;
}
.feat-icon-bell { background: rgba(16,185,129,0.1); }
.feat-icon-bell .icon-img {
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24'%3E%3Cpath d='M12 22c1.1 0 2-.9 2-2h-4a2 2 0 002 2zm6-6V11c0-3.07-1.63-5.64-4.5-6.32V4a1.5 1.5 0 00-3 0v.68C7.64 5.36 6 7.92 6 11v5l-2 2v1h16v-1l-2-2z' fill='%2310B981'/%3E%3C/svg%3E");
}
.feat-icon-mail { background: rgba(59,130,246,0.1); }
.feat-icon-mail .icon-img {
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24'%3E%3Cpath d='M20 4H4c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2zm0 4l-8 5-8-5V6l8 5 8-5v2z' fill='%233B82F6'/%3E%3C/svg%3E");
}
.feat-icon-target { background: rgba(245,158,11,0.1); }
.feat-icon-target .icon-img {
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24'%3E%3Cpath d='M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z' fill='%23F59E0B'/%3E%3C/svg%3E");
}
.feat-icon-shield { background: rgba(236,72,153,0.1); }
.feat-icon-shield .icon-img {
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24'%3E%3Cpath d='M12 1L3 5v6c0 5.55 3.84 10.74 9 12 5.16-1.26 9-6.45 9-12V5l-9-4zm0 10.99h7c-.53 4.12-3.28 7.79-7 8.94V12H5V6.3l7-3.11v8.8z' fill='%23EC4899'/%3E%3C/svg%3E");
}

.feat-content h4 {
  font-size: 15px;
  font-weight: 600;
  color: #1f2937;
  margin: 0 0 4px;
}
.feat-content p {
  font-size: 13px;
  color: #9ca3af;
  margin: 0;
}

/* ===== Lottery cards ===== */
.lottery-section { padding: 28px 16px; }
.lottery-cards { display: flex; flex-direction: column; gap: 14px; }
.lottery-card {
  background: #fff;
  border-radius: 16px;
  padding: 20px;
  border: 1.5px solid #f0f0f0;
  box-shadow: 0 2px 8px rgba(0,0,0,0.03);
}
.ssq-card { border-color: #FEE2E2; }
.dlt-card { border-color: #FEF3C7; }

.lc-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 16px;
}
.lc-badge {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 40px;
  height: 40px;
  border-radius: 12px;
  font-size: 12px;
  font-weight: 800;
  flex-shrink: 0;
}
.lc-badge-r { background: #FEF2F2; color: #EF4444; }
.lc-badge-y { background: #FFFBEB; color: #F59E0B; }
.lc-header h4 {
  font-size: 16px;
  font-weight: 700;
  color: #1f2937;
  margin: 0 0 2px;
}
.lc-header p {
  font-size: 12px;
  color: #9ca3af;
  margin: 0;
}
.lc-balls {
  display: flex;
  align-items: center;
  gap: 6px;
  justify-content: center;
  margin-bottom: 10px;
}
.mini-ball {
  width: 30px;
  height: 30px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: 700;
  color: #fff;
}
.mini-ball.red { background: linear-gradient(135deg, #EF4444, #DC2626); }
.mini-ball.blue { background: linear-gradient(135deg, #3B82F6, #2563EB); }
.mini-sep { font-size: 13px; font-weight: 700; color: #d1d5db; }
.lc-rule {
  text-align: center;
  font-size: 11px;
  color: #d1d5db;
}

/* ===== Steps ===== */
.steps-section { padding: 28px 16px; }
.step-cards {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 12px;
}
.step-card {
  background: #fff;
  border-radius: 14px;
  padding: 20px 16px;
  border: 1px solid #f0f0f0;
  box-shadow: 0 1px 3px rgba(0,0,0,0.03);
}
.step-num {
  font-size: 28px;
  font-weight: 800;
  color: #10B981;
  margin-bottom: 8px;
  line-height: 1;
}
.step-card h4 {
  font-size: 14px;
  font-weight: 600;
  color: #1f2937;
  margin: 0 0 4px;
}
.step-card p {
  font-size: 12px;
  color: #9ca3af;
  margin: 0;
}

/* ===== PC ===== */
@media (min-width: 768px) {
  .page {
    max-width: 480px;
    margin: 0 auto;
    box-shadow: 0 0 40px rgba(0,0,0,0.06);
  }
}
</style>
