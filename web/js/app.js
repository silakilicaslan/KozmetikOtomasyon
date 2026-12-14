let currentUser = null;
let currentAdmin = null;
let metaData = { kategoriler: [], markalar: [] };
let searchMode = 'urun';
let slideIndex = 0;
let slideCount = 0;
let slideTimer = null;

let modalProduct = null;
let modalSelectedTone = null;
let appliedCoupon = null;
let profileDataCache = null;
let currentProfileTab = 'aktif';
let checkoutFinalTotalCache = 0;

window.addEventListener('DOMContentLoaded', () => {
    try {
        const savedUser = localStorage.getItem('duskino_user');
        const savedAdmin = localStorage.getItem('duskino_admin');
        if (savedUser) {
            currentUser = JSON.parse(savedUser);
            enterCustomerApp();
            return;
        }
        if (savedAdmin) {
            currentAdmin = JSON.parse(savedAdmin);
            enterAdminPanel();
            return;
        }
    } catch (e) {
        localStorage.removeItem('duskino_user');
        localStorage.removeItem('duskino_admin');
    }
    setTimeout(() => {
        showScreen('auth-screen');
    }, 1600);
});

function showScreen(id) {
  document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
  document.getElementById(id).classList.add('active');
}

function showToast(msg) {
  const t = document.getElementById('toast');
  t.textContent = msg;
  t.classList.remove('hidden');
  setTimeout(() => t.classList.add('hidden'), 2800);
}

function formatTL(val) {
  return Number(val || 0).toLocaleString('tr-TR', { minimumFractionDigits: 2, maximumFractionDigits: 2 }) + ' TL';
}

function formatCardInput(input) {
  let v = input.value.replace(/\D/g, '').substring(0, 16);
  input.value = v.replace(/(\d{4})(?=\d)/g, '$1 ');
}

function formatExpiryInput(input) {
  let v = input.value.replace(/\D/g, '').substring(0, 4);
  if (v.length >= 3) v = v.substring(0, 2) + '/' + v.substring(2);
  input.value = v;
}

async function api(url, method = 'GET', body = null) {
  const opts = { method, headers: { 'Content-Type': 'application/json' } };
  if (body) opts.body = JSON.stringify(body);
  const res = await fetch(url, opts);
  const json = await res.json();
  if (!json.ok) throw new Error(json.error || 'İşlem başarısız');
  return json.data;
}

// ---------------- AUTH ----------------
function switchAuthRole(role) {
  document.querySelectorAll('.role-tab').forEach((b, i) => {
    b.classList.toggle('active', (role === 'musteri' && i === 0) || (role === 'yonetici' && i === 1));
  });
  document.getElementById('auth-musteri-box').classList.toggle('hidden', role !== 'musteri');
  document.getElementById('auth-yonetici-box').classList.toggle('hidden', role !== 'yonetici');
}

function switchMusteriAuthMode(mode) {
  document.getElementById('tab-btn-login').classList.toggle('active', mode === 'login');
  document.getElementById('tab-btn-register').classList.toggle('active', mode === 'register');
  document.getElementById('form-musteri-login').classList.toggle('hidden', mode !== 'login');
  document.getElementById('form-musteri-register').classList.toggle('hidden', mode !== 'register');
}

async function handleMusteriLogin(e) {
  e.preventDefault();
  try {
    currentUser = await api('/api/login/musteri', 'POST', {
      kimlik: document.getElementById('login-kimlik').value,
      sifre: document.getElementById('login-sifre').value
    });
    localStorage.setItem('duskino_user', JSON.stringify(currentUser));
    localStorage.removeItem('duskino_admin');
    enterCustomerApp();
  } catch (err) { showToast(err.message); }
}

async function handleMusteriRegister(e) {
  e.preventDefault();
  try {
    currentUser = await api('/api/register/musteri', 'POST', {
      ad: document.getElementById('reg-ad').value,
      soyad: document.getElementById('reg-soyad').value,
      telefon: document.getElementById('reg-telefon').value,
      email: document.getElementById('reg-email').value,
      adres: document.getElementById('reg-adres').value,
      kartSahibi: document.getElementById('reg-kart-sahibi').value,
      kartNo: document.getElementById('reg-kart-no').value,
      kartSkt: document.getElementById('reg-kart-skt').value,
      kartCvv: document.getElementById('reg-kart-cvv').value,
      sifre: document.getElementById('reg-sifre').value
    });
    showToast('Kayıt başarılı! Duskino dünyasına hoş geldiniz.');
    localStorage.setItem('duskino_user', JSON.stringify(currentUser));
    localStorage.removeItem('duskino_admin');
    enterCustomerApp();
  } catch (err) { showToast(err.message); }
}

async function handleYoneticiLogin(e) {
  e.preventDefault();
  try {
    currentAdmin = await api('/api/login/yonetici', 'POST', {
      kod: document.getElementById('admin-kod').value,
      sifre: document.getElementById('admin-sifre').value
    });
    localStorage.setItem('duskino_admin', JSON.stringify(currentAdmin));
    localStorage.removeItem('duskino_user');
    enterAdminPanel();
  } catch (err) { showToast(err.message); }
}

function logout() {
  currentUser = null;
  currentAdmin = null;
  localStorage.removeItem('duskino_user');
  localStorage.removeItem('duskino_admin');
  appliedCoupon = null;
  if (slideTimer) clearInterval(slideTimer);
  document.getElementById('sms-banner').classList.add('hidden');
  showScreen('auth-screen');
}

// ---------------- CUSTOMER APP ----------------
async function enterCustomerApp() {
  showScreen('customer-screen');
  document.getElementById('customer-name-text').textContent = currentUser.ad;
  metaData = await api('/api/meta');
  await switchCustomerTab('home');
  await refreshCartBadge();
}

async function switchCustomerTab(tab) {
  document.querySelectorAll('.customer-view').forEach(v => v.classList.remove('active'));
  document.getElementById('view-' + tab).classList.add('active');

  document.querySelectorAll('.nav-item').forEach(n => n.classList.remove('active'));
  if (tab === 'home' || tab === 'search') document.getElementById('nav-home').classList.add('active');
  if (tab === 'cart') document.getElementById('nav-cart').classList.add('active');
  if (tab === 'profile') document.getElementById('nav-profile').classList.add('active');

  if (tab === 'home') await loadHome();
  if (tab === 'cart') await loadCart();
  if (tab === 'profile') await loadProfile();
}

