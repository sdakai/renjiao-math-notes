# 一键发布脚本：把本目录（讲解补充）发布到 GitHub（完全公开）
# 用法：在 PowerShell 里运行  powershell -ExecutionPolicy Bypass -File publish.ps1
# 需要：已安装并登录 gh（gh auth login）
#
# 说明：本脚本【不从原项目复制任何内容】，只发布本目录当前已有的文件。
#       请确认本目录内容已整理好（年级版文件夹、无昵称、无教材 PDF）再运行。

$ErrorActionPreference = "Stop"

$RepoName = "renjiao-math-notes"   # GitHub 仓库名，可自行修改
$RepoDesc = "小学/初中数学·详细讲解补充（人教版，原创，CC BY-NC-SA 4.0）"
$RepoDir  = $PSScriptRoot          # 本脚本所在目录，即发布目录

Set-Location $RepoDir

# 1. 确认 gh 已登录
gh auth status
if ($LASTEXITCODE -ne 0) { throw "gh 未登录，请先运行: gh auth login" }

# 2. 初始化 git 并提交（不复制任何外部文件）
if (-not (Test-Path (Join-Path $RepoDir ".git"))) {
    git init -b main
}
# 确认 git 身份已配置（否则 commit 会失败）
$gitName = (git config user.name)
if ([string]::IsNullOrWhiteSpace($gitName)) {
    throw "git 用户身份未配置。请先运行：git config --global user.name ""你的名字""  以及  git config --global user.email ""你的邮箱"""
}
git add .
git commit -m @'
小学/初中数学详细讲解补充（人教版）首次发布

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>
'@

# 3. 创建公开仓库并推送
gh repo create $RepoName --public --source=. --remote=origin --description $RepoDesc --push

Write-Host ""
Write-Host "=== 完成！仓库地址： ===" -ForegroundColor Green
gh repo view $RepoName --web --json url -q .url
