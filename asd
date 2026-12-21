<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Web & Whiskers — Safe Space Drive</title>
  <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
  <style>
    :root {
      --spidey-crimson: #d94862;
      --spidey-indigo: #3b5bdb;
      --bunny-blush: #f8d7e8;
      --bunny-cream: #fff9f5;
      --bg: #121524;
      --surface: #1a1f34;
      --surface-2: #232944;
      --text: #f6f7fb;
      --muted: #a6b0cf;
      --line: rgba(248, 215, 232, 0.16);
    }

    * { box-sizing: border-box; margin: 0; padding: 0; }

    body {
      font-family: Inter, system-ui, -apple-system, sans-serif;
      color: var(--text);
      min-height: 100vh;
      background:
        radial-gradient(circle at 12% 8%, rgba(217, 72, 98, 0.22), transparent 36%),
        radial-gradient(circle at 88% 12%, rgba(59, 91, 219, 0.24), transparent 40%),
        radial-gradient(circle at 50% 100%, rgba(248, 215, 232, 0.14), transparent 45%),
        var(--bg);
    }

    .hidden { display: none !important; }

    header {
      position: sticky; top: 0; z-index: 20;
      display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 12px;
      padding: 14px 22px;
      background: rgba(18, 21, 36, 0.85);
      backdrop-filter: blur(14px);
      border-bottom: 1px solid var(--line);
    }

    .brand { display: flex; align-items: center; gap: 12px; cursor: pointer; }
    .crest {
      width: 42px; height: 42px; border-radius: 14px; display: grid; place-items: center;
      background: linear-gradient(145deg, var(--spidey-crimson), var(--spidey-indigo));
      border: 1.5px solid var(--bunny-blush);
      font-size: 19px;
    }
    .brand h1 { font-size: 1rem; font-weight: 800; letter-spacing: -0.01em; }
    .brand small { display: block; font-size: 0.75rem; color: var(--bunny-blush); }

    .status-chip {
      font-size: 0.75rem; font-weight: 700; padding: 5px 11px; border-radius: 999px;
      background: rgba(248, 215, 232, 0.12); border: 1px solid var(--line); color: var(--bunny-blush);
    }

    .actions { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; }

    .btn {
      border: 1px solid var(--line); background: var(--surface-2); color: var(--text);
      padding: 9px 14px; border-radius: 12px; font-size: 0.88rem; font-weight: 600;
      cursor: pointer; transition: 0.18s ease; text-decoration: none;
    }
    .btn:hover { transform: translateY(-1px); border-color: rgba(248, 215, 232, 0.42); }
    .btn-primary {
      background: linear-gradient(135deg, var(--spidey-crimson), var(--spidey-indigo));
      border-color: rgba(248, 215, 232, 0.45);
    }

    .gate { max-width: 520px; margin: 48px auto; padding: 0 18px; }
    .safe-card {
      background: rgba(26, 31, 52, 0.92);
      border: 1px solid var(--line);
      border-radius: 24px;
      padding: 28px;
      box-shadow: 0 24px 60px rgba(0, 0, 0, 0.35);
      display: grid; gap: 14px;
    }
    .safe-badge {
      display: inline-flex; width: fit-content; gap: 6px; padding: 5px 12px; border-radius: 999px;
      background: rgba(248, 215, 232, 0.12); color: var(--bunny-blush); font-size: 0.8rem; font-weight: 700;
    }
    .safe-card h2 { font-size: 1.45rem; font-weight: 800; }
    .safe-card p { color: var(--muted); font-size: 0.93rem; line-height: 1.55; }
    .field {
      width: 100%; padding: 12px 14px; border-radius: 12px;
      border: 1px solid var(--line); background: var(--bg); color: var(--text); font-size: 0.95rem;
    }
    .row { display: flex; gap: 8px; flex-wrap: wrap; }

    .workspace { max-width: 1220px; margin: 0 auto; padding: 24px 20px 64px; display: grid; gap: 18px; }

    .note-banner {
      background: linear-gradient(120deg, rgba(217, 72, 98, 0.16), rgba(59, 91, 219, 0.16));
      border: 1px solid var(--line);
      border-radius: 18px;
      padding: 16px 20px;
      display: flex; flex-wrap: wrap; gap: 12px; align-items: center; justify-content: space-between;
    }
    .note-banner strong { color: var(--bunny-cream); display: block; }
    .note-banner span { color: var(--muted); font-size: 0.86rem; }

    .tabs { display: flex; flex-wrap: wrap; gap: 8px; }
    .tab {
      border: 1px solid var(--line); background: var(--surface); color: var(--muted);
      padding: 8px 14px; border-radius: 999px; font-weight: 700; font-size: 0.86rem; cursor: pointer;
    }
    .tab.active { background: var(--bunny-blush); color: #191c2b; border-color: transparent; }

    .drop {
      border: 2px dashed rgba(248, 215, 232, 0.35);
      border-radius: 20px; padding: 20px; text-align: center;
      background: rgba(26, 31, 52, 0.65); cursor: pointer; transition: 0.2s ease;
    }
    .drop.over { border-color: var(--bunny-blush); background: rgba(217, 72, 98, 0.18); }

    .folders { display: grid; grid-template-columns: repeat(auto-fill, minmax(190px, 1fr)); gap: 10px; }
    .folder {
      background: var(--surface); border: 1px solid var(--line); border-radius: 14px;
      padding: 12px 14px; display: flex; justify-content: space-between; align-items: center; cursor: pointer;
    }

    .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(230px, 1fr)); gap: 16px; }
    .card {
      background: var(--surface); border: 1px solid var(--line); border-radius: 18px;
      overflow: hidden; display: flex; flex-direction: column;
    }
    .media { aspect-ratio: 16 / 10; background: #0d101c; cursor: pointer; position: relative; }
    .media img, .media video { width: 100%; height: 100%; object-fit: cover; display: block; }
    .card-body { padding: 12px 14px; display: grid; gap: 8px; }
    .title { font-weight: 700; font-size: 0.9rem; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
    .meta { font-size: 0.76rem; color: var(--muted); display: flex; justify-content: space-between; }
    .card-actions { display: flex; gap: 6px; }
    .mini {
      flex: 1; border: 1px solid var(--line); background: var(--surface-2); color: var(--text);
      padding: 6px 8px; border-radius: 9px; font-size: 0.78rem; cursor: pointer;
    }

    .modal {
      position: fixed; inset: 0; background: rgba(8, 10, 20, 0.86); backdrop-filter: blur(8px);
      display: none; place-items: center; padding: 20px; z-index: 50;
    }
    .modal.open { display: grid; }
    .modal-box {
      width: min(920px, 100%); background: var(--surface); border: 1px solid var(--line);
      border-radius: 20px; overflow: hidden;
    }
    .modal-top {
      display: flex; justify-content: space-between; align-items: center; gap: 10px;
      padding: 12px 16px; border-bottom: 1px solid var(--line);
    }
    .modal-stage { background: #070912; display: grid; place-items: center; max-height: 75vh; overflow: auto; }
    .modal-stage img, .modal-stage video { max-width: 100%; max-height: 72vh; }

    .toast {
      position: fixed; bottom: 20px; right: 20px; z-index: 60;
      background: var(--surface-2); border: 1px solid var(--bunny-blush); color: var(--bunny-cream);
      padding: 11px 16px; border-radius: 13px; font-weight: 700; font-size: 0.86rem;
      opacity: 0; transform: translateY(10px); transition: 0.2s ease; pointer-events: none;
    }
    .toast.show { opacity: 1; transform: translateY(0); }
  </style>
</head>
<body>
  <header>
    <div class="brand" id="goHome">
      <div class="crest">🕷️🐰</div>
      <div>
        <h1>Web & Whiskers</h1>
        <small>Safe Space Drive</small>
      </div>
      <span class="status-chip" id="syncChip">Connecting...</span>
    </div>

    <div class="actions">
      <button class="btn btn-primary" id="uploadBtn">⬆️ Upload</button>
      <button class="btn" id="folderBtn">📁 Folder</button>
      <button class="btn" id="lockBtn">🔒 Lock</button>
      <input id="fileInput" type="file" accept="image/*,video/*" multiple hidden />
    </div>
  </header>

  <section class="gate hidden" id="lockGate">
    <div class="safe-card">
      <span class="safe-badge">🕷️ Safe Space Lock</span>
      <h2>Vault is resting</h2>
      <p>Enter your PIN to unlock your photos and videos on this device.</p>
      <input class="field" id="pinInput" type="password" inputmode="numeric" placeholder="Enter PIN" />
      <div class="row">
        <button class="btn btn-primary" id="unlockBtn">Unlock</button>
      </div>
      <div id="lockMsg" style="color:#fda4af; font-size:0.86rem;"></div>
    </div>
  </section>

  <main class="workspace" id="workspace">
    <div class="note-banner">
      <div>
        <strong>🕸️ Cozy Safe Space Reminder</strong>
        <span>No login required—uploads sync straight to your drive vault when open policies are enabled.</span>
      </div>
      <input class="field" id="searchInput" type="search" placeholder="Search memories..." style="max-width:260px;" />
    </div>

    <div class="tabs">
      <button class="tab active" data-filter="all">All</button>
      <button class="tab" data-filter="image">Photos</button>
      <button class="tab" data-filter="video">Videos</button>
      <button class="tab" data-filter="fav">Favorites</button>
    </div>

    <div class="drop" id="dropZone">
      <strong>Drop photos or videos here</strong>
      <div style="color:var(--muted); font-size:0.85rem; margin-top:4px;">JPG, PNG, WEBP, GIF, MP4, WEBM</div>
    </div>

    <div id="crumbBar" style="font-weight:800;"></div>
    <div class="folders" id="foldersGrid"></div>
    <div class="grid" id="filesGrid"></div>
  </main>

  <div class="modal" id="modal">
    <div class="modal-box">
      <div class="modal-top">
        <strong id="modalTitle">Preview</strong>
        <div class="row">
          <a class="btn" id="modalDownload" download>⬇️ Download</a>
          <button class="btn" id="modalClose">✕ Close</button>
        </div>
      </div>
      <div class="modal-stage" id="modalStage"></div>
    </div>
  </div>

  <div class="toast" id="toast"></div>

  <script>
    const DRIVE_SUPABASE_URL = 'https://zukpfsuoklrwngixqipw.supabase.co';
    const DRIVE_SUPABASE_KEY = 'sb_publishable_BhYhqG2ZbvSEOgCyOnijnA_sMW59m6y';
    const DRIVE_BUCKET = 'media';
    const SHARED_VAULT_ID = 'web-whiskers-shared-vault';

    const driveSb = supabase.createClient(DRIVE_SUPABASE_URL, DRIVE_SUPABASE_KEY);

    const PIN_KEY = 'ww_safespace_pin_hash';
    let db, cloudReady = false, folderId = null, filter = 'all', search = '';
    let folders = [], files = [], channel = null;

    const $ = (id) => document.getElementById(id);

    function toast(msg) {
      const t = $('toast');
      t.textContent = msg;
      t.classList.add('show');
      clearTimeout(toast._t);
      toast._t = setTimeout(() => t.classList.remove('show'), 2200);
    }

    async function sha256(text) {
      const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text));
      return Array.from(new Uint8Array(buf)).map(b => b.toString(16).padStart(2, '0')).join('');
    }

    function openLocalDB() {
      return new Promise((res, rej) => {
        const req = indexedDB.open('WebWhiskersSafeSpace', 1);
        req.onupgradeneeded = (e) => {
          const d = e.target.result;
          if (!d.objectStoreNames.contains('folders')) d.createObjectStore('folders', { keyPath: 'id' });
          if (!d.objectStoreNames.contains('files')) d.createObjectStore('files', { keyPath: 'id' });
        };
        req.onsuccess = () => res(req.result);
        req.onerror = () => rej(req.error);
      });
    }

    const idbAll = (store) => new Promise((res, rej) => {
      const r = db.transaction(store, 'readonly').objectStore(store).getAll();
      r.onsuccess = () => res(r.result || []);
      r.onerror = () => rej(r.error);
    });
    const idbPut = (store, val) => new Promise((res, rej) => {
      const r = db.transaction(store, 'readwrite').objectStore(store).put(val);
      r.onsuccess = () => res();
      r.onerror = () => rej(r.error);
    });
    const idbDel = (store, id) => new Promise((res, rej) => {
      const r = db.transaction(store, 'readwrite').objectStore(store).delete(id);
      r.onsuccess = () => res();
      r.onerror = () => rej(r.error);
    });

    async function refresh() {
      try {
        const [fRes, mRes] = await Promise.all([
          driveSb.from('folders').select('*').order('created_at', { ascending: true }),
          driveSb.from('files').select('*').order('created_at', { ascending: false })
        ]);
        if (fRes.error || mRes.error) throw (fRes.error || mRes.error);
        folders = fRes.data || [];
        files = mRes.data || [];
        cloudReady = true;
        $('syncChip').textContent = 'Cloud Synced ☁️';
      } catch {
        cloudReady = false;
        folders = await idbAll('folders');
        files = await idbAll('files');
        $('syncChip').textContent = 'Local Fallback';
      }
      render();
    }

    function fileSrc(f) {
      if (f.blob) return URL.createObjectURL(f.blob);
      if (f.storage_path) return driveSb.storage.from(DRIVE_BUCKET).getPublicUrl(f.storage_path).data.publicUrl;
      return '';
    }

    function render() {
      const curFolder = folders.find(x => x.id === folderId);
      $('crumbBar').innerHTML = curFolder
        ? `<button class="btn" id="backBtn">← Back to All</button> <span>🐰 ${curFolder.name}</span>`
        : '🕸️ Safe Space Vault';
      $('backBtn')?.addEventListener('click', () => { folderId = null; render(); });

      const visibleFolders = (filter === 'all' && !search)
        ? folders.filter(f => (f.parent_id ?? f.parentId ?? null) === folderId)
        : [];

      $('foldersGrid').innerHTML = visibleFolders.map(f => `
        <div class="folder" data-id="${f.id}">
          <span>🐰📁 <strong>${f.name}</strong></span>
          <button class="mini" data-del-folder="${f.id}" style="flex:0">🗑️</button>
        </div>
      `).join('');

      $('foldersGrid').querySelectorAll('[data-id]').forEach(el => {
        el.addEventListener('click', (e) => {
          if (e.target.dataset.delFolder) return;
          folderId = el.dataset.id;
          render();
        });
      });

      $('foldersGrid').querySelectorAll('[data-del-folder]').forEach(btn => {
        btn.addEventListener('click', async (e) => {
          e.stopPropagation();
          const id = btn.dataset.delFolder;
          if (cloudReady) {
            await driveSb.from('files').update({ folder_id: null }).eq('folder_id', id);
            await driveSb.from('folders').delete().eq('id', id);
          } else {
            for (const f of files.filter(x => x.folderId === id)) { f.folderId = null; await idbPut('files', f); }
            await idbDel('folders', id);
          }
          await refresh();
        });
      });

      const q = search.toLowerCase();
      const visibleFiles = files.filter(f => {
        if (q) return f.name.toLowerCase().includes(q);
        if (filter === 'image') return f.type.startsWith('image/');
        if (filter === 'video') return f.type.startsWith('video/');
        if (filter === 'fav') return Boolean(f.favorite);
        return (f.folder_id ?? f.folderId ?? null) === folderId;
      });

      $('filesGrid').innerHTML = '';
      for (const f of visibleFiles) {
        const src = fileSrc(f);
        const isVid = f.type.startsWith('video/');
        const card = document.createElement('div');
        card.className = 'card';
        card.innerHTML = `
          <div class="media">
            ${isVid ? `<video src="${src}" muted preload="metadata"></video>` : `<img src="${src}" loading="lazy" />`}
          </div>
          <div class="card-body">
            <div class="title" title="${f.name}">${f.name}</div>
            <div class="meta"><span>${isVid ? '🎬 Video' : '🖼️ Photo'}</span><span>${((f.size || 0) / 1048576).toFixed(1)} MB</span></div>
            <div class="card-actions">
              <button class="mini fav">${f.favorite ? '💖' : '🤍'}</button>
              <button class="mini open">View</button>
              <button class="mini del">🗑️</button>
            </div>
          </div>
        `;
        card.querySelector('.media').onclick = () => openModal(f, src);
        card.querySelector('.open').onclick = () => openModal(f, src);
        card.querySelector('.fav').onclick = async () => {
          if (cloudReady) {
            await driveSb.from('files').update({ favorite: !f.favorite }).eq('id', f.id);
          } else {
            f.favorite = !f.favorite;
            await idbPut('files', f);
          }
          await refresh();
        };
        card.querySelector('.del').onclick = async () => {
          if (cloudReady) {
            if (f.storage_path) await driveSb.storage.from(DRIVE_BUCKET).remove([f.storage_path]);
            await driveSb.from('files').delete().eq('id', f.id);
          } else {
            await idbDel('files', f.id);
          }
          toast('Removed');
          await refresh();
        };
        $('filesGrid').appendChild(card);
      }
    }

    function openModal(f, src) {
      $('modalTitle').textContent = f.name;
      $('modalDownload').href = src;
      $('modalDownload').download = f.name;
      $('modalStage').innerHTML = f.type.startsWith('video/')
        ? `<video src="${src}" controls autoplay></video>`
        : `<img src="${src}" />`;
      $('modal').classList.add('open');
    }

    async function addFiles(list) {
      const valid = Array.from(list || []).filter(f => f.type.startsWith('image/') || f.type.startsWith('video/'));
      if (!valid.length) return;
      for (const file of valid) {
        if (cloudReady) {
          const ext = (file.name.split('.').pop() || 'bin').toLowerCase();
          const path = `${SHARED_VAULT_ID}/${crypto.randomUUID()}.${ext}`;
          const { error } = await driveSb.storage.from(DRIVE_BUCKET).upload(path, file, { contentType: file.type });
          if (error) { toast(error.message); continue; }
          await driveSb.from('files').insert({
            name: file.name, type: file.type, size: file.size,
            folder_id: folderId, storage_path: path, favorite: false
          });
        } else {
          await idbPut('files', {
            id: crypto.randomUUID(), name: file.name, type: file.type, size: file.size,
            folderId, favorite: false, createdAt: Date.now(), blob: file
          });
        }
      }
      toast(`Uploaded ${valid.length} item(s)`);
      await refresh();
    }

    $('uploadBtn').onclick = () => $('fileInput').click();
    $('dropZone').onclick = () => $('fileInput').click();
    $('fileInput').onchange = (e) => { addFiles(e.target.files); e.target.value = ''; };

    $('folderBtn').onclick = async () => {
      const name = prompt('Folder name:');
      if (!name?.trim()) return;
      if (cloudReady) {
        await driveSb.from('folders').insert({ name: name.trim(), parent_id: folderId });
      } else {
        await idbPut('folders', { id: crypto.randomUUID(), name: name.trim(), parentId: folderId, createdAt: Date.now() });
      }
      await refresh();
    };

    $('lockBtn').onclick = async () => {
      if (!localStorage.getItem(PIN_KEY)) {
        const pin = prompt('Set a 4+ digit PIN for Safe Space Lock:');
        if (!pin || pin.length < 4) return toast('PIN must be 4+ characters');
        localStorage.setItem(PIN_KEY, await sha256(pin));
        toast('PIN saved');
      }
      $('workspace').classList.add('hidden');
      $('lockGate').classList.remove('hidden');
    };

    $('unlockBtn').onclick = async () => {
      const h = await sha256($('pinInput').value);
      if (h === localStorage.getItem(PIN_KEY)) {
        $('pinInput').value = '';
        $('lockMsg').textContent = '';
        $('lockGate').classList.add('hidden');
        $('workspace').classList.remove('hidden');
      } else {
        $('lockMsg').textContent = 'Incorrect PIN';
      }
    };

    document.querySelectorAll('.tab').forEach(t => t.onclick = () => {
      document.querySelectorAll('.tab').forEach(x => x.classList.remove('active'));
      t.classList.add('active');
      filter = t.dataset.filter;
      folderId = null;
      render();
    });

    $('searchInput').oninput = (e) => { search = e.target.value.trim(); render(); };
    $('goHome').onclick = () => { filter = 'all'; folderId = null; search = ''; $('searchInput').value = ''; render(); };
    $('modalClose').onclick = () => { $('modal').classList.remove('open'); $('modalStage').innerHTML = ''; };
    $('modal').onclick = (e) => { if (e.target === $('modal')) $('modalClose').onclick(); };

    ['dragenter', 'dragover'].forEach(ev => $('dropZone').addEventListener(ev, e => { e.preventDefault(); $('dropZone').classList.add('over'); }));
    ['dragleave', 'drop'].forEach(ev => $('dropZone').addEventListener(ev, e => { e.preventDefault(); $('dropZone').classList.remove('over'); }));
    $('dropZone').addEventListener('drop', e => addFiles(e.dataTransfer.files));

    (async () => {
      db = await openLocalDB();
      await refresh();
      if (cloudReady) {
        channel = driveSb.channel('drive-open-sync')
          .on('postgres_changes', { event: '*', schema: 'public', table: 'files' }, refresh)
          .on('postgres_changes', { event: '*', schema: 'public', table: 'folders' }, refresh)
          .subscribe();
      }
    })();
  </script>
</body>
</html>
