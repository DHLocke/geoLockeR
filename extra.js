// Open links on the home page in a new tab.
// Menu links to other pages of this site, and links to a spot on the same page,
// still open in the same tab.
document.addEventListener('DOMContentLoaded', function () {
  if (!document.querySelector('.template-home')) return;
  document.querySelectorAll('a[href]').forEach(function (link) {
    if (link.getAttribute('href').startsWith('#')) return;
    if (link.closest('nav') && link.hostname === location.hostname) return;
    link.target = '_blank';
    link.rel = 'noopener';
  });
});
