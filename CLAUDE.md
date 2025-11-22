# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Next.js 16 application using the App Router architecture, TypeScript, React 19, and Tailwind CSS v4. The project appears to be a CRUD exercise/learning project based on the directory structure.

## Development Commands

All commands should be run from the `web/` directory:

### Development
```bash
cd web
npm run dev
```
Development server runs at http://localhost:3000 with hot reload enabled.

### Build
```bash
cd web
npm run build
```
Creates an optimized production build.

### Production
```bash
cd web
npm start
```
Runs the production server (requires `npm run build` first).

### Linting
```bash
cd web
npm run lint
```
Runs ESLint with Next.js-specific rules (core-web-vitals and TypeScript configurations).

## Architecture

### Framework & Tooling
- **Next.js 16** with App Router (file-based routing in `web/app/` directory)
- **TypeScript 5** with strict mode enabled
- **React 19** (latest stable)
- **Tailwind CSS v4** using the new `@import "tailwindcss"` syntax

### Project Structure
```
web/
├── app/               # App Router directory (Next.js 13+ convention)
│   ├── layout.tsx    # Root layout with font configuration
│   ├── page.tsx      # Home page route
│   └── globals.css   # Global styles with Tailwind imports
├── public/           # Static assets
└── next.config.ts    # Next.js configuration
```

### Styling System
- Uses Tailwind CSS v4 with the new inline theme configuration syntax
- Custom CSS variables defined in `globals.css` for theming:
  - `--background` and `--foreground` with dark mode support
  - Font variables: `--font-geist-sans` and `--font-geist-mono`
- Dark mode configured via `prefers-color-scheme` media query

### TypeScript Configuration
- Path alias configured: `@/*` maps to `web/` root
- Target: ES2017
- Module resolution: bundler mode (optimized for Next.js)
- Strict mode enabled
- JSX: react-jsx

### Fonts
- Uses next/font with Google Fonts integration
- Primary fonts: Geist (sans) and Geist Mono (monospace)
- Fonts are automatically optimized and loaded via Next.js font system

## Key Patterns

### App Router Conventions
- All routes go in `web/app/` directory
- `layout.tsx` defines shared UI structure
- `page.tsx` creates route segments
- Server Components by default (add `"use client"` directive for client components)

### ESLint Configuration
- Uses Next.js recommended configs (core-web-vitals + TypeScript rules)
- Ignores: `.next/`, `out/`, `build/`, `next-env.d.ts`
- Configuration file: `eslint.config.mjs` (ESLint flat config format)
