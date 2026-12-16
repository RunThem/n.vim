# 平台与路径策略集中在 core.path

平台探测(`is_windows`/`is_macos`), 目录解析(`home`/`confpath`/`datapath`/`cachepath`)与词法路径规则(`under`/`tail`/`is_temp`/`encode`)统一收进 `lua/core/path.lua`, 调用点显式 `require('core.path')`, 平台相关配置仍留在调用点. 路径判断只做词法规范化, 不解析 symlink, 且仅在 Windows 折叠大小写.

## 备选方案

- 在 `_G.util` 或 `_G.path` 上挂路径函数: 会继续让全局命名空间承载隐式依赖.
- 用 `path.new(env)` 工厂注入平台与目录以便在单进程测试多平台: 对当前极简配置过重, 已改为模块级探测.

## 后果

- 多平台规则验证需要在对应平台或临时 headless 脚本中覆盖 `vim.uv` 后重新 require, 不提交常驻测试脚本.
