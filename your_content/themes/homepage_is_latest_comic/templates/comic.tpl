{# This template extends the base.tpl template, meaning that base.tpl provides a large framework
   that this template then adds to. See base.tpl for more information. #}
{% extends "base.tpl" %}
{# `block head` means that the next two lines go where the `head` block is defined in base.tpl #}
{%- block head %}
    {# `super()` means that everything that's currently in the `head` block in base.tpl is added first, and then the
       next line is added to the end. #}
    {{- super() }}
    <link rel="next" href="{{ comic_base_dir }}/comic/{{ next_id }}/">
{%- endblock %}
{# This is the start of the `content` block. It's part of the <body> of the page. This is where all the visible
   parts of the website after the links bar and before the "Powered by comic_git" footer go. #}
{%- block content %}
    {% if navigation_bar_above_comic %}
    {# `include` blocks let you add templates into the middle of other templates. In an `if` block like this,
       we can add navigation bars based on the user's configuration. #}
    {% include "navigation_bar.tpl" %}
    {% endif %}

    {# When text is surrounded by {{ these double curly braces }}, it's representing a variable that's passed in by
       the Python script that generates the HTML file. That value is dropped into the existing HTML with no changes.
       For example, if the value passed in to `comic_base_dir` is `/comic_git`, then `/comic`
       becomes `/comic_git/comic` #}
    {%- if images %}
    <div id="comic-page" class="comic-page">
        {%- for image in images %}
        <div class="comic-image-container" id="comic-image-{{ loop.index }}">
        {% if _on_comic_click == "overlay" %}
        <a id="click-for-overlay">
        {% elif _on_comic_click == "open image" %}
        <a id="open-image" href="{{ base_dir }}/{{ image.web_path | e }}">
        {% elif _on_comic_click == "open image window" %}
        <a id="open-image-window" href="{{ base_dir }}/{{ image.web_path | e }}" target="_blank">
        {% else %}
        <a href="{{ comic_base_dir }}/comic/{{ next_id }}/#{{ next_anchor }}">
        {% endif %}
            <img class="comic-image" src="{{ base_dir }}/{{ image.web_path | e }}" title="{{ image.alt_text | e }}" alt="{{ image.screen_reader_text | e }}"/>
        </a>
        </div>
        {%- endfor %}
    </div>

    <div id="comic-page-overlay" hidden>
        <img id="comic-overlay-image" src="{{ base_dir }}/{{ images[0].web_path | e }}" title="{{ images[0].alt_text | e }}" alt="{{ images[0].screen_reader_text | e }}"/>
    </div>
    {% endif %}

    {% if navigation_bar_below_comic %}
    {% include "navigation_bar.tpl" %}
    {% endif %}

    <div id="blurb">
	<div style="display: flex; gap: 12px;">
		<div>
			<div class="descriptionHeader">
				<img src="{{ base_dir }}/your_content/images/meicon.png" class="icon">
				<div class="post-title-group">
					<h1 id="post-title">{{ page_title }}</h1>
					<h3 id="post-date">{{ _post_date }}</h3>
				</div>
			</div>
			<article id="post-body" style="color: #47604b;">
				{{ post_html }}
			</article>
			<div class="bottomTags">
        {%- if _storyline %}
            <div id="storyline">
                {# `| replace(" ", "-")` takes the value in the variable, in this case `_storyline`, and replaces all
                   spaces with hyphens. This is important when building links to other parts of the site. #}
            <a href="{{ comic_base_dir }}/archive/#archive-section-{{ _storyline | replace(" ", "-") }}">{{ _storyline }}</a>
            </div>
        {%- endif %}
        {%- if _characters %}
            <div id="characters">
            {# For loops let you take a list of a values and do something for each of those values. In this case,
               it runs through list of all the characters in this page, as defined by your info.ini file for this page,
               and it generates a link for each of those characters connecting to the `tagged` page for that
               character. #}
            {%- for character in _characters %}
                {# The `if not loop.last` block at the end of the next line means that the ", " string will be added
                   after every character link EXCEPT the last one. #}
                {% if tagged_pages_enabled %}<a href="{{ comic_base_dir }}/tagged/{{ character }}/">{{ character }}</a>{% else %}{{ character }}{% endif %}{% if not loop.last %}, {% endif %}
            {%- endfor %}
            </div>
        {%- endif %}
        {%- if _tags %}
            <div id="tags">
            {%- for tag in _tags %}
                {% if tagged_pages_enabled %}<a class="tag-link" href="{{ comic_base_dir }}/tagged/{{ tag }}/">{{ tag }}</a>{% else %}{{ tag }}{% endif %}{% if not loop.last %}, {% endif %}
            {%- endfor %}
            </div>
        {%- endif %}
	</div>

        {#{% if transcripts %}
		<details>
			<summary>Click to view transcript</summary>
			<table id="transcripts-container" border>
				<tr>
					<td id="transcript-panel">
						<h3>Transcript</h3>
						<div id="active-transcript">
						{% for language, transcript in transcripts.items() %}
							<div class="transcript" id='{{ language }}-transcript'>
							{{ transcript }}
							</div>
						{% endfor %}
						</div>
					</td>
					{% if transcripts|length > 1 %}
					<td id="language-list">
						<label for="language-select">Languages</label>
						<select id="language-select" size="7">
							{% for language in transcripts.keys() %}
							<option>{{ language }}</option>
							{% endfor %}
						</select>
					</td>
					{% endif %}
				</tr>
			</table>
		</details>
        {% endif %}#}
    </div>
		</div>
	</div>
	<img src="{{ base_dir }}/your_content/images/adbannerMaple.png" style="width: 550px;margin-top: -30px;margin-bottom: -100px;cursor: pointer;" class="patreonButtonComic">

    {% if navigation_bar_below_blurb %}
    {% include "navigation_bar.tpl" %}
    {% endif %}
	<div style="width: 90%;margin: 0 auto;">
	<script async src="https://talk.hyvor.com/embed/embed.js" type="module"></script>
<hyvor-talk-comments
	website-id="15429"
	page-id=""
></hyvor-talk-comments></div>
{%- endblock %}
{%- block script %}
<script type="module">
    import { init_overlay } from "{{ base_dir }}/comic_git_engine/js/comic.js";
    init_overlay();
{% if transcripts %}
    import { init_transcript } from "{{ base_dir }}/comic_git_engine/js/transcript.js";
{% endif %}
</script>
<script>
document.addEventListener('DOMContentLoaded', () => {
  (function() {
    const patreonButtonCanvas = document.createElement('canvas');
    const patreonButtonCtx = patreonButtonCanvas.getContext('2d');
    const patreonButton = document.querySelector('.patreonButtonComic');
    
    if (!patreonButton) return;

    function setupPatreonButtonCanvas(img) {
      patreonButtonCanvas.width = img.naturalWidth;
      patreonButtonCanvas.height = img.naturalHeight;
      patreonButtonCtx.drawImage(img, 0, 0);
    }
    
    patreonButton.onload = () => setupPatreonButtonCanvas(patreonButton);
    if (patreonButton.complete) setupPatreonButtonCanvas(patreonButton);
    
    function isOverOpaque(e, img) {
      const rect = img.getBoundingClientRect();
      const scaleX = img.naturalWidth / rect.width;
      const scaleY = img.naturalHeight / rect.height;
      const x = (e.clientX - rect.left) * scaleX;
      const y = (e.clientY - rect.top) * scaleY;
      return patreonButtonCtx.getImageData(x, y, 1, 1).data[3] > 0;
    }
    
    patreonButton.addEventListener('mousemove', (e) => {
      if (isOverOpaque(e, patreonButton)) {
        patreonButton.style.cursor = 'pointer';
        patreonButton.classList.add('glow-hover');
      } else {
        patreonButton.style.cursor = 'default';
        patreonButton.classList.remove('glow-hover');
      }
    });

    patreonButton.addEventListener('mouseleave', () => {
      patreonButton.style.cursor = 'default';
      patreonButton.classList.remove('glow-hover');
    });
    
    patreonButton.addEventListener('click', (e) => {
      if (isOverOpaque(e, patreonButton)) {
        window.open('https://www.patreon.com/cw/puppeypawbs', '_blank');
      }
    });
  })();
});
</script>
{%- endblock %}
