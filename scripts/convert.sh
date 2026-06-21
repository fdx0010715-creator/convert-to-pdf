#!/usr/bin/env bash
# ================================================================
# convert.sh — 将文档批量/单文件转换为 PDF（基于 Pandoc）
# ================================================================
set -euo pipefail

# --- 默认值 -----------------------------------------------------
PDF_ENGINE=""
FONT="PingFang SC"
FONT_SIZE="12pt"
MARGIN="2.5cm"
PAPER="a4"
TOC="false"
TOC_DEPTH=3
NUMBER_SECTIONS="false"
OUTPUT_DIR=""
BATCH_MODE=false
INPUT=""
OUTPUT=""
VERBOSE=false
CJK_HEADER_FILE=""

# --- 颜色输出 ----------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

info()  { echo -e "${GREEN}[INFO]${NC}  $*" >&2; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*" >&2; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; }

# --- 帮助信息 ----------------------------------------------------
usage() {
  cat <<EOF
用法: convert.sh -i <输入> [-o <输出>] [选项]

选项:
  -i, --input <路径>       输入文件或目录（必填）
  -o, --output <路径>      输出文件或目录
  --batch                  批量模式：将目录下所有支持的文件转为 PDF
  --pdf-engine <引擎>      PDF 引擎：xelatex, tectonic, pdflatex, weasyprint, lualatex
  --font <字体>            中文正文字体（默认: PingFang SC）
  --font-size <大小>       字号（默认: 12pt）
  --margin <边距>          页边距（默认: 2.5cm）
  --paper <纸张>           纸张大小（默认: a4）
  --toc                    生成目录
  --toc-depth <层级>       目录深度（默认: 3）
  --number-sections        章节自动编号
  -v, --verbose            显示详细输出
  -h, --help               显示此帮助

示例:
  # 单文件转换
  convert.sh -i report.md -o report.pdf

  # 批量转换
  convert.sh -i ./docs/ -o ./pdfs/ --batch

  # 自定义参数
  convert.sh -i draft.docx -o final.pdf --font "STKaiti" --font-size 14pt --margin 3cm --toc

支持的输入格式: .md, .markdown, .docx, .html, .htm, .txt, .rst, .tex, .epub
EOF
  exit 0
}

# --- 参数解析 ----------------------------------------------------
while [[ $# -gt 0 ]]; do
  case "$1" in
    -i|--input)     INPUT="$2"; shift 2 ;;
    -o|--output)    OUTPUT="$2"; shift 2 ;;
    --batch)        BATCH_MODE=true; shift ;;
    --pdf-engine)   PDF_ENGINE="$2"; shift 2 ;;
    --font)         FONT="$2"; shift 2 ;;
    --font-size)    FONT_SIZE="$2"; shift 2 ;;
    --margin)       MARGIN="$2"; shift 2 ;;
    --paper)        PAPER="$2"; shift 2 ;;
    --toc)          TOC="true"; shift ;;
    --toc-depth)    TOC_DEPTH="$2"; shift 2 ;;
    --number-sections) NUMBER_SECTIONS="true"; shift ;;
    -v|--verbose)   VERBOSE=true; shift ;;
    -h|--help)      usage ;;
    *)              error "未知参数: $1"; usage ;;
  esac
done

# --- 检查输入 ----------------------------------------------------
if [[ -z "$INPUT" ]]; then
  error "必须指定输入文件或目录 (-i)"
  usage
fi

if [[ ! -e "$INPUT" ]]; then
  error "输入路径不存在: $INPUT"
  exit 1
fi

# --- 检查 Pandoc --------------------------------------------------
if ! command -v pandoc &>/dev/null; then
  error "未找到 Pandoc，请先安装: brew install pandoc"
  exit 1
fi

PANDOC_VERSION=$(pandoc --version | head -1)
info "Pandoc 版本: $PANDOC_VERSION"