async function loadHome() {
  const data = await api('/api/home?musteriId=' + currentUser.id);
  renderCarousel(data.kampanyalar);
  renderProductList('home-products', data.urunler);
}

function renderCarousel(list) {
  const track = document.getElementById('carousel-track');
  const dots = document.getElementById('carousel-dots');
  slideCount = list.length;
  slideIndex = 0;

  track.innerHTML = list.map(k => `
    <div class="carousel-slide" style="background:${k.arkaPlan}">
      ${k.gorselYolu ? `<img src="${k.gorselYolu}" onerror="this.style.display='none'" alt="">` : ''}
      <div class="carousel-overlay">
        <h4>${k.baslik}</h4>
        <p>${k.altBaslik}</p>
      </div>
    </div>
  `).join('');

  dots.innerHTML = list.map((_, i) => `<span class="dot ${i === 0 ? 'active' : ''}" onclick="goSlide(${i})"></span>`).join('');
  if (slideTimer) clearInterval(slideTimer);
  slideTimer = setInterval(() => moveSlide(1), 4000);
}

function moveSlide(step) {
  if (slideCount === 0) return;
  slideIndex = (slideIndex + step + slideCount) % slideCount;
  updateCarousel();
}

function goSlide(i) {
  slideIndex = i;
  updateCarousel();
}

function updateCarousel() {
  document.getElementById('carousel-track').style.transform = `translateX(-${slideIndex * 100}%)`;
  document.querySelectorAll('#carousel-dots .dot').forEach((d, i) => d.classList.toggle('active', i === slideIndex));
}

function renderStars(puan) {
  const full = Math.round(puan);
  let s = '';
  for (let i = 1; i <= 5; i++) s += i <= full ? '★' : '☆';
  return `<div class="stars">${s}<span>(${puan})</span></div>`;
}

function renderProductList(containerId, products) {
  const el = document.getElementById(containerId);
  if (!products.length) {
    el.innerHTML = '<p style="color:#766272;text-align:center;padding:20px;">Ürün bulunamadı.</p>';
    return;
  }
  el.innerHTML = '';
  products.forEach(p => {
    const card = document.createElement('div');
    card.className = 'product-card';
    card.innerHTML = `
      <div class="product-top-row">
        <div class="product-thumb">
          ${p.gorselYolu ? `<img src="${p.gorselYolu}" onerror="this.remove()" alt="">` : ''}
        
        </div>
        <div class="product-info">
          <div class="product-brand">${p.markaAd}</div>
          <div class="product-name">${p.ad}</div>
          ${renderStars(p.puan)}
          <div class="product-price-fav">
            <span class="price-tag">${formatTL(p.fiyat)}</span>
            <button class="fav-btn ${p.favori ? 'active' : ''}" title="Favorilere Ekle">
              ${p.favori ? '❤️' : '🤍'}
            </button>
          </div>
        </div>
      </div>
      <button class="btn-add-cart">Ton Seç ve Sepete Ekle</button>
    `;
    card.querySelector('.product-top-row').addEventListener('click', (e) => {
      if (e.target.closest('.fav-btn')) return;
      openToneModal(p);
    });
    card.querySelector('.fav-btn').addEventListener('click', () => toggleFav(p.id, card.querySelector('.fav-btn')));
    card.querySelector('.btn-add-cart').addEventListener('click', () => openToneModal(p));
    el.appendChild(card);
  });
}

async function toggleFav(urunId, btn) {
  try {
    const res = await api('/api/favori/toggle', 'POST', { musteriId: currentUser.id, urunId });
    btn.classList.toggle('active', res.favori);
    btn.textContent = res.favori ? '❤️' : '🤍';
    showToast(res.favori ? 'Favorilere eklendi' : 'Favorilerden çıkarıldı');
  } catch (err) { showToast(err.message); }
}

// ---------------- TONE POP-UP ----------------
function openToneModal(product) {
  modalProduct = product;
  modalSelectedTone = null;
  document.getElementById('modal-brand').textContent = product.markaAd;
  document.getElementById('modal-product-name').textContent = product.ad;
  document.getElementById('modal-product-price').textContent = formatTL(product.fiyat);
  const modalImg = document.getElementById('modal-product-img');
  const modalImgWrap = document.getElementById('modal-img-wrapper');
  if (product.gorselYolu) {
    modalImg.src = product.gorselYolu;
    modalImg.style.display = 'block';
    if (modalImgWrap) modalImgWrap.style.display = 'flex';
    modalImg.onerror = () => {
      modalImg.style.display = 'none';
      if (modalImgWrap) modalImgWrap.style.display = 'none';
    };
  } else {
    modalImg.style.display = 'none';
    if (modalImgWrap) modalImgWrap.style.display = 'none';
  }
  document.getElementById('modal-selected-tone-info').textContent = 'Lütfen yukarıdan bir ton seçin.';
  document.getElementById('modal-add-btn').disabled = true;

  const grid = document.getElementById('modal-tones-grid');
  grid.innerHTML = '';
  if (!product.tonlar || !product.tonlar.length) {
    grid.innerHTML = '<span style="font-size:13px;color:#766272;">Tanımlı ton bulunamadı.</span>';
  } else {
    product.tonlar.forEach(t => {
      const c = document.createElement('button');
      c.className = 'tone-circle' + (t.stok <= 0 ? ' out' : '');
      c.style.backgroundColor = t.renkKodu;
      c.title = `${t.tonAdi} (Stok: ${t.stok})`;
      c.onclick = () => {
        if (t.stok <= 0) { showToast('Bu ton stokta tükenmiştir.'); return; }
        document.querySelectorAll('.tone-circle').forEach(x => x.classList.remove('selected'));
        c.classList.add('selected');
        modalSelectedTone = t;
        document.getElementById('modal-selected-tone-info').textContent = `${t.tonAdi} • Stok: ${t.stok} adet`;
        document.getElementById('modal-add-btn').disabled = false;
      };
      grid.appendChild(c);
    });
  }
  document.getElementById('tone-modal').classList.remove('hidden');
}

