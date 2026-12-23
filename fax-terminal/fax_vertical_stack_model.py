#!/usr/bin/env python3
"""垂直堆叠纸条传真终端 —— 去掉 FPGA 之后的按毫米建模脚本。

坐标（mm）：x 0(左)->76(右)，y 0(后)->58(前)，z 0(底)->133(顶)。
主控改为 ESP32-S3-WROOM-1-N16R8（18 x 25.5 x 3.1 mm）。
所有尺寸集中在 D 字典里，改完重新运行即可重出两张图。
"""
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib import colors as mc
from matplotlib.patches import Rectangle, Polygon
from mpl_toolkits.mplot3d import proj3d
from mpl_toolkits.mplot3d.art3d import Poly3DCollection

plt.rcParams["font.family"] = ["Noto Sans CJK SC", "Noto Sans CJK HK", "DejaVu Sans"]
plt.rcParams["axes.unicode_minus"] = False

# ---------------- 尺寸参数 (mm) ----------------
D = dict(
    W=76.0, DEP=58.0, H=133.0, wall=1.8,
    tray_top=4.0, note_t=0.30, note=48.0,
    cone_z0=4.5, cone_z1=64.5, cone_bx=58.0, cone_by=52.0,
    cone_tx=16.0, cone_ty=16.0,
    lens_z=64.8, holder_z0=66.0, holder_z1=74.0, holder=13.0,
    cam_pcb=24.0, pcbt=1.6,
    main_pcb_z0=77.0, main_pcb_w=66.0, main_pcb_d=50.0, main_y0=4.0,
    mod_w=18.0, mod_d=25.5, mod_h=3.1, mod_x0=29.0, mod_y0=8.0,
    shield_z0=82.8, shield_t=0.5, shield_y0=26.0, shield_y1=52.4,
    mech_y0=28.0, mech_d=22.4, mech_w=68.2, mech_z0=84.5, mech_h=15.0,
    roll_d=30.0, roll_len=58.0, roll_core=12.0, roll_z0=100.0, roll_yc=36.0,
    lid_z0=130.7,
    scan_slot=(4.0, 8.0), print_slot=(85.5, 91.5), slot_w=60.0,
)
Z = dict(
    tray=D["tray_top"], cone0=D["cone_z0"], cone1=D["cone_z1"],
    holder0=D["holder_z0"], holder1=D["holder_z1"],
    campcb1=D["holder_z1"] + D["pcbt"],
    main0=D["main_pcb_z0"], main1=D["main_pcb_z0"] + D["pcbt"],
    mod1=D["main_pcb_z0"] + D["pcbt"] + D["mod_h"],
    shield0=D["shield_z0"], shield1=D["shield_z0"] + D["shield_t"],
    mech0=D["mech_z0"], mech1=D["mech_z0"] + D["mech_h"],
    roll0=D["roll_z0"], roll1=D["roll_z0"] + D["roll_d"],
    lid0=D["lid_z0"], lid1=D["H"],
)

C = dict(
    shell="#E9E9F0", tray="#D3D3DA", rail="#BEBEC7", paper="#FFFFFF",
    cone_out="#DDD8CB", cone_in="#2F3037", led="#FFF1B8", board="#2F6B4E",
    chip="#18181D", metal="#AAB0B8", dark="#26262C", motor="#5A5A64",
    fpc="#C9813F", roll="#FAFAF5", core="#919199", shield="#B9BEC6",
    screen="#111116", ray="#8C90A6", stroke="#3A3A44",
)
L = np.array([-0.35, -0.55, 0.78]); L /= np.linalg.norm(L)


def _shade(color, n):
    c = np.array(mc.to_rgb(color))
    k = 0.60 + 0.40 * max(0.0, abs(float(np.dot(n, L))))
    return np.clip(c * k, 0, 1)


def _normal(f):
    p = np.asarray(f, float)
    n = np.cross(p[1] - p[0], p[2] - p[0])
    s = np.linalg.norm(n)
    return n / s if s > 1e-9 else np.array([0, 0, 1.0])


def add_faces(ax, faces, color, edge=C["stroke"], lw=0.35, alpha=1.0):
    for f in faces:
        n = _normal(f)
        ax.add_collection3d(Poly3DCollection(
            [f], facecolors=[_shade(color, n)], edgecolors=[edge],
            linewidths=lw, alpha=alpha))


def add_box(ax, x0, x1, y0, y1, z0, z1, color, **kw):
    v = [(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0),
         (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)]
    faces = [
        [v[0], v[3], v[2], v[1]], [v[4], v[5], v[6], v[7]],
        [v[0], v[1], v[5], v[4]], [v[2], v[3], v[7], v[6]],
        [v[1], v[2], v[6], v[5]], [v[3], v[0], v[4], v[7]],
    ]
    add_faces(ax, faces, color, **kw)


