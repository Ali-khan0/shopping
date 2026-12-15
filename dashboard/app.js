const list = document.querySelector('#device-list');
const detail = document.querySelector('#device-detail');
const count = document.querySelector('#device-count');
const locationCount = document.querySelector('#location-count');
const lastSync = document.querySelector('#last-sync');
const safe = value => String(value ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
async function loadDevices(){
  list.innerHTML = '<div class="empty"><div class="empty-icon">⌁</div><strong>Connecting to your API…</strong><p>Checking for enrolled devices.</p></div>';
  try {
    const response = await fetch('/api/devices', {headers:{'Accept':'application/json'}});
    if (!response.ok) throw new Error(response.status === 404 ? 'API_NOT_CONFIGURED' : 'API_UNAVAILABLE');
    const payload = await response.json();
    const devices = Array.isArray(payload.devices) ? payload.devices : [];
    count.textContent = devices.length;
    locationCount.textContent = devices.filter(d => d.locationSharing === true).length;
    lastSync.textContent = payload.lastSync ? new Date(payload.lastSync).toLocaleString() : '—';
    if (!devices.length) {
      list.innerHTML = '<div class="empty"><div class="empty-icon">⌁</div><strong>No devices enrolled yet</strong><p>When a device owner joins and approves sharing, it will appear here.</p></div>';
      return;
    }
    list.innerHTML = devices.map((d,i)=>'<button class="device-row" data-id="'+safe(d.id)+'"><b>'+safe(d.name || 'Android device')+'</b><small>'+safe(d.model || 'Device details unavailable')+'</small><small>'+ (d.locationSharing ? 'Location sharing on' : 'Location sharing off') +'</small></button>').join('');
    list.querySelectorAll('[data-id]').forEach(button=>button.addEventListener('click',()=>loadDetail(button.dataset.id)));
  } catch(error) {
    count.textContent = locationCount.textContent = '—';
    lastSync.textContent = 'Not connected';
    const message = error.message === 'API_NOT_CONFIGURED' ? 'The secure API is not configured yet. No device data is being collected or displayed.' : 'The device API could not be reached. No sample or fabricated devices are shown.';
    list.innerHTML = '<div class="empty"><div class="empty-icon">⌁</div><strong>Dashboard is awaiting its secure API</strong><p>'+safe(message)+'</p></div>';
  }
}
async function loadDetail(id){
  detail.innerHTML = '<div class="detail-empty"><strong>Loading device…</strong></div>';
  try {
    const response = await fetch('/api/devices/'+encodeURIComponent(id));
    if (!response.ok) throw new Error('Device details are unavailable.');
    const d = await response.json();
    detail.innerHTML = '<div style="padding:26px"><p class="eyebrow">DEVICE DETAILS</p><h2>'+safe(d.name || 'Android device')+'</h2><p class="muted">'+safe(d.model || '')+'</p><hr style="border:0;border-top:1px solid #e8ebf1;margin:22px 0"><p><b>Location sharing:</b> '+(d.locationSharing ? 'On' : 'Off')+'</p><p><b>Last update:</b> '+safe(d.lastSeen || '—')+'</p><p><b>Approved contacts:</b> '+safe(d.contactCount ?? 0)+'</p><p class="muted">Exports will be enabled only for data the device owner explicitly approved.</p></div>';
  } catch(error) {
    detail.innerHTML = '<div class="detail-empty"><h3>Could not load details</h3><p>'+safe(error.message)+'</p></div>';
  }
}
document.querySelector('#refresh').addEventListener('click',loadDevices);
loadDevices();