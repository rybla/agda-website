const examples_menuItems = [];
const examples_bodies = [];

document.addEventListener("DOMContentLoaded",(event) => {

    const menu = document.getElementById("examples_menu");
    for (const el of menu.children) {
        examples_menuItems.push(el);
    }

    const bodies = document.getElementById("examples_bodies");
    for (const el of bodies.children) {
        examples_bodies.push(el);
    }

    set_active_example(event,examples_menuItems[0].getAttribute("data-key"));
});

function set_active_example(event,key) {
    if (!key) key = get_key(event.currentTarget);

    for (const el of examples_menuItems) {
        if (get_key(el) === key) {
            el.classList.add("active");
        } else {
            el.classList.remove("active");
        }
    }

    for (const el of examples_bodies) {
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
