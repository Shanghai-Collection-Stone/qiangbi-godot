"""构建《枪毙·最后一发》的赌桌、吊灯和日光桌游室。

输出 ``art/models/table.glb``、``lamp.glb``、``room.glb``，并把检查图写到
``art/source/previews/room/``。运行方式：
``blender -b --factory-startup --python art/blender/build_room.py``。
"""

import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bmesh
import bpy
from mathutils import Vector

import kit

# 后墙墙面（墙纸那一面）的 z；贴墙的东西放在它前面一点
#: 后墙墙纸表面的纵向坐标
#: @keyword-en back-wall, art
#: @keyword-cn 后墙位置, 美术资源
WALL_Z = -2.65
# 窗户中心和窗洞尺寸（scripts/table_scene.gd 的 WINDOW_LIGHT_POS 对着它打一盏日光）
#: 窗户在后墙平面的中心位置
#: @keyword-en window-center, art
#: @keyword-cn 窗户中心, 美术资源
WINDOW_CENTER = (-1.25, 0.95)
#: 窗洞的宽度与高度
#: @keyword-en window-size, art
#: @keyword-cn 窗户尺寸, 美术资源
WINDOW_SIZE = (0.8, 0.72)
def create_materials():
    """创建本脚本使用的全部命名材质（颜色和 Props.MATERIALS 一致，只用于预览）。
    @keyword-en room-materials, named-materials
    @keyword-cn 房间材质, 命名材质
    """
    specs = {
        "wood": ("#c98a52", 0.6, 0.0, None, "wood.png"),
        "felt": ("#9dbab6", 0.95, 0.0, None, "felt.png"),
        "rail": ("#c4a58a", 0.63, 0.0, None, "wood.png"),
        "brass": ("#e0a83a", 0.35, 0.8, None, None),
        "table_star": ("#ffffff", 0.9, 0.0, None, "table_star.png"),
        "metal_dark": ("#3b3f4a", 0.5, 0.7, None, "metal.png"),
        "black": ("#141414", 1.0, 0.0, None, None),
        "lamp_shade": ("#7b8d87", 0.5, 0.0, None, None),
        "lamp_inner": ("#fff6e0", 0.6, 0.0, None, None),
        "bulb": ("#fff2c8", 0.3, 0.0, "#ffd88a", None),
        "planks": ("#ffffff", 0.7, 0.0, None, "planks.png"),
        "wallpaper": ("#ffffff", 0.9, 0.0, None, "wallpaper.png"),
        "leaf_green": ("#455f4e", 0.8, 0.0, None, None),
        "wainscot": ("#76928c", 0.7, 0.0, None, None),
        "paint_white": ("#e2d9c9", 0.6, 0.0, None, None),
        "ceiling": ("#e9e3d8", 0.9, 0.0, None, None),
        "sky": ("#ffffff", 1.0, 0.0, "#a1b6c0", "sky.png"),
        "curtain": ("#a4997e", 0.95, 0.0, None, None),
        "poster": ("#ffffff", 0.9, 0.0, None, "poster.png"),
        "toy_red": ("#a45545", 0.45, 0.0, None, None),
        "toy_yellow": ("#c8a568", 0.45, 0.0, None, None),
        "toy_blue": ("#556d79", 0.45, 0.0, None, None),
    }
    return {
        key: kit.material(key, kit.hex_color(color), rough, metal,
                          emission=kit.hex_color(emit) if emit else None, preview_texture=texture)
        for key, (color, rough, metal, emit, texture) in specs.items()
    }


def add_torus(name, major_radius, minor_radius, center, axis, mat, major_segments=16, minor_segments=6):
    """创建沿指定 Godot 轴向的低模圆环。
    @keyword-en torus-primitive, ring-mesh
    @keyword-cn 圆环图元, 环形网格
    """
    bpy.ops.mesh.primitive_torus_add(
        align="WORLD", major_segments=major_segments, minor_segments=minor_segments,
        location=kit.g(center), major_radius=major_radius, minor_radius=minor_radius,
    )
    obj = bpy.context.object
    obj.name = name
    obj.rotation_euler = kit.axis_rotation(axis)
    kit.assign(obj, mat)
    return obj


