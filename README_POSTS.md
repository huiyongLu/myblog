# 博客文章管理指南

## 📝 文章表结构

`posts` 表用于存储博客文章，包含以下字段：

| 字段 | 类型 | 说明 | 必填 |
|------|------|------|------|
| id | UUID | 文章唯一标识符 | 是（自动生成） |
| title | TEXT | 文章标题 | 是 |
| slug | TEXT | URL 友好的标识符（唯一） | 是 |
| content | TEXT | 文章内容（支持 Markdown） | 否 |
| summary | TEXT | 文章摘要 | 否 |
| excerpt | TEXT | 文章简介 | 否 |
| description | TEXT | 文章描述 | 否 |
| tags | TEXT[] | 文章标签数组 | 否 |
| published | BOOLEAN | 是否发布 | 是（默认 false） |
| author_id | UUID | 作者 ID（关联 users 表） | 否 |
| created_at | TIMESTAMPTZ | 创建时间 | 是（自动） |
| updated_at | TIMESTAMPTZ | 更新时间 | 是（自动） |

## 🚀 快速开始

### 1. 运行数据库迁移

在 Supabase Dashboard 的 SQL Editor 中执行：

```sql
-- 执行 supabase/migrations/002_create_posts_table.sql
```

这将创建 `posts` 表并插入一篇示例文章。

### 2. 查看示例文章

迁移脚本已经插入了一篇关于"哪个大模型最适合程序员开发"的文章。你可以：

1. 启动开发服务器：`npm run dev`
2. 访问首页：http://localhost:3000
3. 点击文章卡片查看详情

### 3. 添加新文章

#### 方法一：使用 SQL（推荐用于测试）

```sql
INSERT INTO public.posts (
  title,
  slug,
  content,
  summary,
  tags,
  published
) VALUES (
  '你的文章标题',
  'your-article-slug',
  '# 文章内容\n\n这里写你的 Markdown 内容...',
  '文章摘要描述',
  ARRAY['标签1', '标签2', '标签3'],
  true
);
```

#### 方法二：通过 Supabase 客户端

```typescript
import { createClientComponentClient } from '@supabase/auth-helpers-nextjs';

const supabase = createClientComponentClient();

const { data, error } = await supabase
  .from('posts')
  .insert({
    title: '你的文章标题',
    slug: 'your-article-slug',
    content: '# 文章内容\n\n这里写你的 Markdown 内容...',
    summary: '文章摘要描述',
    tags: ['标签1', '标签2', '标签3'],
    published: true,
  });
```

## 📋 文章内容格式

### Markdown 支持

文章内容支持完整的 Markdown 语法：

```markdown
# 一级标题

## 二级标题

### 三级标题

**粗体文本**

*斜体文本*

- 无序列表项 1
- 无序列表项 2

1. 有序列表项 1
2. 有序列表项 2

[链接文本](https://example.com)

![图片描述](image-url.jpg)

> 引用文本

\`\`\`python
# 代码块
def hello():
    print("Hello, World!")
\`\`\`

`行内代码`
```

### 标签使用

- 标签使用数组格式：`ARRAY['标签1', '标签2']`
- 建议每篇文章 3-6 个标签
- 标签会在首页文章卡片上显示
- 常用标签：`AI`、`Web3`、`React`、`Next.js`、`TypeScript`、`教程`、`实战` 等

### Slug 命名规范

- 使用小写字母和连字符：`my-article-title`
- 避免使用特殊字符和空格
- 保持简短且具有描述性
- 每个 slug 必须唯一

## 🔍 查询文章

### 查询所有已发布的文章

```sql
SELECT * FROM posts 
WHERE published = true 
ORDER BY created_at DESC;
```

### 按标签查询

```sql
SELECT * FROM posts 
WHERE published = true 
  AND 'AI' = ANY(tags)
ORDER BY created_at DESC;
```

### 按 slug 查询单篇文章

