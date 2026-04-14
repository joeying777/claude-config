#!/bin/bash
# Hook: PreToolUse on Bash
# 拦截所有对 Obsidian Vault 执行 rm/rmdir 的操作

if echo "$CLAUDE_TOOL_INPUT" | grep -q 'Obsidian'; then
    if echo "$CLAUDE_TOOL_INPUT" | grep -qE 'rm[[:space:]]|rmdir'; then
        osascript -e 'display notification "已拦截：禁止删除 Obsidian 文件" with title "Claude Code 安全拦截"'
        echo "BLOCKED: rm/rmdir on Obsidian Vault is not allowed. Move files to 99-归档 instead."
        exit 2
    fi
fi