def add_cyl(ax, p0, p1, r, color, n=32, lw=0.3, edge=C["stroke"], caps=True):
    p0 = np.asarray(p0, float); p1 = np.asarray(p1, float)
    a = p1 - p0; a = a / np.linalg.norm(a)
    tmp = np.array([0, 0, 1.0]) if abs(a[2]) < 0.9 else np.array([1.0, 0, 0])
    u = np.cross(a, tmp); u /= np.linalg.norm(u); v = np.cross(a, u)
    th = np.linspace(0, 2 * np.pi, n, endpoint=False)
    ring0 = [p0 + r * (np.cos(t) * u + np.sin(t) * v) for t in th]
    ring1 = [p1 + r * (np.cos(t) * u + np.sin(t) * v) for t in th]
    faces = []
    for i in range(n):
        j = (i + 1) % n
        faces.append([ring0[i], ring0[j], ring1[j], ring1[i]])
    if caps:
        faces.append(ring0[::-1])
        faces.append(ring1)
    add_faces(ax, faces, color, edge=edge, lw=lw)


def add_line(ax, pts, color, lw=1.0, ls="-", alpha=1.0):
    p = np.asarray(pts, float)
    ax.plot(p[:, 0], p[:, 1], p[:, 2], color=color, lw=lw, ls=ls, alpha=alpha)


