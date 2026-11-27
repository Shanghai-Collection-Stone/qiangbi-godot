"""构建《熊罗斯转盘》的对手：坐在红皮椅上的浣熊庄家，导出 ``art/models/dealer.glb``。

浣熊本体来自图生 3D 工具生成的模型 ``art/source/ai/boss.glb``（约 200 万面、单张贴图、A 字站姿），这个脚本把它改成游戏能用的样子：
原模型的毛是一层层薄片，直接减面会撕出破洞，所以先把它重新网格化成一张干净的封闭表面；
按位置把表面分成头、躯干、左右上臂、前臂和手（腿和尾巴坐在桌后看不见，丢掉）；
每块减面后重新展 UV，再把原模型的颜色和表面起伏烘焙成贴图和法线贴图（``art/textures/boss_*.png``）；
最后放大到游戏里的尺寸，把手臂各段摆成游戏每帧拉伸用的单位长度圆管，手摆成平放在桌上的朝向。
红皮椅、怀表、肩头和肘部的圆球、眼睛高光是脚本直接建的。

运行方式：``blender -b --factory-startup --python art/blender/build_dealer.py``（换一个模型文件就在后面加 ``-- <glb 路径>``）。
结尾会打印 HEAD_POS、SHOULDERS、OPEN_WRIST、FIST_WRIST，要和 ``scripts/table_scene.gd`` 里的同名常量一致。
换成别的模型时，下面标着「原模型坐标」的几个常量要按新模型重新量。
"""

import math
import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit

#: 图生 3D 得到的原模型（放在不被 Godot 导入的 art/source 下）
#: @keyword-en source-model, art
#: @keyword-cn 原模型路径, 美术资源
SOURCE = os.path.join(kit.ROOT, "art", "source", "ai", "boss.glb")
# 由 Godot 方向向量换到 Blender（线性部分，和 kit.g 一致）
#: 将Godot方向向量换算为Blender方向的矩阵
#: @keyword-en direction-matrix, art
#: @keyword-cn 方向矩阵, 美术资源
G2B = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))
#: 原模型放大多少倍进游戏：头连腮毛宽约 0.74 米
#: @keyword-en model-scale, art
#: @keyword-cn 模型放大倍率, 美术资源
SCALE = 1.8
# 原模型坐标（Blender：x 右、-y 朝前、z 上）放大后再平移，就是游戏坐标换成的 Blender 坐标：
# 马甲下摆略低于桌面，肚子前沿贴着桌子靠庄家一侧的外沿
#: 原模型放大后整体的平移（Blender 坐标）
#: @keyword-en model-offset, art
#: @keyword-cn 模型平移, 美术资源
OFFSET = Vector((0.0, 1.3158, -0.80))
# ---- 以下几个点都是原模型坐标 ----
#: 脖子最细处的高度：以上算头，以下算躯干
#: @keyword-en neck-height, art
#: @keyword-cn 脖子高度, 美术资源
NECK_Z = 0.76
#: 躯干保留到胯部这个高度，再往下是腿
#: @keyword-en hip-height, art
#: @keyword-cn 胯部高度, 美术资源
HIP_Z = 0.30
#: 头部的中心（游戏里头绕它点头、后仰）
#: @keyword-en head-pivot, art
#: @keyword-cn 头部枢轴, 美术资源
HEAD_PIVOT = Vector((0.0, -0.06, 0.885))
#: 右半边（x > 0）的肩、肘、腕和指尖；左半边取镜像
#: @keyword-en arm-joints, art
#: @keyword-cn 手臂关节, 美术资源
ARM_JOINTS = (Vector((0.165, -0.023, 0.660)), Vector((0.262, -0.025, 0.568)), Vector((0.332, -0.045, 0.487)),
              Vector((0.408, -0.055, 0.425)))
