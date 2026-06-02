const pageTitle = document.getElementById("page-title");
const timeButton = document.getElementById("time-button");
const lastClick = document.getElementById("last-click");

window.setTimeout(() => {
  if (!pageTitle) {
    return;
  }

  pageTitle.textContent = "Title changed after 5 seconds";
}, 5000);

if (timeButton && lastClick) {
  timeButton.addEventListener("click", () => {
    const clickTime = new Date().toLocaleTimeString();
    console.log(`Button clicked at: ${clickTime}`);
    lastClick.textContent = `Last click: ${clickTime}`;
  });
}

console.log("Script loaded and event listeners set up.");