---
title: Center of George-Eltzroth-Related Activity
layout: layouts/default
---

<h2>Blog Posts</h2>
<h4>(btw I have an <a href="https://eltzroth.me/feed.xml">RSS Feed</a>)</h4>

{% for post in collections.post reversed %}
<div class="blogpost-thumb" id="{{ post.title }}" style="display:flex;">
    <a href="{{ post.url }}" style="height: 100%; width: 100%; display:flex; flex-direction: row;">     
        <div>
            <h3>{{ post.data.title }}</h3>
            <h4>{{ post.date | date: "%B %-d, %Y" }}</h4>
        </div>
    </a>
</div>
{% endfor %}