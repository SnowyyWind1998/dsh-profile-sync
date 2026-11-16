# 隐藏原生输入框统计

## 作用

DSH 原生聊天页在输入框上方挂了两个统计胶囊（`activity` 与 `usage`）。本插件把这两个胶囊隐藏，让输入框上方只留下 cost-meter 的读数。

## 实现

DSH 的 ui-chat 给每个胶囊的外层 `span` 打上 `data-composer-stat` 属性（值为 `activity` 或 `usage`），且没有关闭它们的设置项（`ui-chat.performanceUsage` 只有 `compact` 与 `detailed` 两种）。本插件的 Client 模块在 `apply` 中用 `ctx.effect` 注入一段样式，离开时移除：

```css
[data-composer-stat="activity"],
[data-composer-stat="usage"] { display: none !important; }
```

不改动宿主 React 组件，也不遮挡其他插件注册的 dock 条目。

## 限制

- 依赖 ui-chat 的 `data-composer-stat` 属性约定。DSH 升级后若该属性改名或原生新增第三个胶囊，需要同步更新选择器。
- 隐藏后原生的「每轮用量」弹窗入口也随之消失；cost-meter 自己的读数不受影响。
- 只在 Web 页面（Desktop 界面）生效，命令行输出不受影响。

## 停用

在 插件 页把本插件设为禁用，或直接移除该 bundle，样式随即撤除。
