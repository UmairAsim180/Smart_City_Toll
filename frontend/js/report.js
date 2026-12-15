const reportOptions = {
  fines: {
    title: "Fines per owner",
    note: "Stored procedure: fines_report",
    url: "/api/report/fines-per-owner"
  },
  revenue: {
    title: "Toll revenue per plaza",
    note: "Stored procedure: toll_revenue_report",
    url: "/api/report/toll-revenue"
  },
  status: {
    title: "Challans by status",
    note: "SQL query: challanStatus (COUNT, SUM, GROUP BY status)",
    url: "/api/report/challan-status"
  }
};

// Request and display the selected database-calculated report.
async function runReport(reportKey) {
  const report = reportOptions[reportKey];
  const message = document.getElementById("report-message");
  const table = document.getElementById("report-results");
  document.getElementById("report-title").textContent = report.title;
  document.getElementById("report-query").textContent = "Calculated by: " + report.note;
  message.hidden = true;
  renderTable(table, [], "Loading report...");

  try {
    const result = await requestJSON(report.url);
    renderTable(table, responseRows(result), "No results found.");
  } catch (error) {
    renderTable(table, [], "No results found.");
    setMessage(message, error.message, "is-error");
  }
}

document.querySelectorAll("[data-report]").forEach(function (button) {
  button.addEventListener("click", function () {
    runReport(button.dataset.report);
  });
});