function closeToneModal() {
  document.getElementById('tone-modal').classList.add('hidden');
}

async function confirmAddToneToCart() {
  if (!modalProduct || !modalSelectedTone) return;
  try {
    await api('/api/sepet/ekle', 'POST', {
      musteriId: currentUser.id,
      urunId: modalProduct.id,
      tonId: modalSelectedTone.id,
      adet: 1
    });
    closeToneModal();
    await refreshCartBadge();
    showToast(`${modalProduct.ad} (${modalSelectedTone.tonAdi}) sepete eklendi!`);
  } catch (err) { showToast(err.message); }
}

// ---------------- SEARCH ----------------
function openSearchView() {
  switchCustomerTab('search');
  document.getElementById('quick-search-input').value = '';
  backToSearchChoices();
}

function setSearchMode(mode) {
  searchMode = mode;
  document.getElementById('btn-mode-urun').classList.toggle('active', mode === 'urun');
  document.getElementById('btn-mode-marka').classList.toggle('active', mode === 'marka');
  backToSearchChoices();
}

function backToSearchChoices() {
  document.getElementById('search-results-area').classList.add('hidden');
  document.getElementById('search-list-container').classList.remove('hidden');
  renderSearchChoices();
}

function renderSearchChoices() {
  const filter = document.getElementById('quick-search-input').value.trim().toLowerCase();
  const list = searchMode === 'urun' ? metaData.kategoriler : metaData.markalar;
  const filtered = list.filter(x => x.ad.toLowerCase().includes(filter));

  const container = document.getElementById('search-list-container');
  container.innerHTML = filtered.map(item => `
    <div class="choice-item" onclick="selectSearchChoice(${item.id}, '${item.ad.replace(/'/g, "\\'")}')">
      <span>${item.ad}</span>
      <span>›</span>
    </div>
  `).join('');
}

function handleQuickSearchInput() {
  if (!document.getElementById('search-results-area').classList.contains('hidden')) {
    backToSearchChoices();
  } else {
    renderSearchChoices();
  }
}

async function selectSearchChoice(id, title) {
  const param = searchMode === 'urun' ? `kategoriId=${id}` : `markaId=${id}`;
  const products = await api(`/api/urunler?musteriId=${currentUser.id}&${param}`);
  document.getElementById('search-list-container').classList.add('hidden');
  document.getElementById('search-results-area').classList.remove('hidden');
  document.getElementById('search-results-title').textContent = title;
  renderProductList('search-products', products);
}

// ---------------- CART & PAYMENT ----------------
async function refreshCartBadge() {
  const items = await api('/api/sepet?musteriId=' + currentUser.id);
  const totalQty = items.reduce((sum, x) => sum + x.adet, 0);
  const badge = document.getElementById('nav-cart-badge');
  badge.textContent = totalQty;
  badge.classList.toggle('hidden', totalQty === 0);
}

async function loadCart() {
  const items = await api('/api/sepet?musteriId=' + currentUser.id);
  const totalQty = items.reduce((s, x) => s + x.adet, 0);
  document.getElementById('cart-count-subtitle').textContent = `${totalQty} Ürün`;

  const container = document.getElementById('cart-items-container');
  const couponRow = document.getElementById('cart-coupon-row');
  const checkoutBar = document.getElementById('cart-checkout-bar');

  if (!items.length) {
    container.innerHTML = '<p style="text-align:center;padding:30px;color:#766272;">Sepetiniz şu an boş.</p>';
    couponRow.classList.add('hidden');
    checkoutBar.classList.add('hidden');
    document.getElementById('coupon-applied-info').classList.add('hidden');
    await refreshCartBadge();
    return;
  }

  couponRow.classList.remove('hidden');
  checkoutBar.classList.remove('hidden');

  container.innerHTML = '';
  let selectedQty = 0;
  let subtotal = 0;

  items.forEach(item => {
    if (item.secili) {
      selectedQty += item.adet;
      subtotal += item.fiyat * item.adet;
    }
    const row = document.createElement('div');
    row.className = 'cart-row';
    row.innerHTML = `
      <input type="checkbox" ${item.secili ? 'checked' : ''} />
      <div class="cart-thumb">
        ${item.gorselYolu ? `<img src="${item.gorselYolu}" onerror="this.remove()" alt="">` : ''}
        
      </div>
      <div class="cart-mid">
        <h5>${item.markaAd} ${item.urunAd}</h5>
        <div class="tone-pill">
          <span class="tone-dot-mini" style="background:${item.renkKodu}"></span>
          <span>${item.tonAdi}</span>
        </div>
        <div><strong>${formatTL(item.fiyat * item.adet)}</strong></div>
      </div>
      <div class="cart-qty-col">
        <button class="qty-btn plus">+</button>
        <span>${item.adet}</span>
        <button class="qty-btn minus">${item.adet === 1 ? '🗑' : '−'}</button>
      </div>
    `;
    const cb = row.querySelector('input[type="checkbox"]');
    cb.onchange = async () => {
      await api('/api/sepet/guncelle', 'POST', { sepetId: item.sepetId, adet: item.adet, secili: cb.checked });
      await loadCart();
    };
    row.querySelector('.plus').onclick = async () => {
      await api('/api/sepet/guncelle', 'POST', { sepetId: item.sepetId, adet: item.adet + 1, secili: item.secili });
      await loadCart();
    };
    row.querySelector('.minus').onclick = async () => {
      await api('/api/sepet/guncelle', 'POST', { sepetId: item.sepetId, adet: item.adet - 1, secili: item.secili });
      await loadCart();
    };
    container.appendChild(row);
  });

  document.getElementById('checkout-selected-count').textContent = `${selectedQty} Ürün Seçildi`;
  let finalTotal = subtotal;
  const oldPriceEl = document.getElementById('checkout-old-total');
  const couponInfoEl = document.getElementById('coupon-applied-info');

  if (appliedCoupon && subtotal > 0) {
    const discount = subtotal * (appliedCoupon.indirimOrani / 100);
    finalTotal = subtotal - discount;
    oldPriceEl.textContent = formatTL(subtotal);
    oldPriceEl.classList.remove('hidden');
    couponInfoEl.textContent = `Uygulanan Kupon: ${appliedCoupon.kod} (%${appliedCoupon.indirimOrani} İndirim)`;
    couponInfoEl.classList.remove('hidden');
  } else {
    oldPriceEl.classList.add('hidden');
    couponInfoEl.classList.add('hidden');
  }
  checkoutFinalTotalCache = finalTotal;
  document.getElementById('checkout-final-total').textContent = formatTL(finalTotal);
  await refreshCartBadge();
}

