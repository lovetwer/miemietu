import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const routes = [
  {
    path: '/',
    name: 'home',
    component: () => import('@/pages/HomeView.vue'),
  },
  {
    path: '/detail/:id',
    name: 'detail',
    component: () => import('@/pages/DetailView.vue'),
    meta: { title: '羊毛详情' },
  },
  {
    path: '/publish',
    name: 'publish',
    component: () => import('@/pages/PublishView.vue'),
    meta: { requiresAuth: true, title: '发布羊毛' },
  },
  {
    path: '/profile',
    name: 'profile',
    component: () => import('@/pages/ProfileView.vue'),
    meta: { requiresAuth: true },
  },
  {
    path: '/messages',
    name: 'messages',
    component: () => import('@/pages/MessagesView.vue'),
    meta: { requiresAuth: true },
  },
  {
    path: '/setting',
    name: 'setting',
    component: () => import('@/pages/SettingView.vue'),
    meta: { requiresAuth: true, title: '设置' },
  },
  {
    path: '/feedback',
    name: 'feedback',
    component: () => import('@/pages/FeedbackView.vue'),
    meta: { title: '意见反馈' },
  },
  {
    path: '/login',
    name: 'login',
    component: () => import('@/pages/LoginView.vue'),
    meta: { title: '登录' },
  },
  {
    path: '/login/account',
    name: 'account-login',
    component: () => import('@/pages/AccountLoginView.vue'),
    meta: { title: '账号登录' },
  },
  {
    path: '/login/email',
    name: 'email-login',
    component: () => import('@/pages/EmailLoginView.vue'),
    meta: { title: '邮箱登录' },
  },
  {
    path: '/register',
    name: 'register',
    component: () => import('@/pages/RegisterView.vue'),
    meta: { title: '注册' },
  },
  {
    path: '/guide',
    name: 'guide',
    component: () => import('@/pages/GuideView.vue'),
    meta: { title: '薅毛攻略' },
  },
  {
    path: '/support',
    name: 'support',
    component: () => import('@/pages/SupportView.vue'),
    meta: { title: '客服帮助' },
  },
  {
    path: '/help',
    name: 'help',
    component: () => import('@/pages/HelpView.vue'),
    meta: { title: '平台互助' },
  },
  {
    path: '/help/create',
    name: 'help-create',
    component: () => import('@/pages/HelpCreateView.vue'),
    meta: { requiresAuth: true, title: '发布互助' },
  },
  {
    path: '/help/:id',
    name: 'help-detail',
    component: () => import('@/pages/HelpDetailView.vue'),
    meta: { title: '互助详情' },
  },
  {
    path: '/invite',
    name: 'invite',
    component: () => import('@/pages/InviteView.vue'),
    meta: { requiresAuth: true, title: '新人邀请' },
  },
  {
    path: '/checkin',
    name: 'checkin',
    component: () => import('@/pages/Checkin.vue'),
    meta: { requiresAuth: true, title: '每日签到' },
  },
  {
    path: '/redeem',
    name: 'redeem',
    component: () => import('@/pages/RedeemView.vue'),
    meta: { requiresAuth: true, title: '积分兑换' },
  },
  {
    path: '/pdd-team',
    name: 'pdd-team',
    component: () => import('@/pages/PddTeamView.vue'),
  },
  {
    path: '/lottery-notify',
    name: 'lottery-notify',
    component: () => import('@/pages/LotteryNotifyView.vue'),
    meta: { title: '彩票开奖通知' },
  },
  {
    path: '/admin',
    name: 'admin',
    component: () => import('@/pages/admin/AdminLayout.vue'),
    meta: { requiresAuth: true, requiresAdmin: true },
    children: [
      { path: '', name: 'admin-dashboard', component: () => import('@/pages/admin/DashboardView.vue') },
      { path: 'yangmao', name: 'admin-yangmao', component: () => import('@/pages/admin/YangmaoManage.vue') },
      { path: 'guides', name: 'admin-guides', component: () => import('@/pages/admin/GuideManage.vue') },
      { path: 'users', name: 'admin-users', component: () => import('@/pages/admin/UsersManage.vue') },
      { path: 'hot-activities', name: 'admin-hot-activities', component: () => import('@/pages/admin/HotActivitiesManage.vue') },
      { path: 'feedbacks', name: 'admin-feedbacks', component: () => import('@/pages/admin/FeedbackManage.vue') },
      { path: 'messages', name: 'admin-messages', component: () => import('@/pages/admin/MessageManage.vue') },
      { path: 'visitors', name: 'admin-visitors', component: () => import('@/pages/admin/VisitorManage.vue') },
      { path: 'app-versions', name: 'admin-app-versions', component: () => import('@/pages/admin/AppManage.vue') },
    ],
  },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

router.beforeEach((to, _from, next) => {
  const authStore = useAuthStore()

  if (to.meta.requiresAuth && !authStore.isLoggedIn) {
    next({ name: 'login', query: { redirect: to.fullPath } })
    return
  }

  if (to.meta.requiresAdmin && !authStore.isAdmin) {
    next({ name: 'home' })
    return
  }

  next()
})

export default router
