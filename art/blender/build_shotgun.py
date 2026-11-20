"""生成虚构的复古拳套枪及其独立动画部件。"""

import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from mathutils import Vector

import kit


def make_materials():
    """创建木握把、枪灰机身、旧黄铜和暗红皮革的预览材质。
    @keyword-en punch-materials, preview-shading
    @keyword-cn 拳套枪材质, 预览着色
    """
    return {
        "rail": kit.material("rail", kit.hex_color("#c4a58a"), 0.63, 0.0, preview_texture="wood.png"),
        "metal_dark": kit.material("metal_dark", kit.hex_color("#66686b"), 0.62, 0.25),
        "brass": kit.material("brass", kit.hex_color("#bc9555"), 0.46, 0.55),
        "glove_leather": kit.material("glove_leather", kit.hex_color("#a43f39"), 0.61, 0.0),
        "glove_trim": kit.material("glove_trim", kit.hex_color("#71342d"), 0.72, 0.0),
    }


def build_glove(mats):
    """以腕口为原点拼出圆拳面、独立拇指和包边，尖端朝本地 -Z。
    @keyword-en boxing-glove, glove-model
    @keyword-cn 拳击手套, 拳套模型
    """
    red, trim = mats["glove_leather"], mats["glove_trim"]
    parts = [
        kit.sphere("Knuckles", 0.10, (0, 0.018, -0.085), red, 24, 14, scale=(1.05, 0.92, 1.18)),
        kit.sphere("Palm", 0.072, (0, 0.006, -0.044), red, 18, 10, scale=(1.15, 0.97, 1.0)),
        kit.sphere("Thumb", 0.043, (0.075, -0.047, -0.061), red, 16, 10, scale=(0.85, 0.85, 1.45)),
        kit.box("Cuff", (0.143, 0.125, 0.060), (0, 0, -0.012), trim, bevel=0.023),
        kit.box("CuffBand", (0.143, 0.122, 0.014), (0, 0, 0.008), mats["brass"], bevel=0.007),
    ]
    glove = kit.join(parts, "Glove")
    kit.set_origin(glove, (0, 0, 0))
    kit.smooth(glove, 55)
    return glove


def build_body(mats):
    """拼出夸张的短机身、长木握把和黄铜边饰，保留双手拿枪的位置。
    @keyword-en punch-body, wooden-grip
    @keyword-cn 拳套枪身, 木质握把
    """
    wood, steel, brass = mats["rail"], mats["metal_dark"], mats["brass"]
    stock = kit.box("Stock", (0.13, 0.105, 0.35), (0, -0.065, 0.287), wood, rot=(0.10, 0, 0), bevel=0.046)
    grip = kit.box("Grip", (0.105, 0.14, 0.14), (0, -0.078, 0.17), wood, rot=(-0.32, 0, 0), bevel=0.028)
    for part in (stock, grip):
        kit.apply_all(part)
        kit.box_uv(part, 0.34)
    parts = [stock, grip,
             kit.box("Receiver", (0.17, 0.15, 0.34), (0, 0.009, -0.023), steel, bevel=0.035),
             kit.box("GloveHousing", (0.226, 0.189, 0.19), (0, 0.016, -0.326), steel, bevel=0.035),
             kit.box("BrassRim", (0.233, 0.194, 0.028), (0, 0.016, -0.423), brass, bevel=0.021),
             kit.box("Trigger", (0.03, 0.05, 0.025), (0, -0.088, 0.069), brass, rot=(0.32, 0, 0), bevel=0.007)]
    for side in (-1, 1):
        parts.append(kit.box("SidePlate", (0.01, 0.063, 0.19), (side * 0.084, 0.013, -0.018), brass, bevel=0.006))
        for z in (-0.082, 0.049):
            parts.append(kit.sphere("Rivet", 0.012, (side * 0.092, 0.013, z), steel, 8, 5))
    body = kit.join(parts, "Body")
    kit.set_origin(body, (0, 0, 0))
    return body


def build_hatch(mats):
    """构建拳套仓的实心盖片，以顶边为翻转枢轴。
    @keyword-en glove-hatch, concealed-glove
    @keyword-cn 拳套仓盖, 隐藏拳套
    """
    steel, brass = mats["metal_dark"], mats["brass"]
    face = kit.box("HatchFace", (0.186, 0.15, 0.019), (0, 0.016, -0.445), steel, bevel=0.016)
    seam = kit.box("HatchSeam", (0.09, 0.011, 0.008), (0, -0.002, -0.457), brass, bevel=0.003)
    hinge = kit.cylinder("Hinge", 0.012, 0.146, (0, 0.093, -0.443), "x", brass, 12)
    hatch = kit.join([face, seam, hinge], "Hatch")
    kit.set_origin(hatch, (0, 0.093, -0.443))
    return hatch


def build_pump(mats):
    """创建可沿枪身滑动的木质护木并设置动画原点。
    @keyword-en pump-forearm, reload-slide
    @keyword-cn 泵动护木, 装填滑块
    """
    center = (0, -0.023, -0.24)
    wood = kit.box("Pump", (0.15, 0.116, 0.225), center, mats["rail"], bevel=0.038)
    kit.apply_all(wood)
    kit.box_uv(wood, 0.25)
    kit.set_origin(wood, center)
    return wood


def build_spring(mats):
    """构建沿本地 -Z 延伸的单位长度装饰弹簧，供运行时拉伸。
    @keyword-en punch-spring, spring-mesh
    @keyword-cn 拳套弹簧, 弹簧网格
    """
    pieces = []
    points = []
    for step in range(65):
        t = step / 64
        a = t * math.tau * 8
        points.append(Vector((0.049 * math.cos(a), 0.049 * math.sin(a), -t)))
    for start, end in zip(points, points[1:]):
        delta = kit.g(end - start)
        piece = kit.cylinder("Coil", 0.0085, delta.length * 1.10, (start + end) / 2, "y", mats["brass"], 7)
        piece.rotation_euler = Vector((0, 0, 1)).rotation_difference(delta.normalized()).to_euler()
        pieces.append(piece)
    spring = kit.join(pieces, "Spring")
    kit.set_origin(spring, (0, 0, 0))
    return spring


def main():
    """导出拳套枪模型并渲染收拢与展开两种状态。
    @keyword-en build-punch-gun, export-gun
    @keyword-cn 构建拳套枪, 导出枪模型
    """
    kit.reset_scene()
    mats = make_materials()
    body, pump, glove, spring = build_body(mats), build_pump(mats), build_glove(mats), build_spring(mats)
    hatch = build_hatch(mats)
    mount = kit.g(0, 0.015, -0.442)
    glove.location = mount
    spring.location = mount
    kit.export_glb([body, pump, hatch, glove, spring], "shotgun.glb")
    glove.hide_render = True
    spring.hide_render = True
    kit.render_preview("shotgun/right_front.png", direction=(1.0, 0.42, -0.9), fov=39, resolution=(800, 520),
                       objs=[body, pump, hatch])
    kit.render_preview("shotgun/left_back.png", direction=(-1.0, 0.48, 0.65), fov=39, resolution=(800, 520),
                       objs=[body, pump, hatch])
    hatch.rotation_euler.x = 1.90
    glove.hide_render = False
    spring.hide_render = False
    spring.scale.y = 0.55
    glove.location = mount + kit.g(0, 0, -0.55)
    glove.scale = (1.4, 1.4, 1.4)
    kit.render_preview("shotgun/punch.png", direction=(1.0, 0.38, -0.55), fov=39, resolution=(800, 520),
                       objs=[body, pump, hatch, glove, spring])


if __name__ == "__main__":
    main()
