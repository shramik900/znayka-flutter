"""High-precision 3D sprite cropper for the Znayka app.

Crop boxes are normalised (x1, y1, x2, y2) fractions of the reference collages
and converted with ``int(x * W)`` / ``int(y * H)``.  Coordinates are refined so
that every sprite is clean artwork with no baked UI text or neighbouring tiles.
Also performs edge flood-fill background removal for the kitten mascot and
extracts the colourful 3D navigation icons from the reference sidebar.
"""
import os
from collections import deque

import numpy as np
from PIL import Image, ImageChops, ImageDraw

REF_DIR = '/home/ubuntu/AntiGem/references'
OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'assets', 'images')
os.makedirs(OUT_DIR, exist_ok=True)

ref1 = Image.open(os.path.join(REF_DIR, '1.webp')).convert('RGBA')
ref2 = Image.open(os.path.join(REF_DIR, '8372.png')).convert('RGBA')
ref3 = Image.open(os.path.join(REF_DIR, '8373.png')).convert('RGBA')

# (reference, (x1, y1, x2, y2), options)
CROPS = {
    # ---------------- Home screen (1.webp) ----------------
    'logo_book.png': (ref1, (0.0467, 0.0191, 0.1388, 0.1190), {'round_corners': 16}),
    # Full upper sky scene: castle in the clouds, white rocketship and ringed planet.
    'castle_sky_bg.png': (ref1, (0.19, 0.00, 0.99, 0.38), {}),
    # Boy + robot hero: BFS edge flood-fill removes the sky (tolerance=40).
    'hero_boy_robot.png': (ref1, (0.45, 0.01, 0.73, 0.36), {'hero_sky': 40}),
    'avatar_ivan.png': (ref1, (0.838, 0.066, 0.892, 0.164), {'round_corners': 22}),
    # Kitten mascot + «Ты можешь больше!» sign: BFS edge flood-fill tolerance=36.
    'cat_mascot.png': (ref1, (0.83, 0.65, 0.99, 0.98), {'cat_flood_fill': 36}),
    'subj_math.png': (ref1, (0.1902, 0.4038, 0.2978, 0.5122), {'round_corners': 20}),
    'subj_rus.png': (ref1, (0.3182, 0.4038, 0.4258, 0.5122), {'round_corners': 20}),
    'subj_phys.png': (ref1, (0.4498, 0.4038, 0.5574, 0.5122), {'round_corners': 20}),
    'subj_chem.png': (ref1, (0.5813, 0.4038, 0.6890, 0.5122), {'round_corners': 20}),
    'subj_bio.png': (ref1, (0.7130, 0.4038, 0.8206, 0.5122), {'round_corners': 20}),
    'subj_hist.png': (ref1, (0.1902, 0.6111, 0.2978, 0.7141), {'round_corners': 20}),
    'subj_geo.png': (ref1, (0.3182, 0.6111, 0.4258, 0.7141), {'round_corners': 20}),
    'subj_cs.png': (ref1, (0.4498, 0.6111, 0.5574, 0.7141), {'round_corners': 20}),
    'subj_tat.png': (ref1, (0.5813, 0.6111, 0.6890, 0.7141), {'round_corners': 20}),
    'subj_tat_lit.png': (ref1, (0.7130, 0.6111, 0.8206, 0.7141), {'round_corners': 20}),
    'icon_cup.png': (ref1, (0.1854, 0.7843, 0.2703, 0.9479), {'round_corners': 24}),
    'icon_gamepad.png': (ref1, (0.4079, 0.7886, 0.4844, 0.9479), {'round_corners': 24}),
    'icon_chest.png': (ref1, (0.6196, 0.7886, 0.6889, 0.9479), {'round_corners': 24}),
    # Gift only: the crop ends before the stray blue «Б / и» letters on the right.
    'icon_gift.png': (ref1, (0.020, 0.875, 0.056, 0.955), {'clean_right_blue': True}),
    # ---------------- Portrait collage (8373.png) ----------------
    'game_scales.png': (ref3, (0.498, 0.524, 0.566, 0.556), {'round_corners': 14}),
    'game_abc.png': (ref3, (0.578, 0.524, 0.650, 0.556), {'round_corners': 14}),
    'game_lab.png': (ref3, (0.668, 0.524, 0.738, 0.556), {'round_corners': 14}),
    'game_globe.png': (ref3, (0.496, 0.596, 0.566, 0.635), {'round_corners': 14}),
    'game_history.png': (ref3, (0.578, 0.596, 0.650, 0.635), {'round_corners': 14}),
    'game_robot.png': (ref3, (0.668, 0.596, 0.738, 0.635), {'round_corners': 14}),
    'pizza_fraction.png': (ref3, (0.103, 0.578, 0.212, 0.648), {}),
    'trophy_big.png': (ref3, (0.035, 0.782, 0.210, 0.838), {}),
    'gift_big.png': (ref3, (0.782, 0.760, 0.962, 0.839), {}),
    # ---------------- Landscape collage (8372.png) ----------------
    'subj_env.png': (ref2, (0.548, 0.058, 0.600, 0.118), {'round_corners': 16}),
    'subj_lit.png': (ref2, (0.425, 0.232, 0.478, 0.288), {'round_corners': 16}),
    'boy_graduate.png': (ref2, (0.892, 0.052, 0.998, 0.290), {}),
    'robot_quiz.png': (ref2, (0.174, 0.372, 0.250, 0.546), {}),
    'robot_settings.png': (ref2, (0.666, 0.580, 0.742, 0.736), {}),
    'boy_help.png': (ref2, (0.892, 0.572, 0.998, 0.728), {}),
}

