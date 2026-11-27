"""构建《熊罗斯转盘》的赌桌、吊灯和暖色书房。

书房照待机页（``art/wait_screen.png``）布置：深色木护墙板配墨绿暗纹墙纸，后墙左边一扇大窗挂墨绿丝绒窗帘，
窗下矮柜上摆着浑天仪和几摞书；右边和右墙是到顶的书柜，书架上有国际象棋、棋盘和宝箱；
椅子后面挂一幅金框油画，两盏蒂凡尼吊灯，书柜顶和窗帘杆上垂下常春藤。
输出 ``art/models/table.glb``、``lamp.glb``、``room.glb``，并把检查图写到 ``art/source/previews/room/``。
运行方式：``blender -b --factory-startup --python art/blender/build_room.py``。
"""

import math
import os
import random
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
#: 左右两面墙内表面的 x（右墙是 +SIDE_X）
#: @keyword-en side-walls, art
#: @keyword-cn 侧墙位置, 美术资源
SIDE_X = 2.75
#: 地板表面的高度
#: @keyword-en floor-height, art
#: @keyword-cn 地板高度, 美术资源
FLOOR_Y = -0.75
# 窗户中心和窗洞尺寸（scripts/table_scene.gd 的 WINDOW_LIGHT_POS 对着它打一盏日光）
#: 窗户在后墙平面的中心位置
#: @keyword-en window-center, art
#: @keyword-cn 窗户中心, 美术资源
WINDOW_CENTER = (-1.5, 1.0)
#: 窗洞的宽度与高度
#: @keyword-en window-size, art
#: @keyword-cn 窗户尺寸, 美术资源
WINDOW_SIZE = (1.1, 1.4)
# 两盏蒂凡尼吊灯灯罩的中心，scripts/table_scene.gd 的 TIFFANY_LIGHTS 在这里各放一盏暖光
#: 两盏蒂凡尼吊灯的位置
#: @keyword-en tiffany-lamps, art
#: @keyword-cn 蒂凡尼吊灯位置, 美术资源
TIFFANY = ((-1.45, 1.36, -1.95), (1.45, 1.36, -1.95))
#: 书脊的几种颜色（材质名）
#: @keyword-en book-colors, art
#: @keyword-cn 书脊颜色, 美术资源
BOOK_COLORS = ("book_red", "book_green", "book_brown", "book_navy", "book_cream", "book_red", "book_brown")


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
        "lamp_inner": ("#fff0d0", 0.6, 0.0, None, None),
        "bulb": ("#fff2c8", 0.3, 0.0, "#ffd88a", None),
        "tiffany": ("#ffffff", 0.3, 0.0, "#e0a050", "tiffany.png"),
        "planks": ("#8a6a52", 0.7, 0.0, None, "planks.png"),
        "ceiling": ("#4a3226", 0.8, 0.0, None, "wood.png"),
        "wood_dark": ("#6e4a36", 0.55, 0.0, None, "wood.png"),
        "damask": ("#ffffff", 0.9, 0.0, None, "damask.png"),
        "velvet": ("#2b4a36", 0.95, 0.0, None, None),
        "sky": ("#ffffff", 1.0, 0.0, "#ffffff", "sky.png"),
        "poster": ("#ffffff", 0.7, 0.0, None, "poster.png"),
        "book_red": ("#7a2a22", 0.6, 0.0, None, None),
        "book_green": ("#2f5a3c", 0.6, 0.0, None, None),
        "book_brown": ("#6b4528", 0.6, 0.0, None, None),
        "book_navy": ("#2b3550", 0.6, 0.0, None, None),
        "book_cream": ("#c9b48a", 0.7, 0.0, None, None),
        "ivy": ("#4f7a35", 0.6, 0.0, None, None),
        "chess": ("#ffffff", 0.4, 0.0, None, "chess.png"),
        "chess_white": ("#e9dcc0", 0.4, 0.0, None, None),
        "chess_black": ("#2a1d16", 0.35, 0.0, None, None),
        "rug_red": ("#7c2b24", 0.95, 0.0, None, None),
        "pot": ("#a4553a", 0.6, 0.0, None, None),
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


