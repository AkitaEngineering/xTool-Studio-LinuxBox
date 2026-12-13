const copyButton = document.querySelector('[data-copy]');
const copyStatus = document.getElementById('copy-status');

if (copyButton && navigator.clipboard?.writeText) {
  const commands = document.getElementById(copyButton.dataset.copy);
  copyButton.hidden = false;
  copyButton.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(commands.textContent);
      copyButton.textContent = 'Copied';
      copyStatus.textContent = 'Installation commands copied.';
    } catch {
      copyButton.textContent = 'Copy commands';
      copyStatus.textContent = 'Clipboard access failed. Select and copy the commands from the terminal panel.';
      const range = document.createRange();
      range.selectNodeContents(commands);
      const selection = window.getSelection();
      selection.removeAllRanges();
      selection.addRange(range);
    }
  });
}