# Colourful 3D sidebar icons from the 1.webp left navigation column.
NAV_ICONS = {
    'nav_home.png': (0.238, 0.294),
    'nav_school.png': (0.318, 0.374),
    'nav_classes.png': (0.395, 0.449),
    'nav_olympiads.png': (0.469, 0.520),
    'nav_exams.png': (0.535, 0.591),
    'nav_games.png': (0.602, 0.655),
    'nav_achievements.png': (0.673, 0.720),
    'nav_settings.png': (0.733, 0.788),
    'nav_help.png': (0.801, 0.856),
}

# Full 3D subject tiles (dome + keycap + baked label) from 1.webp.
TILE_CROPS = {
    'tile_math.png': (0.185, 0.365, 0.318, 0.615),
    'tile_rus.png': (0.312, 0.365, 0.444, 0.615),
    'tile_phys.png': (0.438, 0.365, 0.570, 0.615),
    'tile_chem.png': (0.564, 0.365, 0.696, 0.615),
    'tile_bio.png': (0.690, 0.365, 0.822, 0.615),
    'tile_hist.png': (0.185, 0.610, 0.318, 0.858),
    'tile_geo.png': (0.312, 0.610, 0.444, 0.858),
    'tile_cs.png': (0.438, 0.610, 0.570, 0.858),
    'tile_tat.png': (0.564, 0.610, 0.696, 0.858),
    'tile_tat_lit.png': (0.690, 0.610, 0.822, 0.858),
}


def _flood_fill(mask, seeds, connectivity=4):
    """BFS flood fill over a boolean mask starting from a list of (x, y)."""
    h, w = mask.shape
    visited = np.zeros_like(mask)
    queue = deque()
    for x, y in seeds:
        if 0 <= x < w and 0 <= y < h and mask[y, x] and not visited[y, x]:
            visited[y, x] = True
            queue.append((x, y))
    nbrs = ((1, 0), (-1, 0), (0, 1), (0, -1))
    if connectivity == 8:
        nbrs = nbrs + ((1, 1), (-1, -1), (1, -1), (-1, 1))
    while queue:
        x, y = queue.popleft()
        for dx, dy in nbrs:
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h and mask[ny, nx] and not visited[ny, nx]:
                visited[ny, nx] = True
                queue.append((nx, ny))
    return visited


def _flood_region(mask, seeds):
    """4-connected flood fill returning the visited boolean mask."""
    h, w = mask.shape
    visited = np.zeros_like(mask, dtype=bool)
    q = deque()
    for x, y in seeds:
        if 0 <= x < w and 0 <= y < h and mask[y, x] and not visited[y, x]:
            visited[y, x] = True
            q.append((x, y))
    while q:
        x, y = q.popleft()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h and mask[ny, nx] and not visited[ny, nx]:
                visited[ny, nx] = True
                q.append((nx, ny))
    return visited


