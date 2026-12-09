import '../styles/main.css';
import { AuthService } from '../services/auth.service.js';
import { isSupabaseConfigured } from '../config.js';
import { renderNavbar, showToast } from '../utils/ui.js';

let mode = 'login'; // 'login' | 'register'

const tabLogin = document.getElementById('tabLogin');
const tabRegister = document.getElementById('tabRegister');
const displayNameGroup = document.getElementById('displayNameGroup');
const displayNameInput = document.getElementById('displayNameInput');
const emailInput = document.getElementById('emailInput');
const passwordInput = document.getElementById('passwordInput');
const authForm = document.getElementById('authForm');
const authSubmitBtn = document.getElementById('authSubmitBtn');
const authAlert = document.getElementById('authAlert');
const authFormBox = document.getElementById('authFormBox');
const alreadyLoggedInBox = document.getElementById('alreadyLoggedInBox');
const loggedInEmail = document.getElementById('loggedInEmail');
const logoutExistingBtn = document.getElementById('logoutExistingBtn');

function setAlert(message, type = 'error') {
  if (!message) {
    authAlert.classList.add('hidden');
    return;
  }
  authAlert.classList.remove('hidden');
  authAlert.textContent = message;

  if (type === 'success') {
    authAlert.style.background = '#1B8F9E';
    authAlert.style.color = '#FFFFFF';
  } else if (type === 'warning') {
    authAlert.style.background = '#D4A318';
    authAlert.style.color = '#0A090D';
  } else {
    authAlert.style.background = '#D91E2B';
    authAlert.style.color = '#FFFFFF';
  }
}

function setMode(nextMode) {
  mode = nextMode;
  setAlert('');

  if (mode === 'login') {
    tabLogin.classList.add('is-active');
    tabRegister.classList.remove('is-active');
    displayNameGroup.classList.add('hidden');
    passwordInput.autocomplete = 'current-password';
    authSubmitBtn.textContent = 'SIGN IN TO KINOVIBE →';
  } else {
    tabRegister.classList.add('is-active');
    tabLogin.classList.remove('is-active');
    displayNameGroup.classList.remove('hidden');
    passwordInput.autocomplete = 'new-password';
    authSubmitBtn.textContent = 'CREATE NEW ACCOUNT →';
  }
}

function getNextRedirectUrl() {
  const params = new URLSearchParams(window.location.search);
  const next = params.get('next');
  if (next && next.startsWith('/') && !next.startsWith('//')) {
    return next;
  }
  return '/library.html';
}

async function init() {
  await renderNavbar({ active: 'login' });

  if (!isSupabaseConfigured()) {
    setAlert('Supabase is not configured in .env (VITE_SUPABASE_URL & VITE_SUPABASE_PUBLISHABLE_KEY).', 'warning');
    return;
  }

  try {
    const user = await AuthService.getCurrentUser();
    if (user) {
      authFormBox.classList.add('hidden');
      alreadyLoggedInBox.classList.remove('hidden');
      loggedInEmail.textContent = user.email;
    }
  } catch (err) {
    setAlert(err.message || 'Failed to verify Supabase session.');
  }
}

tabLogin.addEventListener('click', () => setMode('login'));
tabRegister.addEventListener('click', () => setMode('register'));

logoutExistingBtn.addEventListener('click', async () => {
  try {
    await AuthService.signOut();
    showToast('Signed out successfully.', 'info');
    window.location.reload();
  } catch (err) {
    showToast(err.message || 'Failed to sign out.', 'error');
  }
});

authForm.addEventListener('submit', async (e) => {
  e.preventDefault();
  setAlert('');

  if (!isSupabaseConfigured()) {
    setAlert('Please set VITE_SUPABASE_URL and VITE_SUPABASE_PUBLISHABLE_KEY in .env first.');
    return;
  }

  const email = emailInput.value.trim();
  const password = passwordInput.value;
  const displayName = displayNameInput.value.trim();

  authSubmitBtn.disabled = true;
  const prevLabel = authSubmitBtn.textContent;
  authSubmitBtn.textContent = mode === 'login' ? 'SIGNING IN...' : 'CREATING ACCOUNT...';

  try {
    if (mode === 'login') {
      await AuthService.signIn(email, password);
      showToast('Signed in! Welcome back.', 'success');
      setTimeout(() => {
        window.location.href = getNextRedirectUrl();
      }, 450);
    } else {
      const result = await AuthService.signUp(email, password, displayName);
      if (result.session) {
        showToast('Account created and signed in!', 'success');
        setTimeout(() => {
          window.location.href = getNextRedirectUrl();
        }, 450);
      } else {
        setAlert('Account created! Check your email inbox to verify before signing in.', 'success');
        setMode('login');
      }
    }
  } catch (err) {
    setAlert(err.message || 'Authentication failed.');
  } finally {
    authSubmitBtn.disabled = false;
    authSubmitBtn.textContent = prevLabel;
  }
});

init();