async function clearCart() {
  await api('/api/sepet/temizle', 'POST', { musteriId: currentUser.id });
  appliedCoupon = null;
  await loadCart();
  showToast('Sepet temizlendi.');
}

async function applyCoupon() {
  const kod = document.getElementById('coupon-input').value.trim();
  try {
    appliedCoupon = await api('/api/kupon/kontrol', 'POST', { kod });
    showToast(`${appliedCoupon.kod} kuponu uygulandı!`);
    await loadCart();
  } catch (err) {
    appliedCoupon = null;
    showToast(err.message);
    await loadCart();
  }
}

function openCheckoutConfirmModal() {
  if (checkoutFinalTotalCache <= 0) {
    showToast('Lütfen en az bir ürün seçiniz.');
    return;
  }
  document.getElementById('pay-adres').textContent = currentUser.adres;
  document.getElementById('pay-kart').textContent = currentUser.kartMaskeli || '****';
  document.getElementById('pay-kart-sahibi').textContent = currentUser.kartSahibi || `${currentUser.ad} ${currentUser.soyad}`;
  document.getElementById('pay-tutar').textContent = formatTL(checkoutFinalTotalCache);

  document.getElementById('pay-step-review').classList.remove('hidden');
  document.getElementById('pay-step-code').classList.add('hidden');
  document.getElementById('pay-step-success').classList.add('hidden');
  document.getElementById('pay-code-input').value = '';
  document.getElementById('payment-modal').classList.remove('hidden');
}

function closePaymentModal() {
  document.getElementById('payment-modal').classList.add('hidden');
  document.getElementById('sms-banner').classList.add('hidden');
}

async function requestSmsCode() {
  try {
    const res = await api('/api/odeme/kod-gonder', 'POST', { musteriId: currentUser.id });
    document.getElementById('pay-step-review').classList.add('hidden');
    document.getElementById('pay-step-code').classList.remove('hidden');
    document.getElementById('pay-code-desc').textContent =
      `${res.telefon} numaralı telefonunuza (${res.kartMaskeli} kartı için) 6 haneli doğrulama kodu gönderildi.`;
    document.getElementById('sms-code-display').textContent = res.kod;
    document.getElementById('sms-banner').classList.remove('hidden');
  } catch (err) { showToast(err.message); }
}

async function verifyAndCreateOrder() {
  const kod = document.getElementById('pay-code-input').value.trim();
  if (kod.length !== 6) {
    showToast('Lütfen 6 haneli doğrulama kodunu giriniz.');
    return;
  }
  try {
    const res = await api('/api/siparis/olustur', 'POST', {
      musteriId: currentUser.id,
      kuponKod: appliedCoupon ? appliedCoupon.kod : '',
      dogrulamaKodu: kod
    });
    appliedCoupon = null;
    document.getElementById('coupon-input').value = '';
    document.getElementById('sms-banner').classList.add('hidden');
    document.getElementById('pay-step-code').classList.add('hidden');
    document.getElementById('pay-step-success').classList.remove('hidden');
    document.getElementById('pay-success-detail').textContent =
      `Sipariş #${res.siparisId} (${formatTL(res.toplamTutar)}) onaylandı. Aktif siparişlerinizden durumunu takip edebilirsiniz.`;
    await refreshCartBadge();
  } catch (err) { showToast(err.message); }
}

async function finishPaymentAndGoOrders() {
  closePaymentModal();
  await switchCustomerTab('profile');
}

// ---------------- PROFILE ----------------
async function loadProfile() {
  profileDataCache = await api('/api/profil?musteriId=' + currentUser.id);
  const u = profileDataCache.kullanici;
  currentUser = u;
  document.getElementById('customer-name-text').textContent = u.ad;
  document.getElementById('prof-fullname').textContent = `${u.ad} ${u.soyad}`;
  document.getElementById('profile-readonly').innerHTML = `
    <div>📞 ${u.telefon}</div>
    <div>✉️ ${u.email}</div>
    <div>📍 ${u.adres}</div>
    <div>💳 ${u.kartMaskeli} (${u.kartSkt})</div>
  `;
  document.getElementById('edit-ad').value = u.ad;
  document.getElementById('edit-soyad').value = u.soyad;
  document.getElementById('edit-telefon').value = u.telefon;
  document.getElementById('edit-email').value = u.email;
  document.getElementById('edit-adres').value = u.adres;
  document.getElementById('edit-kart-sahibi').value = u.kartSahibi || '';
  document.getElementById('edit-kart-no').value = '';
  document.getElementById('edit-kart-skt').value = u.kartSkt || '';
  document.getElementById('edit-kart-cvv').value = '';
  renderProfileTabContent();
}

function toggleProfileEdit() {
  document.getElementById('profile-edit-form').classList.toggle('hidden');
}

async function saveProfile(e) {
  e.preventDefault();
  try {
    await api('/api/profil/guncelle', 'POST', {
      id: currentUser.id,
      ad: document.getElementById('edit-ad').value,
      soyad: document.getElementById('edit-soyad').value,
      telefon: document.getElementById('edit-telefon').value,
      email: document.getElementById('edit-email').value,
      adres: document.getElementById('edit-adres').value,
      kartSahibi: document.getElementById('edit-kart-sahibi').value,
      kartNo: document.getElementById('edit-kart-no').value,
      kartSkt: document.getElementById('edit-kart-skt').value,
      kartCvv: document.getElementById('edit-kart-cvv').value,
      yeniSifre: (document.getElementById('edit-yeni-sifre')?.value || '').trim()
    });
    const pwInput = document.getElementById('edit-yeni-sifre');
    if (pwInput) pwInput.value = '';
    document.getElementById('profile-edit-form').classList.add('hidden');
    showToast('Bilgileriniz güncellendi.');
    await loadProfile();
  } catch (err) { showToast(err.message); }
}