def _border_seeds(h, w):
    seeds = []
    for x in range(w):
        seeds.append((x, 0))
        seeds.append((x, h - 1))
    for y in range(h):
        seeds.append((0, y))
        seeds.append((w - 1, y))
    return seeds


def _largest_component(alpha, min_area=1):
    """Keep only meaningful connected alpha components (drops stray specks)."""
    h, w = alpha.shape
    seen = np.zeros_like(alpha, dtype=bool)
    keep = np.zeros_like(alpha, dtype=bool)
    comps = []
    for y in range(h):
        for x in range(w):
            if alpha[y, x] and not seen[y, x]:
                seen[y, x] = True
                q = deque([(x, y)])
                pts = []
                while q:
                    cx, cy = q.popleft()
                    pts.append((cx, cy))
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        nx, ny = cx + dx, cy + dy
                        if 0 <= nx < w and 0 <= ny < h and alpha[ny, nx] and not seen[ny, nx]:
                            seen[ny, nx] = True
                            q.append((nx, ny))
                comps.append(pts)
    for pts in comps:
        if len(pts) >= min_area:
            for x, y in pts:
                keep[y, x] = True
    return keep, comps


def _tight_crop_rgba(rgba, pad=2):
    ys, xs = np.where(rgba[:, :, 3] > 10)
    if len(xs) == 0:
        return rgba
    h, w = rgba.shape[:2]
    x0 = max(0, int(xs.min()) - pad)
    x1 = min(w, int(xs.max()) + pad + 1)
    y0 = max(0, int(ys.min()) - pad)
    y1 = min(h, int(ys.max()) + pad + 1)
    return np.ascontiguousarray(rgba[y0:y1, x0:x1])


def _remove_hero_sky(img, tolerance=40):
    """Remove the sky around the boy + robot hero via BFS flood-fill.

    A per-row model of the blue sky gradient keeps the fill from leaking into
    the robot's blue parts, hoodie or hair.  Only the largest foreground
    component (the boy + robot) is kept, trimming stray clouds/castle slivers.
    """
    arr = np.array(img.convert('RGB')).astype(float)
    h, w = arr.shape[:2]
    yy = np.arange(h)[:, None]
    t = np.clip(yy / 250.0, 0.0, 1.0)
    top = np.array([28.0, 113.0, 244.0])
    bot = np.array([178.0, 214.0, 253.0])
    sky = top[None, None, :] * (1 - t[:, :, None]) + bot[None, None, :] * t[:, :, None]
    xx = np.arange(w)[None, :]
    right_dark = ((xx / max(1, w - 1)) ** 1.3)[:, :, None] * (1 - t[:, :, None]) * np.array(
        [25.0, 30.0, 12.0]
    )[None, None, :]
    sky = sky - right_dark
    dist = np.linalg.norm(arr - sky, axis=2)

    # Seed only the top edge and upper side edges: the bottom edge touches the
    # robot's pale torso, which would otherwise be flooded as "sky".
    seeds = [(x, 0) for x in range(w)]
    for y in range(int(0.62 * h)):
        seeds.append((0, y))
        seeds.append((w - 1, y))
    bg = _flood_region(dist <= tolerance, seeds)
    fg = ~bg
    keep, _ = _largest_component(fg)

    out = np.array(img.convert('RGBA'))
    out[~keep, 3] = 0
    return Image.fromarray(_tight_crop_rgba(out), 'RGBA')