def build_3d():
    Xc, Yc = 38.0, 29.0   # 四分之一剖切：去掉 x > Xc 且 y > Yc 的前右四分之一

    fig = plt.figure(figsize=(13.2, 8.6), dpi=170)
    ax = fig.add_axes([0.0, 0.03, 0.72, 0.95], projection="3d")
    ax.set_proj_type("ortho")
    ax.view_init(elev=26, azim=62)
    ax.set_axis_off()
    ax.set_xlim(-16, 104)
    ax.set_ylim(-16, 104)
    ax.set_zlim(-12, 145)
    ax.set_box_aspect((120, 120, 157))

    W, DEP, H = D["W"], D["DEP"], D["H"]

    def emit_box(x0, x1, y0, y1, z0, z1, color, **kw):
        if x0 < Xc:
            add_box(ax, x0, min(x1, Xc), y0, y1, z0, z1, color, **kw)
        if x1 > Xc and y0 < Yc:
            add_box(ax, max(x0, Xc), x1, y0, min(y1, Yc), z0, z1, color, **kw)

    def clip_x(poly, xmax=Xc):
        out = []
        n = len(poly)
        for i in range(n):
            a = np.array(poly[i], float); b = np.array(poly[(i + 1) % n], float)
            ina = a[0] <= xmax; inb = b[0] <= xmax
            if ina:
                out.append(tuple(a))
            if ina != inb:
                t = (xmax - a[0]) / (b[0] - a[0])
                out.append(tuple(a + t * (b - a)))
        return out

    t = D["wall"]
    # ---- 外壳 ----
    emit_box(0, W, 0, DEP, 0, t, C["shell"], lw=0.55, edge="#55555F", alpha=0.22)
    emit_box(0, W, 0, t, 0, H, C["shell"], lw=0.55, edge="#55555F", alpha=0.22)
    emit_box(0, t, 0, DEP, 0, H, C["shell"], lw=0.55, edge="#55555F", alpha=0.22)
    emit_box(W - t, W, 0, DEP, 0, H, C["shell"], lw=0.55, edge="#55555F", alpha=0.22)
    sz0, sz1 = D["scan_slot"]; pz0, pz1 = D["print_slot"]
    for za, zb in ((t, sz0), (sz1, pz0), (pz1, H - t)):
        emit_box(0, W, DEP - t, DEP, za, zb, C["shell"], lw=0.55, edge="#55555F", alpha=0.22)
    emit_box(0, W, 0, DEP, H - t, H, C["shell"], lw=0.55, edge="#55555F", alpha=0.22)
    seam = Z["mech1"] + 0.4
    ax.plot([0, min(W, Xc), Xc], [0, 0, 0], [seam] * 3, color="#5C5C66", lw=1.0, ls=(0, (4, 2)))
    for a, b in (((Xc, DEP, 0), (W, DEP, 0)), ((W, DEP, 0), (W, Yc, 0)),
                 ((W, DEP, 0), (W, DEP, H)), ((W, DEP, H), (W, Yc, H)),
                 ((W, DEP, H), (Xc, DEP, H)), ((Xc, DEP, H), (Xc, DEP, 0)),
                 ((W, Yc, 0), (W, Yc, H)), ((W, Yc, H), (Xc, Yc, H))):
        add_line(ax, [a, b], "#9A9AA6", lw=0.7, ls=(0, (3, 2)), alpha=0.75)

    # ---- 底部托盘 / 定位 / 纸条 ----
    emit_box(2.0, 74.0, 1.8, 56.2, 1.8, Z["tray"], C["tray"])
    emit_box(6.5, 8.0, 8.0, 52.0, Z["tray"], Z["tray"] + 1.5, C["rail"])
    emit_box(8.0, 68.0, 5.5, 7.0, Z["tray"], Z["tray"] + 2.0, C["rail"])
    emit_box(14.0, 62.0, 7.0, 55.0, Z["tray"], Z["tray"] + D["note_t"], C["paper"])
    for k in range(4):
        yy = 16 + k * 9
        ax.plot([20, 40], [yy, yy + 2], [Z["tray"] + 0.32] * 2, color=C["stroke"], lw=0.9, alpha=0.6)

    # ---- 方形锥台 ----
    zb0, zb1 = Z["cone0"], Z["cone1"]
    bx0, bx1 = (W - D["cone_bx"]) / 2, (W + D["cone_bx"]) / 2
    by0, by1 = (DEP - D["cone_by"]) / 2, (DEP + D["cone_by"]) / 2
    tx0, tx1 = (W - D["cone_tx"]) / 2, (W + D["cone_tx"]) / 2
    ty0, ty1 = (DEP - D["cone_ty"]) / 2, (DEP + D["cone_ty"]) / 2
    back = [(bx0, by0, zb0), (bx1, by0, zb0), (tx1, ty0, zb1), (tx0, ty0, zb1)]
    left = [(bx0, by0, zb0), (bx0, by1, zb0), (tx0, ty1, zb1), (tx0, ty0, zb1)]
    front = [(bx0, by1, zb0), (bx1, by1, zb0), (tx1, ty1, zb1), (tx0, ty1, zb1)]
    add_faces(ax, [back, left], C["cone_in"], lw=0.4, edge="#5A5A66")
    fp = clip_x(front)
    if len(fp) >= 3:
        add_faces(ax, [fp], C["cone_out"], lw=0.45, edge="#5A5A66")
    for a, b in (((Xc, by1 - 2.7, zb0 + 12.2), (tx1, ty1, zb1)),
                 ((tx1, ty1, zb1), (tx0, ty1, zb1)),
                 ((bx1, by1, zb0), (tx1, ty1, zb1)),
                 ((bx1, by0, zb0), (tx1, ty0, zb1)),
                 ((tx0, ty1, zb1), (tx1, ty1, zb1)),
                 ((tx1, ty1, zb1), (tx1, ty0, zb1))):
        add_line(ax, [a, b], "#8E8E9A", lw=0.65, ls=(0, (3, 2)), alpha=0.8)
    emit_box(tx0 - 1.5, tx1 + 1.5, ty0 - 1.5, ty1 + 1.5, zb1, zb1 + 1.2, C["cone_out"])
    emit_box(tx0, tx1, ty0, ty1, zb1 - 1.0, zb1 + 1.2, "#1C1C22")
    emit_box(tx0 - 3.2, tx0 - 1.4, ty0 - 1.0, ty1 + 1.0, zb1 - 8.0, zb1 - 6.2, C["led"])
    emit_box(tx1 + 1.4, tx1 + 3.2, ty0 - 1.0, min(ty1 + 1.0, Yc), zb1 - 8.0, zb1 - 6.2, C["led"])
    for (ax0, ay0, cx, cy) in ((tx0, ty0, 14.0, 7.0), (tx0, ty1, 14.0, 55.0)):
        add_line(ax, [(ax0, ay0, zb1 - 1.0), (cx, cy, Z["tray"] + 0.4)],
                 C["ray"], lw=0.7, ls=(0, (5, 3)), alpha=0.55)

    # ---- 摄像头 ----
    emit_box(31.5, 44.5, 24.5, 37.5, Z["holder0"], Z["holder1"], "#C4C4CB")
    add_cyl(ax, (38, 31, D["lens_z"]), (38, 31, Z["holder0"]), 4.2, C["dark"], n=28)
    add_cyl(ax, (38, 31, D["lens_z"]), (38, 31, D["lens_z"] + 0.3), 3.0, "#101015", n=24)
    emit_box(26.0, 50.0, 19.0, 43.0, Z["holder1"], Z["campcb1"], C["board"])

    # ---- 主板 + ESP32-S3-WROOM-1-N16R8 ----
    bx0m, bx1m = (W - D["main_pcb_w"]) / 2, (W + D["main_pcb_w"]) / 2
    emit_box(bx0m, bx1m, D["main_y0"], D["main_y0"] + D["main_pcb_d"], Z["main0"], Z["main1"], C["board"])
    for sx, sy in ((28.0, 21.0), (28.0, 41.0), (48.0, 21.0)):
        add_cyl(ax, (sx, sy, Z["campcb1"]), (sx, sy, Z["main0"]), 1.2, "#B0B0B8", n=14)
    mx0, mx1 = D["mod_x0"], D["mod_x0"] + D["mod_w"]
    my0m, my1m = D["mod_y0"], D["mod_y0"] + D["mod_d"]
    emit_box(mx0, mx1, my0m, my1m, Z["main1"], Z["mod1"], "#2A2A31")          # 屏蔽罩主体
    emit_box(mx0, mx1, my0m, my0m + 7.2, Z["main1"], Z["mod1"] - 0.35, "#3B3B45")  # 天线区（端部）
    emit_box(bx0m + 8, bx0m + 12.5, D["main_y0"] + 4, D["main_y0"] + 8.0, Z["main1"], Z["main1"] + 2.2, "#B9BFC7")  # 3.3V 电感
    emit_box(33.0, 42.0, 0.0, 3.0, 8.0, 11.5, "#C2C2C8")                     # USB-C

    # ---- 隔热板 ----
    emit_box(bx0m, bx1m, D["shield_y0"], D["shield_y1"], Z["shield0"], Z["shield1"], C["shield"], lw=0.3)

    # ---- 热敏机芯 ----
    y0, y1 = D["mech_y0"], D["mech_y0"] + D["mech_d"]
    cx0, cx1 = (W - D["mech_w"]) / 2, (W + D["mech_w"]) / 2
    emit_box(cx0, cx1, y0, y1, Z["mech0"], Z["mech0"] + 1.2, C["metal"])
    emit_box(14.0, 62.0, y1 - 5.6, y1, Z["mech0"] + 1.2, Z["mech0"] + 4.8, "#C6CBD2")
    emit_box(14.0, 62.0, y1 - 2.2, y1, Z["mech0"] + 4.8, Z["mech0"] + 5.3, "#8B9098")
    add_cyl(ax, (10.0, y1 - 4.0, Z["mech0"] + 6.6), (min(66.0, Xc), y1 - 4.0, Z["mech0"] + 6.6),
            4.0, C["dark"], n=28)
    add_cyl(ax, (5.5, y0 + 6.0, Z["mech0"] + 6.0), (20.0, y0 + 6.0, Z["mech0"] + 6.0),
            5.0, C["motor"], n=24)
    emit_box(30.0, 58.0, y0 + 0.8, y0 + 4.0, Z["mech0"] + 1.2, Z["mech0"] + 1.6, C["fpc"])

    # ---- 纸卷 Ø30 ----
    rz = (Z["roll0"] + Z["roll1"]) / 2
    add_cyl(ax, (9.0, D["roll_yc"], rz), (Xc, D["roll_yc"], rz), D["roll_d"] / 2, C["roll"], n=40)
    add_cyl(ax, (9.0, D["roll_yc"], rz), (Xc, D["roll_yc"], rz), D["roll_core"] / 2, C["core"], n=28)
    add_line(ax, [(20, D["roll_yc"], Z["roll0"]), (20, D["roll_yc"] - 1.5, Z["mech1"]),
                  (20, y1 - 3.0, Z["mech1"] - 5.0)], C["paper"], lw=2.4)

    # ---- 出纸口与已打印纸条 ----
    emit_box(13.0, 63.0, DEP - 1.6, DEP + 0.2, pz0, pz1, "#1C1C22")
    ang = np.radians(11)
    Ls = 28.0
    yn, zn = DEP, pz0 + 2.5
    yf, zf = DEP + Ls * np.cos(ang), pz0 + 2.5 + Ls * np.sin(ang)
    top = [(12.0, yn, zn + 0.15), (64.0, yn, zn + 0.15), (64.0, yf, zf + 0.15), (12.0, yf, zf + 0.15)]
    bot = [(12.0, yn, zn - 0.15), (64.0, yn, zn - 0.15), (64.0, yf, zf - 0.15), (12.0, yf, zf - 0.15)]
    add_faces(ax, [top, bot], C["paper"], lw=0.35)
    for k in range(3):
        d0, d1 = 4 + k * 7, 9 + k * 7
        y0p, z0p = DEP + d0 * np.cos(ang), pz0 + 2.5 + d0 * np.sin(ang) + 0.18
        y1p, z1p = DEP + d1 * np.cos(ang), pz0 + 2.5 + d1 * np.sin(ang) + 0.18
        ax.plot([24, 50 - k * 4], [y0p, y1p], [z0p, z1p], color=C["stroke"], lw=0.9, alpha=0.75)

    # ---- 前面板：扫描口、OLED ----
    emit_box(8.0, 68.0, DEP - 1.6, DEP + 0.1, sz0, sz1, "#1C1C22")
    emit_box(24.0, 52.0, DEP, DEP + 0.6, 10.5, 17.0, "#17171C")
    emit_box(25.0, 51.0, DEP + 0.1, DEP + 0.62, 11.2, 16.3, C["screen"])

    # ---- 尺寸标注 ----
    dc = "#3F3F4A"

    def dim(a, b):
        a = np.array(a, float); b = np.array(b, float)
        u = (b - a) / np.linalg.norm(b - a)
        add_line(ax, [a, b], dc, lw=0.9)
        for p_ in (a, b):
            add_line(ax, [p_ - u * 2.4, p_ + u * 2.4], dc, lw=0.9)

    dim((0, DEP + 9, 0), (W, DEP + 9, 0))
    dim((W + 8, 0, 0), (W + 8, DEP, 0))
    dim((-9, DEP + 9, 0), (-9, DEP + 9, H))
    fig.canvas.draw()
    FW, FH = fig.get_size_inches() * fig.dpi

    def label3d(x, y, z, txt, kind="num"):
        x2, y2, _ = proj3d.proj_transform(x, y, z, ax.get_proj())
        px, py = ax.transData.transform((x2, y2))
        fx, fy = px / FW, py / FH
        if kind == "num":
            fig.text(fx, fy, txt, fontsize=10.5, weight="bold", color="#1A1759",
                     ha="center", va="center", zorder=60,
                     bbox=dict(boxstyle="circle,pad=0.20", fc="white", ec="#4B3FE3", lw=0.8))
        else:
            fig.text(fx, fy, txt, fontsize=11, color="#26262E", ha="center", va="center",
                     zorder=60, bbox=dict(boxstyle="round,pad=0.22", fc="white", ec="none", alpha=0.92))

    marks = [
        ("1", 52, 44, 123), ("2", 44, 40, 94), ("3", 60, 44, 85.5),
        ("4", 52, 20, 83), ("5", 48, 44, 68), ("6", 52, 45, 36),
        ("7", 50, 42, 8.5),
    ]
    for t_, x_, y_, z_ in marks:
        label3d(x_, y_, z_, t_, "num")
    label3d(38, DEP + 16, 0, "76.0", "txt")
    label3d(W + 15, DEP / 2, 0, "58.0", "txt")
    label3d(-15, DEP + 9, H / 2, "133.0", "txt")

    # ---- 右侧说明面板 ----
    axl = fig.add_axes([0.725, 0.03, 0.265, 0.95])
    axl.set_axis_off()
    rows = [
        (C["roll"], "1  纸卷  58 宽 × Ø30"),
        (C["metal"], "2  热敏机芯  68.2 × 22.4 × 15"),
        (C["shield"], "3  隔热板  0.5 厚"),
        (C["board"], "4  主控板 66×50 + ESP32-S3 模组"),
        ("#C4C4CB", "5  摄像头模组  24 × 24"),
        (C["cone_out"], "6  方形锥台  58→16，高 60"),
        (C["paper"], "7  纸条  48 × 48（底部纸槽 58）"),
    ]
    axl.text(0.02, 0.985, "垂直堆叠方案 · 去掉 FPGA", fontsize=13, weight="bold", va="top")
    axl.text(0.02, 0.945, "单位 mm，外廓 76 × 58 × 133，壁厚 1.8", fontsize=9.2, color="#52525B", va="top")
    axl.text(0.02, 0.912, "图示为前右四分之一剖切", fontsize=9.2, color="#52525B", va="top")
    y = 0.865
    for col, name in rows:
        axl.add_patch(Rectangle((0.02, y - 0.016), 0.042, 0.026, transform=axl.transAxes,
                                facecolor=col, edgecolor="#55555F", lw=0.5))
        axl.text(0.082, y - 0.003, name, fontsize=9.0, va="center")
        y -= 0.048
    axl.text(0.02, 0.505, "高度堆叠（z 从底 0 起）", fontsize=10.5, weight="bold", va="top")
    stack = [
        "  0.0 –   1.8    底壳",
        "  1.8 –   4.0    纸槽平台",
        "  4.0 –   4.3    48×48 纸条",
        "  4.5 –  64.5    光学锥台  60.0",
        " 66.0 –  75.6    镜头 + 摄像头板",
        " 77.0 –  78.6    主控 PCB",
        " 78.6 –  81.7    ESP32-S3 模组 3.1",
        " 82.8 –  83.3    隔热板",
        " 84.5 –  99.5    热敏机芯  15.0",
        "100.0 – 130.0    纸卷 Ø30",
        "130.7 – 133.0    顶盖",
    ]
    y = 0.465
    for s_ in stack:
        axl.text(0.02, y, s_, fontsize=8.7, va="center", color="#26262E")
        y -= 0.032
    axl.text(0.02, 0.075, "主控：ESP32-S3-WROOM-1-N16R8", fontsize=8.8, va="center", color="#26262E")
    axl.text(0.02, 0.043, "前面板：扫描口 z 4–8，出纸口 z 85.5–91.5", fontsize=8.4, va="center", color="#52525B")
    axl.text(0.02, 0.015, "模组天线端朝后，远离机芯金属件", fontsize=8.4, va="center", color="#52525B")

    fig.patch.set_facecolor("white")
    fig.savefig("/workspace/fax-terminal/fax_vertical_stack_3d.png", dpi=170, facecolor="white")
    plt.close(fig)


