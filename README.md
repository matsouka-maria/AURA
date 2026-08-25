# Aura 🌸

A native study hub for Mac, iPad, and iPhone — Notion-style organization meets GoodNotes-style handwriting, built entirely in SwiftUI and SwiftData.

## Overview

Aura brings everything a student needs into one place: course tracking, handwritten notes, AI-powered material sorting, a study calendar, task management, and analytics — wrapped in a soft, minimal design system.

## Features

- **Course dashboard** — gallery view of all courses with live progress rings and custom banner images
- **Four built-in databases per course** — Chapters, Exercises, Textbooks, and Problem Sets, each with status tracking (not started / in progress / done)
- **AI-powered ingestion** — upload raw PDFs or zip files of course material; Claude automatically classifies and sorts content into the right database
- **Handwriting & whiteboards** — unlimited notebooks and whiteboards per course, built on PencilKit with full Apple Pencil support (pressure, tilt, palm rejection)
- **Global calendar** — day/week/month views for classes, deadlines, and exams
- **Smart task management** — tasks auto-organize into per-subject blocks, with due dates and overdue highlighting
- **Study analytics** — daily/weekly/yearly study time tracking, streaks, and goal progress, broken down by course
- **Global search** — search across every course, chapter, and task from one place
- **Light/dark mode**, drag-to-reorder courses, and a floating glass-morphism navigation bar

## Tech Stack

- **SwiftUI** — fully declarative UI across macOS and iOS targets
- **SwiftData** — local persistence for all app models (Course, CourseItem, Canvas, Task, CalendarEvent, StudySession)
- **PencilKit** — native handwriting/drawing engine
- **Swift Charts** — analytics visualizations
- **PDFKit** — text extraction for AI ingestion
- **Anthropic API (Claude)** — material classification during AI ingestion
- **ZIPFoundation** — zip file handling for bulk material uploads

## Architecture

```
Aura/
  Models/        SwiftData models (Course, CourseItem, Canvas, AuraTask, CalendarEvent, StudySession)
  Views/
    Home/        Dashboard, course grid, search, archiving
    Course/      Course detail page, databases, notes, banner
    Canvas/      PencilKit notebook/whiteboard editor
    Calendar/    Calendar views and event creation
    Tasks/       Auto-grouped task blocks
    Analytics/   Study time charts, streaks, goals
    Settings/    Appearance and preferences
    Onboarding/  First-launch welcome flow
    Shared/      Design system (AuraTheme), reusable components
  Services/      AI ingestion pipeline, notifications, study timer
```

## Design Philosophy

Built around a "clean girl" aesthetic — quiet color use, serif display type, whisper-thin borders, generous whitespace, and soft diffuse shadows instead of heavy fills or bright pastels.

## Setup

1. Open in Xcode 16+ (requires iOS 17+ / macOS 14+ for SwiftData)
2. Add the ZIPFoundation package: `https://github.com/weichsel/ZIPFoundation`
3. Set `ANTHROPIC_API_KEY` as an environment variable in your scheme for AI ingestion to work
4. For macOS builds, enable App Sandbox capabilities: "Outgoing Connections (Client)" and "User Selected File — Read"
5. Build and run

## Status

Actively developed as a personal/portfolio project — not published to the App Store.