def _remove_cat_background(img, tolerance=36):
    """Remove the outer background around the kitten mascot and its sign.

    Two-phase BFS edge flood-fill: first clear the exterior card/sky backdrop
    (tolerance steps of 36 RGB units) outside a protective silhouette mask,
    then clean saturated blue gaps inside the silhouette while preserving the
    white fur and the pale «Ты можешь больше!» sign.  Only the lower foreground
    components (kitten, tail, sign) are kept, which drops the card icons above.
    """
    arr = np.array(img.convert('RGB'))
    a = arr.astype(np.int32)
    h, w = arr.shape[:2]
    r, g, b = a[:, :, 0], a[:, :, 1], a[:, :, 2]
    lum = (r + g + b) / 3.0

    # Protective silhouette inside which flood-fill stops.
    prot_img = Image.new('L', (w, h), 0)
    d = ImageDraw.Draw(prot_img)
    d.ellipse([int(0.06 * w), int(0.08 * h), int(0.93 * w), int(0.82 * h)], fill=255)
    d.polygon(
        [(0.27 * w, 0.36 * h), (0.32 * w, 0.13 * h), (0.49 * w, 0.19 * h), (0.45 * w, 0.36 * h)],
        fill=255,
    )
    d.polygon(
        [(0.61 * w, 0.20 * h), (0.78 * w, 0.12 * h), (0.85 * w, 0.36 * h), (0.68 * w, 0.36 * h)],
        fill=255,
    )
    d.ellipse([int(0.76 * w), int(0.28 * h), w + 10, int(0.82 * h)], fill=255)
    d.rounded_rectangle([0, int(0.60 * h), w, h], radius=12, fill=255)
    prot = np.array(prot_img) > 0

    # Interior of the glowing sign: never treated as sky background.
    sign_img = Image.new('L', (w, h), 0)
    ImageDraw.Draw(sign_img).rounded_rectangle(
        [int(0.035 * w), int(0.625 * h), int(0.955 * w), h + 5], radius=14, fill=255
    )
    sign = np.array(sign_img) > 0

    border = _border_seeds(h, w)
    outer_mask = ~prot
    outer = np.zeros((h, w), dtype=bool)
    q = deque()
    for x, y in border:
        if outer_mask[y, x] and not outer[y, x]:
            outer[y, x] = True
            q.append((x, y))
    while q:
        x, y = q.popleft()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h and outer_mask[ny, nx] and not outer[ny, nx]:
                if np.linalg.norm(a[y, x] - a[ny, nx]) <= tolerance:
                    outer[ny, nx] = True
                    q.append((nx, ny))

    strict = (b > 165) & (b - r > 42) & (b - g > 22) & (lum > 90)
    inner_allowed = prot & ~sign
    seeds = []
    ys, xs = np.where(outer)
    for x, y in zip(xs, ys):
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = int(x + dx), int(y + dy)
            if 0 <= nx < w and 0 <= ny < h and inner_allowed[ny, nx] and strict[ny, nx]:
                seeds.append((nx, ny))
    inner = _flood_region(strict & inner_allowed, seeds)
    bg = outer | inner

    keep, comps = _largest_component(~bg, min_area=60)
    # Drop the disconnected bow icons at the top of the crop.
    top_limit = int(0.32 * h)
    for pts in comps:
        if len(pts) < 60 or max(p[1] for p in pts) < top_limit:
            for x, y in pts:
                keep[y, x] = False

    out = np.array(img.convert('RGBA'))
    out[~keep, 3] = 0
    return Image.fromarray(_tight_crop_rgba(out), 'RGBA')


def _edge_grad_score_x(a, x, y1, y2):
    """Robust colour-difference score for a vertical tile edge at column x."""
    h, w, _ = a.shape
    if x - 4 < 0 or x + 5 > w:
        return 0.0
    inside = a[y1:y2, x + 1:x + 5].mean(axis=1)
    outside = a[y1:y2, x - 4:x].mean(axis=1)
    d = np.abs(inside - outside).sum(axis=1)
    return float(np.percentile(d, 40))


def _edge_grad_score_y(a, y, x1, x2):
    """Robust colour-difference score for a horizontal tile edge at row y."""
    h, w, _ = a.shape
    if y - 4 < 0 or y + 5 > h:
        return 0.0
    inside = a[y + 1:y + 5, x1:x2].mean(axis=0)
    outside = a[y - 4:y, x1:x2].mean(axis=0)
    d = np.abs(inside - outside).sum(axis=1)
    return float(np.percentile(d, 40))


def _sky_fraction(region):
    if region.size == 0:
        return 0.0
    r, g, b = region[:, :, 0], region[:, :, 1], region[:, :, 2]
    sky = (b >= 185) & (g >= 155) & (r >= 75) & (b >= r - 25) & (b >= g - 20)
    return float(sky.mean())