function toggleEditPasswordVisibility(btn) {
  const input = document.getElementById('edit-yeni-sifre');
  if (!input) return;
  const isPass = input.type === 'password';
  input.type = isPass ? 'text' : 'password';
  btn.textContent = isPass ? '🙈 Gizle' : '👁 Göster';
}

function switchProfileTab(tab, btn) {
  currentProfileTab = tab;
  document.querySelectorAll('.p-tab').forEach(b => b.classList.remove('active'));
  btn.classList.add('active');
  renderProfileTabContent();
}

function renderProfileTabContent() {
  const container = document.getElementById('profile-tab-content');
  if (!profileDataCache) return;

  if (currentProfileTab === 'favori') {
    container.innerHTML = '<div id="fav-products-list" class="product-list-vertical"></div>';
    renderProductList('fav-products-list', profileDataCache.favoriler);
    return;
  }

  const list = currentProfileTab === 'aktif' ? profileDataCache.aktifSiparisler : profileDataCache.gecmisSiparisler;
  if (!list.length) {
    container.innerHTML = '<p style="color:#766272;text-align:center;padding:18px;">Burada henüz sipariş yok.</p>';
    return;
  }

  container.innerHTML = list.map(o => `
    <div class="order-card">
      <div class="order-head">
        <strong>Sipariş #${o.id}</strong>
        <span class="status-badge">${o.durum}</span>
      </div>
      <div style="font-size:11px;color:#766272;margin-bottom:6px;">${o.tarih} • ${o.kartOzeti}</div>
      ${o.kalemler.map(k => `
        <div style="display:flex;align-items:center;gap:10px;margin:6px 0;">
          ${k.gorselYolu ? `<img src="${k.gorselYolu}" onerror="this.style.display='none'" style="width:34px;height:34px;object-fit:contain;border-radius:8px;border:1px solid #eadde7;background:#fff;padding:2px;flex-shrink:0;" />` : ''}
          <span>${k.urunAdi} <span style="color:#766272;">(${k.tonAdi})</span> <strong>× ${k.adet}</strong></span>
        </div>
      `).join('')}
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:8px;">
        <strong>Toplam: ${formatTL(o.toplamTutar)}</strong>
        ${o.durum === 'Onay Bekliyor' ? `<button class="btn-sm danger" onclick="cancelCustomerOrder(${o.id})">İptal Et</button>` : ''}
      </div>
    </div>
  `).join('');
}

async function cancelCustomerOrder(siparisId) {
  try {
    await api('/api/siparis/iptal', 'POST', { siparisId, musteriId: currentUser.id });
    showToast('Sipariş iptal edildi.');
    await loadProfile();
  } catch (err) { showToast(err.message); }
}

// ---------------- ADMIN PANEL ----------------
async function enterAdminPanel() {
  showScreen('admin-screen');
  document.getElementById('admin-welcome-name').textContent = `Giriş Yapan: ${currentAdmin.adSoyad}`;
  metaData = await api('/api/meta');
  const firstTab = document.querySelector('.a-tab');
  switchAdminTab('ozet', firstTab);
}

