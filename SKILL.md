---
name: convert-to-pdf
description: >-
  将文稿转换为 PDF 格式。当用户想要把文档转成 PDF、生成 PDF、导出 PDF，
  或提到"转PDF""生成PDF""convert to pdf""导出为pdf""批量转pdf"时使用此技能。
  支持 Markdown、Word (.docx)、HTML、纯文本 (.txt) 等常见格式，
  支持单文件和批量转换，支持自定义页边距、字体、页眉页脚等。
  即使用户没有明确说"转PDF"，只要表达了想把文档变成 PDF 的意图，就应该触发此技能。
license: MIT
---

# Convert to PDF

将常见文档格式（Markdown、Word、HTML、纯文本等）转换为 PDF，基于 Pandoc。

## 第一步：检查环境

在开始转换前，必须先检查依赖是否就绪：

```bash
# 检查 Pandoc
which pandoc && pandoc --version | head -1 || echo "PANDOC_MISSING"

# 检查可用的 PDF 引擎
echo "可用的 PDF 引擎:"
which xelatex 2>/dev/null && echo "  ✓ xelatex (推荐，支持中文)" || echo "  ✗ xelatex"
which pdflatex 2>/dev/null && echo "  ✓ pdflatex" || true
which wkhtmltopdf 2>/dev/null && echo "  ✓ wkhtmltopdf" || true
which weasyprint 2>/dev/null && echo "  ✓ weasyprint" || true
```

### 安装缺失依赖

**Pandoc 未安装时：**
```bash
brew install pandoc
```

**PDF 引擎未安装时（按推荐顺序）：**

- **Tectonic**（推荐，约 16MB，安装快，支持中文需配字体 header——脚本自动处理）：
  ```bash
  brew install tectonic
  ```

- **BasicTeX**（约 100MB，xelatex 引擎，最佳中文支持，功能最全）：
  ```bash
  brew install --cask basictex
  # 安装后重启终端，或执行：
  eval "$(/usr/libexec/path_helper)"
  ```

- **WeasyPrint**（Python 方案，适合 HTML 为主的转换）：
  ```bash
  pip install weasyprint
  ```

> **注意**：`wkhtmltopdf` 已不在 Homebrew 中，如需使用请从官网下载。推荐优先使用 `tectonic` 或 `basictex`。

## 第二步：确认转换参数

在转换前，向用户确认以下信息（如果用户已经明确给出则跳过）：

1. **输入文件/目录** — 用户要转换什么
2. **输出路径** — 默认与源文件同目录、同名、`.pdf` 后缀
3. **批量还是单文件** — 如果给了目录，默认转换该目录下所有支持的格式
4. **自定义选项** — 如果用户提到需要特定样式，按需配置（见下方）

不要一次性问完所有问题——只问用户没说清楚的部分。

## 第三步：执行转换

### 单文件转换

**推荐使用内置辅助脚本**（自动检测引擎和字体）：

```bash
bash <skill-path>/scripts/convert.sh -i <输入文件> -o <输出文件>.pdf
```

**或直接使用 Pandoc**（手动指定参数）：

```bash
pandoc "<输入文件>" \
  --pdf-engine=tectonic \
  -o "<输出文件>.pdf" \
  -V geometry:margin=2.5cm \
  -V fontsize=12pt \
  -V papersize=a4 \
  --toc
```

> 如果使用 `xelatex` 引擎，需额外指定中文字体参数（见下方自定义选项）。使用 `tectonic` 时，辅助脚本会自动生成字体配置文件。

**按输入格式选择合适的 Pandoc 读取器：**

| 输入格式 | Pandoc 参数 | 说明 |
|---------|------------|------|
| `.md` / `.markdown` | `-f markdown` (或自动检测) | 支持 GFM 表格、代码高亮 |
| `.docx` | `-f docx` | Word 文档 |
| `.html` / `.htm` | `-f html` | 网页文件 |
| `.txt` | `-f plain` | 纯文本 |
| `.rst` | `-f rst` | reStructuredText |
| `.tex` | `-f latex` | LaTeX 源文件 |
| `.epub` | `-f epub` | 电子书 |

> **提示**：Pandoc 可以自动从扩展名推断格式，一般情况下 `-f` 参数可省略。

### 批量转换

遍历目录中所有支持的格式逐一转换：

```bash
# 批量转换脚本示例
INPUT_DIR="<输入目录>"
OUTPUT_DIR="<输出目录>"
mkdir -p "$OUTPUT_DIR"

for file in "$INPUT_DIR"/*.{md,docx,html,txt}; do
  [ -e "$file" ] || continue
  filename=$(basename "$file")
  name="${filename%.*}"
  echo "正在转换: $filename → ${name}.pdf"
  pandoc "$file" \
    --pdf-engine=xelatex \
    -o "$OUTPUT_DIR/${name}.pdf" \
    -V mainfont="Noto Sans CJK SC" \
    -V geometry:margin=2.5cm
done

echo "全部完成！PDF 文件在: $OUTPUT_DIR"
```