def snap_tile_crop(img, box):
    """Auto-snap a full 3D subject tile inside a rough normalised search box.

    Finds the tight bounding box of the saturated 3D tile (dome + keycap base)
    using robust per-edge colour gradients, with a prior on the standard tile
    width/height and a sky-fraction bias on the left edge so narrow sky gaps
    between tiles are preferred over the neighbouring tile.  Applies a smooth
    rounded alpha mask with radius 16% of the smaller side.
    """
    a = np.array(img.convert('RGB')).astype(float)
    W, H = img.size
    x1, y1, x2, y2 = box
    bx1, bx2 = int(x1 * W), int(x2 * W)
    by1, by2 = int(y1 * H), int(y2 * H)

    xc1, xc2 = bx1 + 24, bx2 - 26
    ty = max(
        range(by1 - 26, min(H - 8, by1 + 30)),
        key=lambda y: _edge_grad_score_y(a, y, xc1, xc2),
    )
    by = max(
        range(ty + 172, min(H - 5, ty + 186)),
        key=lambda y: _edge_grad_score_y(a, y, xc1, xc2),
    )

    yc1, yc2 = ty + 28, by - 28
    rx = max(
        range(bx2 - 30, bx2 - 4),
        key=lambda x: _edge_grad_score_x(a, x, yc1, yc2),
    )
    best_lx = None
    for lx in range(max(5, bx1 - 10), bx1 + 24):
        cw = rx - lx
        if not (185 <= cw <= 212):
            continue
        left_x1 = max(0, lx - 8)
        left_x2 = max(0, lx - 2)
        sf = _sky_fraction(a[yc1:yc2, left_x1:left_x2])
        score = _edge_grad_score_x(a, lx, yc1, yc2) + 120.0 * sf - 2.0 * abs(cw - 198)
        if best_lx is None or score > best_lx[0]:
            best_lx = (score, lx)
    lx = best_lx[1] if best_lx else bx1

    crop = img.crop((lx, ty, rx + 1, by + 1)).convert('RGBA')
    cw, ch = crop.size
    radius = int(min(cw, ch) * 0.16)
    scale = 4
    mask_big = Image.new('L', (cw * scale, ch * scale), 0)
    ImageDraw.Draw(mask_big).rounded_rectangle(
        [0, 0, cw * scale - 1, ch * scale - 1], radius=radius * scale, fill=255
    )
    mask = mask_big.resize((cw, ch), Image.LANCZOS)
    crop.putalpha(mask)
    return crop


def _remove_nav_background(img, name):
    """Remove pale sidebar backdrop from a navigation icon and trim it."""
    arr = np.array(img)
    r = arr[:, :, 0].astype(int)
    g = arr[:, :, 1].astype(int)
    b = arr[:, :, 2].astype(int)
    h, w = r.shape
    if name == 'nav_home.png':
        # Active «Главная» pill is saturated blue; keep the white 3D house glyph.
        lum = (r + g + b) / 3
        sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
        keep = (lum > 195) & (sat < 40)
        out = arr.copy()
        out[~keep, 3] = 0
    else:
        bg = (
            (b > 230) & (g > 188) & (r > 115) & (b - r > 22) & (g - r > 4)
        ) | ((r > 212) & (g > 217) & (b > 222))
        border = []
        for x in range(w):
            border.extend([(x, 0), (x, h - 1)])
        for y in range(h):
            border.extend([(0, y), (w - 1, y)])
        vis = _flood_fill(bg, border)
        out = arr.copy()
        out[vis, 3] = 0

    alpha = out[:, :, 3] > 15
    # Keep meaningful connected components, dropping stray border slivers.
    seen = np.zeros_like(alpha)
    comps = []
    for y in range(h):
        for x in range(w):
            if alpha[y, x] and not seen[y, x]:
                q = deque([(x, y)])
                seen[y, x] = True
                pts = []
                while q:
                    cx, cy = q.popleft()
                    pts.append((cx, cy))
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1),
                                   (1, 1), (-1, -1), (1, -1), (-1, 1)):
                        nx, ny = cx + dx, cy + dy
                        if 0 <= nx < w and 0 <= ny < h and alpha[ny, nx] and not seen[ny, nx]:
                            seen[ny, nx] = True
                            q.append((nx, ny))
                comps.append(pts)

    if comps:
        max_area = max(len(p) for p in comps)
        keepmask = np.zeros_like(alpha)
        selected = []
        for pts in comps:
            xs = [p[0] for p in pts]
            ys = [p[1] for p in pts]
            cw = max(xs) - min(xs) + 1
            ch = max(ys) - min(ys) + 1
            # Drop long thin UI lines and tiny noise specks.
            if cw > ch * 3.5 and ch < 12:
                continue
            if name == 'nav_home.png':
                if len(pts) != max_area:
                    continue
            elif len(pts) < max(18, max_area * 0.08):
                continue
            selected.append(pts)
        for pts in selected:
            for x, y in pts:
                keepmask[y, x] = True
        out[~keepmask, 3] = 0

    ys, xs = np.where(out[:, :, 3] > 10)
    if len(xs) == 0:
        return Image.fromarray(out, 'RGBA')
    bx0 = max(0, int(xs.min()) - 2)
    bx1 = min(w, int(xs.max()) + 3)
    by0 = max(0, int(ys.min()) - 2)
    by1 = min(h, int(ys.max()) + 3)
    return Image.fromarray(out, 'RGBA').crop((bx0, by0, bx1, by1))