async function switchAdminTab(tab, btn) {
  document.querySelectorAll('.a-tab').forEach(b => b.classList.remove('active'));
  if (btn) btn.classList.add('active');
  const box = document.getElementById('admin-content');

  if (tab === 'ozet') {
    const s = await api('/api/admin/ozet');
    box.innerHTML = `
      <div class="kpi-grid">
        <div class="kpi-card"><small>Toplam Aktif Ürün</small><h3>${s.toplamUrun}</h3></div>
        <div class="kpi-card"><small>Kritik Stoktaki Ton (&lt;5)</small><h3>${s.kritikStokSayisi}</h3></div>
        <div class="kpi-card"><small>Bekleyen / Hazırlanan Sipariş</small><h3>${s.bekleyenSiparis}</h3></div>
        <div class="kpi-card"><small>Toplam Ciro</small><h3>${formatTL(s.toplamCiro)}</h3></div>
      </div>
      <div class="admin-box">
        <h4>Kritik Stok Uyarısı (Stoğu 5'in Altındaki Tonlar)</h4>
        <table>
          <thead><tr><th>Marka</th><th>Ürün</th><th>Ton</th><th>Kalan Stok</th></tr></thead>
          <tbody>
            ${s.kritikListe.length ? s.kritikListe.map(k => `
              <tr><td>${k.markaAd}</td><td>${k.urunAd}</td><td>${k.tonAdi}</td><td><strong style="color:#C93B4B">${k.stok}</strong></td></tr>
            `).join('') : '<tr><td colspan="4">Kritik stokta ürün bulunmuyor.</td></tr>'}
          </tbody>
        </table>
      </div>
    `;
  }

  if (tab === 'urunler') {
    if (tab === 'urunler') {
    const urunler = await api('/api/admin/urunler');
    box.innerHTML = `
      <div class="admin-box">
        <h4>Yeni Ürün Ekle</h4>
        <div class="admin-form-grid">
          <input id="adm-u-ad" placeholder="Ürün Adı" />
          <select id="adm-u-marka">${metaData.markalar.map(m => `<option value="${m.id}">${m.ad}</option>`).join('')}</select>
          <select id="adm-u-kat">${metaData.kategoriler.map(k => `<option value="${k.id}">${k.ad}</option>`).join('')}</select>
          <input id="adm-u-fiyat" type="number" step="0.01" placeholder="Fiyat (TL)" />
          <input id="adm-u-gorsel" placeholder="Görsel yolu (ör: assets/urun33.jpg)" />
          <label style="display:flex;align-items:center;gap:6px;font-size:13px;">
            <input id="adm-u-coksatan" type="checkbox" style="width:auto;" /> Çok Satanlarda Göster
          </label>
          <button class="btn-primary" onclick="adminAddProduct()">Ürünü Kaydet</button>
        </div>
      </div>

      <div class="admin-box">
        <h4>Ürüne Yeni Ton / Stok Ekle</h4>
        <div class="admin-form-grid">
          <select id="adm-t-urun">${urunler.map(u => `<option value="${u.id}">${u.markaAd} - ${u.ad}</option>`).join('')}</select>
          <input id="adm-t-ad" placeholder="Ton Adı (ör: 05 Coral)" />
          <input id="adm-t-renk" type="color" value="#B86F8A" style="height:40px;padding:2px;" />
          <input id="adm-t-stok" type="number" placeholder="Stok Adedi" value="10" />
          <button class="btn-primary" onclick="adminAddTone()">Tonu Ekle</button>
        </div>
      </div>

      <div class="admin-box">
        <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;margin-bottom:10px;">
          <h4 style="margin:0;">Mevcut Ürünler, Görseller ve Ton Stokları</h4>
          <span id="adm-gorsel-sayac" style="font-size:12px;color:#766272;font-weight:600;"></span>
        </div>
        <div style="display:flex;gap:10px;align-items:center;flex-wrap:wrap;margin-bottom:12px;">
          <input id="adm-urun-ara" type="text" placeholder="Marka veya ürün adına göre ara..." oninput="filterAdminProducts()" style="flex:1;min-width:200px;" />
          <label style="display:flex;align-items:center;gap:6px;font-size:13px;cursor:pointer;">
            <input id="adm-sadece-gorselsiz" type="checkbox" onchange="filterAdminProducts()" style="width:auto;" /> Sadece Görseli Olmayanlar
          </label>
        </div>
        <table>
          <thead><tr><th>Görsel Ekle</th><th>Ürün</th><th>Fiyat</th><th>Tonlar ve Stok Güncelle</th><th>İşlem</th></tr></thead>
          <tbody id="adm-urun-tbody">
            ${urunler.map(u => `
              <tr id="adm-row-${u.id}" data-search="${(u.markaAd + ' ' + u.ad + ' ' + u.kategoriAd).toLowerCase().replace(/"/g, '')}" data-has-img="0">
                <td>
                  <div style="display:flex;align-items:center;gap:8px;">
                    <div style="width:54px;height:54px;border-radius:8px;border:1px solid #eadbe2;background:#fff;display:flex;align-items:center;justify-content:center;overflow:hidden;flex-shrink:0;padding:3px;">
                      <img id="adm-img-${u.id}" src="${u.gorselYolu || ''}"
                           style="width:100%;height:100%;object-fit:contain;${u.gorselYolu ? '' : 'display:none;'}"
                           onload="markAdminImgLoaded(${u.id}, true)"
                           onerror="markAdminImgLoaded(${u.id}, false)" alt="" />
                      <span id="adm-ph-${u.id}" style="font-size:20px;${u.gorselYolu ? 'display:none;' : ''}">💄</span>
                    </div>
                    <div style="display:flex;flex-direction:column;gap:4px;">
                      <div style="display:flex;gap:4px;">
                        <input id="adm-gorsel-url-${u.id}" type="text" placeholder="Resim linki yapıştır..."
                               onkeydown="if(event.key==='Enter'){event.preventDefault();adminSaveImageUrl(${u.id});}"
                               style="padding:4px 6px;font-size:12px;width:145px;" />
                        <button class="btn-sm" onclick="adminSaveImageUrl(${u.id})">Ekle</button>
                      </div>
                      <div>
                        <input id="adm-gorsel-file-${u.id}" type="file" accept="image/png,image/jpeg,image/webp" style="display:none;" onchange="adminUploadImageFile(${u.id}, this)" />
                        <button class="btn-sm" onclick="document.getElementById('adm-gorsel-file-${u.id}').click()">📁 Bilgisayardan Seç</button>
                      </div>
                    </div>
                  </div>
                </td>
                <td><strong>${u.markaAd}</strong><br>${u.ad}<br><small>${u.kategoriAd}</small></td>
                <td>
                  <input id="fiyat-${u.id}" type="number" step="0.01" value="${u.fiyat}" style="width:90px;" />
                  <button class="btn-sm" onclick="adminUpdatePrice(${u.id})">Kaydet</button>
                </td>
                <td>
                  ${u.tonlar.map(t => `
                    <div style="display:flex;align-items:center;gap:6px;margin-bottom:4px;">
                      <span style="width:12px;height:12px;border-radius:50%;background:${t.renkKodu};display:inline-block;"></span>
                      <span style="min-width:130px;">${t.tonAdi}</span>
                      <input id="stok-${t.id}" type="number" value="${t.stok}" style="width:65px;padding:4px;" />
                      <button class="btn-sm" onclick="adminUpdateStock(${t.id})">Stok</button>
                    </div>
                  `).join('')}
                </td>
                <td><button class="btn-sm danger" onclick="adminDeleteProduct(${u.id})">Sil</button></td>
              </tr>
            `).join('')}
          </tbody>
        </table>
      </div>
    `;
    updateAdminImageCounter();
  }
     
  }

  if (tab === 'siparisler') {
    const siparisler = await api('/api/admin/siparisler');
    const durumlar = ['Onay Bekliyor', 'Hazırlanıyor', 'Kargoda / Teslime Hazır', 'Tamamlandı', 'İptal Edildi'];
    box.innerHTML = `
      <div class="admin-box">
        <h4>Müşteri Siparişleri</h4>
        <table>
          <thead><tr><th>#</th><th>Müşteri & Adres</th><th>Ürünler</th><th>Tutar & Kart</th><th>Durum / İşlem</th></tr></thead>
          <tbody>
            ${siparisler.map(o => `
              <tr>
                <td>#${o.id}<br><small>${o.tarih}</small></td>
                <td><strong>${o.musteriAd}</strong><br>${o.telefon}<br><small>${o.adres}</small></td>
                <td>
                  ${o.kalemler.map(k => `
                    <div style="display:flex;align-items:center;gap:8px;margin:4px 0;">
                      ${k.gorselYolu ? `<img src="${k.gorselYolu}" onerror="this.style.display='none'" style="width:34px;height:34px;object-fit:contain;border-radius:8px;border:1px solid #eadde7;background:#fff;padding:2px;flex-shrink:0;" />` : ''}
                      <span>${k.urunAdi} <span style="opacity:0.75;">(${k.tonAdi})</span> <strong>× ${k.adet}</strong></span>
                    </div>
                  `).join('')}
                </td>
                <td><strong>${formatTL(o.toplamTutar)}</strong><br><small>${o.kartOzeti}</small><br><small>Son: ${o.yoneticiAd}</small></td>
                <td>
                  <select id="durum-${o.id}" style="margin-bottom:6px;">
                    ${durumlar.map(d => `<option ${o.durum === d ? 'selected' : ''}>${d}</option>`).join('')}
                  </select>
                  <button class="btn-sm" onclick="adminUpdateOrder(${o.id})">Güncelle</button>
                </td>
              </tr>
            `).join('')}
          </tbody>
        </table>
      </div>
    `;
  }

  if (tab === 'kuponlar') {
    const kuponlar = await api('/api/admin/kuponlar');
    box.innerHTML = `
      <div class="admin-box">
        <h4>Yeni Kupon Tanımla</h4>
        <div class="admin-form-grid">
          <input id="adm-k-kod" placeholder="Kupon Kodu (ör: YAZ15)" />
          <input id="adm-k-oran" type="number" placeholder="İndirim % (ör: 15)" />
          <button class="btn-primary" onclick="adminAddCoupon()">Kupon Ekle</button>
        </div>
      </div>
      <div class="admin-box">
        <h4>Kuponlar</h4>
        <table>
          <thead><tr><th>Kod</th><th>İndirim</th><th>Durum</th><th>İşlem</th></tr></thead>
          <tbody>
            ${kuponlar.map(k => `
              <tr>
                <td><strong>${k.kod}</strong></td>
                <td>%${k.indirimOrani}</td>
                <td>${k.aktif ? 'Aktif' : 'Pasif'}</td>
                <td>
                  <button class="btn-sm" onclick="adminToggleCoupon(${k.id}, ${!k.aktif})">${k.aktif ? 'Pasif Yap' : 'Aktif Yap'}</button>
                  <button class="btn-sm danger" onclick="adminDeleteCoupon(${k.id})">Sil</button>
                </td>
              </tr>
            `).join('')}
          </tbody>
        </table>
      </div>
    `;
  }

  if (tab === 'musteriler') {
    const musteriler = await api('/api/admin/musteriler');
    box.innerHTML = `
      <div class="admin-box">
        <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;margin-bottom:12px;">
          <h4 style="margin:0;">Kayıtlı Müşteriler (${musteriler.length})</h4>
          <input id="adm-musteri-ara" type="text" placeholder="İsim, telefon, e-posta veya adres ara..."
                 oninput="filterAdminCustomers()" style="min-width:250px;" />
        </div>
        <table>
          <thead>
            <tr>
              <th>#</th>
              <th>Müşteri & İletişim</th>
              <th>Teslimat Adresi</th>
              <th>Kayıtlı Kart</th>
              <th>Şifre / Güvenlik</th>
              <th>Sipariş & Harcama</th>
            </tr>
          </thead>
          <tbody id="adm-musteri-tbody">
            ${musteriler.length ? musteriler.map(m => `
              <tr data-search="${(m.adSoyad + ' ' + m.telefon + ' ' + m.email + ' ' + m.adres).toLowerCase().replace(/"/g, '')}">
                <td>#${m.id}</td>
                <td>
                  <strong>${m.adSoyad}</strong><br>
                  <small>${m.telefon}</small><br>
                  <small style="opacity:0.8;">${m.email}</small>
                </td>
                <td style="max-width:220px;"><small>${m.adres}</small></td>
                <td>
                  <strong>${m.kartMaskeli}</strong><br>
                  <small>${m.kartSahibi}</small>
                </td>
                <td>
                  <div style="font-family:monospace;margin-bottom:4px;">•••••••• <small style="opacity:0.7;">(SHA-256)</small></div>
                  <button class="btn-sm" style="color:#2D132C;font-weight:600;" onclick="adminResetPassword(${m.id}, '${m.adSoyad.replace(/'/g, "\\'")}')">Şifre Sıfırla</button>
                </td>
                <td>
                  <strong>${m.siparisSayisi} Sipariş</strong><br>
                  <small>${formatTL(m.toplamHarcama)}</small>
                </td>
              </tr>
            `).join('') : '<tr><td colspan="6">Henüz kayıtlı müşteri bulunmuyor.</td></tr>'}
          </tbody>
        </table>
      </div>
    `;
  }
}

