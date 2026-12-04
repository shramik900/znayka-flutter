# Znayka — graphics and asset strategy

Status: selected direction; implementation and device profiling still required.
Scope: visual assets, animation, 3D presentation, and mini-game rendering only.
Curriculum and generated learning content remain owned by Gemini and are out of scope.

## Art direction

The supplied Znayka reference is the single visual source of truth:
- bright sky-blue fantasy world, soft clouds, floating islands, distant fairytale castle;
- the same friendly boy mascot in a blue hoodie with a Z emblem;
- a white-and-blue robot companion and a small white cat mascot;
- ten distinct subject podiums with colorful, readable subject-specific objects;
- glossy rounded UI, luminous blue navigation, warm orange primary action, clear right-side progress/profile panel.

Do not substitute unrelated stock mascots or mix incompatible art styles. Any third-party asset must be reworked to fit the approved palette, lighting, proportions, and material language.

## Selected technology stack

| Need | Selection | Use |
|---|---|---|
| App UI | Flutter | Layout, navigation, responsive screens, accessibility and controls |
| Character/UI animation | Rive Flutter runtime | Mascot idle/reaction loops, button states, small UI motion; verify editor/export licensing for each authored file |
| 2D mini-games | Flame | Game loop, sprites, input, collision, particles and sprite animation |
| 3D authoring | Blender | Custom boy, robot, cat, podiums, subject props and optimized environments |
| 3D runtime spike | interactive_3d | Evaluate GLB rendering, touch selection and Android performance in an isolated prototype before production adoption |
| 3D fallback / comparison | flutter_3d_controller or O3D | Compare only if the first runtime fails required Android tests; avoid shipping multiple 3D engines without a measured need |
| PBR materials / HDRI / environment assets | Poly Haven | CC0 materials, lighting and suitable environmental pieces |
| Supplementary game assets | Kenney | CC0 props, icons, sounds or prototypes only when they match the Znayka art direction |

## Asset sources and licensing rules

- Poly Haven: https://polyhaven.com/license — its asset library states CC0, including commercial use and no attribution requirement.
- Kenney: https://kenney.nl/support — Kenney states its game assets are CC0 and can be used commercially without attribution.
- Rive Flutter runtime: https://github.com/rive-app/rive-flutter — runtime repository is MIT-licensed; separately verify the terms for the editor, account tier, and each exported asset before relying on advanced authoring features.
- Flame: https://docs.flame-engine.org/latest/index.html — Flutter game engine for loop, components, input, sprites, animation and collision.
- interactive_3d: https://pub.dev/packages/interactive_3d — candidate Android GLB runtime, MIT according to package documentation; validate maintenance, supported devices, gesture behavior and performance before production use.
- flutter_3d_controller: https://pub.dev/packages/flutter_3d_controller — comparison candidate for GLB/GLTF/OBJ/FBX; verify its current license and native Android behavior before adoption.
- O3D: https://pub.dev/packages/o3d — GLB/GLTF viewer through model-viewer/WebView; fallback candidate, not the first choice for interactive mini-games.
- Sketchfab: https://sketchfab.com/licenses — use only assets with a verified standard/appropriate license; never use editorial-only assets in the app.

Never use an asset unless its exact source page, creator, license, and modifications/attribution requirements are recorded. Avoid ripped game assets, unlicensed character models, and assets whose license cannot be established.

## Production asset list

1. Boy mascot: original custom stylized 3D model, blue hoodie, Z badge, expressive face; idle, wave, point-to-CTA, celebrate and thinking animations.
2. Robot: original white/blue companion, Z chest emblem; idle, blink, thumbs-up, explain and celebrate animations.
3. Cat mascot: original white kitten; idle, blink, paw wave and encouragement poses.
4. Ten subject podiums: mathematics, Russian, physics, chemistry, biology, history, geography, informatics, Tatar language and Tatar literature. Each gets a unique silhouette, material, color and subject prop.
5. Fantasy environment: layered sky, clouds, castle, floating islands, planets and small rocket; use parallax layers for the home screen and a lighter mobile variant.
6. UI kit: logo, navigation icons, profile panel, progress ring, achievement medals, buttons, badges, shadows, glows and reusable card materials.
7. Game-specific assets: separate coherent sets for algebra balance, atom builder, cell explorer, physics lab, globe search, history ordering, robot route coding and word construction.

## Android performance and quality gates

- Deliver optimized GLB assets with named nodes, compressed textures, sensible polygon budgets, baked lighting where appropriate, and LOD variants for large scenes.
- Do not put a continuously rendered 3D scene behind every screen. Use pre-rendered/2.5D layers for decorative background and reserve real-time 3D for interactive scenes.
- Lazy-load large assets, cache safely, dispose renderers/controllers, pause animations off-screen, and provide reduced-motion behavior.
- Keep the app usable on lower-memory Android phones: profile startup time, frame pacing, memory, APK/AAB size and thermal behavior on real devices.
- Every animation must respect reduced-motion/accessibility settings and must not block lesson controls.
- No external asset download should be required for core offline lessons.

## Adoption sequence

1. Build a small Android performance spike with one GLB test model and one Flame interaction.
2. Establish visual style sheets/material presets and asset naming conventions.
3. Create the three original mascots and the ten subject podiums.
4. Integrate the hero scene and responsive subject grid.
5. Add Rive/Flame animations and subject-specific game scenes.
6. Run Flutter analyze, widget tests, Android build, asset-license audit, and real-device visual/performance QA.

## Explicit non-goals

- Do not replace Flutter with Unity.
- Do not replace the approved reference with a generic template.
- Do not embed the entire home screen as a flat screenshot.
- Do not alter curriculum/content files or Gemini workflows.
- Do not merge this strategy or any implementation PR automatically.