#: 两只眼睛高光的位置（x, z），深度由头部表面决定
#: @keyword-en eye-glints, art
#: @keyword-cn 眼睛高光位置, 美术资源
EYE_GLINTS = ((-0.0545, 0.889), (0.0575, 0.888))
#: 嘴巴两个嘴角的位置（x, z），笑的时候往上提
#: @keyword-en mouth-corners, art
#: @keyword-cn 嘴角位置, 美术资源
MOUTH_CORNERS = ((-0.055, 0.810), (0.055, 0.810))
#: 两只眼睛的中心（x, z），笑的时候下眼睑往上推、眯起来
#: @keyword-en eye-centers, art
#: @keyword-cn 眼睛中心, 美术资源
EYE_CENTERS = ((-0.055, 0.884), (0.057, 0.884))
#: 胸前五角星的位置（x, z）
#: @keyword-en badge-spot, art
#: @keyword-cn 星徽位置, 美术资源
BADGE = (0.093, 0.63)
# ---- 以下是游戏坐标或与原模型无关的参数 ----
# 游戏里手臂两段的长度（米），和 scripts/table_scene.gd 的 UPPER_ARM / FOREARM 一致。
# 原模型的手臂很短，照原样够不到桌面，所以每段都比原长拉长了四五成
#: 游戏里上臂、前臂的长度
#: @keyword-en arm-lengths, art
#: @keyword-cn 手臂长度, 美术资源
ARM_LENGTHS = (0.33, 0.30)
#: 与游戏场景一致的肘部弯曲方向（预览摆姿势用）
#: @keyword-en elbow-poles, art
#: @keyword-cn 肘部方向, 美术资源
ELBOW_POLES = ((-0.8, -1.0, -0.25), (0.8, -1.0, -0.25))
# 握枪时用的手：同一只手斜搭在枪身朝外的一面，手背朝外、手腕在靠肩膀的一侧（握枪手的本地 -Y）。
# DRAPE 的三列是平放的手的右、上、前三个方向在握枪手坐标里的朝向
#: 握枪手相对平放的手的朝向
#: @keyword-en grip-drape, art
#: @keyword-cn 握枪手朝向, 美术资源
DRAPE = Matrix(((-1.0, 0.0, 0.0), (0.0, -0.6, 0.8), (0.0, 0.8, 0.6)))
#: 握枪手掌心相对被握的杆的偏移（杆沿本地 X 轴过原点）
#: @keyword-en grip-offset, art
#: @keyword-cn 握枪手偏移, 美术资源
DRAPE_OFFSET = Vector((0.0, -0.023, 0.031))
#: 重新网格化用的体素边长（原模型单位），越小越贴合原来的毛尖
#: @keyword-en voxel-size, art
#: @keyword-cn 体素边长, 美术资源
VOXEL = 0.0026
#: 各块减面后的目标三角面数
#: @keyword-en triangle-targets, art
#: @keyword-cn 面数目标, 美术资源
TARGETS = {"Head": 30000, "Body": 14000, "UpperArm": 1600, "Forearm": 1600, "Hand": 3000}
#: 手臂和手共用一张贴图，每块占三列两行里的一格
#: @keyword-en arm-atlas-cells, art
#: @keyword-cn 手臂图集格子, 美术资源
ARM_CELLS = {"UpperArmL": (0, 0), "ForearmL": (1, 0), "HandL": (2, 0), "UpperArmR": (0, 1), "ForearmR": (1, 1),
             "HandR": (2, 1)}
#: 三张烘焙贴图的名字和边长：头、躯干、手臂和手
#: @keyword-en baked-atlases, art
#: @keyword-cn 烘焙图集, 美术资源
ATLASES = {"boss_head": 2048, "boss_body": 2048, "boss_arms": 1024}


def create_materials():
    """创建庄家用到的命名材质（颜色和 Props.MATERIALS 一致，只用于预览）。boss_* 的贴图要先烘好存盘。
    @keyword-en dealer-materials, named-materials
    @keyword-cn 行刑人材质, 命名材质
    """
    specs = {
        "boss_shirt": ("#b3b0ac", 0.9, 0.0, None, None),
        "pupil": ("#ffffff", 0.2, 0.0, "#ffffff", None),
        "chair_leather": ("#7b2a25", 0.42, 0.0, None, None),
        "chair_wood": ("#6b4a37", 0.55, 0.0, None, "wood.png"),
        "brass": ("#bc9555", 0.35, 0.8, None, None),
        "plastic_black": ("#0d0d0e", 0.45, 0.0, None, None),
    }
    for key in ATLASES:
        specs[key] = ("#ffffff", 0.85, 0.0, None, key + ".png")
    return {key: kit.material(key, kit.hex_color(color), rough, metal,
                              emission=kit.hex_color(emit) if emit else None, preview_texture=texture)
            for key, (color, rough, metal, emit, texture) in specs.items()}


# ---------------------------------------------------------------- 小工具

def smoothstep(a, b, x):
    """x 从 a 到 b 时由 0 平滑升到 1（a > b 时反过来由 1 降到 0）。
    @keyword-en smoothstep, soft-threshold
    @keyword-cn 平滑阶跃, 软边界
    """
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3.0 - 2.0 * t)


def to_game(p):
    """原模型坐标的点换成游戏（Godot）坐标。
    @keyword-en model-to-game, place-point
    @keyword-cn 模型到游戏, 换算坐标
    """
    b = Vector(p) * SCALE + OFFSET
    return Vector((b.x, b.z, -b.y))


def to_blender_matrix():
    """把原模型坐标放大并平移到游戏位置的 4×4 矩阵（作用在 Blender 坐标上）。
    @keyword-en model-placement, scale-offset
    @keyword-cn 模型摆放矩阵, 缩放平移
    """
    m = Matrix.Diagonal(Vector((SCALE,) * 3)).to_4x4()
    m.translation = OFFSET
    return m


def godot_matrix(basis, origin=(0, 0, 0)):
    """把 Godot 坐标里的线性变换（3×3）和平移换成作用在 Blender 坐标上的 4×4 矩阵。
    @keyword-en godot-to-blender-matrix, basis-convert
    @keyword-cn 变换矩阵换算, 基变换
    """
    m = (G2B @ Matrix(basis) @ G2B.transposed()).to_4x4()
    m.translation = kit.g(origin)
    return m