async function adminAddProduct() {
  try {
    await api('/api/admin/urun/ekle', 'POST', {
      ad: document.getElementById('adm-u-ad').value,
      markaId: document.getElementById('adm-u-marka').value,
      kategoriId: document.getElementById('adm-u-kat').value,
      fiyat: document.getElementById('adm-u-fiyat').value,
      gorselYolu: document.getElementById('adm-u-gorsel').value,
      cokSatan: document.getElementById('adm-u-coksatan').checked
    });
    showToast('Ürün eklendi.');
    switchAdminTab('urunler', document.querySelectorAll('.a-tab')[1]);
  } catch (err) { showToast(err.message); }
}

async function adminUpdatePrice(urunId) {
  await api('/api/admin/urun/fiyat', 'POST', { urunId, fiyat: document.getElementById('fiyat-' + urunId).value });
  showToast('Fiyat güncellendi.');
}

async function adminDeleteProduct(urunId) {
  await api('/api/admin/urun/sil', 'POST', { urunId });
  showToast('Ürün kaldırıldı.');
  switchAdminTab('urunler', document.querySelectorAll('.a-tab')[1]);
}

async function adminAddTone() {
  try {
    await api('/api/admin/ton/ekle', 'POST', {
      urunId: document.getElementById('adm-t-urun').value,
      tonAdi: document.getElementById('adm-t-ad').value,
      renkKodu: document.getElementById('adm-t-renk').value,
      stok: document.getElementById('adm-t-stok').value
    });
    showToast('Ton eklendi.');
    switchAdminTab('urunler', document.querySelectorAll('.a-tab')[1]);
  } catch (err) { showToast(err.message); }
}

async function adminUpdateStock(tonId) {
  await api('/api/admin/ton/stok', 'POST', { tonId, stok: document.getElementById('stok-' + tonId).value });
  showToast('Stok güncellendi.');
}

