const dropZone       = document.getElementById('dropZone');
const fileInput      = document.getElementById('fileInput');
const previewImg     = document.getElementById('previewImg');
const convertBtn     = document.getElementById('convertBtn');
const audioEl        = document.getElementById('audioEl');
const downloadBtn    = document.getElementById('downloadBtn');
const spectrogramImg = document.getElementById('spectrogramImg');

let selectedFile = null;

function showImage(file) {
  if (!file || !file.type.startsWith('image/')) return;
  selectedFile = file;
  previewImg.src = URL.createObjectURL(file);
  previewImg.style.display = 'block';
}

dropZone.addEventListener('click', () => fileInput.click());
fileInput.addEventListener('change', () => showImage(fileInput.files[0]));

dropZone.addEventListener('dragover', (e) => {
  e.preventDefault();
  dropZone.classList.add('drag-over');
});
dropZone.addEventListener('dragleave', () => dropZone.classList.remove('drag-over'));
dropZone.addEventListener('drop', (e) => {
  e.preventDefault();
  dropZone.classList.remove('drag-over');
  showImage(e.dataTransfer.files[0]);
});

convertBtn.addEventListener('click', async () => {
  if (!selectedFile) return;

  convertBtn.textContent = 'Converting...';
  convertBtn.disabled = true;

  const formData = new FormData();
  formData.append('image', selectedFile);

  try {
    const res = await fetch('/convert', { method: 'POST', body: formData });
    if (!res.ok) throw new Error('Failed');

    const blob = await res.blob();
    const url = URL.createObjectURL(blob);
    audioEl.src = url;
    downloadBtn.href = url;
    downloadBtn.style.display = 'inline-block';

  } catch (err) {
    alert('Something went wrong. Make sure Flask is running.');
  } finally {
    convertBtn.textContent = 'Convert';
    convertBtn.disabled = false;
  }
});