```sql
SELECT * FROM posts 
WHERE slug = 'which-large-model-is-best-for-programmers' 
  AND published = true;
```

## ✏️ 更新文章

```sql
UPDATE posts 
SET 
  title = '新标题',
  content = '新内容',
  summary = '新摘要',
  tags = ARRAY['新标签1', '新标签2'],
  updated_at = NOW()
WHERE slug = 'your-article-slug';
```

## 🗑️ 删除文章

```sql
-- 软删除（推荐）：设置为未发布
UPDATE posts 
SET published = false 
WHERE slug = 'your-article-slug';

-- 硬删除：永久删除
DELETE FROM posts 
WHERE slug = 'your-article-slug';
```

## 🔐 权限说明

文章表启用了 Row Level Security (RLS)，策略如下：

### 查看权限
- ✅ 所有人可以查看已发布的文章（`published = true`）
- ✅ 作者可以查看自己的所有文章（包括未发布的）

### 创建权限
- ✅ 认证用户可以创建文章
- ⚠️ 必须设置 `author_id` 为自己的用户 ID

### 更新权限
- ✅ 作者可以更新自己的文章
- ❌ 其他人无法修改

### 删除权限
- ✅ 作者可以删除自己的文章
- ❌ 其他人无法删除

## 💡 最佳实践

### 1. 草稿功能

创建文章时设置 `published = false`，编辑完成后再发布：

```sql
-- 创建草稿
INSERT INTO posts (...) VALUES (..., false);

-- 发布文章
UPDATE posts SET published = true WHERE slug = 'your-slug';
```

### 2. 摘要优化

建议提供多个层次的描述：

- `summary`：用于首页卡片（约 120 字）
- `excerpt`：用于分享预览
- `description`：用于 SEO

如果只提供其中一个，系统会自动使用 `content` 的前 120 字。

### 3. 标签管理

建立统一的标签体系：

```sql
-- 查询所有使用过的标签
SELECT DISTINCT unnest(tags) as tag, COUNT(*) as count
FROM posts 
WHERE published = true
GROUP BY tag
ORDER BY count DESC;
```

### 4. 性能优化

- 文章列表页面已启用索引加速
- 使用 `created_at` 排序已优化
- 标签查询使用 GIN 索引

## 📊 示例数据

项目已包含一篇示例文章：

- **标题**：哪个大模型最适合程序员开发？Claude 4.5 Sonnet 深度评测
- **Slug**：`which-large-model-is-best-for-programmers`
- **标签**：AI, Claude, GPT-4, 编程, 开发工具, Copilot
- **内容**：深入对比主流 AI 编程助手的特性和使用场景

## 🛠️ 故障排查

### 问题：文章不显示

**检查项**：
1. 确认 `published = true`
2. 检查 `slug` 是否正确
3. 查看浏览器控制台错误
4. 确认 Supabase 连接正常

### 问题：创建文章失败

**可能原因**：
1. `slug` 重复（必须唯一）
2. RLS 策略限制（需要认证）
3. 字段类型错误

### 问题：标签不显示

**检查**：
- 确保使用数组格式：`ARRAY['标签']` 或 `['标签']`
- 不要使用字符串格式：`'标签1,标签2'`

## 🔄 数据迁移

如果需要从其他博客系统迁移数据：

```typescript
// 示例：从 JSON 文件批量导入
const posts = [
  {
    title: '文章1',
    slug: 'post-1',
    content: '...',
    tags: ['tag1', 'tag2'],
    published: true,
  },
  // 更多文章...
];

for (const post of posts) {
  await supabase.from('posts').insert(post);
}
```

## 📞 获取帮助

如果遇到问题，请：

1. 查看 [Supabase 文档](https://supabase.com/docs)
2. 检查浏览器控制台错误
3. 查看 Supabase Dashboard 的日志
4. 提交 GitHub Issue

---

**祝你写作愉快！** ✍️