async function adminUpdateOrder(siparisId) {
  await api('/api/admin/siparis/durum', 'POST', {
    siparisId,
    durum: document.getElementById('durum-' + siparisId).value,
    yoneticiId: currentAdmin.id
  });
  showToast('Sipariş durumu güncellendi.');
  switchAdminTab('siparisler', document.querySelectorAll('.a-tab')[2]);
}

async function adminAddCoupon() {
  try {
    await api('/api/admin/kupon/ekle', 'POST', {
      kod: document.getElementById('adm-k-kod').value,
      indirimOrani: document.getElementById('adm-k-oran').value
    });
    showToast('Kupon eklendi.');
    switchAdminTab('kuponlar', document.querySelectorAll('.a-tab')[3]);
  } catch (err) { showToast(err.message); }
}

async function adminToggleCoupon(kuponId, aktif) {
  await api('/api/admin/kupon/durum', 'POST', { kuponId, aktif });
  switchAdminTab('kuponlar', document.querySelectorAll('.a-tab')[3]);
}

async function adminDeleteCoupon(kuponId) {
  await api('/api/admin/kupon/sil', 'POST', { kuponId });
  switchAdminTab('kuponlar', document.querySelectorAll('.a-tab')[3]);
}



function markAdminImgLoaded(urunId, ok) {
  const row = document.getElementById('adm-row-' + urunId);
  const img = document.getElementById('adm-img-' + urunId);
  const ph = document.getElementById('adm-ph-' + urunId);
  if (!row || !img || !ph) return;
  row.dataset.hasImg = ok ? '1' : '0';
  img.style.display = ok ? 'block' : 'none';
  ph.style.display = ok ? 'none' : 'inline';
  updateAdminImageCounter();
  if (document.getElementById('adm-sadece-gorselsiz')?.checked) {
    filterAdminProducts();
  }
}

function updateAdminImageCounter() {
  const rows = document.querySelectorAll('#adm-urun-tbody tr');
  if (!rows.length) return;
  let loaded = 0;
  rows.forEach(r => { if (r.dataset.hasImg === '1') loaded++; });
  const el = document.getElementById('adm-gorsel-sayac');
  if (el) el.textContent = `Görselli Ürün: ${loaded} / ${rows.length}`;
}

function filterAdminProducts() {
  const q = (document.getElementById('adm-urun-ara')?.value || '').trim().toLowerCase();
  const onlyMissing = document.getElementById('adm-sadece-gorselsiz')?.checked;
  document.querySelectorAll('#adm-urun-tbody tr').forEach(r => {
    const matchText = !q || (r.dataset.search || '').includes(q);
    const matchImg = !onlyMissing || r.dataset.hasImg !== '1';
    r.style.display = (matchText && matchImg) ? '' : 'none';
  });
}

async function adminSaveImageUrl(urunId) {
  const input = document.getElementById('adm-gorsel-url-' + urunId);
  const url = (input.value || '').trim();
  if (!url) { showToast('Lütfen bir resim linki yapıştırın.'); return; }
  try {
    const res = await fetch('/api/admin/urun/gorsel-url?urunId=' + urunId, { method: 'POST', body: url });
    const json = await res.json();
    if (!json.ok) throw new Error(json.error || 'Görsel kaydedilemedi');
    document.getElementById('adm-img-' + urunId).src = json.data.gorselYolu;
    input.value = '';
    showToast('Görsel kaydedildi!');
  } catch (err) {
    showToast(err.message);
  }
}

async function adminUploadImageFile(urunId, fileInput) {
  const file = fileInput.files && fileInput.files[0];
  if (!file) return;
  try {
    const res = await fetch('/api/admin/urun/gorsel-yukle?urunId=' + urunId, { method: 'POST', body: file });
    const json = await res.json();
    if (!json.ok) throw new Error(json.error || 'Görsel yüklenemedi');
    document.getElementById('adm-img-' + urunId).src = json.data.gorselYolu;
    fileInput.value = '';
    showToast('Görsel bilgisayardan yüklendi!');
  } catch (err) {
    showToast(err.message);
  }
}

// ---------------- TEMA (AÇIK / KOYU MOD) ----------------
function applyTheme(theme) {
  const isDark = theme === 'dark';
  document.documentElement.setAttribute('data-theme', isDark ? 'dark' : 'light');
  localStorage.setItem('duskino_theme', isDark ? 'dark' : 'light');

  const moon = document.getElementById('theme-icon-moon');
  const sun = document.getElementById('theme-icon-sun');
  const label = document.getElementById('theme-label-text');
  if (moon && sun && label) {
    moon.classList.toggle('hidden', isDark);
    sun.classList.toggle('hidden', !isDark);
    label.textContent = isDark ? 'Açık Mod' : 'Koyu Mod';
  }
}

function toggleTheme() {
  const current = document.documentElement.getAttribute('data-theme');
  applyTheme(current === 'dark' ? 'light' : 'dark');
}

// Sayfa açılışında kayıtlı temayı yükle
applyTheme(localStorage.getItem('duskino_theme') || 'light');

function filterAdminCustomers() {
  const q = (document.getElementById('adm-musteri-ara')?.value || '').trim().toLowerCase();
  document.querySelectorAll('#adm-musteri-tbody tr').forEach(tr => {
    const text = tr.getAttribute('data-search') || '';
    tr.style.display = text.includes(q) ? '' : 'none';
  });
}

function toggleCustomerHash(id, btn) {
  const mask = document.getElementById('pw-mask-' + id);
  const hash = document.getElementById('pw-hash-' + id);
  const isHidden = hash.classList.contains('hidden');
  mask.classList.toggle('hidden', isHidden);
  hash.classList.toggle('hidden', !isHidden);
  btn.textContent = isHidden ? 'Gizle' : 'Göster';
}

async function adminResetPassword(musteriId, adSoyad) {
  const yeniSifre = prompt(`${adSoyad} için yeni şifreyi girin (en az 4 karakter):`);
  if (!yeniSifre) return;
  try {
    await api('/api/admin/musteri/sifre-sifirla', 'POST', { musteriId, yeniSifre });
    showToast('Müşteri şifresi güncellendi.');
    switchAdminTab('musteriler', document.querySelectorAll('.a-tab')[4]);
  } catch (err) {
    showToast(err.message);
  }
}