def add_beam(parts, name, start, end, radius, mat, segments=8):
    """在两个 Godot 坐标点之间添加圆柱梁并收集到部件列表。
    @keyword-en point-beam, cylinder-link
    @keyword-cn 点间圆梁, 圆柱连接
    """
    a = Vector(start)
    b = Vector(end)
    center = (a + b) / 2
    obj = kit.cylinder(name, radius, (b - a).length, tuple(center), "y", mat, segments)
    obj.rotation_euler = Vector((0, 0, 1)).rotation_difference(kit.g(b - a).normalized()).to_euler()
    parts.append(obj)
    return obj


def finish_join(parts, name, origin=(0, 0, 0), uv_groups=None):
    """合并逻辑部件、设置原点，并按材质名应用盒式 UV。
    @keyword-en logical-join, origin-uv
    @keyword-cn 逻辑合并, 原点贴图
    """
    obj = kit.join(parts, name)
    kit.set_origin(obj, origin)
    if uv_groups:
        for material_name, size in uv_groups.items():
            # 合并网格只能整体投影；材质密度相近时按主要材质尺寸处理。
            if any(slot.material and slot.material.name == material_name for slot in obj.material_slots):
                kit.box_uv(obj, size=size)
                break
    return obj


def flat_face(name, coords, mat, uvs=None, facing=(0, 0, 1)):
    """一张平面多边形（Godot 坐标点列），法线朝 Godot 方向 facing（游戏里背面不画，所以要朝向镜头）。
    uvs 给了就逐点写 UV。
    @keyword-en flat-face, facing-normal
    @keyword-cn 平面多边形, 朝向法线
    """
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    verts = [bm.verts.new(kit.g(co)) for co in coords]
    face = bm.faces.new(verts)
    if uvs:
        for loop, value in zip(face.loops, uvs):
            loop[uv].uv = value
    face.normal_update()
    if face.normal.dot(kit.g(facing)) < 0:
        face.normal_flip()
    return kit.mesh_object(name, bm, mat)


def build_gun_slot(mats):
    """构建带木质槽边、握把凹口和下沉托板的绒布台面。
    @keyword-en inset-gun-slot, recessed-felt
    @keyword-cn 内嵌枪槽, 下沉绒布
    """
    outer = [(-0.661, -0.254), (0.557, -0.254), (0.557, 0.136), (-0.20, 0.136),
             (-0.24, 0.185), (-0.39, 0.185), (-0.43, 0.136), (-0.661, 0.136)]
    inner = [(-0.644, -0.237), (0.540, -0.237), (0.540, 0.119), (-0.208, 0.119),
             (-0.248, 0.168), (-0.382, 0.168), (-0.422, 0.119), (-0.644, 0.119)]
    surface_outlines = (
        [(-1.05, -0.805), (1.05, -0.805), (1.05, outer[0][1]), (-1.05, outer[0][1])],
        [(-1.05, outer[0][1]), outer[0], outer[-1], (-1.05, outer[-1][1])],
        [outer[1], (1.05, outer[1][1]), (1.05, outer[2][1]), outer[2]],
        [(-1.05, outer[-1][1]), *reversed(outer[2:]), (1.05, outer[2][1]), (1.05, 0.745), (-1.05, 0.745)],
    )
    felt = []
    bevel = []
    for outline in surface_outlines:
        surface = flat_face("FeltTop", [(x, 0, z) for x, z in outline], mats["felt"], facing=(0, 1, 0))
        kit.box_uv(surface, 0.5)
        felt.append(surface)
    floor_y = -0.284
    lip_y = -0.006
    lining = flat_face("SlotLining", [(x, floor_y, z) for x, z in inner], mats["felt"], facing=(0, 1, 0))
    kit.box_uv(lining, 0.5)
    felt.append(lining)
    for i, (a, c) in enumerate(zip(outer, inner)):
        j = (i + 1) % len(inner)
        b, d = outer[j], inner[j]
        lip = flat_face("SlotLip", [(a[0], 0.001, a[1]), (b[0], 0.001, b[1]),
                                   (d[0], lip_y, d[1]), (c[0], lip_y, c[1])],
                        mats["rail"], facing=(0, 1, 0))
        kit.box_uv(lip, 0.32)
        bevel.append(lip)
        facing = (c[1] - d[1], 0, d[0] - c[0])
        wall = flat_face("SlotWall", [(c[0], lip_y, c[1]), (d[0], lip_y, d[1]),
                                     (d[0], floor_y, d[1]), (c[0], floor_y, c[1])],
                         mats["rail"], facing=facing)
        kit.box_uv(wall, 0.32)
        felt.append(wall)
    return felt, finish_join(bevel, "GunSlotRim")


