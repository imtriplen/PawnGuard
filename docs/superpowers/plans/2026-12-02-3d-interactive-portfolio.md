# TripleN 3D Interactive Portfolio Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a premium, responsive React portfolio with the current near black and gold identity, portrait intro reel, and an interactive 3D developer workspace for full stack and cybersecurity work.

**Architecture:** Start a Vite React TypeScript app with typed content data and a page shell that owns intro visibility. Keep the 3D scene, intro overlay, and semantic portfolio sections in separate component areas. Use procedural Three.js geometry and a CSS fallback so the portfolio remains usable without WebGL.

**Tech Stack:** React, TypeScript, Vite, React Three Fiber, Three.js, Framer Motion, CSS custom properties, Google Fonts.

**Spec:** `docs/superpowers/specs/2026-12-02-3d-interactive-portfolio-design.md`

## Global Constraints

- Preserve near black backgrounds, warm gold accents, condensed display typography, portrait zoom, timed intro cards, and the “NOW STREAMING” transition.
- Keep important portfolio content as semantic HTML and keyboard accessible.
- Use procedural geometry in the first version; do not require external 3D model files.
- Respect `prefers-reduced-motion` and provide a non-WebGL fallback.
- Do not invent personal credentials, project outcomes, or links; use clearly marked editable content values.

## Review Focus

- Intro opened, paused, skipped, navigated, and dismissed by keyboard: manually verify Escape, arrows, Space, visible controls, and focus order in the intro task.
- WebGL unavailable or scene initialization fails: manually disable WebGL and verify the CSS workspace and all section links in the scene task.
- Reduced motion enabled: manually verify camera drift, autoplay progress, and reveal transforms are disabled in the shell and intro tasks.
- Narrow touch viewport: manually verify the scene does not depend on hover and the HTML navigation remains usable in the responsive task.
- Missing profile image or optional project image: manually verify the gold-on-black layout still renders in the content task.

---

### Task 1: Scaffold the application and visual tokens

**Files:**
- Create: `package.json`
- Create: `index.html`
- Create: `src/main.tsx`
- Create: `src/app/App.tsx`
- Create: `src/styles/tokens.css`
- Create: `src/styles/global.css`

**Interfaces:**
- Produces a runnable Vite app and CSS token layer consumed by every later component.

- [ ] **Step 1: Create the Vite React TypeScript scaffold and install the planned runtime dependencies.**

- [ ] **Step 2: Define CSS variables for `--ink`, `--gold`, `--gold-bright`, `--bone`, muted text, display/body fonts, spacing, and the motion easing used by the reference site.**

- [ ] **Step 3: Add the app root with a temporary shell and verify `npm run dev` serves the page.**

- [ ] **Step 4: Commit**

```bash
git add package.json index.html src
git commit -m "chore: scaffold portfolio app"
```

### Task 2: Add typed portfolio content and navigation shell

**Files:**
- Create: `src/data/profile.ts`
- Create: `src/data/intro.ts`
- Create: `src/data/projects.ts`
- Create: `src/data/security.ts`
- Create: `src/data/links.ts`
- Create: `src/components/layout/SiteHeader.tsx`
- Modify: `src/app/App.tsx`

**Interfaces:**
- `Profile`, `IntroCard`, `Project`, `SecurityItem`, and `SocialLink` types are exported from their data modules.
- `SiteHeader` accepts `onNavigate: (sectionId: string) => void` and renders equivalent keyboard accessible navigation for all major sections.

- [ ] **Step 1: Define editable placeholder values for display name, roles, bio, project cards, security items, and social links without inventing claims.**

- [ ] **Step 2: Implement the fixed gold-on-black header with desktop links, compact mobile controls, and a contact action.**

- [ ] **Step 3: Wire section navigation to native anchor targets and verify links work before the 3D scene exists.**

- [ ] **Step 4: Commit**

```bash
git add src/data src/components/layout src/app/App.tsx
git commit -m "feat: add typed portfolio content and navigation"
```

### Task 3: Implement the intro preloader and highlight reel

**Files:**
- Create: `src/components/intro/IntroOverlay.tsx`
- Create: `src/components/intro/IntroProgress.tsx`
- Create: `src/components/intro/useIntroController.ts`
- Modify: `src/app/App.tsx`

**Interfaces:**
- `IntroOverlay` accepts `cards: IntroCard[]`, `portraitSrc?: string`, and `onComplete: () => void`.
- `useIntroController` exposes `{ phase, index, progress, paused, next, previous, togglePause, skip, close }`.

