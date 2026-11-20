"""构建《枪毙·最后一发》的对手：坐在扶手椅上的浣熊庄家，导出 ``art/models/dealer.glb``。

马甲、铜胸针、卷袖和怀表用于三局的角色演出。
同时把玩家视角、头部特写和握拳爪子的检查图渲染到 ``art/source/previews/dealer/``。
运行方式：``blender -b --factory-startup --python art/blender/build_dealer.py``。
"""

import math
import os
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit

#: 熊头在场景中的基准中心
#: @keyword-en head-center, art
#: @keyword-cn 头部中心, 美术资源
HEAD_CENTER = Vector((0.0, 1.0, -1.2))
# 头是个椭球：半宽、半高、半深（头部局部坐标，放大前的设计尺寸）。
# 整个头（连同眼睛、帽子、头盔）建好后以 HEAD_CENTER 为中心放大 HEAD_SCALE 倍，大头更像玩偶；
# scripts/table_scene.gd 的 HEAD_RADII = 这里的 HEAD_RADII × HEAD_SCALE
#: 熊头放大前的椭球设计半径
#: @keyword-en head-radii, art
#: @keyword-cn 熊头半径, 美术资源
HEAD_RADII = (0.21, 0.19, 0.185)
#: 建成熊头及头部装扮的统一放大倍率
#: @keyword-en head-scale, art
#: @keyword-cn 大头倍率, 美术资源
HEAD_SCALE = 1.2
# 两只眼睛在脸上的位置（头部局部 x, y）
#: 两只眼睛在头部局部平面的坐标
#: @keyword-en eye-positions, art
#: @keyword-cn 眼睛位置, 美术资源
EYES = ((-0.075, 0.035), (0.075, 0.035))
# 鼻头下面那块浅色口鼻的椭球（头部局部中心、半径）
#: 浅色口鼻椭球的局部中心
#: @keyword-en muzzle-center, art
#: @keyword-cn 口鼻中心, 美术资源
MUZZLE_CENTER = Vector((0.0, -0.07, 0.135))
#: 浅色口鼻椭球的三个半径
#: @keyword-en muzzle-radii, art
#: @keyword-cn 口鼻半径, 美术资源
MUZZLE_RADII = (0.1, 0.07, 0.068)
#: 躯干建模使用的纵向中心坐标
#: @keyword-en torso-center, art
#: @keyword-cn 躯干中心, 美术资源
TORSO_Z = -1.30
# 由 Godot 方向向量换到 Blender（线性部分，和 kit.g 一致）
#: 将Godot方向向量换算为Blender方向的矩阵
#: @keyword-en direction-matrix, art
#: @keyword-cn 方向矩阵, 美术资源
G2B = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))



def create_materials():
    """创建浣熊使用的全部命名材质（颜色和 Props.MATERIALS 一致，只用于预览）。
    @keyword-en dealer-materials, named-materials
    @keyword-cn 行刑人材质, 命名材质
    """
    specs = {
        "raccoon_mask": ("#403b38", 0.95, 0.0, None, "fur.png"),
        "vest": ("#344e49", 0.9, 0.0, None, "cloth.png"),
        "shirt": ("#bcb2a0", 0.95, 0.0, None, None),
        "fur": ("#887d70", 0.95, 0.0, None, "fur.png"),
        "fur_light": ("#d1c7ad", 0.95, 0.0, None, "fur.png"),
        "nose": ("#3d2214", 0.25, 0.0, None, None),
        "bear_eye": ("#120c08", 0.1, 0.0, None, None),
        "pupil": ("#ffffff", 0.2, 0.0, "#ffffff", None),
        "blush": ("#82716a", 0.9, 0.0, None, None),
        "chair_fabric": ("#4f625d", 0.9, 0.0, None, None),
        "paint_white": ("#fbf6ec", 0.6, 0.0, None, None),
        "toy_red": ("#ff5d5d", 0.45, 0.0, None, None),
        "toy_yellow": ("#ffd23f", 0.45, 0.0, None, None),
        "toy_blue": ("#4ab3ff", 0.45, 0.0, None, None),
        "hat": ("#2a2a33", 0.6, 0.0, None, "cloth.png"),
        "pirate_navy": ("#2f3a6e", 0.7, 0.0, None, None),
        "brass": ("#bc9555", 0.35, 0.8, None, None),
        "glass": ("#d6f0ff", 0.05, 0.0, None, None),
        "metal_bright": ("#d9dee6", 0.25, 0.85, None, None),
        "panel_glow": ("#66f2ff", 1.0, 0.0, "#66f2ff", None),
    }
    mats = {key: kit.material(key, kit.hex_color(color), rough, metal,
                              emission=kit.hex_color(emit) if emit else None, preview_texture=texture)
            for key, (color, rough, metal, emit, texture) in specs.items()}
    # 预览里头盔玻璃要透明（游戏里由 Props 的 glass 材质负责）
    glass = mats["glass"]
    glass.node_tree.nodes["Principled BSDF"].inputs["Alpha"].default_value = 0.2
    glass.surface_render_method = "BLENDED"
    return mats