def build_tiffany(mats, name, center, radius):
    """一盏蒂凡尼吊灯：彩色玻璃圆顶灯罩、黄铜底边和一圈流苏、里面的灯泡，链子一直挂到天花板。
    灯罩下沿的中心在 center，radius 是下沿半径。返回 (灯, 灯泡)。
    @keyword-en tiffany-lamp, stained-glass-shade
    @keyword-cn 蒂凡尼吊灯, 彩色玻璃灯罩
    """
    cx, cy, cz = center
    r = radius
    dome = [(r, 0.0), (r * 0.99, 0.04 * r / 0.25), (r * 0.93, 0.10 * r / 0.25), (r * 0.80, 0.17 * r / 0.25),
            (r * 0.60, 0.225 * r / 0.25), (r * 0.36, 0.26 * r / 0.25), (r * 0.16, 0.275 * r / 0.25),
            (r * 0.12, 0.28 * r / 0.25)]
    inner = [(x * 0.95, y - 0.008) for x, y in dome]
    parts = [kit.lathe(name + "Shade", dome, (cx, cy, cz), "y", mats["tiffany"], 28),
             kit.lathe(name + "Inner", list(reversed(inner)), (cx, cy, cz), "y", mats["lamp_inner"], 28),
             add_torus(name + "Rim", r + 0.004, 0.009, (cx, cy, cz), "y", mats["brass"], 28, 5),
             add_torus(name + "Crown", r * 0.13, 0.008, (cx, cy + 0.28 * r / 0.25, cz), "y", mats["brass"], 14, 4)]
    top = cy + 0.28 * r / 0.25
    parts.append(kit.cylinder(name + "Finial", 0.018, 0.06, (cx, top + 0.03, cz), "y", mats["brass"], 10))
    parts.append(kit.cylinder(name + "Chain", 0.006, 2.45 - top - 0.06, (cx, (2.45 + top + 0.06) / 2, cz), "y",
                              mats["brass"], 6))
    parts.append(kit.cylinder(name + "Canopy", 0.06, 0.04, (cx, 2.43, cz), "y", mats["brass"], 14, radius_top=0.035))
    # 下沿一圈小流苏
    for k in range(32):
        a = 2.0 * math.pi * k / 32
        parts.append(kit.cylinder(name + "Fringe", 0.0045, 0.035, (cx + math.cos(a) * r, cy - 0.02, cz + math.sin(a) * r),
                                  "y", mats["brass" if k % 2 else "tiffany"], 5))
    lamp = finish_join(parts, name, (cx, cy, cz))
    bulb = kit.sphere(name + "Bulb", 0.045, (cx, cy + 0.06, cz), mats["bulb"], 12, 6, scale=(1, 1.2, 1))
    kit.set_origin(bulb, (cx, cy + 0.06, cz))
    kit.parent(bulb, lamp)
    return lamp, bulb


def build_lamp(mats):
    """构建赌桌正上方的蒂凡尼吊灯（单独导出，游戏里绕挂点摆动）和独立灯泡子节点。
    @keyword-en build-lamp, pendant-lamp
    @keyword-cn 构建吊灯, 吊灯灯罩
    """
    lamp, bulb = build_tiffany(mats, "Lamp", (0, 1.39, -0.25), 0.31)
    lamp.name = "Lamp"
    kit.set_origin(lamp, (0, 1.5, -0.25))
    bulb.name = "Bulb"
    return lamp, bulb


def make_poster(mats, center=(0.0, 1.45), size=(0.9, 0.56)):
    """椅子后面墙上的金框油画：暖金色天空下的墨绿山丘。
    @keyword-en oil-painting, gilded-frame
    @keyword-cn 金框油画, 镀金画框
    """
    (cx, cy), (w, h) = center, size
    z = WALL_Z + 0.04
    parts = [flat_face("Canvas", [(cx - w / 2, cy - h / 2, z), (cx + w / 2, cy - h / 2, z),
                                  (cx + w / 2, cy + h / 2, z), (cx - w / 2, cy + h / 2, z)],
                       mats["poster"], ((0, 0), (1, 0), (1, 1), (0, 1)))]
    for width, depth, mat in ((0.085, 0.05, "brass"), (0.03, 0.06, "wood_dark")):
        b = width
        for name, size_, at in (
            ("FrameTop", (w + 2 * b, b, depth), (cx, cy + h / 2 + b / 2, z - 0.02 + depth / 2)),
            ("FrameBottom", (w + 2 * b, b, depth), (cx, cy - h / 2 - b / 2, z - 0.02 + depth / 2)),
            ("FrameLeft", (b, h, depth), (cx - w / 2 - b / 2, cy, z - 0.02 + depth / 2)),
            ("FrameRight", (b, h, depth), (cx + w / 2 + b / 2, cy, z - 0.02 + depth / 2)),
        ):
            parts.append(wood_uv(kit.box(name, size_, at, mats[mat], bevel=0.008)))
        w, h = w + 2 * b, h + 2 * b
    return finish_join(parts, "Poster")


