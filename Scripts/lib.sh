#!/usr/bin/env bash
# مكتبة مشتركة لكل السكربتات: رسائل خطأ بالعربي بدل الـ stack traces
# Shared helpers: clear Arabic errors instead of stack traces.

die() { echo "خطأ: $*" >&2; exit 1; }

need_file() {
  [ -n "${1:-}" ] || die "لازم تحدد مسار الملف."
  [ -f "$1" ] || die "الملف مش موجود: $1"
  [ -s "$1" ] || die "الملف فاضي: $1"
}

need_dir() { [ -d "${1:-}" ] || die "المجلد مش موجود: ${1:-}"; }

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "الأداة '$1' مش متثبتة على الجهاز. خطوات التثبيت في docs/INSTALL_AR.md"
}

# tool <اسم متغير البيئة> <اسم الأمر>
# يدوّر على الأداة جوه الـ venv المحدد في config.env، وبعدها في PATH.
tool() {
  local var="$1" bin="$2" path
  path="${!var:-}"
  if [ -n "$path" ] && [ -x "$path/bin/$bin" ]; then echo "$path/bin/$bin"; return 0; fi
  if command -v "$bin" >/dev/null 2>&1; then command -v "$bin"; return 0; fi
  die "الأداة '$bin' مش موجودة. ثبّتها زي ما في docs/INSTALL_AR.md أو حدّد مسارها في config.env (المتغير $var)"
}

# تحميل الإعدادات لو موجودة
load_config() {
  local here; here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  local root; root="$(dirname "$here")"
  [ -f "$root/config.env" ] && . "$root/config.env"
  [ -f "$root/config.env.example" ] && [ ! -f "$root/config.env" ] && . "$root/config.env.example"
  return 0
}

# إنشاء مجلد المخرجات
ensure_out() { mkdir -p "${1:-}" || die "مش قادر أعمل مجلد المخرجات: ${1:-}"; }
