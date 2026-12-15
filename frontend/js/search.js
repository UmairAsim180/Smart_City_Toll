const searchQueries = {
  plate: "JOIN Vehicle, Vehicle_Owner, Traffic_Violation, Violation_Type and LEFT JOIN Fine_Challan.",
  unfined: "Subquery: Traffic_Violation rows whose violation_id is not present in Fine_Challan.",
  unpaid: "JOIN Vehicle_Owner, Vehicle, Traffic_Violation and Fine_Challan where challan status is not Paid."
};

// Run a search and display its query description and returned rows.
async function runSearch(title, queryDescription, url) {
  const message = document.getElementById("search-message");
  const table = document.getElementById("search-results");
  document.getElementById("results-title").textContent = title;
  document.getElementById("query-description").textContent = "Query: " + queryDescription;
  message.hidden = true;
  renderTable(table, [], "Loading results...");

  try {
    const result = await requestJSON(url);
    renderTable(table, responseRows(result), "No results found.");
  } catch (error) {
    renderTable(table, [], "No results found.");
    setMessage(message, error.message, "is-error");
  }
}

document.getElementById("plate-form").addEventListener("submit", function (event) {
  event.preventDefault();
  const plate = document.getElementById("plate-input").value.trim();
  runSearch("Plate lookup", searchQueries.plate, "/api/search/plate/" + encodeURIComponent(plate));
});

document.getElementById("unfined-button").addEventListener("click", function () {
  runSearch("Violations not yet fined", searchQueries.unfined, "/api/search/unfined-violations");
});

document.getElementById("unpaid-form").addEventListener("submit", function (event) {
  event.preventDefault();
  const ownerId = document.getElementById("owner-id-input").value.trim();
  runSearch("Owner's unpaid challans", searchQueries.unpaid, "/api/search/owner-unpaid/" + encodeURIComponent(ownerId));
});