def only(obj, *others):
    """只选中给定的物体，第一个设为活动物体。
    @keyword-en select-only, set-active
    @keyword-cn 单独选中, 设为活动
    """
    for o in bpy.context.selected_objects:
        o.select_set(False)
    for o in (obj,) + others:
        o.select_set(True)
    bpy.context.view_layer.objects.active = obj


def place(obj, matrix):
    """把网格的顶点整体变换一次（写进网格），物体自己的变换保持不动。
    @keyword-en transform-mesh, bake-transform
    @keyword-cn 变换网格, 写入变换
    """
    obj.data.transform(matrix)
    obj.data.update()
    return obj


# ---------------------------------------------------------------- 原模型：分块、减面、烘焙

def read_triangles(obj):
    """读出一个全是三角面的网格：返回 (顶点坐标, 每个三角面的三个顶点下标, 每个三角面的三个 UV)，没有 UV 时全填 0。
    @keyword-en read-triangles, mesh-arrays
    @keyword-cn 读取三角面, 网格数组
    """
    me = obj.data
    co = np.empty(len(me.vertices) * 3, dtype=np.float32)
    me.vertices.foreach_get("co", co)
    corners = np.empty(len(me.loops), dtype=np.int32)
    me.loops.foreach_get("vertex_index", corners)
    uv = np.zeros(len(me.loops) * 2, dtype=np.float32)
    if me.uv_layers:
        me.uv_layers[0].data.foreach_get("uv", uv)
    return co.reshape(-1, 3), corners.reshape(-1, 3), uv.reshape(-1, 3, 2)


def load_source(path):
    """导入原模型并应用变换，返回网格物体。
    @keyword-en load-source, import-model
    @keyword-cn 导入原模型, 导入模型
    """
    bpy.ops.import_scene.gltf(filepath=path)
    obj = next(o for o in bpy.context.scene.objects if o.type == "MESH")
    only(obj)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return obj


def clean_shell(src):
    """把原模型重新网格化成一张干净的封闭表面（没有贴图），再三角化。减面在它上面做。
    @keyword-en voxel-remesh, clean-shell
    @keyword-cn 体素重建, 干净表面
    """
    shell = bpy.data.objects.new("Shell", src.data.copy())
    bpy.context.scene.collection.objects.link(shell)
    only(shell)
    remesh = shell.modifiers.new("Remesh", "REMESH")
    remesh.mode = "VOXEL"
    remesh.voxel_size = VOXEL
    remesh.adaptivity = 0.0
    bpy.ops.object.modifier_apply(modifier=remesh.name)
    # 抹掉体素的台阶和最细的毛丝沟槽（这些细节由法线贴图补回来），展 UV 时才不会碎成上千片
    smooth = shell.modifiers.new("Smooth", "SMOOTH")
    smooth.factor = 0.5
    smooth.iterations = 4
    bpy.ops.object.modifier_apply(modifier=smooth.name)
    triangulate = shell.modifiers.new("Triangulate", "TRIANGULATE")
    bpy.ops.object.modifier_apply(modifier=triangulate.name)
    return shell


def classify(centers):
    """按三角面中心的位置（原模型坐标）分块，返回 {块名: 布尔数组}。相邻两块在接缝处各多拿一点，互相盖住切口。
    @keyword-en classify-faces, split-parts
    @keyword-cn 三角面分块, 拆分部件
    """
    x, y, z = centers[:, 0], centers[:, 1], centers[:, 2]
    ax = np.abs(x)
    arm = (z < 0.745) & ((ax > 0.176) | ((ax > 0.156) & (z > 0.60)))
    # 躯干在袖窿处多留一截袖子根，参差的切口埋进肩头的圆球和上臂里
    past_armhole = (z < 0.745) & ((ax > 0.198) | ((ax > 0.180) & (z > 0.60)))
    tail = (y > 0.105) & (z < 0.62)
    parts = {"Head": (z > NECK_Z - 0.008) & ~arm,
             "Body": (z < NECK_Z + 0.012) & (z > HIP_Z) & ~past_armhole & ~tail}
    for side, tag in ((-1.0, "L"), (1.0, "R")):
        shoulder, elbow, wrist, tip = (np.array((j.x * side, j.y, j.z), dtype=np.float32) for j in ARM_JOINTS)
        upper, fore, hand = elbow - shoulder, wrist - elbow, tip - wrist
        upper, fore, hand = upper / np.linalg.norm(upper), fore / np.linalg.norm(fore), hand / np.linalg.norm(hand)
        # 肘和腕各用一个切面，法线取前后两段方向的平分线
        past_elbow = (centers - elbow) @ (upper + fore) / np.linalg.norm(upper + fore)
        past_wrist = (centers - wrist) @ (fore + hand) / np.linalg.norm(fore + hand)
        mine = arm & (x * side > 0)
        parts["UpperArm" + tag] = mine & (past_elbow < 0.012)
        parts["Forearm" + tag] = mine & (past_elbow > -0.012) & (past_wrist < 0.008)
        parts["Hand" + tag] = mine & (past_wrist > -0.008)
    return parts