def build_floor_walls(mats):
    """构建深色木地板、墨绿暗纹墙纸、深色木护墙板（带竖向分格、腰线、踢脚和顶线）和木天花板。
    @keyword-en room-shell, wainscot-walls
    @keyword-cn 房间外壳, 护墙板
    """
    floor = kit.box("Floor", (5.6, 0.10, 6.7), (0, FLOOR_Y - 0.05, 0.65), mats["planks"])
    kit.apply_all(floor)
    kit.box_uv(floor, 1.2)
    kit.set_origin(floor, (0, 0, 0))

    paper = [
        kit.box("BackWall", (5.6, 3.2, 0.10), (0, 0.85, WALL_Z - 0.05), mats["damask"]),
        kit.box("LeftWall", (0.10, 3.2, 6.7), (-SIDE_X - 0.05, 0.85, 0.65), mats["damask"]),
        kit.box("RightWall", (0.10, 3.2, 6.7), (SIDE_X + 0.05, 0.85, 0.65), mats["damask"]),
    ]
    walls = finish_join(paper, "Walls", uv_groups={"damask": 0.55})
    top_y, rail_y = 2.45, 0.32
    panel_h = rail_y - FLOOR_Y
    trim = [
        kit.box("BackPanel", (5.5, panel_h, 0.03), (0, FLOOR_Y + panel_h / 2, WALL_Z + 0.015), mats["wood_dark"]),
        kit.box("LeftPanel", (0.03, panel_h, 6.6), (-SIDE_X + 0.015, FLOOR_Y + panel_h / 2, 0.65), mats["wood_dark"]),
        kit.box("RightPanel", (0.03, panel_h, 6.6), (SIDE_X - 0.015, FLOOR_Y + panel_h / 2, 0.65), mats["wood_dark"]),
    ]
    for name, size, center in (
        ("BackRail", (5.5, 0.06, 0.05), (0, rail_y, WALL_Z + 0.025)),
        ("LeftRail", (0.05, 0.06, 6.6), (-SIDE_X + 0.025, rail_y, 0.65)),
        ("RightRail", (0.05, 0.06, 6.6), (SIDE_X - 0.025, rail_y, 0.65)),
        ("BackSkirt", (5.5, 0.12, 0.045), (0, FLOOR_Y + 0.06, WALL_Z + 0.022)),
        ("LeftSkirt", (0.045, 0.12, 6.6), (-SIDE_X + 0.022, FLOOR_Y + 0.06, 0.65)),
        ("RightSkirt", (0.045, 0.12, 6.6), (SIDE_X - 0.022, FLOOR_Y + 0.06, 0.65)),
        ("BackCrown", (5.5, 0.14, 0.07), (0, top_y - 0.07, WALL_Z + 0.035)),
        ("LeftCrown", (0.07, 0.14, 6.6), (-SIDE_X + 0.035, top_y - 0.07, 0.65)),
        ("RightCrown", (0.07, 0.14, 6.6), (SIDE_X - 0.035, top_y - 0.07, 0.65)),
    ):
        trim.append(kit.box(name, size, center, mats["wood_dark"], bevel=0.01))
    # 护墙板上一格一格的竖档
    for k in range(-4, 5):
        trim.append(kit.box("Stile", (0.06, panel_h - 0.12, 0.05), (k * 0.6, FLOOR_Y + panel_h / 2, WALL_Z + 0.03),
                            mats["wood_dark"], bevel=0.008))
    for z in (-2.05, -1.45, -0.85, -0.25):
        for s in (-1, 1):
            trim.append(kit.box("Stile", (0.05, panel_h - 0.12, 0.06), (s * (SIDE_X - 0.03), FLOOR_Y + panel_h / 2, z),
                                mats["wood_dark"], bevel=0.008))
    wainscot = finish_join(trim, "Wainscot", uv_groups={"wood_dark": 0.5})
    ceiling = kit.box("Ceiling", (5.6, 0.10, 6.7), (0, 2.50, 0.65), mats["ceiling"])
    kit.apply_all(ceiling)
    kit.box_uv(ceiling, 0.8)
    kit.set_origin(ceiling, (0, 0, 0))
    return floor, walls, wainscot, ceiling


