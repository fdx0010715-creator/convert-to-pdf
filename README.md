# Convert to PDF

> Claude Code 技能 — 基于 Pandoc 的文档转 PDF 工具

将 Markdown、Word (.docx)、HTML、纯文本 (.txt) 等常见格式转换为高质量的 PDF 文件。支持单文件和批量转换，中文排版优化，以及丰富的自定义选项。

## 功能特性

- ✅ **多格式输入** — Markdown、Word、HTML、纯文本、reStructuredText、LaTeX、ePub
- ✅ **批量转换** — 一键转换整个目录
- ✅ **中文优化** — 内置中文字体支持，自动处理 CJK 排版
- ✅ **自定义排版** — 页边距、纸张大小、字号、行间距、页眉页脚
- ✅ **目录生成** — 自动生成带编号的章节目录
- ✅ **代码高亮** — 多种代码高亮主题，适配打印场景
- ✅ **封面页** — 支持 YAML metadata 生成精美封面

## 环境要求

- **Pandoc** — 文档转换核心
- **PDF 引擎**（三选一）：
  - **Tectonic**（推荐，~16MB，安装快）
  - **BasicTeX**（~100MB，xelatex 引擎，中文支持最佳）
  - **WeasyPrint**（Python 方案，适合 HTML 为主的转换）

### 快速安装

```bash
# 安装 Pandoc
brew install pandoc

# 安装 PDF 引擎（推荐 Tectonic）
brew install tectonic

# 或者安装 BasicTeX（功能更全）
brew install --cask basictex
```

## 使用方法

### 单文件转换

```bash
bash scripts/convert.sh -i report.md -o report.pdf
```

### 批量转换

```bash
bash scripts/convert.sh -i ./docs/ -o ./pdfs/ --batch
```

### 自定义参数

```bash
bash scripts/convert.sh -i draft.docx -o final.pdf \
  --font "Noto Serif CJK SC" \
  --font-size 14pt \
  --margin 3cm
```

### 直接使用 Pandoc

```bash
pandoc "input.md" \
  --pdf-engine=tectonic \
  -o "output.pdf" \
  -V geometry:margin=2.5cm \
  -V fontsize=12pt \
  -V papersize=a4 \
  --toc
```

## 作为 Claude Code Skill 安装

将本仓库克隆到 `~/.claude/skills/convert-to-pdf/`：

```bash
git clone https://github.com/fdx0010715-creator/convert-to-pdf.git \
  ~/.claude/skills/convert-to-pdf
```

安装后 Claude Code 会自动识别该技能，当你提到"转PDF""生成PDF""导出PDF"等关键词时会自动触发。

## 常见问题

| 问题 | 解决方法 |
|------|---------|
| `xelatex not found` | `brew install --cask basictex` |
| 中文显示为空白/乱码 | `brew install --cask font-noto-sans-cjk` |
| Word 排版差异大 | 使用 LibreOffice 命令行作为备选方案 |
| 图片不显示 | 检查图片路径和格式（支持 PNG/JPG/PDF） |

## 目录结构

```
convert-to-pdf/
├── SKILL.md                    # Claude Code 技能定义文件
├── README.md                   # 本说明文件
├── scripts/
│   └── convert.sh              # 辅助转换脚本
└── references/
    └── pandoc-options.md       # Pandoc 完整选项参考
```

## 许可证

MIT License