def frame(normal, roll=0.0):
    """一个 Godot 坐标的旋转矩阵：本地 z 朝 normal，本地 x 尽量朝世界 +x，再绕 normal 转 roll 弧度。
    @keyword-en orient-frame, normal-basis
    @keyword-cn 朝向坐标系, 法线基
    """
    z = Vector(normal).normalized()
    ref = Vector((1, 0, 0)) if abs(z.x) < 0.9 else Vector((0, 1, 0))
    x = (ref - z * ref.dot(z)).normalized()
    y = z.cross(x)
    if roll:
        c, s = math.cos(roll), math.sin(roll)
        x, y = x * c + y * s, y * c - x * s
    return Matrix((x, y, z)).transposed()


def blob(name, center, size, mat, normal=(0, 0, 1), roll=0.0, segments=16, rings=8):
    """一个椭球：center 是 Godot 坐标，size 是 frame(normal, roll) 里 x、y、z 三个方向的半径（z 沿 normal）。
    熊的头、耳朵、口鼻、眼睛、肚皮、爪子、装扮的大部分零件都用它拼。
    @keyword-en ellipsoid-blob, oriented-ellipsoid
    @keyword-cn 椭球块, 定向椭球
    """
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segments, v_segments=rings, radius=1.0, calc_uvs=True)
    basis = G2B @ frame(normal, roll) @ Matrix.Diagonal(Vector(size))
    bmesh.ops.transform(bm, matrix=basis.to_4x4(), verts=bm.verts)
    obj = kit.mesh_object(name, bm, mat)
    obj.location = kit.g(center)
    return obj


def head_point(x, y, out=0.0):
    """头部椭球正面 (x, y) 处的表面点和法线（头部局部坐标），点沿法线外推 out（负数往里埋）。
    @keyword-en head-surface, ellipsoid-point
    @keyword-cn 头部表面, 椭球表面点
    """
    rx, ry, rz = HEAD_RADII
    z = rz * math.sqrt(max(0.0, 1.0 - (x / rx) ** 2 - (y / ry) ** 2))
    n = Vector((x / rx ** 2, y / ry ** 2, z / rz ** 2)).normalized()
    return Vector((x, y, z)) + n * out, n


def muzzle_point(x, y, out=0.0):
    """口鼻椭球正面 (x, y) 处的表面点（头部局部坐标），沿近似法线外推 out。嘴巴的线条贴着它画。
    @keyword-en muzzle-surface, snout-point
    @keyword-cn 口鼻表面, 嘴部取点
    """
    c, (rx, ry, rz) = MUZZLE_CENTER, MUZZLE_RADII
    ux, uy = (x - c.x) / rx, (y - c.y) / ry
    uz = math.sqrt(max(0.0, 1.0 - ux * ux - uy * uy))
    n = Vector((ux / rx, uy / ry, uz / rz)).normalized()
    return Vector((x, y, c.z + rz * uz)) + n * out


def oriented_box(name, center, axes, size, mat):
    """沿任意 Godot 坐标轴组摆放的长方体（胸前的控制面板等贴表面的零件）。axes 为三根单位向量，size 为全长。
    @keyword-en oriented-box, surface-detail
    @keyword-cn 定向盒子, 表面细节
    """
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    basis = Matrix([G2B @ Vector(a) * s for a, s in zip(axes, size)]).transposed()
    bmesh.ops.transform(bm, matrix=basis.to_4x4(), verts=bm.verts)
    obj = kit.mesh_object(name, bm, mat)
    obj.location = kit.g(center)
    return obj