def build_table(mats):
    """构建中央内嵌枪槽、持枪定位节点与木质包边赌桌。
    @keyword-en build-table, roulette-table
    @keyword-cn 构建赌桌, 轮盘赌桌
    """
    parts, rim = build_gun_slot(mats)

    # 木框和裙板留出足够的中央道具区域。
    for name, size, center in (
        ("FrameFront", (2.28, 0.105, 0.075), (0, -0.055, 0.7825)),
        ("FrameBack", (2.28, 0.105, 0.075), (0, -0.055, -0.8425)),
        ("FrameLeft", (0.075, 0.105, 1.55), (-1.0875, -0.055, -0.03)),
        ("FrameRight", (0.075, 0.105, 1.55), (1.0875, -0.055, -0.03)),
        ("ApronFront", (2.10, 0.10, 0.055), (0, -0.155, 0.77)),
        ("ApronBack", (2.10, 0.10, 0.055), (0, -0.155, -0.83)),
        ("ApronLeft", (0.055, 0.10, 1.50), (-1.04, -0.155, -0.03)),
        ("ApronRight", (0.055, 0.10, 1.50), (1.04, -0.155, -0.03)),
    ):
        piece = kit.box(name, size, center, mats["wood"], bevel=0.004)
        kit.apply_all(piece)
        kit.box_uv(piece, 0.3)
        parts.append(piece)

    # 四段圆角木边，内边界留出道具区域。
    for name, size, center in (
        ("RailFront", (2.28, 0.09, 0.075), (0, 0.005, 0.7475)),
        ("RailBack", (2.28, 0.09, 0.075), (0, 0.005, -0.8075)),
        ("RailLeft", (0.105, 0.09, 1.48), (-1.0325, 0.005, -0.03)),
        ("RailRight", (0.105, 0.09, 1.48), (1.0325, 0.005, -0.03)),
    ):
        piece = kit.box(name, size, center, mats["rail"], bevel=0.018)
        kit.apply_all(piece)
        kit.box_uv(piece, 0.3)
        parts.append(piece)

    profile = [(0.052, 0.0), (0.052, 0.05), (0.067, 0.075), (0.073, 0.14),
               (0.052, 0.22), (0.045, 0.37), (0.064, 0.45), (0.072, 0.53),
               (0.057, 0.61)]
    for index, (x, z) in enumerate(((-0.95, 0.62), (0.95, 0.62), (-0.95, -0.68), (0.95, -0.68))):
        parts.append(kit.lathe(f"Leg{index + 1}", profile, (x, -0.75, z), "y", mats["wood"], 12))

    # 前后可见面的金色装饰钉。
    for side_z in (-0.884, 0.824):
        for x in (-0.92, -0.61, -0.30, 0.0, 0.30, 0.61, 0.92):
            parts.append(kit.sphere("BrassStud", 0.013, (x, -0.105, side_z), mats["brass"], 8, 4,
                                    scale=(1.0, 1.0, 0.45)))

    # 罗盘星纹移到枪槽前方，整张贴花落在连续的绒布上。
    parts.append(flat_face("TableStar", [(-0.155, 0.0012, 0.635), (0.155, 0.0012, 0.635),
                                         (0.155, 0.0012, 0.325), (-0.155, 0.0012, 0.325)],
                           mats["table_star"], ((0, 0), (1, 0), (1, 1), (0, 1)), facing=(0, 1, 0)))
    table = finish_join(parts, "Table")
    kit.parent(rim, table)
    dock = bpy.data.objects.new("GunDock", None)
    bpy.context.scene.collection.objects.link(dock)
    dock.location = kit.g(-0.05, -0.137, -0.033)
    kit.parent(dock, table)
    return table


