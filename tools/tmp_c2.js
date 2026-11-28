(function(){var ed=document.querySelector("[contenteditable=true]");var t=ed.innerText;var i=t.indexOf("製品名");return JSON.stringify({ctx:t.slice(Math.max(0,i-120), i+200)});})()