def star_prism(name, center, radius, thickness, normal, mat, roll=0.0):
    """一颗有厚度的五角星（帽徽、装饰），星面朝 normal（Godot 方向），尖朝上。
    @keyword-en star-prism, star-badge
    @keyword-cn 五角星, 星星徽章
    """
    bm = bmesh.new()
    rot = G2B @ frame(normal, roll)
    ring = []
    for k in range(10):
        r = radius if k % 2 == 0 else radius * 0.45
        a = math.pi / 2 + k * math.pi / 5
        ring.append(bm.verts.new(rot @ Vector((r * math.cos(a), r * math.sin(a), thickness / 2))))
    face = bm.faces.new(ring)
    ext = bmesh.ops.extrude_face_region(bm, geom=[face])
    moved = [e for e in ext["geom"] if isinstance(e, bmesh.types.BMVert)]
    bmesh.ops.translate(bm, vec=rot @ Vector((0, 0, -thickness)), verts=moved)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    obj = kit.mesh_object(name, bm, mat)
    obj.location = kit.g(center)
    return obj


def ray_front(bvh, x, y, origin_z):
    """从 Godot +z 方向朝 -z 打射线，返回 (命中点 Godot 坐标, 法线 Godot 方向)，没打中返回 None。
    @keyword-en front-raycast, surface-sample
    @keyword-cn 正面射线, 表面采样
    """
    hit = bvh.ray_cast(kit.g(x, y, origin_z), kit.g(0, 0, -1))
    if hit[0] is None:
        return None
    loc, normal = hit[0], hit[1]
    return Vector((loc.x, loc.z, -loc.y)), Vector((normal.x, normal.z, -normal.y))


def superellipse_ring(y, half_width, depth_front, depth_back, center_z, segments=24, power=2.6):
    """躯干放样用的圆角截面（Godot 坐标点列），前半可以比后半更饱满；power = 2 时是椭圆。
    @keyword-en superellipse, loft-section
    @keyword-cn 圆角截面, 放样截面
    """
    pts = []
    for i in range(segments):
        a = 2.0 * math.pi * i / segments
        c, s = math.cos(a), math.sin(a)
        x = half_width * math.copysign(abs(c) ** (2.0 / power), c)
        depth = depth_front if s > 0 else depth_back
        pts.append((x, y, center_z + depth * math.copysign(abs(s) ** (2.0 / power), s)))
    return pts


