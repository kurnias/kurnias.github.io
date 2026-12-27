---
layout: page
title: Photos
permalink: /photos/
---

{% assign photos = site.static_files
  | where_exp: "file", "file.path contains '/assets/images/photos/'"
  | sort: "name"
%}

{% assign images = "" | split: "" %}
{% for photo in photos %}
  {% assign ext = photo.extname | downcase %}
  {% if ext == ".jpg" or ext == ".jpeg" or ext == ".png" or ext == ".webp" or ext == ".avif" or ext == ".gif" %}
    {% assign images = images | push: photo %}
  {% endif %}
{% endfor %}

{% comment %}
  Rows from _plugins/image_size.rb: one or two landscape photos, picked with a
  seed (site.photos_seed, optional), fill a row on their own; the other photos
  go two per row. Within a row each photo's flex-grow is its
  aspect ratio, so photos share one height and keep their proportions.
{% endcomment %}
{% assign rows = images | photo_rows: site.photos_seed %}

<div class="photo-grid">
  {% for row in rows %}
    <div class="photo-row{% if row.size == 1 and row[0].wide == false %} is-single{% endif %}">
      {% for item in row %}
        {% assign photo = item.photo %}
        {% assign alt_text = photo.basename
          | replace: "-", " "
          | replace: "_", " "
        %}

        <figure class="photo-item{% if item.wide %} is-wide{% endif %}" style="--ratio: {{ item.ratio }}">
          <button
            class="photo-button"
            type="button"
            data-photo-src="{{ photo.path | relative_url }}"
            data-photo-alt="{{ alt_text | escape }}"
          >
            <img
              src="{{ photo.path | relative_url }}"
              alt="{{ alt_text | escape }}"
              width="{{ item.width }}"
              height="{{ item.height }}"
              loading="lazy"
              decoding="async"
            >
          </button>
        </figure>
      {% endfor %}
    </div>
  {% endfor %}
</div>

{% if images.size == 0 %}
  <p>No photos yet.</p>
{% endif %}
