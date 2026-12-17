---
title: Center of George-Eltzroth-Related Activity
layout: default
---

<h2>George Eltzroth is a game designer and programmer</h2>
<h3>Currently based in Brooklyn</h3>
<div style="display:inline-flex; margin-top: 0pt;">
    <div style="display:block; vertical-align:top; width: auto; min-width: 40%; margin-right: 1%;">
        <div style="padding: 1em; background-color: #000000">
            <h4 style="padding-top: 0pt; margin-top: 0pt;">About Me:</h4>
            <ul style="list-style-type: &quot;◐ &quot;;" >
                <li>I am a game designer focused on expressive systems and mechanics</li>
                <li>I know a good jambalaya recipe</li>
                <li>I am comfortable with C#, C++, and GDScript</li>
                <!-- <li>I play cello pretty well</li>
                <li>I play recorder and mandocello kind of ok</li>
                <li>I know a good jambalaya recipe</li>
                <li>I like audiobooks and walking</li>
                <li>I have made one OR MORE game(s)</li> -->
            </ul>
        </div>
        <div style="height: 25vh; overflow-y: scroll; margin-top: 1em; padding: 1em; background-color: #000000FF">
            {% for post in site.posts %}
            <div class="blogpost-thumb-mini" id="{{ post.title }}" style="display:flex;">
                <a href="{{ post.url }}" style="height: 100%; width: 100%; display:flex; flex-direction: row;">     
                    <div>
                        <h3>{{ post.title }}</h3>
                        <h4>{{ post.date | date: "%B %-d, %Y" }}</h4>
                    </div>
                </a>
            </div>
            {% endfor %}
        </div>
    </div>
    <div style="align-content: start; vertical-align:top; width: auto; height: fit-content;">
        <div id="socials" style="text-align: justify; text-align-last: justify; display: flex; height: fit-content;">
            <a id="social-button" href="https://babaloga.itch.io/">Itch.io</a>
            <a id="social-button" href="https://soundcloud.com/user-938810952">SoundCloud</a>
            <a id="social-button" href="https://www.linkedin.com/in/george-eltzroth-b03608161/">LinkedIn</a>
        </div>
        <div style="align-content: start; vertical-align:top; width: auto; height: fit-content; padding: 1em; background-color: #000000">
            <h4 style="padding-top: 0pt; margin-top: 0pt; width: auto;">Evita [Not George Eltzroth]</h4>
            <a href="\images\home\Evita.jpg" target="_blank"><img style="object-position: top; object-fit: scale-down; height: auto; max-height: 50vh; width: auto;" src="\images\home\Evita.jpg"></a>
        </div>
    </div>
</div>