# --- 自动检测 PDF 引擎 --------------------------------------------
detect_pdf_engine() {
  if [[ -n "$PDF_ENGINE" ]]; then
    if command -v "$PDF_ENGINE" &>/dev/null; then
      info "使用指定的 PDF 引擎: $PDF_ENGINE"
      return
    else
      error "指定的 PDF 引擎 '$PDF_ENGINE' 未安装"
      exit 1
    fi
  fi

  # 自动检测最佳引擎（优先级从高到低）
  if command -v xelatex &>/dev/null; then
    PDF_ENGINE="xelatex"
  elif command -v tectonic &>/dev/null; then
    PDF_ENGINE="tectonic"
  elif command -v pdflatex &>/dev/null; then
    PDF_ENGINE="pdflatex"
  elif command -v lualatex &>/dev/null; then
    PDF_ENGINE="lualatex"
  elif command -v weasyprint &>/dev/null; then
    PDF_ENGINE="weasyprint"
  else
    error "未找到任何 PDF 引擎！请安装以下之一:"
    error ""
    error "  推荐（支持中文）:"
    error "    brew install --cask basictex       # xelatex，约 100MB，最佳中文支持"
    error "    brew install tectonic              # 轻量级，约 16MB，需配合字体配置"
    error ""
    error "  备选:"
    error "    pip install weasyprint             # Python 方案，适合 HTML 转 PDF"
    exit 1
  fi

  info "自动选择 PDF 引擎: $PDF_ENGINE"
}

# --- 自动检测系统 CJK 字体 -----------------------------------------
detect_cjk_font() {
  # 如果用户已通过 --font 指定了非默认字体，尊重用户选择
  if [[ "$FONT" != "PingFang SC" ]]; then
    return
  fi

  # 检查 fc-list 是否可用
  if ! command -v fc-list &>/dev/null; then
    warn "fc-list 未安装，无法检测系统字体，将使用默认值: $FONT"
    return
  fi

  # 获取系统可用字体列表
  local available
  available=$(fc-list :lang=zh 2>/dev/null || fc-list 2>/dev/null || true)

  # 按优先级尝试各中文字体
  for candidate in "PingFang SC" "Noto Sans CJK SC" "Heiti SC" "STHeiti" "Hiragino Sans GB" "STKaiti" "SimSun" "WenQuanYi Micro Hei"; do
    if echo "$available" | grep -qi "$candidate"; then
      FONT="$candidate"
      info "自动检测到中文字体: $FONT"
      return
    fi
  done

  warn "未检测到中文字体，将使用: $FONT（中文可能无法正常显示）"
}

# --- 创建 CJK 字体 LaTeX Header（tectonic/pdflatex 用）------------
create_cjk_header() {
  # 清理旧的临时文件
  rm -f /tmp/pandoc-cjk-header.*.tex 2>/dev/null || true
  CJK_HEADER_FILE=$(mktemp /tmp/pandoc-cjk-header.tex.XXXXXX)

  cat > "$CJK_HEADER_FILE" << LATEXEOF
% Auto-generated CJK font header for Pandoc → PDF conversion
\usepackage{fontspec}
\setmainfont{${FONT}}
\setsansfont{${FONT}}
\setmonofont{${FONT}}
LATEXEOF

  if $VERBOSE; then
    info "已创建 CJK 字体 header: $CJK_HEADER_FILE"
    info "字体: $FONT"
  fi
}

# --- 清理临时文件 --------------------------------------------------
cleanup() {
  if [[ -n "$CJK_HEADER_FILE" && -f "$CJK_HEADER_FILE" ]]; then
    rm -f "$CJK_HEADER_FILE"
  fi
}
trap cleanup EXIT

# --- 构建 Pandoc 参数 --------------------------------------------
build_pandoc_args() {
  local input_file="$1"
  local output_file="$2"
  local args=()

  args+=("$input_file")
  args+=("--pdf-engine=$PDF_ENGINE")
  args+=("-o" "$output_file")
  args+=("--standalone")

  # 页面设置
  args+=("-V" "geometry:margin=$MARGIN")
  args+=("-V" "papersize=$PAPER")
  args+=("-V" "fontsize=$FONT_SIZE")

  # 字体设置
  case "$PDF_ENGINE" in
    xelatex|lualatex)
      # xelatex/lualatex 原生支持 fontspec，通过 -V 传参即可
      args+=("-V" "mainfont=$FONT")
      args+=("-V" "CJKmainfont=$FONT")
      args+=("-V" "sansfont=$FONT")
      args+=("-V" "CJKsansfont=$FONT")
      args+=("-V" "monofont=$FONT")
      args+=("-V" "CJKmonofont=$FONT")
      ;;
    tectonic|pdflatex)
      # tectonic/pdflatex 需要通过 -H 传入自定义 header 来设置字体
      create_cjk_header
      args+=("-H" "$CJK_HEADER_FILE")
      ;;
    weasyprint)
      # weasyprint 使用 CSS，不需要字体参数
      ;;
  esac

  # 目录
  if [[ "$TOC" == "true" ]]; then
    args+=("--toc")
    args+=("--toc-depth=$TOC_DEPTH")
  fi

  # 章节编号
  if [[ "$NUMBER_SECTIONS" == "true" ]]; then
    args+=("--number-sections")
  fi

  echo "${args[@]}"
}