def build_lamp(mats):
    """构建灰绿双层灯罩、电线灯座以及独立灯泡子节点。
    @keyword-en build-lamp, pendant-lamp
    @keyword-cn 构建吊灯, 吊灯灯罩
    """
    anchor = (0, 1.5, -0.25)
    parts = []
    outer = [(0.305, -0.11), (0.30, -0.095), (0.27, -0.065), (0.225, -0.025),
             (0.17, 0.025), (0.115, 0.075), (0.075, 0.105), (0.07, 0.11)]
    inner = [(0.285, -0.103), (0.265, -0.078), (0.215, -0.035), (0.16, 0.015),
             (0.105, 0.062), (0.064, 0.095), (0.06, 0.103)]
    parts.append(kit.lathe("ShadeOuter", outer, anchor, "y", mats["lamp_shade"], 20))
    parts.append(kit.lathe("ShadeInner", inner, anchor, "y", mats["lamp_inner"], 20))
    parts.append(add_torus("RolledRim", 0.295, 0.012, (0, 1.392, -0.25), "y", mats["lamp_inner"], 20, 5))
    parts.append(kit.cylinder("Socket", 0.055, 0.11, (0, 1.655, -0.25), "y", mats["metal_dark"], 12))
    parts.append(kit.cylinder("Cable", 0.006, 0.79, (0, 2.105, -0.25), "y", mats["black"], 8))
    lamp = finish_join(parts, "Lamp", anchor)

    bulb_profile = [(0.015, -0.055), (0.035, -0.045), (0.052, -0.015), (0.058, 0.02),
                    (0.047, 0.052), (0.027, 0.075), (0.022, 0.095)]
    bulb = kit.lathe("Bulb", bulb_profile, (0, 1.365, -0.25), "y", mats["bulb"], 12)
    kit.smooth(bulb, 50)
    kit.set_origin(bulb, (0, 1.42, -0.25))
    kit.parent(bulb, lamp)
    return lamp, bulb


def make_poster(mats, left=1.08, bottom=0.70):
    """将暖色和灰蓝的山景印刷画装进木框，挂在窗户对侧。
    @keyword-en wall-print, landscape-frame
    @keyword-cn 山景挂画, 木质画框
    """
    w, h = 0.49, 0.69
    z = WALL_Z + 0.032
    frame = kit.box("WoodFrame", (w + 0.065, h + 0.065, 0.035),
                    (left + w / 2, bottom + h / 2, z - 0.017), mats["rail"], bevel=0.006)
    kit.apply_all(frame)
    kit.box_uv(frame, 0.45)
    print_face = flat_face("Landscape", [(left, bottom, z + 0.002), (left + w, bottom, z + 0.002),
                                        (left + w, bottom + h, z + 0.002), (left, bottom + h, z + 0.002)],
                           mats["poster"], ((0, 0), (1, 0), (1, 1), (0, 1)))
    return finish_join([frame, print_face], "Poster")


