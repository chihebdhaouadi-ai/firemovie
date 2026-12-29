{{flutter_js}}
{{flutter_build_config}}

// Render into the full-page #app element from index.html.
_flutter.loader.load({
  config: {
    hostElement: document.getElementById('app'),
  },
});
