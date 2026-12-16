const DATA_URL = "data/online_retail_sample_1000.csv";
let sourceRows = [];

function parseCSV(text) {
  const rows = []; let row = []; let value = ""; let quoted = false;
  for (let i = 0; i < text.length; i++) {
    const char = text[i];
    if (quoted) {
      if (char === '"' && text[i + 1] === '"') { value += '"'; i++; }
      else if (char === '"') quoted = false;
      else value += char;
    } else if (char === '"') quoted = true;
    else if (char === ",") { row.push(value); value = ""; }
    else if (char === "\n") { row.push(value.replace(/\r$/, "")); rows.push(row); row = []; value = ""; }
    else value += char;
  }
  if (value.length || row.length) { row.push(value.replace(/\r$/, "")); rows.push(row); }
  const headers = rows.shift();
  return rows.filter(r => r.length > 1).map(r => Object.fromEntries(headers.map((h, i) => [h, r[i] ?? ""])));
}

function validSales(rows) {
  return rows.filter(r => !r.InvoiceNo.startsWith("C") && Number(r.Quantity) > 0 && Number(r.UnitPrice) > 0 && r.InvoiceDate);
}
function money(value) { return "£" + Number(value).toLocaleString("en-GB", {minimumFractionDigits:2, maximumFractionDigits:2}); }
function dateLabel(value) {
  const [m, d, y] = value.split(" ")[0].split("/");
  return new Date(Date.UTC(Number("20" + y), Number(m)-1, Number(d))).toLocaleDateString("en-GB", {day:"2-digit", month:"short", timeZone:"UTC"});
}
function lineRevenue(r) { return Number(r.Quantity) * Number(r.UnitPrice); }
function grouped(rows, keyFn) {
  const map = new Map();
  rows.forEach(r => { const key = keyFn(r); map.set(key, (map.get(key) || 0) + lineRevenue(r)); });
  return [...map.entries()].sort((a,b) => b[1]-a[1]);
}
function setText(id, value) { document.getElementById(id).textContent = value; }
function renderBars(id, entries) {
  const target = document.getElementById(id); target.replaceChildren();
  const max = Math.max(...entries.map(x => x[1]), 1);
  entries.forEach(([name, value]) => {
    const line = document.createElement("div"); line.className = "bar-row";
    const label = document.createElement("span"); label.className = "bar-name"; label.textContent = name;
    const track = document.createElement("div"); track.className = "bar-track";
    const fill = document.createElement("div"); fill.className = "bar-fill"; fill.style.width = (value / max * 100) + "%"; track.append(fill);
    const amount = document.createElement("span"); amount.className = "bar-value"; amount.textContent = money(value);
    line.append(label, track, amount); target.append(line);
  });
}
function renderTrend(rows) {
  const byDay = grouped(rows, r => r.InvoiceDate.split(" ")[0]).sort((a,b) => {
    const parse = s => { const [m,d,y] = s.split("/"); return new Date(Number("20"+y), Number(m)-1, Number(d)).getTime(); };
    return parse(a[0]) - parse(b[0]);
  });
  const target = document.getElementById("trendChart"); target.replaceChildren();
  const max = Math.max(...byDay.map(x => x[1]), 1);
  byDay.forEach(([day, value]) => {
    const col = document.createElement("div"); col.className = "trend-col";
    const bar = document.createElement("i"); bar.style.height = Math.max(3, value/max*145) + "px"; bar.dataset.tip = money(value);
    const label = document.createElement("small"); label.textContent = dateLabel(day);
    col.append(bar, label); target.append(col);
  });
  if (!byDay.length) target.textContent = "No sales match this filter.";
}
function renderTable(rows) {
  const body = document.getElementById("transactionsBody"); body.replaceChildren();
  const timestamp = r => { const [m,d,y] = r.InvoiceDate.split(" ")[0].split("/"); const [h,minute] = (r.InvoiceDate.split(" ")[1] || "00:00").split(":"); return Date.UTC(Number("20"+y),Number(m)-1,Number(d),Number(h),Number(minute)); };
  const sorted = [...rows].sort((a,b) => timestamp(b)-timestamp(a)).slice(0,10);
  setText("tableCount", sorted.length + " ROWS");
  if (!sorted.length) { const tr=document.createElement("tr"); const td=document.createElement("td"); td.colSpan=6; td.textContent="No transactions match this filter."; tr.append(td); body.append(tr); return; }
  sorted.forEach(r => {
    const tr = document.createElement("tr");
    [r.InvoiceNo, dateLabel(r.InvoiceDate), r.Description || r.StockCode, r.Country, Number(r.Quantity).toLocaleString("en-GB"), money(lineRevenue(r))].forEach((v,i) => {
      const td=document.createElement("td"); td.textContent=v; if(i===5) td.className="right"; tr.append(td);
    });
    body.append(tr);
  });
}
function renderDashboard() {
  const country = document.getElementById("countryFilter").value;
  const selected = country === "all" ? sourceRows : sourceRows.filter(r => r.Country === country);
  const sales = validSales(selected);
  const revenue = sales.reduce((s,r) => s + lineRevenue(r), 0);
  setText("revenueKpi", money(revenue));
  setText("heroRevenue", money(revenue));
  setText("ordersKpi", new Set(sales.map(r => r.InvoiceNo)).size.toLocaleString("en-GB"));
  setText("customersKpi", new Set(sales.map(r => r.CustomerID).filter(Boolean)).size.toLocaleString("en-GB"));
  setText("unitsKpi", sales.reduce((s,r) => s + Number(r.Quantity), 0).toLocaleString("en-GB"));
  setText("rawRows", selected.length.toLocaleString("en-GB"));
  setText("validRows", sales.length.toLocaleString("en-GB"));
  setText("cancelRows", selected.filter(r => r.InvoiceNo.startsWith("C")).length.toLocaleString("en-GB"));
  setText("missingRows", selected.filter(r => !r.CustomerID).length.toLocaleString("en-GB"));
  renderTrend(sales);
  renderBars("countryChart", grouped(sales, r => r.Country).slice(0,5));
  renderBars("productChart", grouped(sales, r => r.Description || r.StockCode).slice(0,5));
  renderTable(selected);
}
async function init() {
  try {
    const response = await fetch(DATA_URL);
    if (!response.ok) throw new Error("Could not load the sample CSV.");
    sourceRows = parseCSV(await response.text());
    const countries = [...new Set(sourceRows.map(r => r.Country).filter(Boolean))].sort();
    const select = document.getElementById("countryFilter");
    countries.forEach(country => { const option=document.createElement("option"); option.value=country; option.textContent=country; select.append(option); });
    select.addEventListener("change", renderDashboard);
    renderDashboard();
  } catch (error) {
    document.querySelectorAll(".kpi-value").forEach(el => el.textContent="Unavailable");
    document.getElementById("trendChart").textContent="The sample data could not be loaded. Open the GitHub repository to access the CSV and SQL files.";
    console.error(error);
  }
}
init();