def build_floor_walls(mats):
    """构建木地板、暖灰壁面、灰绿护墙板、腰线和天花板。
    @keyword-en room-shell, wainscot-walls
    @keyword-cn 房间外壳, 护墙板
    """
    floor = kit.box("Floor", (5.6, 0.10, 6.7), (0, -0.80, 0.65), mats["planks"])
    kit.apply_all(floor)
    kit.box_uv(floor, 1.2)
    kit.set_origin(floor, (0, 0, 0))

    paper = [
        kit.box("BackWall", (5.6, 3.2, 0.10), (0, 0.85, -2.70), mats["wallpaper"]),
        kit.box("LeftWall", (0.10, 3.2, 6.7), (-2.80, 0.85, 0.65), mats["wallpaper"]),
        kit.box("RightWall", (0.10, 3.2, 6.7), (2.80, 0.85, 0.65), mats["wallpaper"]),
    ]
    walls = finish_join(paper, "Walls", uv_groups={"wallpaper": 0.9})
    trim = []
    for name, size, center in (
        ("BackPanel", (5.5, 0.95, 0.02), (0, -0.275, WALL_Z + 0.01)),
        ("LeftPanel", (0.02, 0.95, 6.6), (-2.74, -0.275, 0.65)),
        ("RightPanel", (0.02, 0.95, 6.6), (2.74, -0.275, 0.65)),
    ):
        trim.append(kit.box(name, size, center, mats["wainscot"]))
    for name, size, center in (
        ("BackRail", (5.5, 0.05, 0.045), (0, 0.2, WALL_Z + 0.02)),
        ("LeftRail", (0.045, 0.05, 6.6), (-2.73, 0.2, 0.65)),
        ("RightRail", (0.045, 0.05, 6.6), (2.73, 0.2, 0.65)),
        ("BackSkirt", (5.5, 0.1, 0.04), (0, -0.70, WALL_Z + 0.02)),
        ("LeftSkirt", (0.04, 0.1, 6.6), (-2.73, -0.70, 0.65)),
        ("RightSkirt", (0.04, 0.1, 6.6), (2.73, -0.70, 0.65)),
    ):
        trim.append(kit.box(name, size, center, mats["paint_white"], bevel=0.006))
    wainscot = finish_join(trim, "Wainscot")
    ceiling = kit.box("Ceiling", (5.6, 0.10, 6.7), (0, 2.50, 0.65), mats["ceiling"])
    kit.apply_all(ceiling)
    kit.set_origin(ceiling, (0, 0, 0))
    return floor, walls, wainscot, ceiling


def build_window(mats):
    """后墙左侧的窗户带远山天光、浅色窗棂和亚麻色布帘。
    @keyword-en daylight-window, curtains
    @keyword-cn 窗户, 窗帘
    """
    (cx, cy), (w, h) = WINDOW_CENTER, WINDOW_SIZE
    z = WALL_Z + 0.004
    parts = [flat_face("Sky", [(cx - w / 2, cy - h / 2, z), (cx + w / 2, cy - h / 2, z),
                               (cx + w / 2, cy + h / 2, z), (cx - w / 2, cy + h / 2, z)],
                       mats["sky"], ((0, 0), (1, 0), (1, 1), (0, 1)))]
    f = 0.05
    for name, size, center in (
        ("FrameTop", (w + 2 * f, f, 0.05), (cx, cy + h / 2 + f / 2, WALL_Z + 0.025)),
        ("FrameBottom", (w + 2 * f, f, 0.05), (cx, cy - h / 2 - f / 2, WALL_Z + 0.025)),
        ("FrameLeft", (f, h, 0.05), (cx - w / 2 - f / 2, cy, WALL_Z + 0.025)),
        ("FrameRight", (f, h, 0.05), (cx + w / 2 + f / 2, cy, WALL_Z + 0.025)),
        ("MullionV", (0.025, h, 0.03), (cx, cy, WALL_Z + 0.015)),
        ("MullionH", (w, 0.025, 0.03), (cx, cy, WALL_Z + 0.015)),
        ("Sill", (w + 0.2, 0.035, 0.12), (cx, cy - h / 2 - f - 0.018, WALL_Z + 0.06)),
    ):
        parts.append(kit.box(name, size, center, mats["paint_white"], bevel=0.006))
    rod_y = cy + h / 2 + 0.13
    parts.append(kit.cylinder("CurtainRod", 0.012, w + 0.7, (cx, rod_y, WALL_Z + 0.07), "x", mats["paint_white"], 10))
    for s in (-1, 1):
        parts.append(kit.sphere("RodBall", 0.018, (cx + s * (w / 2 + 0.36), rod_y, WALL_Z + 0.07), mats["brass"],
                                12, 6))
        # 窗帘：几片竖着的圆柱拼出布褶，下摆收窄被系在窗边
        for k in range(4):
            x = cx + s * (w / 2 + 0.06 + k * 0.055)
            parts.append(kit.cylinder("Curtain", 0.034, rod_y - (cy - h / 2 - 0.12), (x, (rod_y + cy - h / 2 - 0.12) / 2,
                                      WALL_Z + 0.06), "y", mats["curtain"], 8, radius_top=0.04))
        parts.append(kit.box("TieBack", (0.26, 0.035, 0.1), (cx + s * (w / 2 + 0.14), cy - 0.12, WALL_Z + 0.07),
                             mats["brass"], bevel=0.01))
    return finish_join(parts, "Window")



