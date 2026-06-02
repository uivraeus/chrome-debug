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
    lastClick.textContent = `Last click: ${clickTime}`;
  });
}