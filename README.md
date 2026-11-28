# 🎄 Interactive Christmas Tree · WebGL

一棵会**炸裂重组**的 3D 粒子圣诞树。纯手写 WebGL，零依赖、零构建、单个 HTML 文件，
支持鼠标 / 触摸 / **摄像头手势**三种玩法。

![预览](preview.png)
![炸裂](preview-boom.png)

炸裂之后会弹出一句祝福语（默认「馒头天天开心」，可改）：

![祝福语](preview-wish.png)

## ✨ 效果

- **42000 个 GPU 粒子**构成圣诞树，枝盘、灯光、旋转光波、地面辉光、飘雪、树顶星芒
- **炸裂重组**：一点下去，整棵树炸成星云，再一颗颗收束归位（错峰 + 漩涡 + 冲击波）
- **炸开那一刻弹出祝福语**：逐字弹簧动画 + 金色渐变 + 辉光
- **手势控制**（MediaPipe HandLandmarker，模型已内置本地）：移动转树、靠近放大、张掌炸裂、**✌️ 剪刀手弹名字**、握拳变暗
- 镜头自动缓旋、拖拽惯性、滚轮/双指缩放
- 音乐是 WebAudio 现场合成的铃铛音，曲子《We Wish You a Merry Christmas》（圣诞快乐歌），无音频文件

## 🚀 跑起来

**在线版**：<https://lly2006leo-pixel.github.io/xmas-tree/>

**本地版**（手势必须走 http，`file://` 下浏览器不允许加载 wasm）：

```bash
node server.mjs          # → http://127.0.0.1:8848/
```

Windows 直接双击 `打开圣诞树.cmd`（自动起服务 + 开 Chrome + 进手势模式）。

只想看看画面、不需要手势的话，双击 `index.html` 也能开（file:// 模式）。

## 🎮 玩法

| 操作 | 效果 |
|---|---|
| 点击 / `空格` / 点放「💥 炸裂」 | 整棵树炸成星云再重组 |
| 拖拽 / 手指滑动 | 旋转视角（带惯性） |
| 滚轮 / 双指捏合 | 缩放 |
| `S` `M` `R` | 下雪 / 音乐 / 复位 |

### 手势（点右上角 ✋）

| 动作 | 效果 |
|---|---|
| 手左右移动 | 整棵树跟着转 |
| 手上下移动 | 抬头 / 低头 |
| 手靠近摄像头 | 树放大，拿远缩小 |
| 五指张开 | 炸裂 + 铃声 |
| 握拳 | 整棵树变暗 |
| 拇指食指捏合 | 炸裂 |
| **✌️ 剪刀手** | **名字以粒子形式弹出（`CFG.NAME`）** |
| 手离开画面 | 恢复自动旋转 |

## ⚙️ 自定义

`index.html` 顶部：

```js
const CFG = {
  COUNT:   42000,   // 粒子数，显卡弱就调 20000
  TREE_R:  200,     // 底面半径
  TREE_H:  560,     // 高度
  FOV:     1500,    // 透视焦距
  SPIN:    0.14,    // 自动旋转速度
  EXPLODE: 2.6,     // 一次炸裂持续秒数
  TITLE:   'Merry Christmas',
  SUBTITLE:'圣诞快乐 · 2026',
  WISH:    '馒头天天开心'   // 炸裂后弹出来的字
};
```

也可以用 URL 参数改文字：

```
?wish=生日快乐          # 炸裂后弹出来的祝福语
?text=Happy%20New%20Year&sub=新年快乐
?hands=1      # 打开页面直接进手势模式
```

## 🧠 怎么实现的

1. **不建 3D 模型，只撒点**：黄金角 `i * 2.399963` 把点均匀铺在圆锥面上，
   再用 `sin(u * 2π * 6)` 让半径周期性收缩，做出 6 层枝盘。
2. **点全部交给 GPU**：一个 `gl.POINTS` 程序，每个粒子只带 `home / dir / color / meta`
   四组属性，位置、相机旋转、透视、闪烁、光波都在顶点着色器里算，42k 粒子 1 次 draw call。
3. **炸裂不用物理引擎**：一个 `u_explode` 时间轴，着色器里按 `meta.y` 错峰延迟，
   `t < 0.22` 快速外扩（`pow(t/0.22, 0.55)`），之后沿 `pow(1-t, 2.2)` 收回，
   同时绕 Y 轴漩涡旋转 —— 纯数学，稳定 60fps。
4. **发光**：`gl_PointCoord` 画柔边圆形 + `SRC_ALPHA, ONE` 加色混合，
   再加一层 PNG 都不用；树顶光芒是 4 个旋转的矩形 quad 着色。
5. **防止过曝**：越靠树顶粒子越挤，按高度 `mix(1.0, 0.24, pow(uu, 1.7))` 压亮度，树尖才不会糊成一坨白。
6. **手势**：`HandLandmarker` 每帧 21 个关键点 →
   食指根 `(x,y)` 控旋转、手腕到中指根的距离估距离、指尖比指节远即「伸直」数出手指数。

## 📁 文件

```
index.html          全部代码（HTML + CSS + GLSL + JS，约 900 行）
server.mjs          40 行本地静态服务器（只为让浏览器肯加载 .mjs/.wasm）
打开圣诞树.cmd      Windows 一键启动
lib/
  vision_bundle.mjs      MediaPipe Tasks Vision
  hand_landmarker.task   手部关键点模型 7.8 MB
  wasm/                  推理引擎 14.7 MB
```

`lib/` 全部本地（约 23 MB），断网也能用。

## 🙏 参考

- [moleculemmeng020425/christmas-tree](https://github.com/moleculemmeng020425/christmas-tree)
- [yaoraobenyao/christmas-tree](https://github.com/yaoraobenyao/christmas-tree)
- [FisherBubble/3d-xmas-tree](https://github.com/FisherBubble/3d-xmas-tree)
- [electronicminer/gesture-Christmas_tree-3d](https://github.com/electronicminer/gesture-Christmas_tree-3d_with_photo) — MediaPipe 手势控制思路来源
- [google-ai-edge/mediapipe](https://github.com/google-ai-edge/mediapipe)

## 📄 License

MIT

---

Merry Christmas 🎄 ｜ 圣诞快乐