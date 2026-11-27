"""程序绘制贴图（不需要原图）：书房的暗纹墙纸、窗外的树林、金框油画、蒂凡尼彩色玻璃、棋盘，以及木地板、桌面星星贴花、升级卡图案。

直接写到 art/textures/<名字>.png。和 process_textures.py 一样用 Blender 自带的 Python（numpy）运行：
``blender -b --factory-startup --python art/blender/paint_textures.py``。
所有图都用固定随机种子，重复运行结果一致。
"""

import math
import os

import bpy
import numpy as np

#: 程序绘图定位到的项目根目录
#: @keyword-en project-root, art
#: @keyword-cn 项目根目录, 美术资源
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
#: 程序绘制的儿童风像素贴图输出目录
#: @keyword-en paint-output, art
#: @keyword-cn 绘图输出, 美术资源
OUT_DIR = os.path.join(ROOT, "art", "textures")


def rgb(hex_color):
    """把 "#rrggbb" 换成 0..1 的 sRGB 数组。
    @keyword-en hex-color, srgb-array
    @keyword-cn 十六进制颜色, 颜色数组
    """
    h = hex_color.lstrip("#")
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)], dtype=np.float32)


def save_png(rgba, name, alpha=False):
    """把从上往下排的 (高, 宽, 4) 数组写成 art/textures/<name>.png（Blender 的像素行序是从下往上，这里翻一下）。
    @keyword-en save-png, write-texture
    @keyword-cn 保存贴图, 写PNG
    """
    h, w, _ = rgba.shape
    path = os.path.join(OUT_DIR, name + ".png")
    img = bpy.data.images.new(name, w, h, alpha=alpha)
    img.pixels.foreach_set(np.ascontiguousarray(np.flipud(np.clip(rgba, 0.0, 1.0)), dtype=np.float32).ravel())
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)
    print("TEXTURE", name, w, h)


def canvas(w, h, color, alpha=1.0):
    """一张填满 color 的 (高, 宽, 4) 画布。
    @keyword-en blank-canvas, fill-color
    @keyword-cn 空白画布, 填充颜色
    """
    out = np.zeros((h, w, 4), dtype=np.float32)
    out[..., :3] = color
    out[..., 3] = alpha
    return out


def tile_noise(w, h, cells, seed):
    """可平铺的值噪声（0..1）：cells×cells 的随机格点，按环绕方式做平滑插值。
    @keyword-en tileable-noise, value-noise
    @keyword-cn 平铺噪声, 值噪声
    """
    rng = np.random.default_rng(seed)
    grid = rng.random((cells, cells)).astype(np.float32)
    ys = np.arange(h) * cells / h
    xs = np.arange(w) * cells / w
    y0 = np.floor(ys).astype(int)
    x0 = np.floor(xs).astype(int)
    ty = ys - y0
    tx = xs - x0
    ty = ty * ty * (3 - 2 * ty)
    tx = tx * tx * (3 - 2 * tx)
    y1 = (y0 + 1) % cells
    x1 = (x0 + 1) % cells
    a = grid[y0][:, x0]
    b = grid[y0][:, x1]
    c = grid[y1][:, x0]
    d = grid[y1][:, x1]
    top = a + (b - a) * tx[None, :]
    bottom = c + (d - c) * tx[None, :]
    return top + (bottom - top) * ty[:, None]


def polygon_mask(w, h, points):
    """多边形内部的像素（奇偶规则，按像素中心判断）。points 是 [(x, y), ...] 像素坐标，y 向下。
    @keyword-en polygon-fill, even-odd
    @keyword-cn 多边形填充, 奇偶规则
    """
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32) + 0.5
    inside = np.zeros((h, w), dtype=bool)
    n = len(points)
    for i in range(n):
        x1, y1 = points[i]
        x2, y2 = points[(i + 1) % n]
        crosses = (y1 > yy) != (y2 > yy)
        with np.errstate(divide="ignore", invalid="ignore"):
            x_at = x1 + (yy - y1) * (x2 - x1) / (y2 - y1)
        inside ^= crosses & (xx < x_at)
    return inside


