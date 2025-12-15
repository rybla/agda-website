const useCases_menuItems = [];
const useCases_bodies = [];

document.addEventListener("DOMContentLoaded",(event) => {

    const menu = document.getElementById("useCases_menu");
    for (const el of menu.children) {
        useCases_menuItems.push(el);
    }

    const bodies = document.getElementById("useCases_bodies");
    for (const el of bodies.children) {
        useCases_bodies.push(el);
    }

    set_active_useCase(event,useCases_menuItems[0].getAttribute("data-key"));
});

function set_active_useCase(event,key) {
    if (!key) key = get_key(event.currentTarget);

    for (const el of useCases_menuItems) {
        if (get_key(el) === key) {
            el.classList.add("active");
        } else {
            el.classList.remove("active");
        }
    }

    for (const el of useCases_bodies) {
        if (get_key(el) == key) {
            el.classList.add("active");
        } else {
            el.classList.remove("active");
        }
    }
}

function get_key(el) {
    return el.getAttribute("data-key");
}

