(function () {
    try {
        const isUwuValue = window.location
            && window.location.search
            && window.location.search.match(/uwu=(true|false)/);

        if (isUwuValue) {
            const isUwu = isUwuValue[1] === 'true';
            if (isUwu) {
                document.documentElement.classList.add('alternative-logo');
                console.log('alternative logo enabled. turn off with ?uwu=false')
                console.log('logo credit to @sawaratsuki1004. Slightly tweaked by @Tritlo');
            }
        }
    } catch (err) { }
})();