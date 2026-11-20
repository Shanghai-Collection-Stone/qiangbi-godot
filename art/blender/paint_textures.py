"""程序绘制儿童风格的像素贴图（不需要原图）：熊的绒毛、墙纸、木地板、窗外的天空、彩虹海报、桌面星星贴花。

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


def paint_fur():
    """熊的绒毛（64×64，可平铺）：接近白色的底，材质颜色负责染成棕色或奶油色；
    两层噪声做出起伏，再撒上一些竖着的短毛簇（暗的一笔 + 亮的一笔）。
    @keyword-en fur-texture, plush
    @keyword-cn 绒毛贴图, 毛绒
    """
    w = h = 64
    base = 0.86 + 0.08 * (tile_noise(w, h, 8, 1) - 0.5) + 0.06 * (tile_noise(w, h, 16, 2) - 0.5)
    rng = np.random.default_rng(3)
    for _ in range(170):
        x, y = rng.integers(0, w), rng.integers(0, h)
        length = rng.integers(2, 5)
        shade = 0.72 if rng.random() < 0.6 else 1.0
        dx = rng.choice([-1, 0, 0, 1])
        for k in range(length):
            base[(y + k) % h, (x + (dx if k == length - 1 else 0)) % w] = shade
    img = canvas(w, h, rgb("#ffffff"))
    img[..., :3] = base[..., None] * np.array([1.0, 0.98, 0.95], dtype=np.float32)
    save_png(img, "fur")



def paint_wallpaper():
    """暖灰砂浆墙面像素贴图，低对比细纹可无缝平铺。
    @keyword-en wallpaper, plaster-texture
    @keyword-cn 墙纸, 砂浆墙面
    """
    w = h = 128
    img = canvas(w, h, rgb("#c8bcaa"))
    grain = tile_noise(w, h, 8, 16) * 0.65 + tile_noise(w, h, 32, 8) * 0.35
    img[..., :3] *= (0.94 + grain[..., None] * 0.12)
    save_png(img, "wallpaper")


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
    """绘制灰蓝天光与远山剪影，供窗户自发光材质使用。
    @keyword-en window-sky, distant-hills
    @keyword-cn 窗外天空, 远山剪影
    """
    w = h = 64
    t = (np.arange(h, dtype=np.float32) / (h - 1))[:, None, None]
    img = canvas(w, h, rgb("#dbe0d8"))
    img[..., :3] = rgb("#8baec2") * (1 - t) + rgb("#dbe0d8") * t
    paint(img, polygon_mask(w, h, [(0, 48), (13, 39), (22, 43), (37, 33), (49, 43), (64, 38), (64, 64), (0, 64)]),
          rgb("#9aaea5"))
    save_png(img, "sky")


def paint_poster():
    """绘制米白衬纸上的灰绿山景，远山、前景和落日只用少量色块。
    @keyword-en landscape-print, wall-art
    @keyword-cn 山景印刷画, 墙面装饰
    """
    w, h = 96, 144
    img = canvas(w, h, rgb("#ddd0b8"))
    art = canvas(76, 114, rgb("#b7b5a4"))
    paint(art, disc_mask(76, 114, 53, 34, 13), rgb("#b78057"))
    paint(art, polygon_mask(76, 114, [(0, 80), (23, 52), (35, 69), (54, 47), (76, 74), (76, 114), (0, 114)]),
          rgb("#7c9290"))
    paint(art, polygon_mask(76, 114, [(0, 93), (19, 72), (40, 88), (61, 65), (76, 76), (76, 114), (0, 114)]),
          rgb("#53675b"))
    paint(art, polygon_mask(76, 114, [(0, 111), (31, 96), (57, 102), (76, 91), (76, 114), (0, 114)]),
          rgb("#3f5250"))
    img[12:126, 10:86] = art
    save_png(img, "poster")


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
    paint_fur()
    paint_wallpaper()
    paint_planks()
    paint_sky()
    paint_poster()
    paint_table_star()
    paint_boost_card()


if __name__ == "__main__":
    main()
