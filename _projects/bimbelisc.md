---
layout: project
title: Authmein
year: 2026
stack: OAuth 2.0, PostgreSQL, Redis, Nginx
description: A self-hosted identity service that gives multiple apps one shared login.
order: 2
permalink: /projects/authmein/
---

Authmein ([authmein.com](https://authmein.com)) is a shared identity service: one account and one login that multiple apps can use, instead of each app building its own authentication.

It is built on an open-source identity server and self-hosted on a VPS behind Nginx, with mandatory email verification and multi-factor authentication. Authmein handles identity only, and it already signs users in to internal tools. Social login and a Go gateway for per-app access control are planned next.