def build_2d():
    """正视（x-z）与侧剖（y-z）带尺寸图。"""
    W, DEP, H = D["W"], D["DEP"], D["H"]
    fig = plt.figure(figsize=(14, 8.4), dpi=170)
    fig.patch.set_facecolor("white")
    dc = "#44444F"

    # ============ (a) 正视 x-z ============
    ax = fig.add_axes([0.03, 0.06, 0.38, 0.88])
    ax.set_aspect("equal")
    ax.set_xlim(-18, W + 30); ax.set_ylim(-26, H + 8)
    ax.axis("off")
    ax.add_patch(Rectangle((0, 0), W, H, fc="#F5F5F8", ec="#33333C", lw=1.4))
    ax.plot([0, W], [Z["mech1"] + 0.4] * 2, color="#55555F", lw=0.9, ls=(0, (4, 2)))

    def rect2(x0, x1, z0, z1, fc, ec="#33333C", lw=0.8):
        ax.add_patch(Rectangle((x0, z0), x1 - x0, z1 - z0, fc=fc, ec=ec, lw=lw))

    rect2(2, 74, 1.8, Z["tray"], C["tray"])
    rect2(14, 62, Z["tray"], Z["tray"] + 0.3, "#FFFFFF")
    cx = W / 2
    cone = [(cx - D["cone_bx"] / 2, Z["cone0"]), (cx + D["cone_bx"] / 2, Z["cone0"]),
            (cx + D["cone_tx"] / 2, Z["cone1"]), (cx - D["cone_tx"] / 2, Z["cone1"])]
    ax.add_patch(Polygon(cone, closed=True, fc="#EDE8DC", ec="#33333C", lw=0.9))
    rect2(cx - 6.5, cx + 6.5, Z["holder0"], Z["holder1"], "#CFCFD6")
    rect2(cx - 4.2, cx + 4.2, D["lens_z"], Z["holder0"], "#3A3A42")
    rect2(cx - 12, cx + 12, Z["holder1"], Z["campcb1"], C["board"])
    bx0m, bx1m = (W - D["main_pcb_w"]) / 2, (W + D["main_pcb_w"]) / 2
    rect2(bx0m, bx1m, Z["main0"], Z["main1"], C["board"])
    rect2(D["mod_x0"], D["mod_x0"] + D["mod_w"], Z["main1"], Z["mod1"], "#2A2A31")
    rect2(bx0m, bx1m, Z["shield0"], Z["shield1"], C["shield"])
    rect2(cx - D["mech_w"] / 2, cx + D["mech_w"] / 2, Z["mech0"], Z["mech1"], C["metal"])
    rect2(cx - 24, cx + 24, Z["mech0"] + 1.2, Z["mech0"] + 4.8, "#D3D7DC")
    rect2(cx - D["roll_len"] / 2, cx + D["roll_len"] / 2, Z["roll0"], Z["roll1"], "#FBFBF6")
    ax.plot([cx - 6, cx + 6], [(Z["roll0"] + Z["roll1"]) / 2] * 2, color="#8E8E9A", lw=0.8)
    rect2(24, 52, 10.5, 17.0, "#17171C")
    rect2(8, 68, *D["scan_slot"], fc="#2A2A32", ec="#33333C")
    rect2(8, 68, *D["print_slot"], fc="#2A2A32", ec="#33333C")

    def hdim(x0, x1, z, txt, up=2.0, fs=8.6):
        ax.annotate("", xy=(x0, z), xytext=(x1, z),
                    arrowprops=dict(arrowstyle="<->", color=dc, lw=0.9))
        ax.text((x0 + x1) / 2, z + up, txt, ha="center", va="bottom", fontsize=fs, color="#26262E")

    def vdim(x, z0, z1, txt, fs=8.6):
        ax.annotate("", xy=(x, z0), xytext=(x, z1),
                    arrowprops=dict(arrowstyle="<->", color=dc, lw=0.9))
        ax.text(x - 1.6, (z0 + z1) / 2, txt, rotation=90, ha="right", va="center",
                fontsize=fs, color="#26262E")

    hdim(0, W, -14, "76.0")
    hdim(cx - D["mech_w"] / 2, cx + D["mech_w"] / 2, -6, "68.2（机芯）")
    hdim(cx - D["cone_bx"] / 2, cx + D["cone_bx"] / 2, 19.5, "58.0")
    hdim(cx - 24, cx + 24, 26, "48.0（纸条）")
    vdim(-9, 0, H, "%.1f" % H)
    ax.annotate("扫描口 60×4", xy=(68, 6), xytext=(W + 3, 3),
                fontsize=7.8, color="#26262E", va="center", ha="left",
                arrowprops=dict(arrowstyle="-|>", color=dc, lw=0.6))
    ax.annotate("出纸口 60×6", xy=(68, 88.5), xytext=(W + 3, 88.5),
                fontsize=7.8, color="#26262E", va="center", ha="left",
                arrowprops=dict(arrowstyle="-|>", color=dc, lw=0.6))
    ax.annotate("前面板 OLED", xy=(52, 13.8), xytext=(W + 3, 13.8), fontsize=7.8,
                color="#26262E", va="center", ha="left",
                arrowprops=dict(arrowstyle="-|>", color=dc, lw=0.6))
    ax.annotate("ESP32-S3 模组\n3.1 厚", xy=(D["mod_x0"] + D["mod_w"], 80.2),
                xytext=(W + 3, 76), fontsize=7.8, color="#26262E", va="center", ha="left",
                arrowprops=dict(arrowstyle="-|>", color=dc, lw=0.6))
    ax.text(W + 3, Z["roll0"] + 22, "纸卷 58 宽", fontsize=7.8, color="#52525B", va="center")
    ax.text(W + 3, Z["cone0"] + 34, "锥台 58→16\n高 60", fontsize=7.8, color="#52525B", va="center")
    ax.set_title("(a) 正视 x–z", fontsize=11, loc="left")

    # ============ (b) 侧剖 y-z ============
    ax = fig.add_axes([0.46, 0.06, 0.52, 0.88])
    ax.set_aspect("equal")
    ax.set_xlim(-28, DEP + 46); ax.set_ylim(-26, H + 16)
    ax.axis("off")
    t = D["wall"]
    ax.add_patch(Rectangle((0, 0), DEP, t, fc="#DCDCE3", ec="#33333C", lw=1.0))
    ax.add_patch(Rectangle((0, H - t), DEP, t, fc="#DCDCE3", ec="#33333C", lw=1.0))
    ax.add_patch(Rectangle((0, 0), t, H, fc="#DCDCE3", ec="#33333C", lw=1.0))
    for (za, zb) in ((t, D["scan_slot"][0]), (D["scan_slot"][1], D["print_slot"][0]),
                     (D["print_slot"][1], H - t)):
        ax.add_patch(Rectangle((DEP - t, za), t, zb - za, fc="#DCDCE3", ec="#33333C", lw=1.0))
    ax.plot([t, DEP - t], [Z["mech1"] + 0.4] * 2, color="#55555F", lw=0.9, ls=(0, (4, 2)))

    def rects(y0, y1, z0, z1, fc, ec="#33333C", lw=0.8):
        ax.add_patch(Rectangle((y0, z0), y1 - y0, z1 - z0, fc=fc, ec=ec, lw=lw))

    rects(1.8, 56.2, 1.8, Z["tray"], C["tray"])
    rects(7.0, 55.0, Z["tray"], Z["tray"] + 0.3, "#FFFFFF")
    cy0, cy1 = (DEP - D["cone_by"]) / 2, (DEP + D["cone_by"]) / 2
    ty0, ty1 = (DEP - D["cone_ty"]) / 2, (DEP + D["cone_ty"]) / 2
    ax.add_patch(Polygon([(cy0, Z["cone0"]), (cy1, Z["cone0"]), (ty1, Z["cone1"]), (ty0, Z["cone1"])],
                         closed=True, fc="#EDE8DC", ec="#33333C", lw=0.9))
    rects(DEP / 2 - 6.5, DEP / 2 + 6.5, Z["holder0"], Z["holder1"], "#CFCFD6")
    rects(DEP / 2 - 4.2, DEP / 2 + 4.2, D["lens_z"], Z["holder0"], "#3A3A42")
    rects(DEP / 2 - 12, DEP / 2 + 12, Z["holder1"], Z["campcb1"], C["board"])
    rects(D["main_y0"], D["main_y0"] + D["main_pcb_d"], Z["main0"], Z["main1"], C["board"])
    rects(D["mod_y0"], D["mod_y0"] + D["mod_d"], Z["main1"], Z["mod1"], "#2A2A31")
    rects(D["mod_y0"], D["mod_y0"] + 7.2, Z["main1"], Z["mod1"] - 0.35, "#3B3B45")
    rects(D["shield_y0"], D["shield_y1"], Z["shield0"], Z["shield1"], C["shield"])
    rects(D["mech_y0"], D["mech_y0"] + D["mech_d"], Z["mech0"], Z["mech1"], C["metal"])
    rects(D["mech_y0"] + D["mech_d"] - 5.6, D["mech_y0"] + D["mech_d"],
          Z["mech0"] + 1.2, Z["mech0"] + 4.8, "#C6CBD2")
    ax.add_patch(plt.Circle((D["mech_y0"] + D["mech_d"] - 4.0, Z["mech0"] + 6.6), 4.0,
                            fc="#2E2E34", ec="#33333C", lw=0.8))
    rz = (Z["roll0"] + Z["roll1"]) / 2
    ax.add_patch(plt.Circle((D["roll_yc"], rz), D["roll_d"] / 2, fc="#FBFBF6", ec="#33333C", lw=1.0))
    ax.add_patch(plt.Circle((D["roll_yc"], rz), D["roll_core"] / 2, fc="#919199", ec="#33333C", lw=0.8))
    pz = D["print_slot"][0] + 2.5
    paper = [(DEP, pz - 0.2), (DEP + 30, pz + 5.8), (DEP + 30, pz + 6.2), (DEP, pz + 0.2)]
    ax.add_patch(Polygon(paper, closed=True, fc="#FFFFFF", ec="#44444F", lw=0.8))

    xdim = -13
    for z0, z1, txt in ((0, Z["tray"], "4.0"), (Z["cone0"], Z["cone1"], "60.0 锥台"),
                        (Z["mech0"], Z["mech1"], "15.0"), (Z["roll0"], Z["roll1"], "Ø30")):
        ax.annotate("", xy=(xdim, z0), xytext=(xdim, z1),
                    arrowprops=dict(arrowstyle="<->", color=dc, lw=0.9))
        ax.text(xdim - 1.8, (z0 + z1) / 2, txt, rotation=90, ha="right", va="center",
                fontsize=8.4, color="#26262E")
    ax.annotate("", xy=(0, -14), xytext=(DEP, -14),
                arrowprops=dict(arrowstyle="<->", color=dc, lw=0.9))
    ax.text(DEP / 2, -12, "58.0", ha="center", va="bottom", fontsize=8.6, color="#26262E")

    ax.annotate("纸卷 Ø30 × 58", xy=(D["roll_yc"] + 10, rz + 10.6), xytext=(DEP + 44, 126),
                fontsize=8.4, color="#26262E", ha="right", va="center",
                arrowprops=dict(arrowstyle="-", color="#6A6A76", lw=0.6))
    ax.annotate("热敏机芯 22.4 深", xy=(D["mech_y0"] + 18, Z["mech1"]),
                xytext=(DEP + 44, 102), fontsize=8.4, color="#26262E", ha="right", va="center",
                arrowprops=dict(arrowstyle="-", color="#6A6A76", lw=0.6))
    ax.annotate("ESP32-S3 模组\n18×25.5×3.1", xy=(D["mod_y0"] + D["mod_d"], 80.2),
                xytext=(DEP + 44, 76), fontsize=7.6, color="#26262E", ha="right", va="center",
                arrowprops=dict(arrowstyle="-", color="#6A6A76", lw=0.6))
    ax.annotate("摄像头", xy=(DEP / 2 + 6, (Z["holder0"] + Z["holder1"]) / 2),
                xytext=(DEP + 16, 69), fontsize=8.0, color="#26262E", ha="left", va="center",
                arrowprops=dict(arrowstyle="-", color="#6A6A76", lw=0.6))
    ax.text(DEP / 2, 30, "光学锥台\n内壁哑光黑", ha="center", va="center", fontsize=8.0)
    ax.text(4, H + 10, "顶盖分型面 z ≈ %.1f（换纸）" % (Z["mech1"] + 0.4), fontsize=8.2,
            color="#3F3F4A", va="center")
    ax.text(0, -22, "走纸方向：纸卷 → 机芯 → 前上方出纸口", fontsize=8.2, color="#3F3F4A", va="center")
    ax.set_title("(b) 侧剖 y–z（x = 38 中心面）", fontsize=11, loc="left")

    fig.text(0.03, 0.012, "单位 mm。纸卷 Ø30、机芯 68.2×22.4×15、模组 18×25.5×3.1、纸条 48×48 为器件/纸张尺寸；外壳 76×58×133 为设计取值。",
             fontsize=8.6, color="#52525B")
    fig.savefig("/workspace/fax-terminal/fax_vertical_stack_dims_2d.png", dpi=170, facecolor="white")
    plt.close(fig)


if __name__ == "__main__":
    build_3d()
    build_2d()
    print("saved: /workspace/fax-terminal/fax_vertical_stack_3d.png, /workspace/fax-terminal/fax_vertical_stack_dims_2d.png")
