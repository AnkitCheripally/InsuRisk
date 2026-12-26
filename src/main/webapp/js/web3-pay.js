/*
 * InsuRisk — Web3 / MetaMask policy-payment hook (IJARCS paper design).
 *
 * Progressive enhancement over the classic buy_policy form POST:
 *  - No wallet (window.ethereum absent)  -> purchase proceeds exactly as before.
 *  - Wallet present, no recipient configured on the form
 *    (data-web3-recipient)               -> connects the account, shows its
 *                                            address, then proceeds with the
 *                                            standard purchase (demo connect).
 *  - Wallet + recipient configured       -> sends the premium as an ETH
 *                                            transaction (eth_sendTransaction),
 *                                            records the tx hash in a hidden
 *                                            web3TxHash field, then submits.
 *  - User rejects in MetaMask            -> purchase is aborted (nothing is
 *                                            submitted), status explains why.
 *
 * Uses the EIP-1193 provider (window.ethereum) directly — the interface
 * Web3.js/ethers wrap — so there is no CDN dependency and the page works
 * offline. To enable real payments: set data-web3-recipient="<insurer wallet>"
 * on each buy form in customer.jsp, and point MetaMask at a local Ganache
 * network (RPC http://127.0.0.1:7545) for testing.
 *
 * DEMO_RATE: 1 ETH = 100,000 INR is a placeholder for local/Ganache testing
 * only. Never use a fixed rate in production.
 */
(function () {
  'use strict';

  var DEMO_INR_PER_ETH = 100000;

  function statusFor(form, message, isError) {
    var el = form.querySelector('.web3-status');
    if (!el) {
      el = document.createElement('div');
      el.className = 'web3-status small mt-1';
      form.appendChild(el);
    }
    el.textContent = message;
    el.style.color = isError ? '#b00020' : '#1b5e20';
  }

  function toHexWei(premiumInr) {
    var wei = Math.round((Number(premiumInr) / DEMO_INR_PER_ETH) * 1e18);
    return '0x' + BigInt(wei).toString(16);
  }

  function isAddress(value) {
    return /^0x[0-9a-fA-F]{40}$/.test(value || '');
  }

  async function handleSubmit(form, event) {
    if (!window.ethereum) return; // no wallet: let the normal POST happen

    event.preventDefault();
    var button = form.querySelector('button[type="submit"]');
    if (button) button.disabled = true;

    try {
      statusFor(form, 'Connecting MetaMask…');
      var accounts = await window.ethereum.request({ method: 'eth_requestAccounts' });
      var account = accounts && accounts[0];
      if (!account) throw new Error('No account selected in MetaMask.');

      var recipient = form.getAttribute('data-web3-recipient') || '';
      if (!isAddress(recipient)) {
        statusFor(form, 'Wallet connected: ' + account +
          ' (set data-web3-recipient to enable ETH premium payment). Continuing…');
        form.submit();
        return;
      }

      var premium = form.querySelector('input[name="premiumAmount"]');
      statusFor(form, 'Confirm the ETH premium payment in MetaMask…');
      var txHash = await window.ethereum.request({
        method: 'eth_sendTransaction',
        params: [{
          from: account,
          to: recipient,
          value: toHexWei(premium ? premium.value : 0)
        }]
      });

      var hashInput = form.querySelector('input[name="web3TxHash"]');
      if (!hashInput) {
        hashInput = document.createElement('input');
        hashInput.type = 'hidden';
        hashInput.name = 'web3TxHash';
        form.appendChild(hashInput);
      }
      hashInput.value = txHash;
      statusFor(form, 'Payment confirmed (tx ' + txHash + '). Completing purchase…');
      form.submit();
    } catch (err) {
      var rejected = err && (err.code === 4001 || /rejected|denied/i.test(err.message || ''));
      statusFor(form, rejected
        ? 'MetaMask transaction rejected — purchase cancelled. No payment was sent.'
        : 'Web3 payment failed (' + (err && err.message ? err.message : err) + ') — purchase cancelled.', true);
      if (button) button.disabled = false;
    }
  }

  document.addEventListener('DOMContentLoaded', function () {
    document.querySelectorAll('form.web3-buy-form').forEach(function (form) {
      form.addEventListener('submit', function (event) { handleSubmit(form, event); });
    });
  });

  // Exposed for demos/tests.
  window.InsuRiskWeb3 = { toHexWei: toHexWei, isAddress: isAddress, DEMO_INR_PER_ETH: DEMO_INR_PER_ETH };
})();