- [ ] **Step 1: Implement the controller phases `zoom`, `reel`, and `end`, with a roughly 1.7 second portrait zoom, timed card progress, and automatic close after the end screen.**

- [ ] **Step 2: Implement the overlay dialog with progress segments, click zones, pause/resume, Escape, ArrowLeft, ArrowRight, Space, and a visible skip/back control.**

- [ ] **Step 3: Match the reference visual treatment: full black overlay, portrait mask, gold radial light, condensed headings, chips, and “NOW STREAMING” ending.**

- [ ] **Step 4: Add reduced-motion behavior that skips automatic transforms and timing while preserving explicit controls. Manually verify the keyboard interactions and focus order.**

- [ ] **Step 5: Commit**

```bash
git add src/components/intro src/app/App.tsx
git commit -m "feat: add cinematic intro reel"
```

### Task 4: Build the procedural 3D developer workspace and fallback

**Files:**
- Create: `src/components/scene/WorkspaceScene.tsx`
- Create: `src/components/scene/WorkspaceObjects.tsx`
- Create: `src/components/scene/WorkspaceFallback.tsx`
- Create: `src/components/scene/useWebGLAvailable.ts`
- Create: `src/components/scene/SceneControlRail.tsx`
- Modify: `src/app/App.tsx`

**Interfaces:**
- `WorkspaceScene` accepts `onSelectSection: (sectionId: string) => void` and `reducedMotion: boolean`.
- `WorkspaceFallback` accepts the same callback and renders equivalent labeled controls.

- [ ] **Step 1: Add a lazy loaded React Three Fiber canvas with capped device pixel ratio, dark scene background, gold lighting, and procedural desk, monitor, keyboard, lamp, and security panel meshes.**

- [ ] **Step 2: Add pointer parallax and subtle idle animation without storing per-frame values in React state; disable both when reduced motion is enabled.**

- [ ] **Step 3: Add hover/focus/click behavior for the monitor, keyboard, and security panel, mapping each to `projects`, `about`, or `security`.**

- [ ] **Step 4: Add WebGL detection and an error boundary so initialization failure renders the CSS fallback.**

- [ ] **Step 5: Add an always available HTML control rail with the same destinations as the scene objects. Manually verify navigation with keyboard and with WebGL disabled.**

- [ ] **Step 6: Commit**

```bash
git add src/components/scene src/app/App.tsx
git commit -m "feat: add interactive 3d workspace"
```

### Task 5: Implement semantic portfolio sections

**Files:**
- Create: `src/components/sections/HeroSection.tsx`
- Create: `src/components/sections/ProjectsSection.tsx`
- Create: `src/components/sections/SecuritySection.tsx`
- Create: `src/components/sections/AboutSection.tsx`
- Create: `src/components/sections/ContactSection.tsx`
- Create: `src/components/sections/SectionReveal.tsx`
- Modify: `src/app/App.tsx`

**Interfaces:**
- Each section consumes only its typed data module and renders semantic headings, lists, links, and buttons.
- `SectionReveal` accepts `children` and an optional `delay` and becomes static when reduced motion is active.

- [ ] **Step 1: Build the hero with role statement, primary calls to action, scene mount, and accessible HTML control rail.**

- [ ] **Step 2: Build featured project cards with title, role, outcome placeholder, tech chips, and external link slots.**

- [ ] **Step 3: Build the cybersecurity dashboard/timeline section from typed security data.**

- [ ] **Step 4: Build about/skills and contact sections from profile and links data, including resume and social link fallbacks.**

- [ ] **Step 5: Add restrained scroll reveals and verify that missing optional images do not break the layout.**

- [ ] **Step 6: Commit**

```bash
git add src/components/sections src/app/App.tsx
git commit -m "feat: add portfolio sections"
```

### Task 6: Responsive styling, metadata, and final manual review

**Files:**
- Modify: `src/styles/global.css`
- Modify: `index.html`
- Modify: `src/app/App.tsx`

**Interfaces:**
- No new public interfaces; this task integrates the complete page and hardens the responsive behavior.

- [ ] **Step 1: Add responsive layouts for desktop, tablet, and narrow touch viewports, including the static workspace fallback and touch sized controls.**

- [ ] **Step 2: Add page title, description, theme color, favicon slot, and social preview metadata using editable profile values.**

- [ ] **Step 3: Manually review desktop and mobile widths, keyboard-only navigation, reduced-motion mode, missing image behavior, and WebGL-disabled fallback.**

- [ ] **Step 4: Run `npm run build` and resolve any TypeScript or bundling errors.**

- [ ] **Step 5: Commit**

```bash
git add index.html src
git commit -m "polish: make portfolio responsive and production ready"
```