def build_shelf(mats):
    """构建木制矮柜，隔层收纳桌游盒，顶面叠放几本薄册。
    @keyword-en board-game-shelf, storage-cabinet
    @keyword-cn 桌游柜, 木制矮柜
    """
    x, z = 1.56, WALL_Z + 0.20
    parts = [
        kit.box("ShelfTop", (0.94, 0.05, 0.37), (x, 0.30, z), mats["rail"], bevel=0.009),
        kit.box("ShelfBottom", (0.89, 0.05, 0.34), (x, -0.66, z), mats["rail"], bevel=0.008),
        kit.box("ShelfMiddle", (0.89, 0.04, 0.34), (x, -0.20, z), mats["rail"], bevel=0.008),
        kit.box("ShelfBack", (0.89, 0.92, 0.025), (x, -0.17, z - 0.16), mats["rail"]),
    ]
    for side in (-1, 1):
        parts.append(kit.box("ShelfSide", (0.042, 1.02, 0.35), (x + side * 0.43, -0.22, z), mats["rail"], bevel=0.008))
    for part in parts:
        kit.apply_all(part)
        kit.box_uv(part, 0.53)
    for i, color in enumerate(("toy_blue", "wainscot", "toy_red", "toy_yellow", "paint_white")):
        bx = x - 0.33 + i * 0.113
        height = 0.24 + (i % 3) * 0.043
        parts.append(kit.box("GameBox", (0.09, height, 0.25), (bx, -0.18 + height / 2, z), mats[color], bevel=0.007))
        parts.append(kit.box("SpineMark", (0.049, 0.034, 0.005), (bx, -0.23 + height, z + 0.127), mats["paint_white"]))
    for i, color in enumerate(("toy_blue", "toy_red", "paint_white")):
        parts.append(kit.box("FlatBox", (0.34 - i * 0.03, 0.06, 0.23),
                             (x + 0.12, -0.603 + i * 0.06, z), mats[color], bevel=0.008))
    for i, color in enumerate(("toy_blue", "paint_white")):
        parts.append(kit.box("Booklet", (0.29, 0.036, 0.20), (x - 0.18, 0.343 + i * 0.037, z),
                             mats[color], rot=(0, i * 0.16, 0), bevel=0.006))
    return finish_join(parts, "Shelf")


def build_plant(mats):
    """构建阳光窗边的陶盆与宽叶植物。
    @keyword-en potted-plant, window-greenery
    @keyword-cn 窗边绿植, 陶盆
    """
    x, z = -1.9, -2.17
    parts = [kit.lathe("Pot", [(0.16, 0), (0.16, 0.04), (0.21, 0.35), (0.22, 0.38),
                              (0.195, 0.38), (0.183, 0.33)], (x, -0.75, z), "y", mats["toy_red"], 18),
             kit.cylinder("Soil", 0.18, 0.02, (x, -0.417, z), "y", mats["black"], 18)]
    for i, (dx, dy, dz) in enumerate(((-0.20, 0.09, 0.06), (0.16, 0.19, 0.1), (-0.13, 0.30, -0.04),
                                      (0.17, 0.39, -0.09), (0.01, 0.49, 0.07), (0.02, 0.18, 0.19))):
        start = (x, -0.40, z)
        end = (x + dx, dy, z + dz)
        add_beam(parts, "Stem", start, end, 0.009, mats["wainscot"], 7)
        leaf = kit.sphere("Leaf", 0.14, end, mats["wainscot" if i % 2 else "leaf_green"], 12, 7,
                          scale=(0.55, 1.0, 0.13))
        leaf.rotation_euler = Vector((0, 0, 1)).rotation_difference(kit.g(Vector((dx, 0.15, dz))).normalized()).to_euler()
        parts.append(leaf)
    return finish_join(parts, "Plant")