def build_window(mats):
    """后墙左边的大窗：窗外是阳光下的树林和远处的尖塔，深色木窗框分成三列四行；
    两边垂着墨绿丝绒窗帘，用黄铜流苏绳束在窗边，顶上一条丝绒帷幔和黄铜窗帘杆。
    @keyword-en daylight-window, velvet-curtains
    @keyword-cn 窗户, 丝绒窗帘
    """
    (cx, cy), (w, h) = WINDOW_CENTER, WINDOW_SIZE
    z = WALL_Z + 0.004
    parts = [flat_face("View", [(cx - w / 2, cy - h / 2, z), (cx + w / 2, cy - h / 2, z),
                                (cx + w / 2, cy + h / 2, z), (cx - w / 2, cy + h / 2, z)],
                       mats["sky"], ((0, 0), (1, 0), (1, 1), (0, 1)))]
    f = 0.07
    frame = [("FrameTop", (w + 2 * f, f, 0.08), (cx, cy + h / 2 + f / 2, WALL_Z + 0.04)),
             ("FrameBottom", (w + 2 * f, f, 0.08), (cx, cy - h / 2 - f / 2, WALL_Z + 0.04)),
             ("FrameLeft", (f, h, 0.08), (cx - w / 2 - f / 2, cy, WALL_Z + 0.04)),
             ("FrameRight", (f, h, 0.08), (cx + w / 2 + f / 2, cy, WALL_Z + 0.04)),
             ("Sill", (w + 0.3, 0.05, 0.18), (cx, cy - h / 2 - f - 0.025, WALL_Z + 0.09))]
    for k in (1, 2):
        frame.append(("MullionV", (0.032, h, 0.04), (cx - w / 2 + w * k / 3, cy, WALL_Z + 0.02)))
    for k in (1, 2, 3):
        frame.append(("MullionH", (w, 0.032, 0.04), (cx, cy - h / 2 + h * k / 4, WALL_Z + 0.02)))
    for name, size, center in frame:
        parts.append(wood_uv(kit.box(name, size, center, mats["wood_dark"], bevel=0.008)))

    rod_y, rod_z = cy + h / 2 + 0.22, WALL_Z + 0.16
    span = w / 2 + 0.55
    parts.append(kit.cylinder("CurtainRod", 0.016, 2 * span + 0.1, (cx, rod_y, rod_z), "x", mats["brass"], 12))
    parts.append(kit.box("Valance", (2 * span + 0.05, 0.2, 0.08), (cx, rod_y - 0.02, rod_z + 0.05), mats["velvet"],
                         bevel=0.02))
    parts.append(kit.box("ValanceTrim", (2 * span + 0.06, 0.025, 0.09), (cx, rod_y - 0.115, rod_z + 0.05), mats["brass"]))
    bottom_y, tie_y = 0.14, cy - 0.25
    for s in (-1, 1):
        parts.append(kit.sphere("RodFinial", 0.03, (cx + s * (span + 0.06), rod_y, rod_z), mats["brass"], 12, 6))
        # 每边六道布褶：上端沿着杆铺开，在流苏绳处收拢，下摆再散开一点
        for k in range(6):
            top = (cx + s * (w / 2 + 0.02 + k * 0.085), rod_y - 0.06, rod_z - 0.02 + (k % 2) * 0.03)
            tie = (cx + s * (w / 2 + 0.16 + k * 0.03), tie_y, rod_z + 0.02 + (k % 2) * 0.02)
            low = (cx + s * (w / 2 + 0.08 + k * 0.07), bottom_y, rod_z - 0.01 + (k % 2) * 0.03)
            for a, b, r0, r1 in ((top, tie, 0.05, 0.03), (tie, low, 0.03, 0.055)):
                piece = kit.cylinder("Curtain", r0, (Vector(b) - Vector(a)).length, tuple((Vector(a) + Vector(b)) / 2),
                                     Vector(b) - Vector(a), mats["velvet"], 10, radius_top=r1)
                parts.append(piece)
            parts.append(kit.sphere("CurtainTie", 0.03, tie, mats["velvet"], 8, 4))
        tx = cx + s * (w / 2 + 0.26)
        parts.append(add_torus("TieRope", 0.13, 0.012, (tx, tie_y, rod_z + 0.03), "y", mats["brass"], 18, 5))
        parts.append(kit.cylinder("TasselCord", 0.006, 0.14, (tx + s * 0.12, tie_y - 0.07, rod_z + 0.12), "y",
                                  mats["brass"], 6))
        parts.append(kit.cylinder("Tassel", 0.035, 0.12, (tx + s * 0.12, tie_y - 0.19, rod_z + 0.12), "y", mats["brass"],
                                  10, radius_top=0.012))
    return finish_join(parts, "Window")