也可以使用 `scripts/convert.sh` 辅助脚本（见下方）。

### 使用辅助脚本

技能内置了 `scripts/convert.sh`，支持快捷操作：

```bash
# 单文件
bash <skill-path>/scripts/convert.sh -i report.md -o report.pdf

# 批量转换
bash <skill-path>/scripts/convert.sh -i ./docs/ -o ./pdfs/ --batch

# 自定义参数
bash <skill-path>/scripts/convert.sh -i draft.docx -o final.pdf \
  --font "Noto Serif CJK SC" --font-size 14pt --margin 3cm
```

## 自定义选项速查

用户常提的自定义需求及对应参数：

### 页面设置
```
-V geometry:margin=2.5cm          # 页边距 (top,bottom,left,right 也可分别设)
-V papersize=a4                   # 纸张大小 (a4, letter, b5...)
-V fontsize=12pt                  # 正文字号
-V linestretch=1.5                # 行间距
```

### 字体（中文文档重要）
```
-V mainfont="Noto Sans CJK SC"    # 正文字体
-V CJKmainfont="Noto Sans CJK SC" # CJK 专用字体
-V monofont="Fira Code"           # 代码字体
```

可以使用 `fc-list :lang=zh` 查看系统中可用的中文字体。

### 内容结构
```
--toc                            # 生成目录
--toc-depth=3                    # 目录深度
--number-sections                # 章节自动编号
--number-offset=1                # 起始编号偏移
```

### 页眉页脚
```
-V header-left="文档标题"
-V header-center=""
-V header-right="第 X 页"
-V footer-left="公司名称"
-V footer-center=""
-V footer-right="机密"
```

### 水印/背景
Pandoc 原生不支持水印。如需水印，在转换后用 macOS 工具添加：

```bash
# 使用 CoreImage 添加文字水印（macOS 内置）
# 或使用 Python + PyPDF2 / pypdf 添加水印
python3 -c "
from pypdf import PdfReader, PdfWriter
# ... 见 references/watermark.md
"
```

如需更复杂的水印效果，可使用 LaTeX 的 `draftwatermark` 或 `background` 包（通过 Pandoc 的 `-H` 传入自定义 preamble）。

### 代码高亮（Markdown 专属）
```
--highlight-style=tango           # 代码高亮主题
--highlight-style=monochrome      # 黑白风格，适合打印
```
可用主题：`pygments`, `tango`, `espresso`, `zenburn`, `kate`, `monochrome`, `breezedark`, `haddock`

### 封面页
如果用户需要封面，使用 `--template` 自定义模板，或在 Markdown 文件开头用 YAML metadata：

```yaml
---
title: "文档标题"
author: "作者名"
date: "2026-06-21"
titlepage: true
titlepage-color: "3C5A7D"
titlepage-text-color: "FFFFFF"
titlepage-rule-color: "FFFFFF"
titlepage-rule-height: 2
---
```

## 转换后

转换完成后：
1. 告知用户 PDF 文件的路径和大小
2. 如果用户说"打开看看"，用 `open "<pdf路径>"` 在默认 PDF 阅读器中打开
3. 如果转换结果不理想（排版错乱、字体缺失等），参考下方故障排查

## 常见问题排查

| 问题 | 可能原因 | 解决方法 |
|------|---------|---------|
| `xelatex not found` | 未安装 LaTeX 引擎 | `brew install --cask basictex` |
| 中文显示为空白/乱码 | 缺少中文字体 | `brew install --cask font-noto-sans-cjk` 或指定已有中文字体 |
| `! LaTeX Error: File 'xxx.sty' not found` | 缺少 LaTeX 宏包 | `sudo tlmgr install <包名>` |
| Word 文档转 PDF 排版差异大 | Word 复杂格式 Pandoc 无法完美还原 | 建议先在 Word 中另存为 PDF，或用 LibreOffice 命令行转换 |
| 图片不显示 | 图片路径不正确或格式不支持 | 使用绝对路径，确保图片格式为 PNG/JPG/PDF |

### 备选方案：LibreOffice 命令行

对于复杂的 `.docx` 文件（有复杂表格、文本框、艺术字等），Pandoc 可能无法完美还原。作为备选：

```bash
# 安装 LibreOffice（如果还没装）
# brew install --cask libreoffice

# 命令行转换
/Applications/LibreOffice.app/Contents/MacOS/soffice \
  --headless \
  --convert-to pdf \
  --outdir <输出目录> \
  <输入文件.docx>
```

### 备选方案：macOS 内置工具

对于简单场景，也可使用 macOS 自带的工具：

```bash
# 用 textutil 转 HTML/RTF 然后通过 cupsfilter 打印为 PDF
textutil -convert html <输入文件> -stdout | \
  cupsfilter -o media=A4 > <输出文件>.pdf
```

## 参考资源

- Pandoc 完整选项参考：[references/pandoc-options.md](references/pandoc-options.md)
- 辅助脚本：[scripts/convert.sh](scripts/convert.sh)
