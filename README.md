# Aaradhana Panchangam

A full-stack application for the Panchangam module, combining a Flutter mobile client with a GoFiber backend and Neon PostgreSQL storage.

## Overview

This repository includes:

- A **Flutter** frontend for the Panchangam experience
- A **GoFiber** API backend for serving calendar and slot data
- **Neon PostgreSQL** integration for persistence

## Project Structure

- `flutter_aaradhana/` — Flutter application
- `aaradhana_backend/` — GoFiber backend
- `backend_obsolete_2026-06-16/` — archived backend snapshot

## Features

- Panchangam calendar display
- Auspicious day markers and legends
- Time slot selection flow
- Backend API integration for panchangam and slot retrieval

## Tech Stack

- **Frontend:** Flutter, Dart
- **Backend:** Go, GoFiber
- **Database:** Neon PostgreSQL
- **Version Control:** Git, GitHub

## Getting Started

### Backend

1. Navigate to `aaradhana_backend/`
2. Configure your environment variables for Neon PostgreSQL
3. Run the server:

   ```bash
   go run main.go
   ```

### Frontend

1. Navigate to `flutter_aaradhana/`
2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Run the app:

   ```bash
   flutter run
   ```

## Environment Configuration

Create a `.env` file in the backend directory and configure your database and app settings as needed. Secret files are already ignored by `.gitignore`.

## Notes

- Sensitive files such as `.env`, API keys, certificates, and local configuration files are excluded from version control.
- This repository is intended for source code collaboration and deployment setup.
