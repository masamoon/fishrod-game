from pathlib import Path

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"


PALETTE = {
    "ink": (23, 28, 43, 255),
    "deep": (33, 68, 89, 255),
    "sea": (43, 146, 150, 255),
    "foam": (166, 232, 206, 255),
    "skin": (239, 180, 126, 255),
    "skin_shadow": (194, 112, 83, 255),
    "cap": (216, 69, 73, 255),
    "cap_dark": (141, 43, 60, 255),
    "shirt": (247, 220, 151, 255),
    "overalls": (42, 91, 151, 255),
    "boot": (88, 57, 48, 255),
    "brass": (239, 191, 75, 255),
    "brass_dark": (172, 112, 49, 255),
    "wood": (126, 82, 55, 255),
    "wood_dark": (77, 54, 49, 255),
    "stone": (83, 117, 123, 255),
    "stone_dark": (45, 70, 82, 255),
    "stone_light": (135, 170, 156, 255),
    "coral": (221, 101, 91, 255),
}


def ensure_dirs():
    for subdir in ("sprites", "tiles", "backgrounds", "ui"):
        (ASSETS / subdir).mkdir(parents=True, exist_ok=True)


def save(image: Image.Image, relative_path: str):
    image.save(ASSETS / relative_path)


def rect(draw: ImageDraw.ImageDraw, xy, color):
    draw.rectangle(xy, fill=color)


def outline(draw: ImageDraw.ImageDraw, xy, color=PALETTE["ink"]):
    draw.rectangle(xy, outline=color)


def frame_sheet(frame_size, frame_count):
    return Image.new("RGBA", (frame_size[0] * frame_count, frame_size[1]), (0, 0, 0, 0))