def loft(name, rings, mat):
    """把一串同点数的截面（Godot 坐标，自下而上）放样成封口的管状网格。
    @keyword-en loft-mesh, section-sweep
    @keyword-cn 截面放样, 管状网格
    """
    bm = bmesh.new()
    vs = [[bm.verts.new(kit.g(p)) for p in ring] for ring in rings]
    n = len(rings[0])
    for lower, upper in zip(vs, vs[1:]):
        for i in range(n):
            bm.faces.new((lower[i], lower[(i + 1) % n], upper[(i + 1) % n], upper[i]))
    bm.faces.new(list(reversed(vs[0])))
    bm.faces.new(vs[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return kit.mesh_object(name, bm, mat)


def surface_panel(name, outline, bvh, offset, mat, thickness=0.0, cuts=2):
    """把一个 Godot (x, y) 平面轮廓从正面投影到躯干表面上，沿法线浮起 offset，做成贴身的布片（海盗围巾）。
    thickness > 0 时加实体化修改器，边缘在灯光下有阴影线。
    @keyword-en surface-panel, projected-decal
    @keyword-cn 贴身衣片, 投影贴片
    """
    bm = bmesh.new()
    face = bm.faces.new([bm.verts.new((x, 0.0, y)) for x, y in outline])
    bmesh.ops.triangulate(bm, faces=[face])
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    for v in bm.verts:
        hit = ray_front(bvh, v.co.x, v.co.z, TORSO_Z + 0.6)
        if hit is None:
            v.co = kit.g(v.co.x, v.co.z, TORSO_Z + 0.15)
        else:
            v.co = kit.g(hit[0] + hit[1] * offset)
    bm.normal_update()
    bm.faces.ensure_lookup_table()
    if bm.faces and bm.faces[0].normal.y > 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    obj = kit.mesh_object(name, bm, mat)
    if thickness > 0:
        mod = obj.modifiers.new("Solidify", "SOLIDIFY")
        mod.thickness = thickness
        mod.offset = -1.0
    return obj


def cylinder_between(name, start, end, radius, mat, segments=8, radius_end=None):
    """生成连接两个 Godot 坐标点的圆柱或圆台。
    @keyword-en cylinder-between, limb-segment
    @keyword-cn 两点圆柱, 肢体分节
    """
    start_v = Vector(start)
    end_v = Vector(end)
    direction = end_v - start_v
    return kit.cylinder(name, radius, direction.length, (start_v + end_v) / 2, axis=direction, mat=mat,
                        segments=segments, radius_top=radius if radius_end is None else radius_end)


def scale_about(obj, center, factor):
    """把物体以 Godot 坐标 center 为中心整体缩放 factor 倍（改世界矩阵，之后 apply 时写进网格）。
    @keyword-en scale-about, uniform-scale
    @keyword-cn 中心缩放, 等比放大
    """
    bpy.context.view_layer.update()
    cb = kit.g(center)
    obj.matrix_world = Matrix.Translation(cb) @ Matrix.Scale(factor, 4) @ Matrix.Translation(-cb) @ obj.matrix_world
    return obj


def tube_path(name, points, radius, mat):
    """沿一串 Godot 坐标点的细管（每段一个圆柱，关节处一个小球），用来画嘴巴的线条。
    @keyword-en tube-path, line-stroke
    @keyword-cn 折线细管, 线条
    """
    parts = []
    for a, b in zip(points, points[1:]):
        parts.append(cylinder_between(name, a, b, radius, mat, 6))
    for p in points:
        parts.append(kit.sphere(name + "Joint", radius, p, mat, 6, 3))
    return parts


def build_chair(mats):
    """构建灰绿布面扶手椅，靠背带细滚边和绗缝扣。
    @keyword-en dealer-chair, armchair
    @keyword-cn 行刑人椅子, 扶手椅
    """
    fabric, yellow = mats["chair_fabric"], mats["toy_yellow"]
    parts = [kit.box("ChairBack", (0.98, 1.42, 0.16), (0, 0.27, -1.7), fabric, bevel=0.06),
             kit.cylinder("ChairRoll", 0.085, 1.0, (0, 0.99, -1.68), "x", fabric, 16),
             kit.box("ChairSeat", (0.98, 0.18, 0.7), (0, -0.48, -1.36), fabric, bevel=0.05)]
    for s in (-1, 1):
        parts.append(kit.sphere("ChairFinial", 0.053, (s * 0.5, 0.99, -1.68), fabric, 14, 7))
        parts.append(kit.box("ChairArm", (0.14, 0.34, 0.62), (s * 0.5, -0.24, -1.36), fabric, bevel=0.05))
        parts.append(kit.cylinder("ChairArmRoll", 0.08, 0.64, (s * 0.5, -0.07, -1.36), "z", fabric, 14))
    # 靠背正面一排浅色绗缝扣
    for x in (-0.28, 0.0, 0.28):
        for y in (0.25, 0.6):
            parts.append(kit.sphere("ChairButton", 0.018, (x, y, -1.618), yellow, 8, 4, scale=(1, 1, 0.5)))
    chair = kit.join(parts, "Chair")
    kit.box_uv(chair, 0.6)
    kit.smooth(chair, 40)
    kit.set_origin(chair, (0, 0, -1.65))
    return chair


def build_body(mats):
    """构建衬衣和马甲包覆的躯干，给独立胸针提供表面采样。
    返回 (身子, 射线树)，射线树给装扮零件贴身体表面用。
    @keyword-en dealer-body, waistcoat
    @keyword-cn 庄家躯干, 马甲
    """
    sections = [
        (-0.40, 0.26, 0.20, 0.18, TORSO_Z - 0.02),
        (-0.22, 0.31, 0.26, 0.21, TORSO_Z - 0.02),
        (0.00, 0.33, 0.29, 0.22, TORSO_Z - 0.01),
        (0.20, 0.33, 0.28, 0.21, TORSO_Z),
        (0.40, 0.31, 0.24, 0.19, TORSO_Z),
        (0.55, 0.29, 0.19, 0.16, TORSO_Z + 0.01),
        (0.66, 0.23, 0.15, 0.14, TORSO_Z + 0.03),
        (0.76, 0.14, 0.11, 0.10, TORSO_Z + 0.05),
        (0.83, 0.05, 0.05, 0.05, TORSO_Z + 0.06),
    ]
    torso = loft("Torso", [superellipse_ring(*s, segments=28, power=2.0) for s in sections], mats["vest"])
    bm = bmesh.new()
    bm.from_mesh(torso.data)
    bm.transform(torso.matrix_world)
    bvh = BVHTree.FromBMesh(bm)
    bm.free()
    parts = [torso, surface_panel("ShirtFront", [(-0.115, 0.69), (0.115, 0.69), (0.058, 0.41), (0, 0.31),
                                                 (-0.055, 0.44)], bvh, 0.008, mats["shirt"], 0.005)]
    for x in (-0.36, 0.36):
        parts.append(blob("Shoulder", (x * 0.92, 0.6, -1.29), (0.1, 0.1, 0.1), mats["shirt"], segments=14, rings=7))
    for y in (0.12, 0.22, 0.32):
        p, n = ray_front(bvh, 0.025, y, TORSO_Z + 0.6)
        parts.append(blob("VestButton", p + n * 0.009, (0.013, 0.013, 0.007), mats["brass"], n, segments=10, rings=5))
    body = kit.join(parts, "Body")
    kit.box_uv(body, 0.5)
    kit.smooth(body, 60)
    kit.set_origin(body, (0, 0, 0))
    return body, bvh


def build_head(mats):
    """构建浣熊头，带浅口鼻、深色眼罩与独立眼睛高光节点。
    @keyword-en dealer-head, raccoon-mask
    @keyword-cn 庄家头部, 浣熊眼罩
    """
    c = HEAD_CENTER
    parts = [blob("Skull", c, HEAD_RADII, mats["fur"], segments=32, rings=16),
             blob("Muzzle", c + MUZZLE_CENTER, MUZZLE_RADII, mats["fur_light"], segments=20, rings=10),
             blob("Nose", c + muzzle_point(0.0, -0.035, -0.006), (0.034, 0.024, 0.022), mats["nose"], (0, 0.3, 1),
                  segments=14, rings=7)]
    smile = [c + muzzle_point(x, -0.081 + x * 0.11, 0.002) for x in (-0.043, -0.025, 0, 0.025, 0.046)]
    parts += tube_path("Mouth", smile, 0.004, mats["nose"])
    for side in (-1, 1):
        normal = Vector((side * 0.28, 0.14, 1.0))
        ear = c + Vector((side * 0.157, 0.148, -0.025))
        parts.append(blob("Ear", ear, (0.067, 0.087, 0.042), mats["fur"], normal, roll=side * -0.28))
        parts.append(blob("EarInner", ear + normal.normalized() * 0.029, (0.045, 0.065, 0.016), mats["raccoon_mask"],
                          normal, roll=side * -0.28))
        point, n = head_point(side * 0.093, 0.017)
        parts.append(blob("EyeMask", c + point - n * 0.013, (0.083, 0.049, 0.028), mats["raccoon_mask"], n,
                          roll=side * -0.17, segments=20, rings=10))
        point, n = head_point(side * 0.093, 0.090)
        parts.append(blob("Eyebrow", c + point - n * 0.008, (0.063, 0.018, 0.019), mats["fur_light"], n,
                          roll=side * -0.16))
    eye_centers = []
    for ex, ey in EYES:
        p, n = head_point(ex, ey)
        center = c + p + n * 0.012
        parts.append(blob("Eye", center, (0.022, 0.026, 0.018), mats["bear_eye"], n, segments=16, rings=8))
        eye_centers.append((center, n))
    for p in parts:
        scale_about(p, c, HEAD_SCALE)
        kit.box_uv(p, 0.5)
    head = kit.join(parts, "Head")
    kit.smooth(head, 60)
    kit.set_origin(head, HEAD_CENTER)
    for name, (center, n) in zip(("PupilL", "PupilR"), eye_centers):
        spot = c + (center + frame(n) @ Vector((0.011, 0.014, 0.017)) - c) * HEAD_SCALE
        pupil = kit.sphere(name, 0.0085 * HEAD_SCALE, spot, mats["pupil"], segments=10, rings=5)
        kit.set_origin(pupil, spot)
        kit.parent(pupil, head)

    return head


def build_accessories(mats, bvh):
    """构建贴合衣襟的铜胸针、桌上的怀表。
    @keyword-en dealer-accessories, pocket-watch
    @keyword-cn 庄家配饰, 怀表
    """
    p, n = ray_front(bvh, 0.164, 0.53, TORSO_Z + 0.6)
    badge_center = p + n * 0.021
    badge = kit.join([blob("BadgeBase", badge_center, (0.040, 0.044, 0.009), mats["brass"], n),
                       star_prism("BadgeStar", badge_center + n * 0.009, 0.026, 0.004, n, mats["raccoon_mask"])], "Brooch")
    kit.set_origin(badge, badge_center)
    watch = kit.join([
        kit.cylinder("WatchCase", 0.057, 0.023, (0, 0.015, 0), "y", mats["brass"], 24),
        kit.cylinder("WatchFace", 0.045, 0.006, (0, 0.029, 0), "y", mats["shirt"], 24),
        kit.box("WatchHand", (0.007, 0.004, 0.036), (0, 0.033, -0.011), mats["raccoon_mask"], rot=(0, 0.48, 0)),
        kit.sphere("WatchCrown", 0.012, (0, 0.013, -0.057), mats["brass"], 10, 6),
    ], "Watch")
    kit.set_origin(watch, (0, 0, 0))
    return {"Brooch": badge, "Watch": watch}


def build_hand(name, center, mats):
    """构建一只平放在桌上的圆爪子：扁圆的爪子、前面三个小肉球似的趾头，后面一截手腕接前臂。
    @keyword-en paw, open-hand
    @keyword-cn 熊爪, 张开的手
    """
    c = Vector(center)
    parts = [blob("Paw", c + Vector((0, 0.032, 0.008)), (0.074, 0.08, 0.04), mats["fur"], (0, 1, 0), segments=16,
                  rings=8)]
    for k, dx in enumerate((-0.034, 0.0, 0.034)):
        parts.append(blob("Toe", c + Vector((dx * 1.15, 0.035 + (0.004 if k == 1 else 0.0), 0.074)), (0.025, 0.025, 0.022),
                          mats["fur"], (0, 1, 0), segments=10, rings=5))
    parts.append(cylinder_between("Wrist", c + Vector((0, 0.03, -0.075)), c + Vector((0, 0.03, -0.01)), 0.07,
                                  mats["fur"], 12, 0.066))
    for p in parts:
        kit.box_uv(p, 0.5)
    hand = kit.join(parts, name)
    kit.smooth(hand, 60)
    kit.set_origin(hand, center)
    return hand


# 手臂两段长度和肘部弯曲方向，必须和 scripts/table_scene.gd 的 UPPER_ARM / FOREARM / ELBOW_POLES 一致
#: 与游戏场景一致的上臂长度
#: @keyword-en upper-arm, art
#: @keyword-cn 上臂长度, 美术资源
UPPER_ARM = 0.48
#: 与游戏场景一致的前臂长度
#: @keyword-en forearm, art
#: @keyword-cn 前臂长度, 美术资源
FOREARM = 0.5
#: 两侧肩部在Godot坐标中的位置
#: @keyword-en shoulder-points, art
#: @keyword-cn 肩部位置, 美术资源
SHOULDERS = ((-0.36, 0.62, -1.28), (0.36, 0.62, -1.28))
#: 与游戏场景一致的肘部弯曲方向
#: @keyword-en elbow-poles, art
#: @keyword-cn 肘部方向, 美术资源
ELBOW_POLES = ((-0.8, -1.0, -0.25), (0.8, -1.0, -0.25))
# 握拳爪子里被握住的杆的半径；手腕（前臂末端）在握拳爪子本地坐标里的位置，和 table_scene.gd 的 FIST_WRIST 一致
#: 握拳爪子包裹的握持杆半径
#: @keyword-en fist-bar, art
#: @keyword-cn 握杆半径, 美术资源
FIST_BAR = 0.032
#: 握拳爪子连接前臂的局部腕点
#: @keyword-en fist-wrist, art
#: @keyword-cn 握拳腕点, 美术资源
FIST_WRIST = (0.0, -0.085, -0.062)


def build_arm_segment(name, profile, mats):
    """手臂的一段（上臂或前臂）：沿本地 Y 轴长 1 米、原点居中的毛绒圆管，-y 端是近端（肩或肘）。
    游戏每帧把它拉伸到两个关节之间。
    @keyword-en arm-segment, unit-sleeve
    @keyword-cn 手臂分段, 单位袖管
    """
    material = mats["shirt" if name.startswith("UpperArm") else "fur"]
    arm = kit.lathe(name, profile, (0, 0, 0), "y", material, segments=16)
    kit.box_uv(arm, 0.5)
    kit.smooth(arm, 40)
    kit.set_origin(arm, (0, 0, 0))
    return arm


def build_elbow(name, mats):
    """肘关节：一个毛绒球，游戏每帧放到肘部，盖住上臂和前臂的接缝。
    @keyword-en elbow-joint, sleeve-ball
    @keyword-cn 肘关节, 关节球
    """
    elbow = kit.sphere(name, 0.09, (0, 0, 0), mats["fur"], segments=14, rings=7)
    kit.apply_all(elbow)
    kit.box_uv(elbow, 0.5)
    return elbow


def build_fist(name, side, mats):
    """握拳的爪子（握枪用）：一个圆滚滚的爪子把一根沿本地 X 轴、半径 FIST_BAR 的杆整个包住，原点在杆的中心；
    侧面一个拇指小球（side 决定在 ±X 哪边），手腕朝下后方，末端在 FIST_WRIST。
    @keyword-en gripping-fist, gun-grip-paw
    @keyword-cn 握拳手, 握枪爪子
    """
    parts = [blob("Mitt", (0, -0.004, -0.008), (0.072, 0.072, 0.064), mats["fur"], segments=16, rings=8),
             blob("Thumb", (side * 0.058, -0.024, 0.026), (0.025, 0.027, 0.025), mats["fur"], segments=10, rings=5),
             cylinder_between("Wrist", (0, -0.04, -0.04), FIST_WRIST, 0.066, mats["fur"], 12, 0.07)]
    for p in parts:
        kit.box_uv(p, 0.5)
    fist = kit.join(parts, name)
    kit.smooth(fist, 60)
    kit.set_origin(fist, (0, 0, 0))
    return fist


def solve_elbow(shoulder, wrist, pole):
    """两段手臂的解析 IK（和 table_scene.gd 的 _solve_arm 同一算法）：返回肘部位置，够不着时沿直线拉长。
    @keyword-en two-bone-ik, elbow-solve
    @keyword-cn 两段IK, 肘部求解
    """
    s, w, pole = Vector(shoulder), Vector(wrist), Vector(pole)
    to = w - s
    d = to.length
    direction = to / d
    if d >= UPPER_ARM + FOREARM:
        return s + direction * UPPER_ARM * d / (UPPER_ARM + FOREARM)
    cos_a = max(-1.0, min(1.0, (UPPER_ARM ** 2 + d * d - FOREARM ** 2) / (2 * UPPER_ARM * d)))
    perp = (pole - direction * direction.dot(pole)).normalized()
    return s + direction * UPPER_ARM * cos_a + perp * UPPER_ARM * math.sqrt(1 - cos_a * cos_a)


def place_segment(obj, start, end):
    """仅为预览把单位长的手臂段摆到两点之间（Godot 坐标）。
    @keyword-en preview-segment, place-between
    @keyword-cn 预览手臂段, 两点摆放
    """
    a, b = kit.g(start), kit.g(end)
    obj.location = (a + b) / 2
    obj.rotation_euler = Vector((0, 0, 1)).rotation_difference((b - a).normalized()).to_euler()
    obj.scale = (1.0, 1.0, (b - a).length)


def reset_transform(obj):
    """把物体恢复到导出所需的原点、零旋转、单位缩放。
    @keyword-en reset-transform, export-ready
    @keyword-cn 重置变换, 导出就绪
    """
    obj.location = (0, 0, 0)
    obj.rotation_euler = (0, 0, 0)
    obj.scale = (1, 1, 1)





def render_previews(objects):
    """渲染三个阶段的玩家视角和头部特写，以及握拳爪子检查图。
    @keyword-en dealer-previews, visual-inspection
    @keyword-cn 行刑人预览, 视觉检查
    """
    posed = []
    for i, side in enumerate("LR"):
        wrist = Vector(((-0.3, 0.3)[i], 0.04, -0.82))
        elbow = solve_elbow(SHOULDERS[i], wrist, ELBOW_POLES[i])
        place_segment(objects["UpperArm" + side], SHOULDERS[i], elbow)
        place_segment(objects["Forearm" + side], elbow, wrist)
        objects["Elbow" + side].location = kit.g(elbow)
        posed += [objects["UpperArm" + side], objects["Forearm" + side], objects["Elbow" + side]]
    for side in "LR":
        objects["Grip" + side].hide_render = True
    for form in (1, 2, 3):
        objects["Watch"].hide_render = form != 3
        objects["Watch"].location = kit.g(0.36, 0.01, -0.55)
        kit.render_preview("dealer/player_view_form%d.png" % form, direction=(0, 0.30, 2.30), target=(0, 0.68, -1.1),
                           distance=2.6, fov=56, resolution=(768, 512))
    for obj in posed:
        reset_transform(obj)

    head_parts = {objects["Head"]} | set(objects["Head"].children)
    for obj in bpy.context.scene.objects:
        if obj not in head_parts:
            obj.hide_render = True
    for form in (1, 2, 3):
        objects["Watch"].hide_render = form != 3
        objects["Watch"].location = kit.g(0.36, 0.01, -0.55)
        kit.render_preview("dealer/head_form%d.png" % form, direction=(0.55, 0.12, 1.0), target=(0, 1.06, -1.15),
                           distance=1.25, fov=34, resolution=(640, 640), objs=[objects["Head"]])
    kit.render_preview("dealer/head_front.png", direction=(0, 0.02, 1.0), target=(0, 1.0, -1.13),
                       distance=1.0, fov=30, resolution=(640, 640), objs=[objects["Head"]])
    for obj in head_parts:
        obj.hide_render = True
    objects["GripR"].hide_render = False
    bar = kit.cylinder("PreviewBar", FIST_BAR, 0.24, (0, 0, 0), "x", kit.material("metal_dark", (0.15, 0.15, 0.17)))
    kit.render_preview("dealer/fist.png", direction=(0.5, 0.35, 1.0), target=(0, -0.02, 0), distance=0.42,
                       fov=35, resolution=(640, 512), objs=[objects["GripR"], bar])
    bpy.data.objects.remove(bar, do_unlink=True)
    for obj in bpy.context.scene.objects:
        obj.hide_render = False


def print_statistics(objects):
    """打印各逻辑节点与头部子节点的三角面数统计。
    @keyword-en dealer-statistics, triangle-budget
    @keyword-cn 行刑人统计, 三角面预算
    """
    for name, obj in objects.items():
        print(f"TRIS {name} {kit.triangle_count([obj])}")
        for child in obj.children:
            print(f"TRIS {name}/{child.name} {kit.triangle_count([child])}")


def main():
    """重置场景、构建全部节点、导出 GLB 并生成预览。
    @keyword-en build-dealer, export-dealer
    @keyword-cn 构建行刑人, 导出行刑人
    """
    kit.reset_scene()
    mats = create_materials()
    body, bvh = build_body(mats)
    objects = {
        "Chair": build_chair(mats),
        "Body": body,
        **build_accessories(mats, bvh),
        "Head": build_head(mats),
        "HandL": build_hand("HandL", (-0.3, 0.015, -0.74), mats),
        "HandR": build_hand("HandR", (0.3, 0.015, -0.74), mats),
        "GripL": build_fist("GripL", 1, mats),
        "GripR": build_fist("GripR", -1, mats),
    }
    upper = [(0.088, -0.5), (0.087, -0.25), (0.085, 0.0), (0.083, 0.25), (0.082, 0.5)]
    fore = [(0.082, -0.5), (0.08, -0.25), (0.078, 0.0), (0.075, 0.25), (0.072, 0.5)]
    for side in "LR":
        objects["UpperArm" + side] = build_arm_segment("UpperArm" + side, upper, mats)
        objects["Forearm" + side] = build_arm_segment("Forearm" + side, fore, mats)
        objects["Elbow" + side] = build_elbow("Elbow" + side, mats)
    print_statistics(objects)
    kit.export_glb(list(objects.values()), "dealer.glb")
    render_previews(objects)


if __name__ == "__main__":
    main()
