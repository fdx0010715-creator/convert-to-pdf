# Pandoc PDF 转换选项参考

## 目录

- [PDF 引擎选择](#pdf-引擎选择)
- [页面与版式](#页面与版式)
- [字体与排版](#字体与排版)
- [内容结构](#内容结构)
- [元数据与封面](#元数据与封面)
- [代码高亮](#代码高亮)
- [表格](#表格)
- [图片](#图片)
- [高级：自定义 LaTeX 模板](#高级自定义-latex-模板)
- [环境变量](#环境变量)

---

## PDF 引擎选择

| 引擎 | 安装方式 | 中文支持 | 速度 | 适用场景 |
|------|---------|---------|------|---------|
| `xelatex` | BasicTeX / MacTeX | ✓ 原生 | 慢 | 中英文混排、自定义字体 |
| `pdflatex` | BasicTeX / MacTeX | 需配置 | 中 | 纯英文文档 |
| `lualatex` | MacTeX | ✓ 原生 | 慢 | 复杂排版需求 |
| `wkhtmltopdf` | 官网下载（已不在 Homebrew） | ✓ | 快 | HTML 转 PDF |
| `weasyprint` | `pip install weasyprint` | ✓ | 快 | HTML/CSS 转 PDF |
| `tectonic` | `brew install tectonic` | ✓ | 快 | 轻量替代，自动下载依赖 |

**推荐方案**：
- 中文文档：`xelatex`（最佳支持）或 `tectonic`（轻量快速）
- 英文文档、追求速度：`tectonic`
- 轻量无依赖：`tectonic`

---

## 页面与版式

```
-V papersize=a4               # 纸张：a4, letter, b5, legal, executive
-V geometry:margin=2.5cm      # 统一页边距
-V geometry:top=3cm           # 上边距
-V geometry:bottom=2cm        # 下边距
-V geometry:left=3cm          # 左边距
-V geometry:right=2.5cm       # 右边距
-V geometry:bindingoffset=1cm # 装订线
-V fontsize=12pt              # 字号：10pt, 11pt, 12pt
-V linestretch=1.5            # 行距：1.0, 1.5, 2.0
-V parskip=6pt                # 段间距
-V parindent=2em              # 首行缩进
--columns=72                  # 每行字符数（纯文本）
```

---

## 字体与排版

### 常用字体设置

```
-V mainfont="Times New Roman"           # 西文正文字体
-V sansfont="Helvetica"                 # 西文无衬线字体
-V monofont="Menlo"                     # 代码等宽字体
-V mathfont="Latin Modern Math"         # 数学字体
-V CJKmainfont="Noto Sans CJK SC"       # 中文正文字体
-V CJKsansfont="Noto Sans CJK SC"       # 中文无衬线字体
-V CJKmonofont="Noto Sans Mono CJK SC"  # 中文等宽字体
```

### 查看系统可用字体

```bash
# 列出所有中文字体
fc-list :lang=zh

# 列出所有可用字体
fc-list | cut -d: -f2 | sort -u

# 搜索特定字体
fc-list | grep -i "noto"
```

### macOS 系统自带中文字体

- `PingFang SC` — 苹方（macOS 10.11+）
- `Heiti SC` — 黑体
- `STSong` — 华文宋体
- `STKaiti` — 华文楷体
- `STHeiti` — 华文黑体
- `Hiragino Sans GB` — 冬青黑体

---

## 内容结构

```
--toc                          # 生成目录
--toc-depth=3                  # 目录深度（默认 3）
--number-sections              # 章节自动编号
--number-offset=0              # 起始编号偏移
--shift-heading-level-by=0     # 标题级别偏移（-1 将所有标题降一级）
--top-level-division=section   # 顶层划分：section, chapter, part
--standalone / -s              # 生成完整文档（含 preamble）
--embed-resources              # 内嵌图片等资源
--resource-path=.:assets       # 资源搜索路径
```

---

## 元数据与封面

### YAML Metadata（写在 Markdown 文件开头）

```yaml
---
title: "文档标题"
subtitle: "副标题"
author: "作者"
date: "2026-06-21"
lang: zh-CN
keywords: [关键词1, 关键词2]
abstract: "摘要内容"
titlepage: true
titlepage-color: "3C5A7D"
titlepage-text-color: "FFFFFF"
titlepage-rule-color: "FFFFFF"
titlepage-rule-height: 2
toc: true
toc-title: "目录"
lof: true          # 图目录
lot: true          # 表目录
---
```

### 命令行传参

```
--metadata title="标题"
--metadata author="作者"
--metadata date="2026-06-21"
```

---

## 代码高亮

```
--highlight-style=tango        # 代码块高亮主题
--listings                     # 使用 listings 包（LaTeX，功能更丰富）
```

### 可用高亮主题

| 主题 | 风格 |
|------|------|
| `pygments` | 默认，类似 Python 文档 |
| `tango` | 暖色调，可读性好 |
| `espresso` | 深色背景风格 |
| `zenburn` | 护眼暗色 |
| `kate` | Kate 编辑器风格 |
| `monochrome` | 黑白，适合打印 |
| `breezedark` | KDE Breeze 暗色 |
| `haddock` | Haskell 文档风格 |

---

## 表格

### Markdown 表格增强

Pandoc 支持多种表格语法：

**简单表：**
```
  Right     Left     Center     Default
-------     ------ ----------   -------
     12     12        12            12
    123     123       123          123
      1     1          1             1
```

**网格表（复杂表格用）：**
```
+---------------+---------------+--------------------+
| Right         | Left          | Centered           |
+===============+===============+====================+
| Bananas       | $1.34         | built-in wrapper   |
+---------------+---------------+--------------------+
```

**管道表（常用）：**
```
| Right | Left | Default | Center |
|------:|:-----|---------|:------:|
|   12  |  12  |    12   |    12  |
```

---

## 图片

Markdown 中的图片语法：

```markdown
![alt text](path/to/image.png){ width=50% }
![alt text](path/to/image.jpg){ height=8cm }
```

常用图片属性：
- `width=80%` — 宽度为页面宽度的 80%
- `height=6cm` — 固定高度
- `page` — 另起一页的图片

支持的图片格式：PNG, JPG, PDF, SVG（需 inkscape 或 rsvg-convert）

---

## 高级：自定义 LaTeX 模板

### 查看 Pandoc 默认模板

```bash
pandoc -D latex > default.latex
```

### 使用自定义模板

```bash
pandoc input.md -o output.pdf --template=custom.latex
```

### 传入自定义 LaTeX preamble

```bash
pandoc input.md -o output.pdf -H header.tex
```

`header.tex` 示例（添加水印）：
```latex
\usepackage{draftwatermark}
\SetWatermarkText{机密}
\SetWatermarkScale{0.3}
\SetWatermarkColor[gray]{0.9}
```

---

## 环境变量

```bash
# 指定 PDF 引擎
export PDFENGINE=xelatex

# LaTeX 编译次数（解决交叉引用需要多次编译的问题）
export PANDOCLATEX=pdflatex

# TEX 搜索路径
export TEXINPUTS=.:/path/to/texmf//
```