def draw_player_frame(sheet, frame, pose):
    x = frame * 32
    draw = ImageDraw.Draw(sheet)
    ink = PALETTE["ink"]

    # Rod pack and ponytail shadow.
    rect(draw, (x + 5, 14, x + 8, 25), PALETTE["wood_dark"])
    rect(draw, (x + 8, 12, x + 11, 14), PALETTE["cap_dark"])

    # Head, cap and hair.
    rect(draw, (x + 11, 7, x + 22, 18), ink)
    rect(draw, (x + 12, 8, x + 21, 17), PALETTE["skin"])
    rect(draw, (x + 10, 5, x + 22, 10), PALETTE["cap"])
    rect(draw, (x + 14, 3, x + 20, 6), PALETTE["cap"])
    rect(draw, (x + 22, 8, x + 27, 10), PALETTE["cap"])
    rect(draw, (x + 19, 12, x + 20, 13), ink)
    rect(draw, (x + 12, 16, x + 22, 18), PALETTE["skin_shadow"])

    # Torso.
    rect(draw, (x + 10, 19, x + 23, 30), ink)
    rect(draw, (x + 12, 20, x + 21, 29), PALETTE["shirt"])
    rect(draw, (x + 13, 24, x + 21, 31), PALETTE["overalls"])
    rect(draw, (x + 12, 21, x + 14, 25), PALETTE["overalls"])
    rect(draw, (x + 20, 21, x + 22, 25), PALETTE["overalls"])

    # Pose-specific arms and legs.
    if pose == "idle":
        rect(draw, (x + 7, 21, x + 11, 28), ink)
        rect(draw, (x + 8, 22, x + 10, 27), PALETTE["skin"])
        rect(draw, (x + 23, 21, x + 26, 27), ink)
        rect(draw, (x + 23, 22, x + 25, 26), PALETTE["skin"])
        rect(draw, (x + 12, 31, x + 15, 36), PALETTE["overalls"])
        rect(draw, (x + 19, 31, x + 22, 36), PALETTE["overalls"])
        rect(draw, (x + 10, 36, x + 15, 38), PALETTE["boot"])
        rect(draw, (x + 19, 36, x + 25, 38), PALETTE["boot"])
    elif pose == "run_a":
        rect(draw, (x + 6, 20, x + 10, 26), ink)
        rect(draw, (x + 7, 21, x + 9, 25), PALETTE["skin"])
        rect(draw, (x + 23, 22, x + 28, 25), ink)
        rect(draw, (x + 23, 22, x + 27, 24), PALETTE["skin"])
        rect(draw, (x + 10, 31, x + 14, 36), PALETTE["overalls"])
        rect(draw, (x + 19, 30, x + 25, 33), PALETTE["overalls"])
        rect(draw, (x + 8, 36, x + 14, 38), PALETTE["boot"])
        rect(draw, (x + 24, 33, x + 29, 35), PALETTE["boot"])
    elif pose == "run_b":
        rect(draw, (x + 6, 23, x + 12, 26), ink)
        rect(draw, (x + 7, 23, x + 11, 25), PALETTE["skin"])
        rect(draw, (x + 23, 20, x + 27, 27), ink)
        rect(draw, (x + 24, 21, x + 26, 26), PALETTE["skin"])
        rect(draw, (x + 11, 31, x + 17, 34), PALETTE["overalls"])
        rect(draw, (x + 20, 31, x + 23, 36), PALETTE["overalls"])
        rect(draw, (x + 7, 34, x + 13, 36), PALETTE["boot"])
        rect(draw, (x + 19, 36, x + 25, 38), PALETTE["boot"])
    elif pose == "jump":
        rect(draw, (x + 6, 18, x + 11, 23), ink)
        rect(draw, (x + 7, 19, x + 10, 22), PALETTE["skin"])
        rect(draw, (x + 22, 17, x + 27, 21), ink)
        rect(draw, (x + 23, 18, x + 26, 20), PALETTE["skin"])
        rect(draw, (x + 11, 31, x + 16, 34), PALETTE["overalls"])
        rect(draw, (x + 19, 31, x + 24, 34), PALETTE["overalls"])
        rect(draw, (x + 9, 34, x + 15, 36), PALETTE["boot"])
        rect(draw, (x + 22, 34, x + 27, 36), PALETTE["boot"])
    elif pose == "fall":
        rect(draw, (x + 5, 22, x + 11, 27), ink)
        rect(draw, (x + 6, 23, x + 10, 26), PALETTE["skin"])
        rect(draw, (x + 23, 22, x + 29, 27), ink)
        rect(draw, (x + 24, 23, x + 28, 26), PALETTE["skin"])
        rect(draw, (x + 12, 31, x + 15, 35), PALETTE["overalls"])
        rect(draw, (x + 20, 31, x + 23, 35), PALETTE["overalls"])
        rect(draw, (x + 10, 35, x + 15, 37), PALETTE["boot"])
        rect(draw, (x + 20, 35, x + 26, 37), PALETTE["boot"])
    else:
        rect(draw, (x + 6, 19, x + 11, 28), ink)
        rect(draw, (x + 7, 20, x + 10, 27), PALETTE["skin_shadow"])
        rect(draw, (x + 23, 19, x + 28, 28), ink)
        rect(draw, (x + 24, 20, x + 27, 27), PALETTE["skin_shadow"])
        rect(draw, (x + 12, 31, x + 15, 35), PALETTE["overalls"])
        rect(draw, (x + 20, 31, x + 23, 35), PALETTE["overalls"])
        rect(draw, (x + 10, 35, x + 15, 37), PALETTE["boot"])
        rect(draw, (x + 20, 35, x + 26, 37), PALETTE["boot"])

    # Rod handle on the player's back.
    rect(draw, (x + 6, 8, x + 7, 24), PALETTE["brass_dark"])
    rect(draw, (x + 5, 8, x + 8, 9), PALETTE["brass"])


def create_player():
    poses = ["idle", "run_a", "run_b", "jump", "fall", "hurt"]
    sheet = frame_sheet((32, 40), len(poses))
    for i, pose in enumerate(poses):
        draw_player_frame(sheet, i, pose)
    save(sheet, "sprites/player.png")


def create_fish():
    sheet = frame_sheet((36, 24), 2)
    for frame in range(2):
        x = frame * 36
        draw = ImageDraw.Draw(sheet)
        tail_shift = 1 if frame == 0 else -1
        rect(draw, (x + 7, 8, x + 27, 17), PALETTE["ink"])
        rect(draw, (x + 9, 9, x + 25, 16), PALETTE["coral"])
        rect(draw, (x + 12, 7, x + 20, 9), PALETTE["foam"])
        rect(draw, (x + 24, 11, x + 26, 13), PALETTE["ink"])
        rect(draw, (x + 28, 10 + tail_shift, x + 33, 14 + tail_shift), PALETTE["ink"])
        rect(draw, (x + 29, 11 + tail_shift, x + 32, 13 + tail_shift), PALETTE["coral"])
        rect(draw, (x + 5, 11, x + 8, 14), PALETTE["ink"])
        rect(draw, (x + 6, 12, x + 7, 13), PALETTE["brass"])
    save(sheet, "sprites/fish_enemy.png")