def crop_normalised(img, box, opts):
    w, h = img.size
    x1, y1, x2, y2 = box
    px = (int(x1 * w), int(y1 * h), int(x2 * w), int(y2 * h))
    crop = img.crop(px).convert('RGBA')
    cw, ch = crop.size

    if opts.get('hero_sky'):
        crop = _remove_hero_sky(crop, tolerance=int(opts['hero_sky']))
        cw, ch = crop.size

    if opts.get('cat_flood_fill'):
        crop = _remove_cat_background(crop, tolerance=int(opts['cat_flood_fill']))
        cw, ch = crop.size

    if opts.get('round_corners'):
        r = min(int(opts['round_corners']), cw // 2, ch // 2)
        mask = Image.new('L', (cw, ch), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            [(0, 0), (cw - 1, ch - 1)], radius=r, fill=255)
        crop.putalpha(ImageChops.multiply(crop.getchannel('A'), mask))

    if opts.get('clean_right_blue'):
        # Erase any stray saturated blue lettering near the right edge.
        pixels = crop.load()
        edge = max(1, int(cw * 0.16))
        for yy in range(ch):
            for xx in range(cw - edge, cw):
                r, g, b, a = pixels[xx, yy]
                if b > 130 and b > r + 30 and b > g + 15:
                    pixels[xx, yy] = (r, g, b, 0)
    return crop


def main():
    for junk in ['1.webp', '8372.png', '8373.png', 'games_scales.png']:
        p = os.path.join(OUT_DIR, junk)
        if os.path.exists(p):
            os.remove(p)

    for name, (img, box, opts) in CROPS.items():
        crop = crop_normalised(img, box, opts)
        path = os.path.join(OUT_DIR, name)
        crop.save(path, 'PNG', optimize=True)
        print(f'{name:24s} {crop.width:4d}x{crop.height:<4d} {os.path.getsize(path) // 1024:4d} KB')

    w, h = ref1.size
    x1, x2 = int(0.018 * w), int(0.065 * w)
    for name, (y1, y2) in NAV_ICONS.items():
        icon = ref1.crop((x1, int(y1 * h), x2, int(y2 * h))).convert('RGBA')
        icon = _remove_nav_background(icon, name)
        path = os.path.join(OUT_DIR, name)
        icon.save(path, 'PNG', optimize=True)
        print(f'{name:24s} {icon.width:4d}x{icon.height:<4d} {os.path.getsize(path) // 1024:4d} KB')

    for name, box in TILE_CROPS.items():
        tile = snap_tile_crop(ref1, box)
        path = os.path.join(OUT_DIR, name)
        tile.save(path, 'PNG', optimize=True)
        print(f'{name:24s} {tile.width:4d}x{tile.height:<4d} {os.path.getsize(path) // 1024:4d} KB')

    print(f'\nSaved {len(CROPS) + len(NAV_ICONS) + len(TILE_CROPS)} high-precision 3D sprites to {OUT_DIR}')


if __name__ == '__main__':
    main()
