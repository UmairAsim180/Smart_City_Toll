// Escape database values before placing them in the page.
function escapeHTML(value) {
  return String(value === null || value === undefined ? "" : value)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#039;");
}

// Render database rows as a table using their returned column names.
function renderTable(table, rows, emptyMessage) {
  table.replaceChildren();

  if (!Array.isArray(rows) || rows.length === 0) {
    const body = document.createElement("tbody");
    const row = document.createElement("tr");
    const cell = document.createElement("td");
    cell.className = "empty-cell";
    cell.textContent = emptyMessage || "No results found.";
    row.appendChild(cell);
    body.appendChild(row);
    table.appendChild(body);
    return;
  }

  const columns = Object.keys(rows[0]);
  const head = document.createElement("thead");
  const headRow = document.createElement("tr");
  columns.forEach(function (column) {
    const cell = document.createElement("th");
    cell.textContent = column.replace(/_/g, " ");
    headRow.appendChild(cell);
  });
  head.appendChild(headRow);

  const body = document.createElement("tbody");
  rows.forEach(function (item) {
    const row = document.createElement("tr");
    columns.forEach(function (column) {
      const cell = document.createElement("td");
      cell.innerHTML = escapeHTML(item[column]);
      row.appendChild(cell);
    });
    body.appendChild(row);
  });
  table.appendChild(head);
  table.appendChild(body);
}

// Display a success or error message without interpreting database text as HTML.
function setMessage(element, message, type) {
  element.textContent = message;
  element.className = "message-box " + type;
  element.hidden = false;
}

// Read the API response and preserve the backend's database error message.
async function requestJSON(url, options) {
  const response = await fetch(url, options);
  const body = await response.text();
  let result;
  try {
    result = body ? JSON.parse(body) : {};
  } catch {
    throw new Error(body || "The server returned an unreadable response.");
  }

  if (!response.ok) {
    throw new Error(result.error || result.message || "Request failed.");
  }
  return result;
}

// Normalize either documented success response shape to an array of rows.
function responseRows(result) {
  if (Array.isArray(result)) {
    return result;
  }
  return Array.isArray(result.data) ? result.data : [];
}