def create_crab():
    sheet = frame_sheet((36, 24), 2)
    for frame in range(2):
        x = frame * 36
        draw = ImageDraw.Draw(sheet)
        leg = 1 if frame == 0 else -1
        rect(draw, (x + 9, 9, x + 26, 18), PALETTE["ink"])
        rect(draw, (x + 11, 10, x + 24, 17), PALETTE["cap"])
        rect(draw, (x + 13, 8, x + 15, 10), PALETTE["ink"])
        rect(draw, (x + 21, 8, x + 23, 10), PALETTE["ink"])
        rect(draw, (x + 4, 10, x + 9, 13), PALETTE["ink"])
        rect(draw, (x + 26, 10, x + 31, 13), PALETTE["ink"])
        rect(draw, (x + 4, 14, x + 8, 16), PALETTE["cap"])
        rect(draw, (x + 27, 14, x + 31, 16), PALETTE["cap"])
        rect(draw, (x + 10, 18 + leg, x + 15, 20 + leg), PALETTE["ink"])
        rect(draw, (x + 20, 18 - leg, x + 25, 20 - leg), PALETTE["ink"])
    save(sheet, "sprites/crab_enemy.png")


def create_key():
    image = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    rect(draw, (4, 6, 12, 14), PALETTE["ink"])
    rect(draw, (6, 8, 10, 12), PALETTE["brass"])
    rect(draw, (11, 10, 20, 13), PALETTE["ink"])
    rect(draw, (12, 11, 19, 12), PALETTE["brass"])
    rect(draw, (17, 13, 20, 17), PALETTE["ink"])
    rect(draw, (18, 13, 19, 16), PALETTE["brass"])
    save(image, "sprites/key.png")
    save(image.resize((16, 16), Image.Resampling.NEAREST), "ui/key_icon.png")


def create_door():
    sheet = frame_sheet((48, 64), 2)
    draw = ImageDraw.Draw(sheet)
    for frame in range(2):
        x = frame * 48
        rect(draw, (x + 9, 10, x + 39, 63), PALETTE["ink"])
        rect(draw, (x + 12, 13, x + 36, 63), PALETTE["wood"])
        for stripe in (17, 25, 33):
            rect(draw, (x + stripe, 14, x + stripe + 2, 62), PALETTE["wood_dark"])
        rect(draw, (x + 12, 28, x + 36, 31), PALETTE["brass_dark"])
        rect(draw, (x + 30, 34, x + 34, 38), PALETTE["brass"])
        rect(draw, (x + 19, 4, x + 29, 14), PALETTE["stone_dark"])
        rect(draw, (x + 21, 6, x + 27, 13), PALETTE["stone_light"])
    # Open frame.
    rect(draw, (48 + 15, 16, 48 + 34, 62), (18, 24, 35, 255))
    rect(draw, (48 + 17, 18, 48 + 32, 60), (43, 68, 89, 255))
    rect(draw, (48 + 24, 20, 48 + 30, 58), PALETTE["wood_dark"])
    save(sheet, "sprites/door.png")


def create_hook_and_ring():
    hook = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    draw = ImageDraw.Draw(hook)
    rect(draw, (7, 1, 9, 11), PALETTE["ink"])
    rect(draw, (8, 2, 8, 10), PALETTE["brass"])
    rect(draw, (6, 10, 12, 13), PALETTE["ink"])
    rect(draw, (7, 10, 11, 12), PALETTE["brass"])
    rect(draw, (11, 7, 13, 10), PALETTE["ink"])
    save(hook, "sprites/hook.png")

    ring = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(ring)
    draw.ellipse((7, 7, 25, 25), fill=PALETTE["ink"])
    draw.ellipse((10, 10, 22, 22), fill=(0, 0, 0, 0))
    draw.ellipse((9, 8, 23, 22), outline=PALETTE["brass"], width=2)
    rect(draw, (14, 2, 18, 8), PALETTE["ink"])
    rect(draw, (15, 3, 17, 8), PALETTE["brass_dark"])
    save(ring, "sprites/hook_ring.png")


