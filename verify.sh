#!/bin/sh
# 在一次性 Cargo 包内检查配置，不修改调用方的项目。
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/miit-rust-clippy.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
mkdir -p "$tmp/src"
cat > "$tmp/Cargo.toml" <<'TOML'
[package]
name = "lint_probe"
version = "0.0.0"
edition = "2024"
publish = false

[workspace]

TOML
cat Cargo.lints.toml >> "$tmp/Cargo.toml"
cd "$tmp"
export CARGO_TARGET_DIR="$tmp/target" CLIPPY_CONF_DIR="$tmp"
touch clippy.toml
check() {
    cargo clippy --offline --lib --color never -- -D unknown_lints -D renamed_and_removed_lints
}

cargo clippy --version
cat > src/lib.rs <<'RS'
//! Configuration check.
use std::sync::atomic::AtomicUsize;

static COUNT: AtomicUsize = AtomicUsize::new(0);
extern "C" fn count() -> usize {
    COUNT.load(std::sync::atomic::Ordering::Relaxed)
}
const _: extern "C" fn() -> usize = count;
RS
check

cat > src/lib.rs <<'RS'
//! Negative cases for 8.1.1 and 10.4.
use std::sync::atomic::AtomicUsize;

const COUNT: AtomicUsize = AtomicUsize::new(0);
extern fn count() -> usize {
    COUNT.load(std::sync::atomic::Ordering::Relaxed)
}
const _: extern "C" fn() -> usize = count;
RS
if check >diagnostics 2>&1; then
    echo '反例未被拦截。' >&2
    exit 1
fi
for lint in declare_interior_mutable_const missing_abi; do
    if ! grep -Eq "$lint|$(printf '%s' "$lint" | tr '_' '-')" diagnostics; then
        cat diagnostics >&2
        echo "未找到预期诊断 $lint" >&2
        exit 1
    fi
done
echo '配置通过验证，8.1.1 与 10.4 的反例均触发预期诊断。'
