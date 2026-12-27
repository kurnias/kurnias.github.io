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
  Bento grid laid out by _plugins/image_size.rb (photo_tiles): order and tile
  size (columns x rows, for the 3- and 2-column grids) are chosen so the grid
  packs without holes; a file name starting with "hlp_" makes a large
  highlight tile. Optional site.photos_seed changes the arrangement.
{% endcomment %}
{% assign tiles = images | photo_tiles: site.photos_seed %}

<div class="photo-gallery">
  <div class="photo-grid">
    {% for item in tiles %}
      {% assign photo = item.photo %}
      <figure
        class="photo-item is-{{ item.shape }}{% if item.highlight %} is-highlight{% endif %}"
        style="--tile-c: {{ item.cols }}; --tile-r: {{ item.rows }}; --tile-nc: {{ item.cols_narrow }}; --tile-nr: {{ item.rows_narrow }}"
      >
        <button
          class="photo-button"
          type="button"
          data-photo-src="{{ photo.path | relative_url }}"
          data-photo-alt="{{ item.alt | escape }}"
        >
          <img
            src="{{ photo.path | relative_url }}"
            alt="{{ item.alt | escape }}"
            width="{{ item.width }}"
            height="{{ item.height }}"
            loading="lazy"
            decoding="async"
          >
        </button>
      </figure>
    {% endfor %}
  </div>
</div>

{% if images.size == 0 %}
  <p>No photos yet.</p>
{% endif %}
