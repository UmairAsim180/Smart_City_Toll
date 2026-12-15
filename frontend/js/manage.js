// Load the current owner records from the API.
async function loadOwners() {
  const message = document.getElementById("owner-message");
  try {
    const result = await requestJSON("/api/owners");
    const rows = responseRows(result);
    renderTable(document.getElementById("owners-table"), rows, "No owners found.");
    document.querySelectorAll("#owners-table tbody tr").forEach(function (row, index) {
      if (rows[index]) {
        row.tabIndex = 0;
        row.addEventListener("click", function () {
          fillForm(document.getElementById("owner-form"), rows[index]);
        });
        row.addEventListener("keydown", function (event) {
          if (event.key === "Enter" || event.key === " ") {
            fillForm(document.getElementById("owner-form"), rows[index]);
          }
        });
      }
    });
  } catch (error) {
    setMessage(message, error.message, "is-error");
  }
}

// Load the current vehicle records from the API.
async function loadVehicles() {
  const message = document.getElementById("vehicle-message");
  try {
    const result = await requestJSON("/api/vehicles");
    const rows = responseRows(result);
    renderTable(document.getElementById("vehicles-table"), rows, "No vehicles found.");
    document.querySelectorAll("#vehicles-table tbody tr").forEach(function (row, index) {
      if (rows[index]) {
        row.tabIndex = 0;
        row.addEventListener("click", function () {
          fillForm(document.getElementById("vehicle-form"), rows[index]);
        });
        row.addEventListener("keydown", function (event) {
          if (event.key === "Enter" || event.key === " ") {
            fillForm(document.getElementById("vehicle-form"), rows[index]);
          }
        });
      }
    });
  } catch (error) {
    setMessage(message, error.message, "is-error");
  }
}

// Copy a selected database row into the matching form fields.
function fillForm(form, record) {
  Object.keys(record).forEach(function (key) {
    const field = form.elements.namedItem(key);
    if (field) {
      field.value = record[key] === null ? "" : record[key];
    }
  });
}

// Collect form values while leaving empty nullable columns as SQL NULL.
function formValues(form, entity) {
  const values = Object.fromEntries(new FormData(form).entries());
  if (entity === "owner") {
    values.cnic = values.cnic || null;
    values.email = values.email || null;
    delete values.owner_id;
  } else {
    values.make = values.make || null;
    values.model = values.model || null;
  }
  return values;
}

// Send an insert, update, or delete request and refresh the affected table.
async function saveRecord(entity, action) {
  const owner = entity === "owner";
  const form = document.getElementById(owner ? "owner-form" : "vehicle-form");
  const message = document.getElementById(owner ? "owner-message" : "vehicle-message");
  const values = formValues(form, entity);
  const identifier = owner ? form.elements.owner_id.value : form.elements.plate_no.value;

  if (action !== "insert" && !identifier) {
    setMessage(message, "Select a row from the table before updating or deleting it.", "is-error");
    return;
  }

  let url = owner ? "/api/owners" : "/api/vehicles";
  if (action !== "insert") {
    url += "/" + encodeURIComponent(identifier);
  }

  const options = { method: action === "insert" ? "POST" : action === "update" ? "PUT" : "DELETE" };
  if (action !== "delete") {
    options.headers = { "Content-Type": "application/json" };
    options.body = JSON.stringify(values);
  }

  try {
    const result = await requestJSON(url, options);
    setMessage(message, result.message || "Database operation completed.", "is-success");
    if (owner) {
      await loadOwners();
    } else {
      await loadVehicles();
    }
  } catch (error) {
    setMessage(message, error.message, "is-error");
  }
}

document.querySelectorAll("[data-entity][data-action]").forEach(function (button) {
  button.addEventListener("click", function () {
    saveRecord(button.dataset.entity, button.dataset.action);
  });
});

document.getElementById("owner-form").addEventListener("reset", function () {
  document.getElementById("owner-message").hidden = true;
});

document.getElementById("vehicle-form").addEventListener("reset", function () {
  document.getElementById("vehicle-message").hidden = true;
});

loadOwners();
loadVehicles();
