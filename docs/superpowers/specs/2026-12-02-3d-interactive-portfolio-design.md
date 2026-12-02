# TripleN 3D Interactive Portfolio Design

## Goal

Create a premium portfolio for TripleN, a full stack developer and cybersecurity student. The experience should appeal to recruiters, freelance clients, and the creative community. It should retain the current portfolio's near black and warm gold visual language, portrait zoom preloader, and timed intro reel while making the main experience more interactive and three dimensional.

## Design direction

The visual concept is a cinematic developer workspace with security details. The hero presents a stylized 3D desk and monitor environment, using gold light, dark surfaces, glass panels, and restrained motion. The scene supports the story without hiding the work: important text and project information remains HTML and keyboard accessible.

Reference traits to preserve:

- near black backgrounds and warm gold accent colors
- condensed display typography for large titles
- portrait zoom on entry
- timed intro highlight cards with progress indicators
- “NOW STREAMING” style transition into the portfolio

The new content should describe full stack development, production-minded engineering, and cybersecurity learning without inventing credentials or project results. Placeholder project data will be clearly marked for replacement.

## Experience flow

1. First visit opens the intro overlay. A portrait or supplied profile image scales forward for approximately 1.7 seconds.
2. The intro reel advances through three or four highlight cards. Each card has a kicker, title, short lines, optional chips, and a progress segment. Arrow keys, click zones, pause, Escape, and a skip action are supported.
3. The reel ends on a short “NOW STREAMING” transition and reveals the home page.
4. The hero shows the 3D workspace. Pointer movement produces subtle camera parallax; desk objects have hover states and click targets. Selecting an object scrolls to the matching HTML section.
5. The user scrolls through featured projects, cybersecurity work, about/skills, and contact. Smooth scrolling and reveal motion are used sparingly and respect reduced-motion preferences.

## Page sections

### Hero / workspace

The hero includes the name, role statement, two primary calls to action, and a 3D workspace. The scene contains a monitor, keyboard, desk lamp or light strip, terminal/security panel, and a few decorative objects. The scene should be lightweight enough to load on mid-range devices. On small screens or when WebGL is unavailable, it becomes a layered CSS illustration with the same labels and links.

### Featured projects

Projects are presented as large visual cards with title, role, short outcome, technology chips, and links. Hover or focus can tilt the card and reveal a small metadata layer. The first implementation uses local data objects so projects can be replaced without changing layout code.

### Cybersecurity lab

This section explains security interests through labs, tooling, writeups, or study milestones. It uses a dashboard-like visual treatment: status labels, small metric panels, and a timeline. Only user-provided facts should be shown; unknown details remain editable placeholders.

### About and skills

An editorial biography sits beside grouped skills for frontend, backend, data, cloud/devops, and security. The layout should communicate range without presenting an unreadable technology wall.

### Contact

The final section provides email, GitHub, LinkedIn, resume, and any other links the user supplies. The contact action should remain visible from the navigation on desktop and mobile.

## Technical architecture

Build a fresh React + TypeScript web app with Vite. Use React Three Fiber and Three.js for the workspace, Framer Motion for UI transitions, and a smooth-scroll utility only if it does not interfere with keyboard or native scrolling. Keep scene components separate from content components:

- `src/app` owns the page shell, route-level composition, and intro visibility.
- `src/components/intro` owns the preloader and reel state machine.
- `src/components/scene` owns the 3D workspace, camera, lighting, objects, and WebGL fallback.
- `src/components/sections` owns the HTML portfolio sections.
- `src/data` owns profile, intro cards, projects, skills, and links.
- `src/styles` owns tokens, typography, global layout, and reduced-motion rules.

The first version can use procedural Three.js geometry rather than external model files. This keeps the repository self-contained and avoids asset licensing and loading failures. A later pass can replace individual objects with optimized GLB assets.

## State and data flow

The app has a small top-level experience state: `intro`, `portfolio`, and `reducedMotion`. Intro progress is local to the reel; its completion calls the page shell to reveal the portfolio. Scene object actions emit section IDs to a shared scroll helper. Portfolio content is read from typed data objects, so visual components do not contain personal facts.

## Responsive and accessibility behavior

- Intro overlay uses a dialog role, focus containment, visible controls, Escape to close, and keyboard navigation.
- All interactive scene objects have equivalent buttons or links in an HTML control rail.
- The scene is decorative to screen readers; section content remains semantic HTML.
- `prefers-reduced-motion` disables camera drift, autoplay timing, and nonessential reveal transforms.
- Touch devices use tap targets and a static or lightly animated scene instead of hover-only behavior.
- WebGL failure, low-power preference, or unsupported device renders the CSS fallback without blocking access to content.

## Performance and failure handling

Use lazy loading for the 3D scene and intro-only assets where possible. Cap device pixel ratio, avoid per-frame React state updates, and pause scene animation when the hero is offscreen. If a profile image or optional asset fails, show the gold-on-black layout without the image. If WebGL initialization fails, switch to the fallback and keep all navigation available.

## Testing and review

The initial implementation should be reviewed at desktop and mobile widths, with keyboard-only navigation, reduced-motion enabled, and WebGL disabled. Verify intro controls, section links, fallback rendering, and that the page remains readable before the 3D scene loads.

## Open content inputs

Before final polish, replace placeholders with the user's preferred display name, profile image, project list, cybersecurity labs or writeups, social links, resume link, and exact role wording.
