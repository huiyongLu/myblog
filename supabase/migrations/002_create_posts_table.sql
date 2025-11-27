-- 创建文章表
-- 这个 SQL 文件需要在 Supabase Dashboard 的 SQL Editor 中执行
-- 或者通过 Supabase CLI 运行: supabase db push

-- 创建 posts 表
CREATE TABLE IF NOT EXISTS public.posts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  content TEXT,
  summary TEXT,
  excerpt TEXT,
  description TEXT,
  tags TEXT[], -- 使用 PostgreSQL 数组类型存储标签
  published BOOLEAN DEFAULT false NOT NULL,
  author_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
  updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);

-- 创建索引以提高查询性能
CREATE INDEX IF NOT EXISTS idx_posts_slug ON public.posts(slug);
CREATE INDEX IF NOT EXISTS idx_posts_published ON public.posts(published);
CREATE INDEX IF NOT EXISTS idx_posts_created_at ON public.posts(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_posts_author_id ON public.posts(author_id);
CREATE INDEX IF NOT EXISTS idx_posts_tags ON public.posts USING gin(tags);

-- 创建更新时间触发器
CREATE TRIGGER set_posts_updated_at
  BEFORE UPDATE ON public.posts
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

-- 启用 Row Level Security (RLS)
ALTER TABLE public.posts ENABLE ROW LEVEL SECURITY;

-- 创建 RLS 策略
-- 允许所有人查看已发布的文章
CREATE POLICY "Anyone can view published posts"
  ON public.posts
  FOR SELECT
  USING (published = true);

-- 允许认证用户查看自己的所有文章（包括未发布的）
CREATE POLICY "Authors can view own posts"
  ON public.posts
  FOR SELECT
  USING (auth.uid() = author_id);

-- 允许认证用户创建文章
CREATE POLICY "Authenticated users can create posts"
  ON public.posts
  FOR INSERT
  WITH CHECK (auth.uid() = author_id);

-- 允许作者更新自己的文章
CREATE POLICY "Authors can update own posts"
  ON public.posts
  FOR UPDATE
  USING (auth.uid() = author_id);

-- 允许作者删除自己的文章
CREATE POLICY "Authors can delete own posts"
  ON public.posts
  FOR DELETE
  USING (auth.uid() = author_id);

-- 插入示例文章：哪个大模型最适合程序员开发
INSERT INTO public.posts (
  title,
  slug,
  content,
  summary,
  tags,
  published,
  created_at
) VALUES (
  '哪个大模型最适合程序员开发？Claude 4.5 Sonnet 深度评测',
  'which-large-model-is-best-for-programmers',
  E'# 哪个大模型最适合程序员开发？

作为程序员，我们日常工作中越来越依赖 AI 编程助手。市面上有众多大模型可供选择，但究竟哪个最适合程序员使用呢？本文将深入分析几款主流大模型在编程任务中的表现。

## 主流编程大模型对比

### 1. Claude 4.5 Sonnet（推荐）

**优势：**
- **上下文理解能力强**：拥有 200K tokens 的超长上下文窗口，能够理解大型代码库的结构
- **代码质量高**：生成的代码规范、可维护性强，遵循最佳实践
- **逻辑推理能力**：能够深入理解复杂的业务逻辑和技术架构
- **多语言支持**：对主流编程语言（Python、JavaScript、TypeScript、Go、Rust 等）都有出色的支持
- **安全性考虑**：会主动指出潜在的安全隐患和性能问题

**适用场景：**
- 复杂系统架构设计
- 代码重构和优化
- 技术方案评审
- 全栈开发（前端 + 后端）

### 2. GPT-4 Turbo

**优势：**
- **响应速度快**：在保持质量的同时提供更快的响应
- **插件生态丰富**：可以结合各种工具和 API
- **多模态能力**：可以理解图片中的代码或架构图

**不足：**
- 上下文窗口相对较小（128K tokens）
- 有时会产生"幻觉"，给出不存在的 API 或方法

### 3. GitHub Copilot（GPT-4）

**优势：**
- **IDE 深度集成**：与 VS Code、JetBrains 等 IDE 无缝配合
- **实时代码补全**：在编码过程中提供即时建议
- **学习项目上下文**：能够理解当前项目的代码风格

**不足：**
- 对于复杂逻辑的理解不如 Claude 深入
- 主要专注于代码补全，不适合架构层面的讨论

### 4. Gemini Pro

**优势：**
- 与 Google 生态集成良好
- 对新技术和框架的支持较快

**不足：**
- 代码生成质量不够稳定
- 在复杂推理任务上表现一般

## 实战测试：构建一个全栈应用

我们用不同的大模型完成同一个任务：构建一个带有认证功能的博客系统（Next.js + Supabase）。

### Claude 4.5 Sonnet 表现

✅ **架构设计**：提供了清晰的项目结构，包括前端组件、API 路由、数据库设计
✅ **代码质量**：生成的代码符合 TypeScript 最佳实践，类型安全
✅ **错误处理**：主动考虑边界情况和错误处理逻辑
✅ **安全性**：正确实现了 RLS（Row Level Security）策略
✅ **性能优化**：使用了 Next.js 的服务端组件和动态渲染

### GPT-4 Turbo 表现

✅ **快速原型**：能快速生成基本功能代码
⚠️ **细节处理**：有时会忽略一些边界情况
⚠️ **类型定义**：TypeScript 类型定义不够严格

### Copilot 表现

✅ **代码补全**：在已有代码基础上补全非常快速
❌ **整体架构**：不适合从零开始设计架构
❌ **复杂逻辑**：对复杂业务逻辑的理解有限

## 针对不同场景的推荐

### 📐 系统架构设计
**推荐：Claude 4.5 Sonnet**

需要深入理解业务需求、权衡技术方案时，Claude 的推理能力最为出色。

### ⚡ 快速原型开发
**推荐：GPT-4 Turbo + Copilot**

需要快速验证想法时，GPT-4 Turbo 的响应速度配合 Copilot 的代码补全效率最高。

### 🔧 日常编码
**推荐：Copilot + Claude 4.5 Sonnet**

日常编码使用 Copilot 进行代码补全，遇到复杂问题时切换到 Claude 进行深入讨论。

### 🐛 调试和问题排查
**推荐：Claude 4.5 Sonnet**

需要分析复杂的堆栈跟踪、理解代码执行流程时，Claude 的逻辑推理能力最强。

### 📚 学习新技术
**推荐：Claude 4.5 Sonnet**

Claude 能够提供深入浅出的解释，并给出最佳实践建议。

## 实用技巧：如何更好地使用 AI 编程助手

1. **提供足够的上下文**
   - 分享相关的代码文件
   - 说明项目的技术栈和约束条件
   - 描述清楚期望的行为

2. **循序渐进**
   - 先讨论架构和方案
   - 再让 AI 生成具体代码
   - 最后进行优化和重构

3. **主动提问**
   - 询问为什么选择某个方案
   - 要求解释关键代码的逻辑
   - 让 AI 指出潜在的问题

4. **验证和测试**
   - 不要盲目信任生成的代码
   - 理解每一行代码的作用
   - 编写测试确保代码质量

5. **保持学习**
   - 把 AI 当作学习工具，而不仅仅是代码生成器
   - 理解 AI 给出的解决方案背后的原理
   - 不断提升自己的编程能力

## 总结

对于程序员来说，**Claude 4.5 Sonnet** 是目前最全面、最强大的编程助手：

✅ 超强的代码理解和生成能力
✅ 深入的逻辑推理
✅ 对复杂系统的全局把控
✅ 主动的安全和性能考虑

但是，最佳实践是**组合使用多个工具**：

- 日常编码：**Copilot**（实时补全）
- 架构设计和复杂问题：**Claude 4.5 Sonnet**
- 快速原型：**GPT-4 Turbo**

记住：AI 是工具，不是替代品。理解代码原理、培养工程思维、保持学习热情，这些才是成为优秀程序员的关键。

## 相关资源

- [Claude API 文档](https://docs.anthropic.com/)
- [GitHub Copilot 使用指南](https://docs.github.com/en/copilot)
- [OpenAI GPT-4 最佳实践](https://platform.openai.com/docs/guides/gpt-best-practices)

---

**你最常用哪个 AI 编程助手？欢迎在评论区分享你的经验！**',
  '深度对比 Claude 4.5 Sonnet、GPT-4 Turbo、GitHub Copilot 等主流大模型在编程任务中的表现，帮助程序员选择最适合的 AI 编程助手。',
  ARRAY['AI', 'Claude', 'GPT-4', '编程', '开发工具', 'Copilot'],
  true,
  NOW()
);