def build_cabinet(mats):
    """窗下的深色木矮柜：两排六个抽屉带黄铜拉手，柜顶左边几摞书、中间一排立着的书，右边是黄铜浑天仪。
    @keyword-en window-cabinet, armillary-sphere
    @keyword-cn 窗下矮柜, 浑天仪
    """
    x0, x1, top, depth = -2.6, -0.66, 0.06, 0.44
    z = WALL_Z + depth / 2
    cx, w = (x0 + x1) / 2, x1 - x0
    parts = [kit.box("CabinetBody", (w, top - FLOOR_Y - 0.03, depth), (cx, (top + FLOOR_Y) / 2, z), mats["wood_dark"]),
             kit.box("CabinetTop", (w + 0.06, 0.04, depth + 0.05), (cx, top, z + 0.02), mats["wood_dark"], bevel=0.01),
             kit.box("CabinetPlinth", (w + 0.03, 0.08, depth + 0.02), (cx, FLOOR_Y + 0.04, z + 0.01), mats["wood_dark"],
                     bevel=0.006)]
    dw = (w - 0.08) / 3
    for row, (ry, rh) in enumerate(((-0.12, 0.27), (-0.47, 0.33))):
        for col in range(3):
            dx = x0 + 0.04 + dw * (col + 0.5)
            parts.append(kit.box("Drawer", (dw - 0.04, rh, 0.025), (dx, ry, z + depth / 2 + 0.012), mats["wood_dark"],
                                 bevel=0.008))
            parts.append(kit.sphere("Knob", 0.018, (dx, ry, z + depth / 2 + 0.035), mats["brass"], 10, 5))
    rng = random.Random(4)
    # 左边两摞平放的书
    for sx, count in ((-2.38, 4), (-2.02, 3)):
        y = top + 0.02
        for k in range(count):
            th = rng.uniform(0.035, 0.06)
            parts.append(kit.box("StackBook", (rng.uniform(0.24, 0.3), th, rng.uniform(0.17, 0.21)),
                                 (sx + rng.uniform(-0.02, 0.02), y + th / 2, z + rng.uniform(-0.03, 0.03)),
                                 mats[rng.choice(BOOK_COLORS)], rot=(0, rng.uniform(-0.25, 0.25), 0), bevel=0.004))
            y += th
    # 中间一排立着的书，两头黄铜书立
    bx = -1.78
    parts.append(kit.box("Bookend", (0.02, 0.18, 0.14), (bx - 0.02, top + 0.11, z), mats["brass"], bevel=0.004))
    for k in range(9):
        bw, bh = rng.uniform(0.035, 0.05), rng.uniform(0.2, 0.27)
        parts.append(kit.box("Book", (bw, bh, 0.17), (bx + bw / 2, top + 0.02 + bh / 2, z), mats[rng.choice(BOOK_COLORS)],
                             bevel=0.003))
        bx += bw + 0.003
    parts.append(kit.box("Bookend", (0.02, 0.18, 0.14), (bx + 0.012, top + 0.11, z), mats["brass"], bevel=0.004))
    # 浑天仪：底座、立柱、三个交错的黄铜环、中间一个小球
    ax, ay, az, r = -0.98, top + 0.02, z, 0.14
    parts.append(kit.lathe("SphereStand", [(0.09, 0.0), (0.09, 0.02), (0.05, 0.035), (0.022, 0.05), (0.018, 0.12),
                                           (0.03, 0.14)], (ax, ay, az), "y", mats["brass"], 18))
    cy = ay + 0.14 + r
    for name, axis in (("RingA", "y"), ("RingB", (1, 0, 0)), ("RingC", (0.6, 0.6, 0.5))):
        parts.append(add_torus(name, r, 0.007, (ax, cy, az), axis, mats["brass"], 32, 5))
    parts.append(add_torus("Meridian", r + 0.012, 0.009, (ax, cy, az), (0, 0, 1), mats["brass"], 32, 5))
    parts.append(kit.sphere("Core", 0.035, (ax, cy, az), mats["book_navy"], 12, 6))
    parts.append(add_beam([], "Axis", (ax - 0.05, cy - r - 0.02, az), (ax + 0.05, cy + r + 0.02, az), 0.005,
                          mats["brass"], 6))
    return finish_join(parts, "Cabinet", uv_groups={"wood_dark": 0.5})


def wood_uv(obj, size=0.45):
    """给一块木件单独做盒式 UV（合并前做，免得把画布、窗景、棋盘这些自带 UV 的面一起覆盖掉）。
    @keyword-en wood-uv, per-part-uv
    @keyword-cn 木件UV, 单件投影
    """
    kit.box_uv(obj, size)
    return obj


def bookcase_box(parts, frame, name, u, v, w, mat, rot=0.0, bevel=0.0):
    """在书柜自己的坐标里放一个盒子：u 沿着书柜、v 向上、w 朝屋里，各给 (起, 止)。rot 是绕朝外方向的倾斜角。
    frame = (原点, 沿书柜方向, 朝外方向)，两个方向都是 Godot 世界坐标轴。
    @keyword-en bookcase-box, local-frame
    @keyword-cn 书柜盒子, 书柜坐标
    """
    origin, along, out = frame
    up = Vector((0, 1, 0))
    corners = [Vector(origin) + Vector(along) * a + up * b + Vector(out) * c for a in u for b in v for c in w]
    lo = Vector((min(p.x for p in corners), min(p.y for p in corners), min(p.z for p in corners)))
    hi = Vector((max(p.x for p in corners), max(p.y for p in corners), max(p.z for p in corners)))
    euler = (0, 0, rot) if abs(out[2]) > 0.5 else (rot, 0, 0)
    obj = kit.box(name, tuple(hi - lo), tuple((lo + hi) / 2), mat, rot=euler, bevel=bevel)
    if mat.name == "wood_dark":
        wood_uv(obj)
    parts.append(obj)
    return obj


def fill_books(parts, frame, rng, mats, u0, u1, v0, v1, depth):
    """在书柜一格里从左到右塞满书：宽窄、高矮、颜色随机，偶尔空一点，大半的书脊上有两道金色烫印。
    @keyword-en fill-books, shelf-books
    @keyword-cn 摆满书, 书格
    """
    u = u0 + 0.01
    room = v1 - v0
    while u < u1 - 0.03:
        if rng.random() < 0.05:
            u += rng.uniform(0.03, 0.07)
            continue
        bw = rng.uniform(0.028, 0.058)
        bh = room * rng.uniform(0.62, 0.9)
        bd = depth * rng.uniform(0.72, 0.92)
        if u + bw > u1 - 0.008:
            break
        lean = 0.0
        if u + bw + 0.09 > u1 and rng.random() < 0.6:
            lean = rng.choice((-1, 1)) * rng.uniform(0.08, 0.16)
        mat = mats[rng.choice(BOOK_COLORS)]
        bookcase_box(parts, frame, "Book", (u, u + bw), (v0, v0 + bh), (0.02, 0.02 + bd), mat, lean, 0.003)
        if rng.random() < 0.6 and not lean:
            for t in (0.14, 0.84):
                bookcase_box(parts, frame, "BookBand", (u + bw * 0.08, u + bw * 0.92),
                             (v0 + bh * t - 0.006, v0 + bh * t + 0.006), (0.02 + bd, 0.024 + bd), mats["brass"])
        u += bw + 0.002


