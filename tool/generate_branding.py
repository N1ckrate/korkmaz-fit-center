"""Programmatic branding generator for Korkmaz Fit Center.

Generates:
- 1024x1024 master app icon (opaque RGB, 2x supersampled with Lanczos downsampling)
- Transparent emblem & launch screen images
- All required iOS AppIcon.appiconset PNGs + Contents.json
- iOS LaunchImage.imageset PNGs + dark LaunchScreen.storyboard
- Web favicons & PWA icons
"""

from __future__ import annotations

import json
import math
import os
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent

OBSIDIAN = (10, 11, 15)
CHARCOAL = (22, 24, 32)
CRIMSON = (255, 59, 48)
CRIMSON_DARK = (180, 24, 24)
AMBER = (255, 159, 10)
WHITE = (245, 247, 250)
SILVER = (186, 194, 208)


def _load_font(size: int, bold: bool = True) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    candidates = (
        [
            r"C:\Windows\Fonts\segoeuib.ttf",
            r"C:\Windows\Fonts\arialbd.ttf",
            r"C:\Windows\Fonts\calibrib.ttf",
            "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        ]
        if bold
        else [
            r"C:\Windows\Fonts\segoeui.ttf",
            r"C:\Windows\Fonts\arial.ttf",
            "/System/Library/Fonts/Supplemental/Arial.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        ]
    )
    for path in candidates:
        if os.path.exists(path):
            try:
                return ImageFont.truetype(path, size)
            except OSError:
                continue
    return ImageFont.load_default()


def _hex_points(cx: float, cy: float, radius: float, rotation_deg: float = -90.0) -> list[tuple[float, float]]:
    pts = []
    for i in range(6):
        angle = math.radians(rotation_deg + i * 60.0)
        pts.append((cx + radius * math.cos(angle), cy + radius * math.sin(angle)))
    return pts


def render_emblem(size: int = 1024, with_background: bool = True) -> Image.Image:
    """Render the Korkmaz Fit Center geometric shield + K-barbell emblem."""
    scale = 2
    s = size * scale
    cx, cy = s / 2.0, s / 2.0

    if with_background:
        base = Image.new("RGBA", (s, s), (*OBSIDIAN, 255))
        # Radial ambient glow behind shield
        glow = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        gd = ImageDraw.Draw(glow)
        for r_frac, alpha, color in [
            (0.46, 38, CHARCOAL),
            (0.38, 60, CRIMSON_DARK),
            (0.28, 70, CRIMSON),
            (0.18, 45, AMBER),
        ]:
            r = s * r_frac
            gd.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(*color, alpha))
        glow = glow.filter(ImageFilter.GaussianBlur(radius=s * 0.08))
        base = Image.alpha_composite(base, glow)

        # Subtle athletic diagonal carbon stripes
        stripes = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        sd = ImageDraw.Draw(stripes)
        step = int(s * 0.045)
        for offset in range(-s, s * 2, step):
            sd.line([(offset, 0), (offset - s, s)], fill=(255, 255, 255, 7), width=int(s * 0.008))
        base = Image.alpha_composite(base, stripes)
    else:
        base = Image.new("RGBA", (s, s), (0, 0, 0, 0))

    # Glowing crimson hexagonal outer ring
    ring_glow = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    rgd = ImageDraw.Draw(ring_glow)
    outer_hex = _hex_points(cx, cy, s * 0.415, rotation_deg=-90.0)
    rgd.polygon(outer_hex, outline=(*CRIMSON, 175), width=int(s * 0.026))
    ring_glow = ring_glow.filter(ImageFilter.GaussianBlur(radius=s * 0.022))
    base = Image.alpha_composite(base, ring_glow)

    # Shield body + crisp double-bevel hex border
    fg = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(fg)

    shield_hex = _hex_points(cx, cy, s * 0.405, rotation_deg=-90.0)
    d.polygon(shield_hex, fill=(16, 18, 24, 245))
    inner_hex = _hex_points(cx, cy, s * 0.375, rotation_deg=-90.0)
    d.polygon(inner_hex, fill=(12, 13, 18, 255), outline=(48, 53, 66, 200), width=int(s * 0.006))

    # Crisp crimson outer border + amber bottom accent segments
    for i in range(6):
        p1 = outer_hex[i]
        p2 = outer_hex[(i + 1) % 6]
        col = AMBER if i in (2, 3) else CRIMSON
        d.line([p1, p2], fill=(*col, 255), width=int(s * 0.018), joint="curve")
    # Re-stroke vertices smoothly with circles
    vr = s * 0.009
    for idx, (px, py) in enumerate(outer_hex):
        col = AMBER if idx == 3 else CRIMSON
        d.ellipse((px - vr, py - vr, px + vr, py + vr), fill=(*col, 255))

    # Stylized Olympic Barbell across the lower third
    bar_y = cy + s * 0.215
    bar_half = s * 0.23
    bar_h = s * 0.013
    d.rounded_rectangle(
        (cx - bar_half, bar_y - bar_h, cx + bar_half, bar_y + bar_h),
        radius=int(bar_h),
        fill=(*SILVER, 255),
    )
    # Plates (left & right)
    plates = [
        (0.155, 0.022, 0.068, CRIMSON),
        (0.185, 0.018, 0.054, AMBER),
        (0.210, 0.014, 0.038, SILVER),
    ]
    for x_off, w_f, h_f, color in plates:
        for sign in (-1, 1):
            px = cx + sign * s * x_off
            pw = s * w_f
            ph = s * h_f
            d.rounded_rectangle(
                (px - pw / 2, bar_y - ph, px + pw / 2, bar_y + ph),
                radius=int(s * 0.006),
                fill=(*color, 255),
            )

    # Bold custom geometric "K" monogram centered above the barbell
    k_top = cy - s * 0.235
    k_bot = cy + s * 0.115
    k_left = cx - s * 0.155
    stem_w = s * 0.068
    k_mid_y = (k_top + k_bot) * 0.50
    k_right = cx + s * 0.175
    diag_w = s * 0.072

    # Upper crimson wing (starts cleanly from stem right edge, slopes up-right)
    d.polygon(
        [
            (k_left + stem_w, k_mid_y + s * 0.005),
            (k_right - diag_w, k_top),
            (k_right, k_top),
            (k_left + stem_w + diag_w * 0.85, k_mid_y + s * 0.005),
        ],
        fill=(*CRIMSON, 255),
    )

    # Lower metallic-white kick (branches cleanly from midpoint down-right)
    d.polygon(
        [
            (k_left + stem_w + s * 0.015, k_mid_y - s * 0.010),
            (k_left + stem_w + diag_w * 0.92, k_mid_y - s * 0.036),
            (k_right + s * 0.012, k_bot),
            (k_right - diag_w, k_bot),
        ],
        fill=(*WHITE, 255),
    )

    # Vertical stem drawn on top so left seam is razor sharp
    d.rounded_rectangle(
        (k_left, k_top, k_left + stem_w, k_bot),
        radius=int(s * 0.006),
        fill=(*WHITE, 255),
    )

    # Crisp amber athletic accent stripe along the top inner edge of the stem
    d.rectangle(
        (k_left, k_top, k_left + stem_w, k_top + s * 0.018),
        fill=(*AMBER, 255),
    )

    out = Image.alpha_composite(base, fg)
    return out.resize((size, size), Image.Resampling.LANCZOS)


def render_launch_logo(size: int = 768) -> Image.Image:
    """Transparent emblem + bold wordmark for LaunchScreen."""
    emblem = render_emblem(size=int(size * 0.62), with_background=False)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ex = (size - emblem.width) // 2
    ey = int(size * 0.06)
    canvas.alpha_composite(emblem, (ex, ey))

    draw = ImageDraw.Draw(canvas)
    title_font = _load_font(int(size * 0.072), bold=True)
    sub_font = _load_font(int(size * 0.034), bold=True)

    title = "KORKMAZ FIT CENTER"
    tb = draw.textbbox((0, 0), title, font=title_font)
    tw = tb[2] - tb[0]
    tx = (size - tw) / 2
    ty = ey + emblem.height + int(size * 0.04)
    draw.text((tx, ty), title, font=title_font, fill=(*WHITE, 255))

    subtitle = "OFFLINE ATHLETIC PERFORMANCE"
    sb = draw.textbbox((0, 0), subtitle, font=sub_font)
    sw = sb[2] - sb[0]
    sx = (size - sw) / 2
    sy = ty + (tb[3] - tb[1]) + int(size * 0.028)
    draw.text((sx, sy), subtitle, font=sub_font, fill=(*CRIMSON, 235))

    return canvas


def generate_ios_icons(master_rgb: Image.Image) -> None:
    appicon_dir = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    if not appicon_dir.parent.exists():
        print("Skipping iOS icons (ios/Runner/Assets.xcassets not scaffolded yet).")
        return
    appicon_dir.mkdir(parents=True, exist_ok=True)

    specs = [
        ("iphone", "20x20", "2x", 40, "Icon-App-20x20@2x.png"),
        ("iphone", "20x20", "3x", 60, "Icon-App-20x20@3x.png"),
        ("iphone", "29x29", "1x", 29, "Icon-App-29x29@1x.png"),
        ("iphone", "29x29", "2x", 58, "Icon-App-29x29@2x.png"),
        ("iphone", "29x29", "3x", 87, "Icon-App-29x29@3x.png"),
        ("iphone", "40x40", "2x", 80, "Icon-App-40x40@2x.png"),
        ("iphone", "40x40", "3x", 120, "Icon-App-40x40@3x.png"),
        ("iphone", "60x60", "2x", 120, "Icon-App-60x60@2x.png"),
        ("iphone", "60x60", "3x", 180, "Icon-App-60x60@3x.png"),
        ("ipad", "20x20", "1x", 20, "Icon-App-20x20@1x.png"),
        ("ipad", "20x20", "2x", 40, "Icon-App-20x20@2x.png"),
        ("ipad", "29x29", "1x", 29, "Icon-App-29x29@1x.png"),
        ("ipad", "29x29", "2x", 58, "Icon-App-29x29@2x.png"),
        ("ipad", "40x40", "1x", 40, "Icon-App-40x40@1x.png"),
        ("ipad", "40x40", "2x", 80, "Icon-App-40x40@2x.png"),
        ("ipad", "76x76", "1x", 76, "Icon-App-76x76@1x.png"),
        ("ipad", "76x76", "2x", 152, "Icon-App-76x76@2x.png"),
        ("ipad", "83.5x83.5", "2x", 167, "Icon-App-83.5x83.5@2x.png"),
        ("ios-marketing", "1024x1024", "1x", 1024, "Icon-App-1024x1024@1x.png"),
    ]

    seen_files: set[str] = set()
    images_json = []
    for idiom, sz_str, scale, px, fname in specs:
        if fname not in seen_files:
            resized = master_rgb.resize((px, px), Image.Resampling.LANCZOS)
            resized.save(appicon_dir / fname, format="PNG", optimize=True)
            seen_files.add(fname)
        images_json.append(
            {"size": sz_str, "idiom": idiom, "filename": fname, "scale": scale}
        )

    contents = {"images": images_json, "info": {"version": 1, "author": "xcode"}}
    (appicon_dir / "Contents.json").write_text(json.dumps(contents, indent=2), encoding="utf-8")
    print(f"Generated {len(seen_files)} iOS AppIcon files.")


def generate_ios_launch_screen(launch_logo: Image.Image) -> None:
    launch_dir = ROOT / "ios" / "Runner" / "Assets.xcassets" / "LaunchImage.imageset"
    storyboard_path = ROOT / "ios" / "Runner" / "Base.lproj" / "LaunchScreen.storyboard"
    if not launch_dir.parent.exists():
        print("Skipping iOS launch screen (ios/ not scaffolded yet).")
        return

    launch_dir.mkdir(parents=True, exist_ok=True)
    for fname, px in [
        ("LaunchImage.png", 256),
        ("LaunchImage@2x.png", 512),
        ("LaunchImage@3x.png", 768),
    ]:
        launch_logo.resize((px, px), Image.Resampling.LANCZOS).save(
            launch_dir / fname, format="PNG", optimize=True
        )

    storyboard = """<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.Storyboard.XIB" version="3.0" toolsVersion="12121" systemVersion="16G29" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="YES" launchScreen="YES" colorMatched="YES" initialViewController="01J-lp-oVM">
    <dependencies>
        <deployment identifier="iOS"/>
        <plugIn identifier="com.apple.InterfaceBuilder.IBCocoaTouchPlugin" version="12089"/>
    </dependencies>
    <scenes>
        <scene sceneID="EHf-IW-A2E">
            <objects>
                <viewController id="01J-lp-oVM" sceneMemberID="viewController">
                    <layoutGuides>
                        <viewControllerLayoutGuide type="top" id="Ydg-fD-yQy"/>
                        <viewControllerLayoutGuide type="bottom" id="xbc-2k-c8Z"/>
                    </layoutGuides>
                    <view key="view" contentMode="scaleToFill" id="Ze5-6b-2t3">
                        <rect key="frame" x="0.0" y="0.0" width="375" height="667"/>
                        <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                        <subviews>
                            <imageView opaque="NO" clipsSubviews="YES" multipleTouchEnabled="YES" contentMode="scaleAspectFit" image="LaunchImage" translatesAutoresizingMaskIntoConstraints="NO" id="YRO-k0-Ey4">
                                <rect key="frame" x="59.5" y="205.5" width="256" height="256"/>
                                <constraints>
                                    <constraint firstAttribute="width" constant="256" id="w-launch-img"/>
                                    <constraint firstAttribute="height" constant="256" id="h-launch-img"/>
                                </constraints>
                            </imageView>
                        </subviews>
                        <color key="backgroundColor" red="0.03921568627" green="0.04313725490" blue="0.05882352941" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
                        <constraints>
                            <constraint firstItem="YRO-k0-Ey4" firstAttribute="centerX" secondItem="Ze5-6b-2t3" secondAttribute="centerX" id="1a2-6s-vTC"/>
                            <constraint firstItem="YRO-k0-Ey4" firstAttribute="centerY" secondItem="Ze5-6b-2t3" secondAttribute="centerY" id="4X2-HB-R7a"/>
                        </constraints>
                    </view>
                </viewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="iYj-Kq-Ea1" userLabel="First Responder" sceneMemberID="firstResponder"/>
            </objects>
            <point key="canvasLocation" x="53" y="375"/>
        </scene>
    </scenes>
    <resources>
        <image name="LaunchImage" width="256" height="256"/>
    </resources>
</document>
"""
    if storyboard_path.parent.exists():
        storyboard_path.write_text(storyboard, encoding="utf-8")
        print("Updated iOS LaunchScreen.storyboard to dark obsidian theme.")


def generate_web_icons(master_rgb: Image.Image) -> None:
    web_dir = ROOT / "web"
    if not web_dir.exists():
        return
    icons_dir = web_dir / "icons"
    icons_dir.mkdir(parents=True, exist_ok=True)
    master_rgb.resize((64, 64), Image.Resampling.LANCZOS).save(web_dir / "favicon.png")
    for fname, px in [
        ("Icon-192.png", 192),
        ("Icon-512.png", 512),
        ("Icon-maskable-192.png", 192),
        ("Icon-maskable-512.png", 512),
    ]:
        master_rgb.resize((px, px), Image.Resampling.LANCZOS).save(icons_dir / fname)
    print("Generated Web icons & favicon.")


def main() -> None:
    assets_icon_dir = ROOT / "assets" / "icon"
    assets_icon_dir.mkdir(parents=True, exist_ok=True)

    master_rgba = render_emblem(size=1024, with_background=True)
    master_rgb = Image.new("RGB", master_rgba.size, OBSIDIAN)
    master_rgb.paste(master_rgba, mask=master_rgba.split()[3])
    master_rgb.save(assets_icon_dir / "app_icon.png", format="PNG", optimize=True)

    launch_logo = render_launch_logo(size=768)
    launch_logo.save(assets_icon_dir / "launch_logo.png", format="PNG", optimize=True)
    print("Saved assets/icon/app_icon.png and assets/icon/launch_logo.png")

    generate_ios_icons(master_rgb)
    generate_ios_launch_screen(launch_logo)
    generate_web_icons(master_rgb)


if __name__ == "__main__":
    main()
