(function () {
  const TABLE = 'portal_state';
  const ROW_ID = 'live';

  function getCfg() {
    const cfg = window.NEXAPAY_CONFIG || {};
    const url = (cfg.supabaseUrl || '').replace(/\/rest\/v1\/?$/, '').trim();
    const key = (cfg.supabaseAnonKey || '').trim();
    return { url, key };
  }

  function applyPayloadToUI(payload) {
    if (!payload || typeof payload !== 'object') return;

    // 1. Local storage state আপডেট
    try {
      const prev = JSON.parse(localStorage.getItem('nexapay_live_state_v4') || '{}');
      const merged = Object.assign({}, prev, payload, {
        currentUserId: prev.currentUserId,
        isAdmin: false,
        adminView: false
      });
      localStorage.setItem('nexapay_live_state_v4', JSON.stringify(merged));
      if (typeof window.state === 'object' && window.state) {
        Object.assign(window.state, payload);
      }
    } catch (e) {}

    // 2. DOM-এ সরাসরি বিকাশ / নগদ / লোগো / নির্দেশনা বসানো
    const setText = (id, val) => {
      if (!val) return;
      const el = document.getElementById(id);
      if (el) el.textContent = val;
    };
    const setVal = (id, val) => {
      if (!val) return;
      const el = document.getElementById(id);
      if (el && document.activeElement !== el) el.value = val;
    };

    setText('depBkashNum', payload.bkashNo);
    setText('depNagadNum', payload.nagadNo);
    setText('bkashPersonalInstructionText', payload.instructionBn);
    setText('headerBrandName', payload.siteName);
    setVal('profBkashNo', payload.bkashNo);

    if (payload.siteLogo) {
      const logoBox = document.getElementById('headerLogoBox');
      if (logoBox) {
        logoBox.innerHTML = '<img src="' + payload.siteLogo + '" alt="Logo" style="width:100%;height:100%;object-fit:cover;border-radius:10px;" />';
      }
    }

    if (typeof window.renderAll === 'function') {
      try { window.renderAll(); } catch (e) {}
    }
  }

  async function pullOnce(client) {
    const { data, error } = await client
      .from(TABLE)
      .select('payload, updated_at')
      .eq('id', ROW_ID)
      .maybeSingle();

    if (error) {
      console.warn('[NexaPay Sync] Read error:', error.message);
      return;
    }
    if (data && data.payload) {
      applyPayloadToUI(data.payload);
    }
  }

  async function start() {
    const { url, key } = getCfg();
    if (!url || !key || !window.supabase) {
      console.warn('[NexaPay Sync] Missing config or supabase sdk');
      return;
    }

    const client = window.supabase.createClient(url, key);
    window.__nexapaySupabase = client;

    await pullOnce(client);

    // Realtime subscription
    client
      .channel('portal-state-live-sync')
      .on(
        'postgres_changes',
        { event: '*', schema: 'public', table: TABLE, filter: 'id=eq.' + ROW_ID },
        (ev) => {
          if (ev && ev.new && ev.new.payload) {
            applyPayloadToUI(ev.new.payload);
          }
        }
      )
      .subscribe();

    // Fallback polling (Realtime ব্লক থাকলেও প্রতি ৫ সেকেন্ডে সিংক হবে)
    setInterval(() => pullOnce(client), 5000);
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', start);
  } else {
    start();
  }
})();