def create_tiles():
    stone = Image.new("RGBA", (32, 32), PALETTE["stone"])
    draw = ImageDraw.Draw(stone)
    rect(draw, (0, 0, 31, 31), PALETTE["stone_dark"])
    rect(draw, (2, 2, 29, 29), PALETTE["stone"])
    for y in (9, 20):
        rect(draw, (2, y, 29, y + 1), PALETTE["stone_dark"])
    for x in (10, 22):
        rect(draw, (x, 2, x + 1, 10), PALETTE["stone_dark"])
    for x in (5, 18, 27):
        rect(draw, (x, 20, x + 1, 29), PALETTE["stone_dark"])
    rect(draw, (4, 4, 12, 5), PALETTE["stone_light"])
    rect(draw, (17, 13, 25, 14), PALETTE["stone_light"])
    save(stone, "tiles/stone.png")

    grass = Image.new("RGBA", (32, 32), PALETTE["stone"])
    grass.paste(stone, (0, 0))
    draw = ImageDraw.Draw(grass)
    rect(draw, (0, 0, 31, 5), PALETTE["foam"])
    for x in range(0, 32, 4):
        rect(draw, (x, 4, x + 2, 8), PALETTE["sea"])
    save(grass, "tiles/stone_foam.png")

    plank = Image.new("RGBA", (32, 32), PALETTE["wood"])
    draw = ImageDraw.Draw(plank)
    rect(draw, (0, 0, 31, 31), PALETTE["wood_dark"])
    for y in range(2, 30, 9):
        rect(draw, (2, y, 29, y + 6), PALETTE["wood"])
        rect(draw, (2, y + 6, 29, y + 7), PALETTE["wood_dark"])
        rect(draw, (8, y + 2, 11, y + 3), PALETTE["brass_dark"])
        rect(draw, (22, y + 3, 25, y + 4), PALETTE["brass_dark"])
    save(plank, "tiles/plank.png")


def create_heart():
    image = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    rect(draw, (3, 4, 6, 7), PALETTE["ink"])
    rect(draw, (9, 4, 12, 7), PALETTE["ink"])
    rect(draw, (2, 7, 13, 11), PALETTE["ink"])
    rect(draw, (5, 11, 10, 14), PALETTE["ink"])
    rect(draw, (4, 5, 6, 7), PALETTE["cap"])
    rect(draw, (9, 5, 11, 7), PALETTE["cap"])
    rect(draw, (3, 8, 12, 10), PALETTE["cap"])
    rect(draw, (6, 11, 9, 12), PALETTE["cap"])
    save(image, "ui/heart.png")


def create_background():
    image = Image.new("RGBA", (960, 540), (84, 183, 190, 255))
    draw = ImageDraw.Draw(image)
    # Sky bands, ocean, distant bridge, and chunky clouds.
    for y in range(0, 260, 16):
        color = (84 - y // 12, 183 - y // 20, 190 + y // 20, 255)
        rect(draw, (0, y, 959, y + 15), color)
    rect(draw, (0, 260, 959, 539), (35, 119, 143, 255))
    for y in range(280, 540, 36):
        rect(draw, (0, y, 959, y + 3), (93, 198, 189, 255))
    for x in range(0, 960, 96):
        rect(draw, (x + 8, 232, x + 70, 238), (35, 79, 99, 255))
        rect(draw, (x + 34, 210, x + 39, 260), (35, 79, 99, 255))
    for cloud in ((120, 72), (450, 104), (720, 58)):
        cx, cy = cloud
        rect(draw, (cx, cy, cx + 80, cy + 18), (214, 241, 222, 255))
        rect(draw, (cx + 18, cy - 12, cx + 58, cy + 26), (214, 241, 222, 255))
        rect(draw, (cx + 86, cy + 7, cx + 130, cy + 22), (214, 241, 222, 255))
    save(image, "backgrounds/harbor.png")


def main():
    ensure_dirs()
    create_player()
    create_fish()
    create_crab()
    create_key()
    create_door()
    create_hook_and_ring()
    create_tiles()
    create_heart()
    create_background()


if __name__ == "__main__":
    main()