def bookcase(parts, frame, rng, mats, length, depth, bays, shelves, specials=None):
    """一整面到顶的书柜：背板、两侧和分隔板、一层层隔板、顶上的檐口和底座，每格摆满书。
    specials 里列出的格子（(第几列, 第几层)）不放书，留给调用方摆别的东西。
    @keyword-en bookcase, library-shelves
    @keyword-cn 书柜, 整面书墙
    """
    wood = mats["wood_dark"]
    top = shelves[-1]
    bookcase_box(parts, frame, "CaseBack", (0, length), (0, top), (0, 0.02), wood)
    edges = [length * k / bays for k in range(bays + 1)]
    for k, e in enumerate(edges):
        t = 0.04
        bookcase_box(parts, frame, "CaseSide", (max(0.0, e - t / 2), min(length, e + t / 2)), (0, top), (0, depth), wood,
                     bevel=0.006)
    for y in shelves[:-1]:
        bookcase_box(parts, frame, "Shelf", (0, length), (y - 0.03, y), (0.02, depth), wood, bevel=0.004)
    bookcase_box(parts, frame, "Cornice", (-0.03, length + 0.03), (top - 0.1, top), (0, depth + 0.05), wood, bevel=0.012)
    bookcase_box(parts, frame, "Plinth", (0, length), (0, shelves[0] - 0.03), (0.0, depth + 0.02), wood, bevel=0.006)
    specials = specials or {}
    for bay in range(bays):
        for row in range(len(shelves) - 2):
            if (bay, row) in specials:
                continue
            fill_books(parts, frame, rng, mats, edges[bay] + 0.02, edges[bay + 1] - 0.02, shelves[row],
                       shelves[row + 1] - 0.05, depth - 0.04)


def chess_piece(parts, name, at, mat, kind):
    """一枚车削出来的国际象棋棋子：pawn、rook、king 三种轮廓。
    @keyword-en chess-piece, lathe-piece
    @keyword-cn 国际象棋子, 车削棋子
    """
    profiles = {
        "pawn": [(0.02, 0), (0.02, 0.008), (0.012, 0.016), (0.008, 0.032), (0.012, 0.036), (0.013, 0.046),
                 (0.009, 0.055), (0.0, 0.058)],
        "rook": [(0.022, 0), (0.022, 0.009), (0.013, 0.018), (0.011, 0.05), (0.017, 0.054), (0.017, 0.068),
                 (0.0, 0.068)],
        "king": [(0.024, 0), (0.024, 0.01), (0.014, 0.02), (0.009, 0.07), (0.016, 0.075), (0.011, 0.088),
                 (0.004, 0.096), (0.004, 0.108), (0.0, 0.108)],
    }
    parts.append(kit.lathe(name, profiles[kind], at, "y", mat, 14))
    if kind == "king":
        parts.append(kit.box(name + "Cross", (0.028, 0.006, 0.006), (at[0], at[1] + 0.112, at[2]), mat))


