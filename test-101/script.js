const pageTitle = document.getElementById("page-title");

window.setTimeout(() => {
  if (!pageTitle) {
    return;
  }

  pageTitle.textContent = "Title changed after 5 seconds";
}, 5000);