def star_points(cx, cy, outer, inner, spikes=5, turn=0.0):
    """星形多边形的顶点（尖朝上），用于 polygon_mask。
    @keyword-en star-polygon, star-shape
    @keyword-cn 星形多边形, 星星形状
    """
    pts = []
    for k in range(spikes * 2):
        r = outer if k % 2 == 0 else inner
        a = -math.pi / 2 + turn + k * math.pi / spikes
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def disc_mask(w, h, cx, cy, rx, ry=None):
    """椭圆（圆）内部的像素。
    @keyword-en disc-mask, ellipse-fill
    @keyword-cn 圆形遮罩, 椭圆填充
    """
    ry = rx if ry is None else ry
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32) + 0.5
    return ((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2 <= 1.0


def paint(img, mask, color, alpha=1.0):
    """在 mask 为真的像素上涂 color。
    @keyword-en paint-mask, fill-region
    @keyword-cn 涂色, 区域填充
    """
    img[mask, :3] = color
    img[mask, 3] = alpha


def paint_damask():
    """书房墙纸（128×128，可平铺）：墨绿底上一层织物的明暗起伏，菱形格线交点处一朵四瓣暗金小花，对比很低。
    @keyword-en damask-wallpaper, study-wall
    @keyword-cn 暗纹墙纸, 书房墙面
    """
    w = h = 128
    img = canvas(w, h, rgb("#2c4434"))
    weave = tile_noise(w, h, 16, 41) * 0.6 + tile_noise(w, h, 64, 42) * 0.4
    img[..., :3] *= (0.86 + 0.24 * weave[..., None])
    gold = rgb("#7d6a3f")
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32) + 0.5
    # 两组斜线组成的菱形格，线宽一像素出头
    for direction in (1, -1):
        d = np.mod(xx * direction + yy, 64.0)
        line = np.clip(1.4 - np.minimum(d, 64.0 - d), 0.0, 1.0)[..., None] * 0.22
        img[..., :3] = img[..., :3] * (1 - line) + gold * line
    for cx, cy in ((32, 0), (96, 0), (0, 32), (64, 32), (128, 32), (32, 64), (96, 64), (0, 96), (64, 96), (128, 96),
                   (32, 128), (96, 128), (64, 0), (0, 0), (0, 64), (64, 64)):
        for turn in (0.0, math.pi / 4):
            petals = polygon_mask(w, h, star_points(cx, cy, 9, 3, spikes=4, turn=turn))
            img[petals, :3] = img[petals, :3] * 0.72 + gold * 0.28
    save_png(img, "damask")


def paint_planks():
    """木地板（128×128，可平铺）：16 像素一条的蜂蜜色木板，每条颜色略有不同，
    顺着木板方向的木纹，板与板之间一条深色缝，木板两头错开接缝。
    @keyword-en wood-planks, floorboards
    @keyword-cn 木地板, 地板条
    """
    w = h = 128
    rng = np.random.default_rng(5)
    img = canvas(w, h, rgb("#a78361"))
    grain = tile_noise(w, h, 4, 6)
    # 沿木板方向拉长的噪声：先生成窄的一张再横向重复 8 倍
    stretch = np.repeat(tile_noise(w // 8, h, 4, 7), 8, axis=1)
    for k in range(h // 16):
        y0, y1 = k * 16, k * 16 + 16
        tint = 1.0 + rng.uniform(-0.08, 0.08)
        band = img[y0:y1, :, :3]
        g = grain[y0:y1, :] * 0.5 + stretch[y0:y1, :] * 0.5
        lines = (np.sin((np.arange(16)[:, None] + g * 9.0) * 1.7) > 0.75)
        band[:] = band * tint
        band[lines] = band[lines] * 0.88
        img[y0, :, :3] = rgb("#765a42")
        seam = (k * 48 + rng.integers(0, 32)) % w
        img[y0:y1, seam, :3] = rgb("#826649")
    save_png(img, "planks")



def paint_sky():
    """窗外的景色（200×256）：上方淡蓝的天空、左上角一团阳光，地平线上淡淡的远树和一座尖塔，
    两边是被阳光照亮的大树，底下一排树篱。窗户用自发光材质直接显示它。
    @keyword-en window-view, sunlit-trees
    @keyword-cn 窗外景色, 阳光树林
    """
    w, h = 200, 256
    rng = np.random.default_rng(31)
    t = (np.arange(h, dtype=np.float32) / (h - 1))[:, None, None]
    img = canvas(w, h, rgb("#ffffff"))
    img[..., :3] = rgb("#9cc6e6") * (1 - t) + rgb("#f2ead0") * t
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32) + 0.5
    glow = np.exp(-((xx - 30) ** 2 + (yy - 20) ** 2) / (2 * 55.0 ** 2))[..., None]
    img[..., :3] = img[..., :3] * (1 - glow * 0.7) + rgb("#fff4c8") * glow * 0.7
    horizon = 150
    # 远处的尖塔和一排灰绿色的远树
    paint(img, polygon_mask(w, h, [(118, horizon), (118, 96), (112, 96), (124, 62), (136, 96), (130, 96), (130, horizon)]),
          rgb("#b7bcc0"))
    paint(img, polygon_mask(w, h, [(106, horizon), (106, 112), (100, 112), (110, 92), (120, 112), (114, 112), (114, horizon)]),
          rgb("#c2c5c4"))
    for k in range(26):
        cx = k * 8 + rng.uniform(-3, 3)
        paint(img, disc_mask(w, h, cx, horizon - rng.uniform(0, 10), rng.uniform(8, 14), rng.uniform(7, 11)),
              rgb("#9fb092"))
    img[horizon:, :, :3] = rgb("#8fa36f")

    def tree(cx, cy, radius, dark, mid, light, count):
        for color, spread, size, n in ((dark, 0.55, (0.14, 0.24), count), (mid, 0.45, (0.12, 0.2), count),
                                       (light, 0.35, (0.08, 0.15), count // 2)):
            for _ in range(n):
                ax = cx + rng.normal(0, radius * spread) - (radius * 0.2 if color is light else 0.0)
                ay = cy + rng.normal(0, radius * spread * 0.8) - (radius * 0.2 if color is light else 0.0)
                r = rng.uniform(*size) * radius
                paint(img, disc_mask(w, h, ax, ay, r, r * 0.85), color)

    paint(img, polygon_mask(w, h, [(171, 256), (175, 110), (183, 110), (187, 256)]), rgb("#5a4632"))
    paint(img, polygon_mask(w, h, [(176, 150), (150, 118), (154, 114), (180, 140)]), rgb("#5a4632"))
    tree(172, 62, 58, rgb("#3f6e36"), rgb("#5f9443"), rgb("#9cc862"), 55)
    paint(img, polygon_mask(w, h, [(12, 256), (16, 140), (24, 140), (28, 256)]), rgb("#5a4632"))
    tree(14, 112, 46, rgb("#3a6633"), rgb("#578c40"), rgb("#93c05c"), 45)
    for k in range(20):
        paint(img, disc_mask(w, h, k * 11 + rng.uniform(-4, 4), 226 + rng.uniform(-6, 6), rng.uniform(12, 18),
                             rng.uniform(9, 13)), rgb("#4d7c3b" if k % 2 else "#5e8e45"))
    img[245:, :, :3] = rgb("#47703a")
    save_png(img, "sky")


def paint_poster():
    """椅子后面的油画（192×128）：暖金色的黄昏天空、淡淡的落日，几层墨绿山丘和一棵树，四周压暗像旧清漆。
    @keyword-en oil-painting, golden-landscape
    @keyword-cn 油画, 金色风景
    """
    w, h = 192, 128
    rng = np.random.default_rng(37)
    t = (np.arange(h, dtype=np.float32) / (h - 1))[:, None, None]
    img = canvas(w, h, rgb("#ffffff"))
    img[..., :3] = rgb("#c99a4e") * (1 - t) + rgb("#f0d49a") * t
    paint(img, disc_mask(w, h, 128, 58, 13), rgb("#f7e3b2"))
    paint(img, polygon_mask(w, h, [(0, 78), (38, 58), (72, 70), (110, 54), (150, 66), (192, 56), (192, 128), (0, 128)]),
          rgb("#6f7d4f"))
    paint(img, polygon_mask(w, h, [(0, 94), (44, 78), (96, 92), (140, 80), (192, 90), (192, 128), (0, 128)]),
          rgb("#4b5d38"))
    paint(img, polygon_mask(w, h, [(0, 112), (60, 98), (120, 110), (192, 102), (192, 128), (0, 128)]), rgb("#33452a"))
    paint(img, polygon_mask(w, h, [(52, 104), (54, 72), (58, 72), (60, 104)]), rgb("#2b2418"))
    for _ in range(14):
        paint(img, disc_mask(w, h, 56 + rng.normal(0, 9), 64 + rng.normal(0, 7), rng.uniform(5, 9)), rgb("#3a4e2c"))
    strokes = tile_noise(w, h, 24, 38)[..., None]
    img[..., :3] *= 0.9 + 0.2 * strokes
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32) + 0.5
    vignette = (((xx - w / 2) / (w / 2)) ** 2 + ((yy - h / 2) / (h / 2)) ** 2)[..., None]
    img[..., :3] *= np.clip(1.08 - 0.45 * vignette, 0.4, 1.0)
    save_png(img, "poster")


def paint_tiffany():
    """蒂凡尼灯罩的彩色玻璃（128×128，左右可平铺）：不规则的玻璃块，底边一圈红橙、中间琥珀和蜜黄、顶上一圈绿叶色，
    玻璃块之间是深色的铅条。灯罩用车削网格，横向绕一圈、纵向从下沿到顶。
    @keyword-en tiffany-glass, stained-glass
    @keyword-cn 蒂凡尼玻璃, 彩色玻璃
    """
    w = h = 128
    rng = np.random.default_rng(43)
    seeds = rng.random((70, 2)) * np.array([w, h])
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32) + 0.5
    best = np.full((h, w), 1e9, dtype=np.float32)
    second = np.full((h, w), 1e9, dtype=np.float32)
    owner = np.zeros((h, w), dtype=np.int32)
    for k, (sx, sy) in enumerate(seeds):
        for shift in (-w, 0, w):
            d = np.hypot(xx - sx - shift, (yy - sy) * 1.3)
            closer = d < best
            second = np.where(closer, best, np.minimum(second, d))
            owner = np.where(closer, k, owner)
            best = np.where(closer, d, best)
    bands = [(0.0, 0.2, ("#b8432c", "#d9692f", "#c4552a")), (0.2, 0.78, ("#e0a040", "#f2c460", "#d98a34", "#eab352")),
             (0.78, 1.01, ("#6f8f3a", "#8aa64a", "#5a7a34"))]
    img = canvas(w, h, rgb("#000000"))
    for k, (sx, sy) in enumerate(seeds):
        v = 1.0 - sy / h
        palette = next(colors for lo, hi, colors in bands if lo <= v < hi)
        img[owner == k, :3] = rgb(palette[rng.integers(0, len(palette))]) * rng.uniform(0.9, 1.08)
    lead = (second - best) < 1.2
    img[lead, :3] = rgb("#3a2a1a")
    save_png(img, "tiffany")


def paint_chess():
    """书架上斜靠的棋盘（128×128）：八乘八的奶油色和深棕色方格，外面一圈木色边框。
    @keyword-en chessboard, checker-texture
    @keyword-cn 棋盘, 方格贴图
    """
    w = h = 128
    img = canvas(w, h, rgb("#6e4a36"))
    for row in range(8):
        for col in range(8):
            color = rgb("#e8d9b5") if (row + col) % 2 == 0 else rgb("#5a3a26")
            img[8 + row * 14:8 + (row + 1) * 14, 8 + col * 14:8 + (col + 1) * 14, :3] = color
    save_png(img, "chess")


def paint_table_star():
    """绘制低对比的细圆环和四角罗盘桌面贴花。
    @keyword-en compass-rose, felt-decal
    @keyword-cn 罗盘星纹, 绒布贴花
    """
    w = h = 192
    c = 96
    img = canvas(w, h, rgb("#ffffff"), alpha=0.0)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32) + 0.5
    radius = np.hypot(xx - c, yy - c)
    ink = rgb("#d5c093")
    paint(img, (abs(radius - 64) < 1.3) | (abs(radius - 58) < 0.8), ink, 0.53)
    paint(img, polygon_mask(w, h, star_points(c, c, 41, 10, spikes=4)), ink, 0.65)
    for dx, dy in ((0, 64), (0, -64), (64, 0), (-64, 0)):
        paint(img, disc_mask(w, h, c + dx, c + dy, 3), ink, 0.75)
    save_png(img, "table_star", alpha=True)


def paint_boost_card():
    """以高清轮廓绘制纸牌上的暗红拳头、升级箭头和 ×2 标记。
    @keyword-en boost-card-art, fist-arrow
    @keyword-cn 强化卡图案, 拳头箭头
    """
    scale = 4
    w, h = 64 * scale, 96 * scale
    img = canvas(w, h, rgb("#d8c7a5"))
    img[8:-8, 8:-8, :3] = rgb("#354d45")
    img[20:-20, 20:-20, :3] = rgb("#e1d4b8")
    img[32:256, 32:-32, :3] = rgb("#c1b294")
    fist = [(21, 54), (19, 43), (13, 39), (14, 32), (20, 30), (21, 21), (25, 17),
            (30, 19), (36, 16), (41, 20), (48, 20), (51, 25), (48, 40), (42, 47),
            (42, 55), (34, 59), (25, 58)]
    inset = [(22, 49), (21, 41), (16, 38), (16, 34), (25, 33), (24, 22), (27, 20), (30, 23),
             (36, 19), (39, 23), (47, 23), (48, 26), (45, 39), (39, 45), (39, 50), (31, 53)]
    arrow = [(13, 78), (24, 67), (35, 78), (29, 78), (29, 89), (19, 89), (19, 78)]
    times = [(36, 76), (38, 74), (41, 77), (44, 74), (46, 76), (43, 79),
             (46, 82), (44, 84), (41, 81), (38, 84), (36, 82), (39, 79)]
    two = [(47, 75), (49, 72), (55, 72), (58, 75), (58, 79), (51, 86),
           (58, 86), (58, 89), (47, 89), (47, 85), (55, 78), (55, 76), (50, 76), (49, 77)]
    for outline, color in ((fist, "#653930"), (inset, "#a55044"), (arrow, "#354d45"),
                           (times, "#354d45"), (two, "#354d45")):
        paint(img, polygon_mask(w, h, [(x * scale, y * scale) for x, y in outline]), rgb(color))
    img[204:220, 92:156, :3] = rgb("#c79e5e")
    save_png(img, "boost_card")


def main():
    """画出全部程序贴图。
    @keyword-en paint-all, procedural-textures
    @keyword-cn 绘制全部, 程序贴图
    """
    os.makedirs(OUT_DIR, exist_ok=True)
    paint_damask()
    paint_planks()
    paint_sky()
    paint_poster()
    paint_tiffany()
    paint_chess()
    paint_table_star()
    paint_boost_card()


if __name__ == "__main__":
    main()
