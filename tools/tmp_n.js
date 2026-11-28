(function(){var n=0;document.querySelectorAll("img").forEach(function(i){var s=i.getAttribute("src")||"";if(s.indexOf("data:image")===0)n++;});return "images:"+n;})()