# --- 转换单个文件 ------------------------------------------------
convert_file() {
  local input_file="$1"
  local output_file="$2"

  local filename
  filename=$(basename "$input_file")
  local pandoc_args
  pandoc_args=$(build_pandoc_args "$input_file" "$output_file")

  echo -n "转换: $filename → $(basename "$output_file") ... "

  if $VERBOSE; then
    echo ""
    info "执行命令: pandoc $pandoc_args"
  fi

  # shellcheck disable=SC2086
  if pandoc $pandoc_args 2>&1; then
    if [[ -f "$output_file" ]]; then
      local size
      size=$(du -h "$output_file" | cut -f1)
      echo -e "${GREEN}✓${NC} ($size)"
      return 0
    else
      echo -e "${RED}✗ 输出文件未生成${NC}"
      return 1
    fi
  else
    echo -e "${RED}✗ 转换失败${NC}"
    return 1
  fi
}

# --- 主逻辑 ------------------------------------------------------
main() {
  detect_pdf_engine
  detect_cjk_font

  local SUPPORTED_EXTS=("md" "markdown" "docx" "html" "htm" "txt" "rst" "tex" "epub")
  local SUCCESS=0
  local FAILED=0
  local TOTAL=0

  if [[ -d "$INPUT" ]] || $BATCH_MODE; then
    # --- 批量模式 --------------------------------------------------
    info "批量转换模式"
    info "PDF 引擎: $PDF_ENGINE | 字体: $FONT | 字号: $FONT_SIZE"

    if [[ -z "$OUTPUT" ]]; then
      OUTPUT_DIR="${INPUT%/}_pdf"
    elif [[ -f "$OUTPUT" ]]; then
      error "批量模式需要输出为目录，不是文件"
      exit 1
    else
      OUTPUT_DIR="$OUTPUT"
    fi

    mkdir -p "$OUTPUT_DIR"
    info "输入目录: $INPUT"
    info "输出目录: $OUTPUT_DIR"

    # 构建 glob 模式
    local glob_pattern=""
    for ext in "${SUPPORTED_EXTS[@]}"; do
      glob_pattern+="$INPUT"/*."$ext "
    done

    # shellcheck disable=SC2086
    for file in $glob_pattern; do
      [[ -e "$file" ]] || continue
      TOTAL=$((TOTAL + 1))
      local name
      name=$(basename "$file")
      local out_name="${name%.*}.pdf"

      if convert_file "$file" "$OUTPUT_DIR/$out_name"; then
        SUCCESS=$((SUCCESS + 1))
      else
        FAILED=$((FAILED + 1))
      fi
    done

    if [[ $TOTAL -eq 0 ]]; then
      error "在 '$INPUT' 中没有找到支持的文档格式"
      error "支持: ${SUPPORTED_EXTS[*]}"
      exit 1
    fi

  else
    # --- 单文件模式 ------------------------------------------------
    TOTAL=1
    info "PDF 引擎: $PDF_ENGINE | 字体: $FONT | 字号: $FONT_SIZE"

    if [[ -z "$OUTPUT" ]]; then
      local dir
      dir=$(dirname "$INPUT")
      local name
      name=$(basename "$INPUT")
      OUTPUT="$dir/${name%.*}.pdf"
    fi

    mkdir -p "$(dirname "$OUTPUT")"

    if convert_file "$INPUT" "$OUTPUT"; then
      SUCCESS=1
    else
      FAILED=1
    fi
  fi

  # --- 汇总 ------------------------------------------------------
  echo ""
  info "转换完成: 成功 $SUCCESS / 失败 $FAILED / 共 $TOTAL"
  if [[ $FAILED -gt 0 ]]; then
    exit 1
  fi
}

main
