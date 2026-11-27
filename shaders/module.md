# shaders 模块

## 模块名称 (Module Name)

shaders · 着色器

## 概述 (Overview)

画面后期和场景特效用的着色器。

## 文件清单 (File List)

- `post.gdshader` — 高清三维画面的连续色调后期；混合受击色差、暖色、暗角、闪光和低生命色边。挂在 `main.gd` 的 SubViewportContainer 上。
- `light_cone.gdshader` — spatial 加色光锥，GL Compatibility 下代替体积雾。挂在 `table_scene.gd` 的吊灯下，窗户斜照进来的那道光柱也用它。
- `hit_overlay.gdshader` — canvas_item 屏幕金星：玩家中弹时画面四周一颗颗冒出来、一闪一闪的四角星。挂在 `main.gd` 的 HitOverlay 上。

## 函数清单 (Function List)

- `post.fragment()` — 连续色调下混合暖色、暗角、低生命提示和受击闪光 | keywords: post-process, continuous-tones, 后期处理, 连续色调
- `light_cone.fragment()` — 视线正对处最亮、上浓下淡，乘上吊灯亮度 | keywords: light-cone-shading, fake-volumetric, 光锥着色, 体积光
- `hit_overlay.fragment()` — 已经冒出来的星星不透明，按冒出时刻错开一闪一闪；星心是白色，光芒是金黄色 | keywords: screen-stars, twinkle-reveal, 屏幕金星, 星星闪烁

## 关键词索引 (Keyword Index)

| 中文 | English |
|---|---|
| 后期处理 | post-process |
| 连续色调 | continuous-tones |
| 光锥着色 | light-cone-shading |
| 体积光 | fake-volumetric |
| 屏幕金星 | screen-stars |
| 星星闪烁 | twinkle-reveal |

## 模块功能描述 (Module Description)

- `post.gdshader` 的 uniform：`vignette`、`tint`、`shadow_lift`、`saturation` 调整房间色调；`flash_color`、`fade`、`hurt`、`aberration` 由游戏流程控制。色差偏移根据高清视口尺寸换算，输出使用连续色调。
- `light_cone.gdshader` 的 uniform：`color`、`strength`、`flicker`（`table_scene.gd` 每帧写入吊灯的亮度，换装时灯暗下来光锥也跟着淡）。用在顶部开口的 CylinderMesh 上，UV.y 从顶端 0 到底端 1。房间够亮，`table_scene.gd` 把 `strength` 设得很低，只留一点暖意。
- `hit_overlay.gdshader` 的 uniform：`amount`（整体不透明度）、`reveal`（0..1，冒出时刻不晚于它的星星才显示）、`star_color`（光芒的金黄色）。遮罩贴图由 `scripts/hit_overlay.gd` 每次中弹现画（320×180，最近邻放大）：R = 有星星，G = 冒出时刻，B = 白色星心。