def make_mesh(name, co, corners, uv, mask, material):
    """用选中的三角面新建一个网格物体（带原来的 UV；material 给了就挂上）。
    @keyword-en mesh-from-faces, extract-part
    @keyword-cn 三角面建网格, 提取部件
    """
    tri = corners[mask]
    used, remap = np.unique(tri, return_inverse=True)
    me = bpy.data.meshes.new(name)
    me.vertices.add(len(used))
    me.vertices.foreach_set("co", co[used].ravel())
    me.loops.add(tri.size)
    me.loops.foreach_set("vertex_index", remap.astype(np.int32).ravel())
    me.polygons.add(len(tri))
    me.polygons.foreach_set("loop_start", np.arange(0, tri.size, 3, dtype=np.int32))
    me.polygons.foreach_set("loop_total", np.full(len(tri), 3, dtype=np.int32))
    me.uv_layers.new(name="UVMap").data.foreach_set("uv", uv[mask].ravel())
    me.update()
    me.validate()
    me.shade_smooth()
    if material is not None:
        me.materials.append(material)
    obj = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(obj)
    return obj


def make_low(low, triangles, cell=None):
    """把干净表面上切下来的一块减到 triangles 个三角面，重新展 UV；cell 给了就把 UV 缩进三列两行图集里的那一格。
    @keyword-en decimate-unwrap, low-poly-part
    @keyword-cn 减面展UV, 低模部件
    """
    only(low)
    mod = low.modifiers.new("Decimate", "DECIMATE")
    mod.ratio = min(1.0, triangles / len(low.data.polygons))
    bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(82), island_margin=0.006)
    bpy.ops.object.mode_set(mode="OBJECT")
    low.data.shade_smooth()
    if cell is not None:
        for corner in low.data.uv_layers[0].data:
            corner.uv = ((cell[0] + 0.02 + corner.uv[0] * 0.96) / 3.0, (cell[1] + 0.02 + corner.uv[1] * 0.96) / 2.0)
    return low


def bake(high, low, color, normal):
    """把高模的颜色和表面起伏烘到低模的贴图里（多块共用一张图时不清空已有内容）。
    @keyword-en bake-maps, high-to-low
    @keyword-cn 烘焙贴图, 高模到低模
    """
    mat = bpy.data.materials.new(low.name + "Bake")
    mat.use_nodes = True
    node = mat.node_tree.nodes.new("ShaderNodeTexImage")
    mat.node_tree.nodes.active = node
    low.data.materials.clear()
    low.data.materials.append(mat)
    only(low, high)
    settings = dict(use_selected_to_active=True, cage_extrusion=0.012, max_ray_distance=0.04, margin=12,
                    use_clear=False)
    node.image = color
    bpy.ops.object.bake(type="DIFFUSE", pass_filter={"COLOR"}, **settings)
    node.image = normal
    bpy.ops.object.bake(type="NORMAL", **settings)
    low.data.materials.clear()
    bpy.data.materials.remove(mat)


def save_image(img, name):
    """把烘好的贴图存成 art/textures/<name>.png。
    @keyword-en save-baked, write-texture
    @keyword-cn 保存烘焙图, 写贴图
    """
    img.filepath_raw = os.path.join(kit.TEXTURES_DIR, name + ".png")
    img.file_format = "PNG"
    img.save()
    print("TEXTURE", name, tuple(img.size))


def bake_parts(source_path):
    """导入原模型，分块、减面、烘焙并存好贴图，返回 {块名: (还在原模型坐标里的低模, 贴图名)}。
    @keyword-en bake-parts, convert-source
    @keyword-cn 烘焙各块, 转换原模型
    """
    src = load_source(source_path)
    source_material = src.data.materials[0]
    co, corners, uv = read_triangles(src)
    masks = classify(co[corners].mean(axis=1))
    shell = clean_shell(src)
    shell_co, shell_corners, shell_uv = read_triangles(shell)
    shell_masks = classify(shell_co[shell_corners].mean(axis=1))
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 2
    images = {}
    for key, size in ATLASES.items():
        color = bpy.data.images.new(key, size, size, alpha=False)
        color.generated_color = (0.3, 0.3, 0.3, 1.0)
        normal = bpy.data.images.new(key + "_n", size, size, alpha=False)
        normal.generated_color = (0.5, 0.5, 1.0, 1.0)
        normal.colorspace_settings.name = "Non-Color"
        images[key] = (color, normal)
    lows = {}
    for name, mask in masks.items():
        high = make_mesh(name + "High", co, corners, uv, mask, source_material)
        key = "boss_head" if name == "Head" else "boss_body" if name == "Body" else "boss_arms"
        low = make_low(make_mesh(name, shell_co, shell_corners, shell_uv, shell_masks[name], None),
                       TARGETS[name.rstrip("LR")], ARM_CELLS.get(name))
        bake(high, low, *images[key])
        bpy.data.objects.remove(high, do_unlink=True)
        lows[name] = (low, key)
    bpy.data.objects.remove(src, do_unlink=True)
    bpy.data.objects.remove(shell, do_unlink=True)
    for key, (color, normal) in images.items():
        save_image(color, key)
        save_image(normal, key + "_n")
    return lows


