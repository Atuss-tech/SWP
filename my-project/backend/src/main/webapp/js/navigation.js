(function () {
    var transitionDelay = 110;

    function isModifiedClick(event) {
        return event.metaKey || event.ctrlKey || event.shiftKey || event.altKey || event.button !== 0;
    }

    function canSmoothNavigate(link) {
        if (!link || !link.href || link.target || link.hasAttribute("download")) {
            return false;
        }

        var destination = new URL(link.href, window.location.href);
        var current = new URL(window.location.href);
        var samePageHash = destination.pathname === current.pathname
            && destination.search === current.search
            && destination.hash;

        return destination.origin === current.origin && !samePageHash;
    }

    function goTo(target, trigger) {
        if (!target) {
            return;
        }

        if (trigger) {
            trigger.classList.add("is-clicking");
        }

        document.body.classList.add("page-leaving");
        window.setTimeout(function () {
            window.location.assign(target);
        }, transitionDelay);
    }

    document.addEventListener("click", function (event) {
        var link = event.target.closest("a[href]");
        if (link && canSmoothNavigate(link) && !isModifiedClick(event)) {
            event.preventDefault();
            goTo(link.href, link);
            return;
        }

        var trigger = event.target.closest("[data-href]");
        if (!trigger || event.target.closest("a, button, input, select, textarea")) {
            return;
        }

        event.preventDefault();
        goTo(trigger.getAttribute("data-href"), trigger);
    });

    document.addEventListener("keydown", function (event) {
        if (event.key !== "Enter" && event.key !== " ") {
            return;
        }

        var trigger = event.target.closest("[data-href]");
        if (!trigger) {
            return;
        }

        event.preventDefault();
        goTo(trigger.getAttribute("data-href"), trigger);
    });
}());
