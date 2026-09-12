---
layout: page
title: Photos
permalink: /photos/
---

{% assign photos = site.static_files
  | where_exp: "file", "file.path contains '/assets/images/photos/'"
  | sort: "name"
%}

{% assign photo_count = 0 %}

<div class="photo-grid">
  {% for photo in photos %}
    {% assign ext = photo.extname | downcase %}

    {% if ext == ".jpg" or ext == ".jpeg" or ext == ".png" or ext == ".webp" or ext == ".avif" or ext == ".gif" %}
      {% assign photo_count = photo_count | plus: 1 %}

      {% assign alt_text = photo.basename
        | replace: "-", " "
        | replace: "_", " "
      %}

      <figure class="photo-item photo-variant-{{ forloop.index0 | modulo: 5 }}">
        <button
          class="photo-button"
          type="button"
          data-photo-src="{{ photo.path | relative_url }}"
          data-photo-alt="{{ alt_text | escape }}"
        >
          <img
            src="{{ photo.path | relative_url }}"
            alt="{{ alt_text | escape }}"
            loading="lazy"
            decoding="async"
          >
        </button>
      </figure>
    {% endif %}
  {% endfor %}
</div>

{% if photo_count == 0 %}
  <p>No photos yet.</p>
{% endif %}
