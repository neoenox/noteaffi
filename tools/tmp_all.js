(function(){var out=[];document.querySelectorAll("img").forEach(function(i){out.push((i.getAttribute("src")||"").slice(0,90));});return JSON.stringify({n:out.length,srcs:out});})()