# ---------------------------------------------------------------- 笑的表情

def smile_offset(p):
    """头上一点（原模型坐标）在「笑」这个形变里的位移（原模型单位）：嘴角往上往外提、两腮鼓起往上推、
    下眼睑往上收（眼睛眯起来）、上眼睑稍微往下压。只动脸的正面，后脑勺不动。
    眯眼用的是把眼睛中心上下的距离按比例压短，压缩比随距离平滑变化，网格不会翻折。
    @keyword-en smile-offset, expression-morph
    @keyword-cn 笑的位移, 表情形变
    """
    x, y, z = p
    front = smoothstep(-0.10, -0.15, y)
    if front <= 0.0:
        return Vector((0.0, 0.0, 0.0))
    d = Vector((0.0, 0.0, 0.0))
    for cx, cz in MOUTH_CORNERS:
        side = 1.0 if cx > 0 else -1.0
        w = math.exp(-((x - cx) ** 2 + (z - cz) ** 2) / (2 * 0.022 ** 2))
        d += Vector((side * 0.004, 0.002, 0.012)) * w
        w = math.exp(-((x - cx * 1.65) ** 2 + (z - 0.832) ** 2) / (2 * 0.03 ** 2))
        d += Vector((side * 0.003, -0.004, 0.008)) * w
    for ex, ez in EYE_CENTERS:
        across = 1.0 - smoothstep(0.022, 0.048, abs(x - ex))
        if across <= 0.0:
            continue
        reach = 0.05
        if ez - reach < z < ez:
            u = ez - z
            d.z += (u - u * (0.42 + 0.58 * smoothstep(0.0, reach, u))) * across
        elif ez < z < ez + reach:
            u = z - ez
            d.z -= (u - u * (0.82 + 0.18 * smoothstep(0.0, reach, u))) * across
    return d * front


def add_smile(head):
    """给头加一个叫 Smile 的形态键（导出成 glTF 的变形目标），游戏里从 0 推到 1 就是咧嘴笑。
    @keyword-en smile-shape-key, morph-target
    @keyword-cn 笑的形态键, 变形目标
    """
    head.shape_key_add(name="Basis", from_mix=False)
    smile = head.shape_key_add(name="Smile", from_mix=False)
    # set_origin 之后物体位置就是头部中心（Blender 坐标），矩阵这时还没刷新，直接读 location
    origin = head.location.copy()
    moved = 0
    for v, key in zip(head.data.vertices, smile.data):
        source = (origin + v.co - OFFSET) / SCALE
        offset = smile_offset(source)
        if offset.length > 1e-6:
            moved += 1
        key.co = v.co + offset * SCALE
    print("SMILE vertices moved", moved)


# ---------------------------------------------------------------- 摆成游戏用的节点

def unit_segment(obj, start, end, length):
    """把手臂的一段摆成游戏用的样子：沿 Godot 本地 Y 轴、原点居中，start→end 这一段正好占 -0.5..0.5。
    朝向用和游戏里 _place_segment 相同的「从 +Y 到骨头方向的最短旋转」反过来算，A 字站姿下摆回去和原模型一致。
    粗细按 length ÷ 原长 的开方略微加粗一点，拉长之后不至于显得太细。
    @keyword-en unit-arm-segment, canonical-bone
    @keyword-cn 单位手臂段, 规范骨段
    """
    a, b = to_game(start), to_game(end)
    direction = (b - a).normalized()
    back = Vector((0, 1, 0)).rotation_difference(direction).inverted().to_matrix()
    thick = math.sqrt(length / (b - a).length)
    squash = Matrix.Diagonal(Vector((thick, 1.0 / (b - a).length, thick)))
    place(obj, to_blender_matrix())
    place(obj, godot_matrix(squash @ back) @ Matrix.Translation(-kit.g((a + b) / 2)))
    return obj


def flat_hand(obj, wrist, tip, side):
    """把一只手摆成平放在桌上的样子（Godot 本地坐标）：手背朝上、手指朝 +Z（玩家那边）、掌心中点在原点上方。
    返回手腕在这个坐标系里的位置。
    @keyword-en flat-hand, palm-down
    @keyword-cn 平放的手, 掌心朝下
    """
    place(obj, to_blender_matrix())
    pts = np.array([(v.co.x, v.co.z, -v.co.y) for v in obj.data.vertices], dtype=np.float64)
    w, t = np.array(to_game(wrist)), np.array(to_game(tip))
    forward = (t - w) / np.linalg.norm(t - w)
    centered = pts - pts.mean(0)
    # 手最薄的方向就是手掌的法线；A 字站姿下手背朝外上方
    _, _, axes = np.linalg.svd(centered - np.outer(centered @ forward, forward), full_matrices=False)
    up = axes[1] - forward * (axes[1] @ forward)
    up /= np.linalg.norm(up)
    if up @ np.array((side, 1.0, 0.0)) < 0:
        up = -up
    right = np.cross(up, forward)
    basis = Matrix((Vector(right), Vector(up), Vector(forward)))
    local = (pts - w) @ np.array(basis).T
    palm = Vector((0.0, float(local[:, 1].min()), float((local[:, 2].min() + local[:, 2].max()) / 2)))
    place(obj, godot_matrix(basis) @ Matrix.Translation(-kit.g(Vector(w))))
    place(obj, Matrix.Translation(-kit.g(palm)))
    return -palm