def build_bookcases(mats):
    """后墙右边和右墙上到顶的书柜，摆满彩色皮面书；后墙那面的格子里还有一块斜靠的棋盘、一排国际象棋和一只宝箱。
    @keyword-en library-wall, bookcases
    @keyword-cn 书墙, 书柜组
    """
    rng = random.Random(11)
    parts = []
    shelves = [FLOOR_Y + 0.1, -0.27, 0.13, 0.53, 0.93, 1.33, 1.73, 2.13, 2.45]
    depth = 0.36
    back = ((0.78, FLOOR_Y, WALL_Z), (1, 0, 0), (0, 0, 1))
    length = SIDE_X - 0.78
    specials = {(1, 4): "chessboard", (0, 3): "pieces", (2, 2): "chest"}
    bookcase(parts, back, rng, mats, length, depth, 3, [y - FLOOR_Y for y in shelves], specials)
    edges = [length * k / 3 for k in range(4)]
    # 棋盘：靠在格子后板上，正面贴棋盘贴图
    u0, u1 = edges[1], edges[2]
    mid = (u0 + u1) / 2 + 0.78
    v0 = shelves[4]
    board_w, board_h = 0.34, 0.34
    lean = 0.18
    bx, by, bz = mid, v0 + board_h / 2 * math.cos(lean) + 0.012, WALL_Z + 0.06 + board_h / 2 * math.sin(lean)
    parts.append(wood_uv(kit.box("BoardBack", (board_w + 0.03, board_h + 0.03, 0.02), (bx, by, bz - 0.012),
                                 mats["wood_dark"], rot=(-lean, 0, 0), bevel=0.004)))
    face = flat_face("ChessBoard", [(-board_w / 2, -board_h / 2, 0), (board_w / 2, -board_h / 2, 0),
                                     (board_w / 2, board_h / 2, 0), (-board_w / 2, board_h / 2, 0)],
                     mats["chess"], ((0, 0), (1, 0), (1, 1), (0, 1)))
    face.rotation_euler = kit._godot_euler((-lean, 0, 0))
    face.location = kit.g(bx, by, bz)
    parts.append(face)
    for k in range(5):
        bookcase_box(parts, back, "Book", (u1 - 0.03 - (k + 1) * 0.045, u1 - 0.03 - k * 0.045),
                     (v0 - FLOOR_Y, v0 - FLOOR_Y + rng.uniform(0.25, 0.32)), (0.02, 0.3), mats[rng.choice(BOOK_COLORS)],
                     bevel=0.003)
    # 一排国际象棋：白子在前、黑子在后
    v0 = shelves[3]
    xs = [0.78 + edges[0] + 0.1 + k * 0.07 for k in range(7)]
    kinds = ["rook", "pawn", "king", "pawn", "pawn", "rook", "pawn"]
    for k, (x, kind) in enumerate(zip(xs, kinds)):
        chess_piece(parts, "White", (x, v0, WALL_Z + 0.24), mats["chess_white"], kind)
        chess_piece(parts, "Black", (x + 0.03, v0, WALL_Z + 0.13), mats["chess_black"], kinds[-1 - k])
    # 宝箱：木箱身、半圆箱盖、黄铜包角和箍条、正面一把锁
    v0 = shelves[2]
    cx = 0.78 + (edges[2] + edges[3]) / 2
    cw, ch, cd = 0.42, 0.17, 0.25
    cz = WALL_Z + 0.04 + cd / 2
    parts.append(wood_uv(kit.box("ChestBody", (cw, ch, cd), (cx, v0 + ch / 2, cz), mats["wood_dark"], bevel=0.008), 0.3))
    parts.append(wood_uv(kit.cylinder("ChestLid", cd / 2, cw, (cx, v0 + ch, cz), "x", mats["wood_dark"], 16), 0.3))
    for dx in (-cw / 2 + 0.03, 0.0, cw / 2 - 0.03):
        parts.append(add_torus("ChestBand", cd / 2 + 0.004, 0.008, (cx + dx, v0 + ch, cz), "x", mats["brass"], 18, 4))
        parts.append(kit.box("ChestStrap", (0.03, ch, cd + 0.01), (cx + dx, v0 + ch / 2, cz), mats["brass"]))
    parts.append(kit.box("ChestLock", (0.05, 0.06, 0.02), (cx, v0 + ch - 0.02, cz + cd / 2 + 0.008), mats["brass"],
                         bevel=0.005))
    # 右墙上的书柜：朝 -x，沿 +z 排开
    side = ((SIDE_X, FLOOR_Y, WALL_Z + depth + 0.02), (0, 0, 1), (-1, 0, 0))
    bookcase(parts, side, rng, mats, 1.56, depth, 2, [y - FLOOR_Y for y in shelves])
    return finish_join(parts, "Bookcases")


def vine(parts, rng, mats, start, length, sway):
    """一根从 start 往下垂的常春藤：细茎左右摆着往下，两边交错长出心形小叶子。
    @keyword-en ivy-vine, hanging-leaves
    @keyword-cn 常春藤, 垂叶
    """
    points = []
    x, y, z = start
    steps = max(3, int(length / 0.055))
    phase = rng.uniform(0, math.pi * 2)
    for k in range(steps + 1):
        t = k / steps
        points.append((x + math.sin(phase + t * 5.0) * sway * t, y - length * t, z + math.cos(phase + t * 3.0) * 0.03 * t))
    for a, b in zip(points, points[1:]):
        add_beam(parts, "IvyStem", a, b, 0.004, mats["ivy"], 5)
    for k, p in enumerate(points[1:]):
        for side in (-1, 1):
            if rng.random() < 0.12:
                continue
            size = rng.uniform(0.045, 0.068) * (1.0 - 0.3 * k / len(points))
            at = (p[0] + side * size * 0.8, p[1] + rng.uniform(-0.02, 0.02), p[2] + rng.uniform(0.0, 0.04))
            leaf = kit.sphere("IvyLeaf", size, at, mats["ivy"], 8, 4, scale=(0.9, 0.8, 0.14))
            leaf.rotation_euler = kit._godot_euler((rng.uniform(-0.9, 0.3), rng.uniform(-0.6, 0.6), side * rng.uniform(0.3, 1.0)))
            parts.append(leaf)


