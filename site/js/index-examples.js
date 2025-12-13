const examples = {
    "natural_numbers": {
        "name": "Natural Numbers",
        "description": "Nisi culpa ut nulla nostrud deserunt dolore adipisicing. Aliquip aliquip commodo enim velit occaecat nisi laboris incididunt deserunt dolore. Labore cupidatat nulla ea nulla mollit minim ipsum. Ipsum aute ut nulla dolore. Ullamco dolor fugiat ad id.",
        "src": "./example/html/Data.Nat.Base.html"
    },
    "cubical": {
        "name": "Cubical Type Theory",
        "description": "Duis consequat eiusmod ea fugiat eu et sint amet aliquip magna. Aute culpa elit consequat anim velit do pariatur officia. Aute aute aliqua nostrud culpa in voluptate quis minim elit sit laborum ex.",
        "src": "./example/html/Example.Cubical.html"
    },
    "category_theory": {
        "name": "Category Theory",
        "description": "Veniam cillum ex eiusmod fugiat ipsum deserunt qui esse nostrud Lorem est. Pariatur mollit magna aute magna dolore ullamco officia eiusmod sint cupidatat aliquip et excepteur laboris. Amet ipsum reprehenderit enim exercitation dolor aliquip nostrud enim ipsum dolore mollit enim. Commodo irure pariatur tempor cupidatat eu id cillum. Amet reprehenderit qui enim officia ad tempor. Sunt minim reprehenderit voluptate sunt ut incididunt aliqua quis culpa.",
        "src": "./example/html/Everything.html"
    },
    "machine_learning": {
        "name": "Machine Learning",
        "description": "Commodo Lorem nostrud veniam laborum nostrud voluptate nisi minim excepteur sunt dolor eiusmod sint occaecat. Nisi consequat sunt minim elit cupidatat labore. Voluptate ullamco commodo aliquip irure ipsum culpa qui amet cillum dolor.",
        "src": "./example/html/Everything.html"
    },
};

const examples_menu_items = [];

document.addEventListener("DOMContentLoaded",(event) => {
    const menu = document.getElementById("examples-menu");

    for (const [key,ex] of Object.entries(examples)) {
        const item = document.createElement("button");
        item.classList.add("item");
        item.setAttribute("data-key",key);
        item.addEventListener("click",set_example);
        item.innerText = ex["name"];
        menu.appendChild(item);
        examples_menu_items.push(item);
    }

    // set_example(Array(Object.keys(examples))[0]);
    set_example(event,"natural_numbers");
});

function set_example(event,key) {
    if (!key) key = get_key(event.currentTarget);

    const ex = get_example(key);

    for (const child of examples_menu_items) {
        const child_key = get_key(child);
        if (child_key === key) {
            child.classList.add("active");
        } else {
            child.classList.remove("active");
        }
    }

    document.getElementById("example-name").innerText = ex["name"];
    document.getElementById("example-description").innerText = ex["description"];
    document.getElementById("example-iframe").src = ex["src"];
}

function get_key(menu_item) {
    return menu_item.getAttribute("data-key");
}

function get_example(key) {
    const ex = examples[key];
    if (!ex) throw new Error(`unknown example: ${key}`);
    return ex;
}