def chair_half_width(y):
    """红皮椅靠背在高度 y 处的半宽：两侧往上略微外张，顶上收成一道圆弧。
    @keyword-en chair-outline, backrest-width
    @keyword-cn 椅背轮廓, 靠背宽度
    """
    bottom, shoulder, top = -0.44, 0.72, 1.08
    if y <= shoulder:
        return 0.50 + 0.07 * smoothstep(bottom, shoulder, y)
    t = min(1.0, (y - shoulder) / (top - shoulder))
    return 0.57 * math.sqrt(max(0.0, 1.0 - t * t))


def build_chair(mats):
    """构建铆钉红皮椅：深色木框、菱形拉扣的皮面靠背、沿边一圈黄铜钉，皮面坐垫和扶手。
    @keyword-en dealer-chair, armchair
    @keyword-cn 行刑人椅子, 扶手椅
    """
    leather, wood, brass = mats["chair_leather"], mats["chair_wood"], mats["brass"]
    # 木框：靠背轮廓挤出的一块厚板
    heights = [-0.44 + 1.16 * i / 12 for i in range(13)] + [0.72 + 0.36 * math.sin(math.pi / 2 * i / 12)
                                                           for i in range(1, 13)]
    outline = [(chair_half_width(y), y) for y in heights]
    outline = outline + [(-x, y) for x, y in reversed(outline[:-1])]
    bm = bmesh.new()
    face = bm.faces.new([bm.verts.new(kit.g(x, y, -1.64)) for x, y in outline])
    ext = bmesh.ops.extrude_face_region(bm, geom=[face])
    bmesh.ops.translate(bm, vec=kit.g(0, 0, -0.16), verts=[e for e in ext["geom"] if isinstance(e, bmesh.types.BMVert)])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    frame_obj = kit.mesh_object("ChairFrame", bm, wood)
    kit.add_bevel(frame_obj, 0.012)
    parts = [frame_obj]

    # 皮面：比木框小一圈的网格，四周收进木框，中间按菱形格一格格鼓起来
    cols, rows, inset = 44, 60, 0.06
    y_low, y_high = -0.44 + inset, 1.08 - inset - 0.03
    tuft_x, tuft_y = 0.25, 0.29

    def cushion(u, v):
        y = y_low + (y_high - y_low) * v
        half = max(0.02, chair_half_width(y) - inset)
        x = u * half
        edge = (1.0 - abs(u) ** 6) * (1.0 - abs(2.0 * v - 1.0) ** 10)
        a, b = x / tuft_x, (y - 0.3) / tuft_y
        pillow = math.sqrt(abs(math.sin(math.pi * (a + b)) * math.sin(math.pi * (a - b))))
        return x, y, -1.645 + edge * (0.05 + 0.04 * pillow)

    bm = bmesh.new()
    grid = [[bm.verts.new(kit.g(*cushion(-1.0 + 2.0 * i / cols, j / rows))) for i in range(cols + 1)]
            for j in range(rows + 1)]
    for j in range(rows):
        for i in range(cols):
            bm.faces.new((grid[j][i], grid[j][i + 1], grid[j + 1][i + 1], grid[j + 1][i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    if sum(f.normal.y for f in bm.faces) > 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    parts.append(kit.mesh_object("ChairCushion", bm, leather))

    # 拉扣落在菱形格的交点上；黄铜钉沿皮面外沿排一圈
    for k1 in range(-6, 7):
        for k2 in range(-6, 7):
            x, y = tuft_x * (k1 + k2) / 2, 0.3 + tuft_y * (k1 - k2) / 2
            if y_low + 0.08 < y < y_high - 0.06 and abs(x) < chair_half_width(y) - inset - 0.07:
                parts.append(kit.sphere("ChairButton", 0.016, (x, y, -1.588), leather, 8, 4, scale=(1, 1, 0.55)))
    rim = [(chair_half_width(y) - 0.03, y) for y in heights if y > -0.3]
    rim = rim + [(-x, y) for x, y in reversed(rim[:-1])]
    travelled = 0.0
    for (x0, y0), (x1, y1) in zip(rim, rim[1:]):
        step = math.hypot(x1 - x0, y1 - y0)
        while travelled <= step:
            t = travelled / step
            parts.append(kit.sphere("ChairStud", 0.011, (x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, -1.636), brass, 8, 4,
                                    scale=(1, 1, 0.6)))
            travelled += 0.052
        travelled -= step

    parts.append(kit.box("ChairSeat", (1.0, 0.18, 0.7), (0, -0.48, -1.36), leather, bevel=0.05))
    for s in (-1, 1):
        parts.append(kit.box("ChairArm", (0.14, 0.34, 0.62), (s * 0.52, -0.24, -1.36), wood, bevel=0.03))
        parts.append(kit.cylinder("ChairArmRoll", 0.085, 0.62, (s * 0.52, -0.07, -1.36), "z", leather, 16))
        parts.append(kit.cylinder("ChairArmCap", 0.07, 0.012, (s * 0.52, -0.07, -1.046), "z", wood, 16))
        parts.append(kit.sphere("ChairArmStud", 0.016, (s * 0.52, -0.07, -1.04), brass, 10, 5, scale=(1, 1, 0.6)))
    chair = kit.join(parts, "Chair")
    kit.box_uv(chair, 0.6)
    kit.smooth(chair, 50)
    kit.set_origin(chair, (0, 0, -1.65))
    return chair


def build_watch(mats):
    """构建第三局扣在桌上的黄铜怀表。
    @keyword-en pocket-watch, dealer-accessories
    @keyword-cn 怀表, 庄家配饰
    """
    watch = kit.join([
        kit.cylinder("WatchCase", 0.057, 0.023, (0, 0.015, 0), "y", mats["brass"], 24),
        kit.cylinder("WatchFace", 0.045, 0.006, (0, 0.029, 0), "y", mats["boss_shirt"], 24),
        kit.box("WatchHand", (0.007, 0.004, 0.036), (0, 0.033, -0.011), mats["plastic_black"], rot=(0, 0.48, 0)),
        kit.sphere("WatchCrown", 0.012, (0, 0.013, -0.057), mats["brass"], 10, 6),
    ], "Watch")
    kit.set_origin(watch, (0, 0, 0))
    return watch


def assemble(lows, mats):
    """把烘好的各块摆成游戏用的节点：头、躯干（带肩头圆球）、单位长度的手臂段、肘部圆球、平放的手、握枪的手、
    眼睛高光和五角星的定位点，再加上红皮椅和怀表。返回 (节点表, 游戏脚本要用的坐标表)。
    @keyword-en assemble-dealer, game-nodes
    @keyword-cn 组装庄家, 游戏节点
    """
    scene = bpy.context.scene
    for low, key in lows.values():
        low.data.materials.append(mats[key])
    head = place(lows["Head"][0], to_blender_matrix())
    kit.set_origin(head, to_game(HEAD_PIVOT))
    add_smile(head)
    body_parts = [place(lows["Body"][0], to_blender_matrix())]
    objects = {"Chair": build_chair(mats), "Head": head, "Watch": build_watch(mats)}
    shoulders, wrists, fist_wrists = [], [], []
    for side, tag in ((-1.0, "L"), (1.0, "R")):
        shoulder, elbow, wrist, tip = (Vector((j.x * side, j.y, j.z)) for j in ARM_JOINTS)
        shoulders.append(to_game(shoulder))
        body_parts.append(kit.sphere("Shoulder", 0.105, to_game(shoulder) + Vector((-side * 0.02, 0, 0)),
                                     mats["boss_shirt"], 16, 8))
        objects["UpperArm" + tag] = unit_segment(lows["UpperArm" + tag][0], shoulder, elbow, ARM_LENGTHS[0])
        objects["Forearm" + tag] = unit_segment(lows["Forearm" + tag][0], elbow, wrist, ARM_LENGTHS[1])
        elbow_ball = kit.sphere("Elbow" + tag, 0.098, (0, 0, 0), mats["boss_shirt"], 16, 8)
        kit.apply_all(elbow_ball)
        objects["Elbow" + tag] = elbow_ball
        hand = lows["Hand" + tag][0]
        wrists.append(flat_hand(hand, wrist, tip, side))
        objects["Hand" + tag] = hand
        grip = bpy.data.objects.new("Grip" + tag, hand.data.copy())
        scene.collection.objects.link(grip)
        place(grip, godot_matrix(DRAPE, DRAPE_OFFSET))
        fist_wrists.append(DRAPE @ wrists[-1] + DRAPE_OFFSET)
        objects["Grip" + tag] = grip
    objects["Body"] = kit.join(body_parts, "Body")
    kit.set_origin(objects["Body"], (0, 0, 0))
    for obj in objects.values():
        if obj.data.shape_keys is None:
            obj.data.shade_smooth()

    # 眼睛高光：贴着眼球表面的两个小亮点，游戏里用它的颜色提示轮到谁、是否晕倒
    for name, (x, z) in zip(("PupilL", "PupilR"), EYE_GLINTS):
        hit = head.ray_cast(head.matrix_world.inverted() @ kit.g(to_game((x, -0.6, z))), Vector((0, 1, 0)))
        spot = (head.matrix_world @ hit[1]) + Vector((0, -0.004, 0))
        spot = Vector((spot.x, spot.z, -spot.y))
        glint = kit.sphere(name, 0.0075, spot, mats["pupil"], 10, 5)
        kit.set_origin(glint, spot)
        kit.parent(glint, head)
    # 五角星烘在躯干的贴图里，这里只留一个定位点：庄家受击后伸手扶正胸针时手往这里去
    hit = objects["Body"].ray_cast(kit.g(to_game((BADGE[0], -0.6, BADGE[1]))), Vector((0, 1, 0)))
    badge = bpy.data.objects.new("Brooch", None)
    scene.collection.objects.link(badge)
    badge.location = hit[1]
    objects["Brooch"] = badge
    points = {"HEAD_POS": to_game(HEAD_PIVOT), "SHOULDERS": shoulders, "OPEN_WRIST": wrists, "FIST_WRIST": fist_wrists}
    return objects, points


# ---------------------------------------------------------------- 预览和入口

def solve_elbow(shoulder, wrist, pole):
    """两段手臂的解析 IK（和 table_scene.gd 的 _solve_arm 同一算法）：返回肘部位置，够不着时沿直线拉长。
    @keyword-en two-bone-ik, elbow-solve
    @keyword-cn 两段IK, 肘部求解
    """
    upper, fore = ARM_LENGTHS
    s, w, pole = Vector(shoulder), Vector(wrist), Vector(pole)
    to = w - s
    d = to.length
    direction = to / d
    if d >= upper + fore:
        return s + direction * upper * d / (upper + fore)
    cos_a = max(-1.0, min(1.0, (upper ** 2 + d * d - fore ** 2) / (2 * upper * d)))
    perp = (pole - direction * direction.dot(pole)).normalized()
    return s + direction * upper * cos_a + perp * upper * math.sqrt(1 - cos_a * cos_a)


def place_segment(obj, start, end):
    """仅为预览把单位长的手臂段摆到两点之间（Godot 坐标）。
    @keyword-en preview-segment, place-between
    @keyword-cn 预览手臂段, 两点摆放
    """
    a, b = kit.g(start), kit.g(end)
    obj.location = (a + b) / 2
    obj.rotation_euler = Vector((0, 0, 1)).rotation_difference((b - a).normalized()).to_euler()
    obj.scale = (1.0, 1.0, (b - a).length)


def render_previews(objects, points):
    """渲染检查图：双手搭在桌边的玩家视角、头部正面，以及平放的手和握枪的手。
    @keyword-en dealer-previews, visual-inspection
    @keyword-cn 行刑人预览, 视觉检查
    """
    for i, tag in enumerate("LR"):
        hand = Vector(((-0.3, 0.3)[i], 0.015, -0.74))
        wrist = hand + points["OPEN_WRIST"][i]
        elbow = solve_elbow(points["SHOULDERS"][i], wrist, ELBOW_POLES[i])
        place_segment(objects["UpperArm" + tag], points["SHOULDERS"][i], elbow)
        place_segment(objects["Forearm" + tag], elbow, wrist)
        objects["Elbow" + tag].location = kit.g(elbow)
        objects["Hand" + tag].location = kit.g(hand)
        objects["Grip" + tag].hide_render = True
    objects["Watch"].location = kit.g(0.12, 0.004, -0.71)
    kit.render_preview("dealer/player_view.png", direction=(0, 0.30, 2.30), target=(0, 0.5, -1.1), distance=2.6, fov=56,
                       resolution=(768, 512))
    kit.render_preview("dealer/head_front.png", direction=(0, 0.02, 1.0), target=to_game(HEAD_PIVOT), distance=1.5,
                       fov=30, resolution=(640, 640), objs=[objects["Head"]])
    objects["Head"].data.shape_keys.key_blocks["Smile"].value = 1.0
    kit.render_preview("dealer/head_smile.png", direction=(0, 0.02, 1.0), target=to_game(HEAD_PIVOT), distance=1.5,
                       fov=30, resolution=(640, 640), objs=[objects["Head"]])
    objects["Head"].data.shape_keys.key_blocks["Smile"].value = 0.0
    for obj in bpy.context.scene.objects:
        obj.hide_render = not obj.name.startswith(("Hand", "Grip"))
    for i, tag in enumerate("LR"):
        objects["Grip" + tag].location = kit.g((-0.3, 0.3)[i], 0.015, -0.3)
    kit.render_preview("dealer/hands.png", direction=(0.0, 1.0, 0.7), target=(0, 0.0, -0.5), distance=1.6, fov=40,
                       resolution=(768, 512))


def main():
    """重置场景，把原模型转成各块并烘好贴图，组装成游戏节点导出，打印要同步到游戏脚本的坐标，最后渲染预览。
    @keyword-en build-dealer, export-dealer
    @keyword-cn 构建行刑人, 导出行刑人
    """
    source_path = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else SOURCE
    kit.reset_scene()
    lows = bake_parts(source_path)
    objects, points = assemble(lows, create_materials())
    for name, value in points.items():
        rounded = [tuple(round(c, 3) for c in v) for v in value] if isinstance(value, list) else tuple(
            round(c, 3) for c in value)
        print(name, rounded)
    for name, obj in objects.items():
        if obj.type == "MESH":
            print(f"TRIS {name} {kit.triangle_count([obj])}")
    kit.export_glb(list(objects.values()), "dealer.glb")
    render_previews(objects, points)


if __name__ == "__main__":
    main()