def build_clock(mats):
    """左墙上的圆挂钟（朝 +x）：灰蓝外圈、白色表盘、十二个刻度点和两根指针。
    @keyword-en wall-clock, clock-face
    @keyword-cn 挂钟, 表盘
    """
    cx, cy, cz = -2.72, 1.25, -1.15
    parts = [kit.cylinder("ClockFace", 0.17, 0.03, (cx, cy, cz), "x", mats["paint_white"], 24),
             add_torus("ClockRim", 0.175, 0.025, (cx + 0.01, cy, cz), "x", mats["toy_blue"], 24, 6)]
    for k in range(12):
        a = k * math.pi / 6
        parts.append(kit.sphere("Tick", 0.01 if k % 3 else 0.015, (cx + 0.018, cy + math.cos(a) * 0.13,
                                                                    cz + math.sin(a) * 0.13), mats["black"], 6, 3))
    parts.append(kit.box("HourHand", (0.008, 0.08, 0.018), (cx + 0.022, cy + 0.035, cz - 0.02), mats["black"],
                         rot=(-0.5, 0, 0)))
    parts.append(kit.box("MinuteHand", (0.008, 0.12, 0.014), (cx + 0.026, cy + 0.04, cz + 0.035), mats["toy_red"],
                         rot=(0.9, 0, 0)))
    parts.append(kit.sphere("ClockPin", 0.014, (cx + 0.03, cy, cz), mats["toy_yellow"], 8, 4))
    return finish_join(parts, "Clock")


def build_rug(mats):
    """桌子底下的圆地毯，灰蓝面料配一圈浅边。
    @keyword-en round-rug, concentric-rings
    @keyword-cn 圆地毯, 同心圆
    """
    parts = []
    for k, (radius, color) in enumerate(((1.75, "toy_blue"), (1.69, "paint_white"), (1.66, "toy_blue"))):
        parts.append(kit.cylinder("RugRing", radius, 0.004, (0, -0.748 + k * 0.0015, -0.1), "y", mats[color], 40))
    return finish_join(parts, "Rug")


def build_room(mats):
    """汇总日光桌游室全部顶层逻辑节点并统一设置世界原点。
    @keyword-en build-room, room-assembly
    @keyword-cn 构建房间, 房间装配
    """
    floor, walls, wainscot, ceiling = build_floor_walls(mats)
    return [floor, walls, wainscot, ceiling, build_rug(mats), build_window(mats),
            build_shelf(mats), make_poster(mats), build_plant(mats), build_clock(mats)]


def render_all_previews(table, lamp, room_objects):
    """从玩家、桌面、房间全景和桌游柜机位渲染检查图。
    @keyword-en preview-angles, scene-review
    @keyword-cn 预览角度, 场景检查
    """
    all_objects = [table, lamp, *room_objects]
    kit.render_preview("room/player_view.png", direction=(0, 0.20, 1.8), target=(0, 0.65, -0.42),
                       distance=1.72, fov=84, resolution=(960, 640), objs=all_objects)
    kit.render_preview("room/table_closeup.png", direction=(1.25, 1.15, 1.4), target=(0, -0.10, -0.05),
                       distance=2.45, fov=48, resolution=(800, 600), objs=[table])
    ceiling = next(obj for obj in room_objects if obj.name == "Ceiling")
    ceiling.hide_render = True
    kit.render_preview("room/room_overview.png", direction=(2.0, 1.6, 4.0), target=(0, 0.48, -0.25),
                       distance=4.0, fov=62, resolution=(960, 640), objs=all_objects)
    ceiling.hide_render = False
    kit.render_preview("room/shelf.png", direction=(-0.4, 0.25, 1.0), target=(1.7, 0.1, -2.45),
                       distance=1.9, fov=48, resolution=(800, 640), objs=room_objects)


def main():
    """重置场景，构建、导出模型，打印预算并渲染预览。
    @keyword-en build-entry, export-assets
    @keyword-cn 构建入口, 导出资产
    """
    kit.reset_scene()
    mats = create_materials()
    table = build_table(mats)
    lamp, bulb = build_lamp(mats)
    room_objects = build_room(mats)
    kit.export_glb([table], "table.glb")
    kit.export_glb([lamp], "lamp.glb")
    kit.export_glb(room_objects, "room.glb")
    print("BUDGET table", kit.triangle_count([table]), "/ 3500")
    print("BUDGET lamp", kit.triangle_count([lamp, bulb]), "/ 1200")
    print("BUDGET room total", kit.triangle_count(room_objects))
    render_all_previews(table, lamp, room_objects)


if __name__ == "__main__":
    main()
