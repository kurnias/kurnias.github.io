---
layout: post
title: "Kenapa Skill Baru Gak Langsung Keluar di Claude Code"
date: 2026-08-16 13:23:46 +0700
---

Catatan super singkat. Baru mau pakai skill `/blog-post` yang sebelumnya sudah dibuat untuk nulis postingan ini sendiri (meta), eh malah gak muncul di daftar skill.

## Problem yang Ditemui

Cek `~/.claude/skills/blog-post/SKILL.md` — filenya ada, frontmatter (`name`, `description`) juga valid. Bandingkan juga dengan skill lain yang jalan normal, strukturnya sama. Jadi bukan masalah isi file.

## Fix

Ternyata bukan bug — cuma soal timing. Skill folder di-scan pas sesi/klien start, jadi skill yang baru ditambahkan setelah itu belum ke-load ke daftar yang aktif. Begitu direfresh (di sesi ini, terdeteksi otomatis lewat notifikasi "New skills discovered in sindhu/.claude/skills"), `blog-post` langsung muncul dan bisa dipanggil.

## Hasil

Gak ada perubahan config apapun. Cukup tunggu re-scan (atau mulai sesi baru) supaya skill yang baru ditulis ke `~/.claude/skills/` kepakai.

## Selanjutnya

Kalau nulis skill baru lagi, jangan panik kalau belum muncul langsung — cek dulu apakah filenya valid, baru curiga ke caching/scan timing.