def build_ivy(mats):
    """书柜顶上、窗帘杆两头和左上角垂下来的几串常春藤，每个垂挂点再堆一团叶子。
    @keyword-en ivy-clusters, greenery
    @keyword-cn 常春藤丛, 绿植
    """
    rng = random.Random(23)
    parts = []
    (cx, cy), (w, h) = WINDOW_CENTER, WINDOW_SIZE
    rod_y = cy + h / 2 + 0.22
    anchors = [((1.0, 2.36, WALL_Z + 0.4), 1.0), ((1.25, 2.36, WALL_Z + 0.42), 0.6), ((2.05, 2.36, WALL_Z + 0.41), 0.85),
               ((2.55, 2.36, WALL_Z + 0.42), 1.25), ((SIDE_X - 0.42, 2.36, -1.55), 1.1),
               ((cx - w / 2 - 0.5, rod_y, WALL_Z + 0.25), 1.15), ((cx - w / 2 - 0.2, rod_y, WALL_Z + 0.25), 0.55),
               ((cx + w / 2 + 0.45, rod_y, WALL_Z + 0.25), 0.7), ((-SIDE_X + 0.25, 2.3, -1.9), 1.3)]
    for start, length in anchors:
        vine(parts, rng, mats, start, length, 0.06)
        for _ in range(14):
            at = (start[0] + rng.uniform(-0.16, 0.16), start[1] + rng.uniform(-0.05, 0.06), start[2] + rng.uniform(-0.05, 0.08))
            leaf = kit.sphere("IvyLeaf", rng.uniform(0.04, 0.06), at, mats["ivy"], 8, 4, scale=(0.9, 0.8, 0.14))
            leaf.rotation_euler = kit._godot_euler((rng.uniform(-1.2, 0.2), rng.uniform(-1, 1), rng.uniform(-1, 1)))
            parts.append(leaf)
    return finish_join(parts, "Ivy")


def build_plant(mats):
    """左后墙角一盆高高的宽叶绿植（陶盆），叶子朝屋里伸展。
    @keyword-en potted-plant, corner-greenery
    @keyword-cn 墙角绿植, 陶盆
    """
    x, z = -2.3, -1.55
    rng = random.Random(9)
    parts = [kit.lathe("Pot", [(0.16, 0), (0.16, 0.04), (0.22, 0.36), (0.235, 0.39), (0.21, 0.39), (0.19, 0.34)],
                       (x, FLOOR_Y, z), "y", mats["pot"], 18),
             kit.cylinder("Soil", 0.19, 0.02, (x, FLOOR_Y + 0.35, z), "y", mats["black"], 18)]
    for k in range(11):
        a = k * 2.4
        reach = rng.uniform(0.12, 0.35)
        top_y = FLOOR_Y + 0.6 + k * 0.1
        end = (x + math.cos(a) * reach + 0.08, top_y, z + math.sin(a) * reach + 0.05)
        add_beam(parts, "Stem", (x, FLOOR_Y + 0.36, z), end, 0.01, mats["ivy"], 7)
        leaf = kit.sphere("Leaf", rng.uniform(0.11, 0.16), end, mats["ivy" if k % 3 else "book_green"], 12, 7,
                          scale=(0.6, 1.0, 0.12))
        leaf.rotation_euler = Vector((0, 0, 1)).rotation_difference(
            kit.g(Vector((math.cos(a), 0.6, math.sin(a)))).normalized()).to_euler()
        parts.append(leaf)
    return finish_join(parts, "Plant")


def build_rug(mats):
    """桌子底下的圆地毯：暗红底配一圈黄铜色花边。
    @keyword-en round-rug, concentric-rings
    @keyword-cn 圆地毯, 同心圆
    """
    parts = []
    for k, (radius, color) in enumerate(((1.75, "rug_red"), (1.66, "brass"), (1.6, "rug_red"))):
        parts.append(kit.cylinder("RugRing", radius, 0.004, (0, FLOOR_Y + 0.002 + k * 0.0015, -0.1), "y", mats[color], 40))
    return finish_join(parts, "Rug")


def build_room(mats):
    """汇总暖色书房全部顶层逻辑节点：地板墙面、窗户窗帘、矮柜、书柜、油画、两盏蒂凡尼吊灯、常春藤、绿植和地毯。
    @keyword-en build-room, room-assembly
    @keyword-cn 构建房间, 房间装配
    """
    floor, walls, wainscot, ceiling = build_floor_walls(mats)
    objects = [floor, walls, wainscot, ceiling, build_rug(mats), build_window(mats), build_cabinet(mats),
               build_bookcases(mats), make_poster(mats), build_plant(mats), build_ivy(mats)]
    for k, center in enumerate(TIFFANY):
        lamp, _ = build_tiffany(mats, "Tiffany%d" % (k + 1), center, 0.22)
        objects.append(lamp)
    return objects


def render_all_previews(table, lamp, room_objects):
    """从玩家、桌面、房间全景和书柜机位渲染检查图。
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
    kit.render_preview("room/shelf.png", direction=(-0.4, 0.25, 1.0), target=(1.7, 0.7, -2.45),
                       distance=2.4, fov=48, resolution=(800, 640), objs=room_objects)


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
    print("BUDGET lamp", kit.triangle_count([lamp, bulb]), "/ 4000")
    print("BUDGET room total", kit.triangle_count(room_objects))
    render_all_previews(table, lamp, room_objects)


if __name__ == "__main__":
    main()
