# MyBlog - 现代化 Web3 博客平台

这是一个基于 Next.js 14 和 Supabase 构建的现代化博客平台，支持用户认证、文章发布、标签分类等功能，并集成了 Web3 打赏功能。

## ✨ 特性

- 📝 **Markdown 博客系统**：支持富文本内容发布
- 🔐 **用户认证**：基于 Supabase Auth 的完整认证系统
- 🎨 **深色模式**：优雅的深色/浅色主题切换
- 🏷️ **标签分类**：文章标签和分类管理
- 💰 **Web3 打赏**：支持加密货币打赏功能
- 📱 **响应式设计**：完美适配各种屏幕尺寸
- ⚡ **高性能**：使用 Next.js 14 App Router 和服务端组件

## 🚀 快速开始

### 前置要求

- Node.js 18.17 或更高版本
- npm / yarn / pnpm / bun
- Supabase 账号

### 1. 安装依赖

```bash
npm install
# 或
yarn install
# 或
pnpm install
```

### 2. 环境变量配置

创建 `.env.local` 文件并配置以下环境变量：

```env
# Supabase 配置
NEXT_PUBLIC_SUPABASE_URL=your_supabase_project_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_supabase_service_role_key

# 打赏功能配置（可选）
NEXT_PUBLIC_TIP_RECIPIENT_ADDRESS=your_wallet_address

# WalletConnect 配置（可选）
NEXT_PUBLIC_WALLETCONNECT_PROJECT_ID=your_walletconnect_project_id
```

### 3. 数据库设置

#### 方法一：使用 Supabase Dashboard（推荐）

1. 登录 [Supabase Dashboard](https://app.supabase.com/)
2. 选择你的项目
3. 进入 **SQL Editor**
4. 依次执行以下迁移文件：
   - `supabase/migrations/001_create_users_table.sql`
   - `supabase/migrations/002_create_posts_table.sql`

#### 方法二：使用 Supabase CLI

```bash
# 安装 Supabase CLI
npm install -g supabase

# 链接到你的项目
supabase link --project-ref your-project-ref

# 运行迁移
supabase db push
```

### 4. 运行开发服务器

```bash
npm run dev
# 或
yarn dev
# 或
pnpm dev
```

打开 [http://localhost:3000](http://localhost:3000) 查看应用。

## 📦 项目结构

```
/workspace
├── app/                    # Next.js App Router
│   ├── api/               # API 路由
│   │   └── users/         # 用户相关 API
│   ├── auth/              # 认证相关页面
│   ├── blog/              # 博客文章页面
│   ├── gategories/        # 分类页面
│   └── login/             # 登录页面
├── components/            # React 组件
│   ├── nav.tsx           # 导航栏
│   ├── ThemeToggle.tsx   # 主题切换
│   └── TipButton.tsx     # 打赏按钮
├── contexts/             # React Context
│   └── AuthContext.tsx   # 认证上下文
├── hooks/                # 自定义 Hooks
│   └── useTheme.ts       # 主题管理
├── lib/                  # 工具库
│   ├── supabase-client.ts  # Supabase 客户端
│   ├── supabase-server.ts  # Supabase 服务端
│   ├── user-api.ts         # 用户 API
│   ├── user-service.ts     # 用户服务
│   └── wagmi-config.ts     # Web3 配置
├── supabase/             # 数据库迁移
│   └── migrations/
│       ├── 001_create_users_table.sql
│       └── 002_create_posts_table.sql
├── styles/               # 全局样式
├── types/                # TypeScript 类型定义
└── public/               # 静态资源
```

## 🗄️ 数据库架构

### Users 表

存储用户信息，与 Supabase Auth 集成：

- `id` (UUID): 主键，关联 auth.users
- `email` (TEXT): 用户邮箱
- `username` (TEXT): 用户名
- `full_name` (TEXT): 全名
- `avatar_url` (TEXT): 头像 URL
- `bio` (TEXT): 个人简介
- `created_at` (TIMESTAMPTZ): 创建时间
- `updated_at` (TIMESTAMPTZ): 更新时间

### Posts 表

存储博客文章：

- `id` (UUID): 主键
- `title` (TEXT): 文章标题
- `slug` (TEXT): URL 友好的标识符
- `content` (TEXT): 文章内容（支持 Markdown）
- `summary` (TEXT): 文章摘要
- `tags` (TEXT[]): 文章标签
- `published` (BOOLEAN): 是否发布
- `author_id` (UUID): 作者 ID
- `created_at` (TIMESTAMPTZ): 创建时间
- `updated_at` (TIMESTAMPTZ): 更新时间

## 🎨 技术栈

- **框架**: [Next.js 14](https://nextjs.org/) - React 全栈框架
- **样式**: [Tailwind CSS](https://tailwindcss.com/) - 实用优先的 CSS 框架
- **UI 组件**: [Ant Design](https://ant.design/) - 企业级 UI 组件库
- **数据库**: [Supabase](https://supabase.com/) - 开源的 Firebase 替代品
- **认证**: [Supabase Auth](https://supabase.com/docs/guides/auth) - 完整的认证解决方案
- **Web3**: [Wagmi](https://wagmi.sh/) + [Viem](https://viem.sh/) - 以太坊开发工具
- **语言**: [TypeScript](https://www.typescriptlang.org/) - JavaScript 的超集

## 📝 示例文章

项目已包含一篇示例文章：**《哪个大模型最适合程序员开发？Claude 4.5 Sonnet 深度评测》**

这篇文章深入对比了：
- Claude 4.5 Sonnet
- GPT-4 Turbo
- GitHub Copilot
- Gemini Pro

帮助程序员选择最适合的 AI 编程助手。

## 🔒 安全性

- 启用了 Row Level Security (RLS)
- 用户只能修改自己的数据
- 环境变量安全管理
- API 路由认证保护

## 📚 更多文档

- [数据库设置详细说明](./README_DATABASE.md)
- [Next.js 文档](https://nextjs.org/docs)
- [Supabase 文档](https://supabase.com/docs)

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 开源协议

MIT License

## 👤 作者

- 邮箱：yuyi.gz@163.com, yuyigz@gmail.com
- GitHub: [@yy9331](https://github.com/yy9331)
