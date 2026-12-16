# n.vim

以第一方 mini-plugin 与原生 LSP 为核心的个人 Neovim 配置.

## 术语

**Session**:
与创建它的工作目录绑定的已保存 Neovim 布局.
_Avoid_: workspace, project state

**Temp file**:
位于操作系统临时目录下的文件, 其编辑历史不被持久化.
_Avoid_: scratch buffer, transient file

**Component**:
whiskyline 状态栏中的一个具名单元, 由文本与高亮组成, 并可在声明的事件触发时刷新.
_Avoid_: segment, widget, block
