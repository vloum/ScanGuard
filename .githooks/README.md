# Git Hooks 说明

本目录包含 Git hooks，用于自动维护项目文件。

## 📋 包含的 Hooks

### pre-commit

**功能**：自动更新 `README.md` 中的最后更新时间

**工作原理**：
1. 在每次提交前，自动检测 `README.md` 中的 `<!-- LAST_UPDATE_DATE -->` 占位符
2. 将其替换为当前日期（格式：YYYY年MM月）
3. 自动将更新后的文件添加到暂存区

**启用方法**：

```bash
# 方式一：使用 Git 配置（推荐）
git config core.hooksPath .githooks

# 方式二：手动创建符号链接
ln -s ../../.githooks/pre-commit .git/hooks/pre-commit
```

**验证**：

```bash
# 测试 hook 是否正常工作
bash .githooks/pre-commit

# 查看 README.md 中的时间是否已更新
grep "最后更新" README.md
```

## 🔧 自定义

如果需要修改日期格式或其他行为，请编辑 `.githooks/pre-commit` 文件。

## 📝 注意事项

- ⚠️ **重要**：README.md 中必须保留占位符 `<!-- LAST_UPDATE_DATE -->`，**不要手动填写时间**！
- Hook 脚本会在每次提交前自动运行，将占位符替换为当前日期
- 如果 README.md 没有被修改，hook 不会影响提交
- 如果 hook 执行失败，提交会被阻止（可以添加 `--no-verify` 跳过）
- 提交后，README.md 中的时间会自动更新为提交时的日期

