let bankingData = null;

function formatMoney(n){ return "$"+Number(n).toLocaleString(); }

function renderTx(list){
    const el = document.getElementById('tx-list');
    if(!list || list.length===0){ el.innerHTML = '<small style="color:#6b7190">No transactions yet</small>'; return; }
    el.innerHTML = list.map(tx=>{
        const date = new Date(tx.date).toLocaleString();
        const cls = tx.type;
        const sign = (tx.type==='deposit'||tx.type==='paycheck')?'+':'';
        const name = tx.type==='transfer' ? `${tx.sender_name} → ${tx.receiver_name}` : (tx.message||tx.type);
        return `<div class="tx ${cls}"><div><b>${sign}${formatMoney(tx.amount)}</b><br><small>${name} • ${date}</small></div><small>${tx.type.toUpperCase()}</small></div>`;
    }).join('');
}

function openBanking(data){
    document.getElementById('banking').style.display='flex';
    document.getElementById('player-name').textContent = "Welcome, "+data.name;
    document.getElementById('bank-amount').textContent = formatMoney(data.bank);
    document.getElementById('cash-amount').textContent = formatMoney(data.cash);
    document.getElementById('black-amount').textContent = formatMoney(data.black_money||0);
    renderTx(data.transactions);
    bankingData = data;
}
function closeBank(){
    document.getElementById('banking').style.display='none';
    fetch(`https://${GetParentResourceName()}/close`, {method:'POST',body:JSON.stringify({})});
}
function doDeposit(){
    const amount = document.getElementById('deposit-amount').value;
    if(!amount) return;
    fetch(`https://${GetParentResourceName()}/deposit`, {method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({amount})});
}
function doWithdraw(){
    const amount = document.getElementById('withdraw-amount').value;
    if(!amount) return;
    fetch(`https://${GetParentResourceName()}/withdraw`, {method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({amount})});
}
function doTransfer(){
    const target = document.getElementById('transfer-target').value;
    const amount = document.getElementById('transfer-amount').value;
    const note = document.getElementById('transfer-note').value;
    if(!target||!amount) return;
    fetch(`https://${GetParentResourceName()}/transfer`, {method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({target, amount, note})});
}
// live search
let searchTimeout;
document.getElementById('transfer-target')?.addEventListener('input', e=>{
    clearTimeout(searchTimeout);
    const q = e.target.value.trim();
    if(q.length<2) { document.getElementById('search-results').innerHTML=''; return; }
    searchTimeout = setTimeout(()=>{
        fetch(`https://${GetParentResourceName()}/searchPlayer`, {method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({query:q})})
        .then(r=>r.json()).then(data=>{
            // NUI callback returns via cb, not fetch response — so we handle alternative via message
        });
    }, 400);
});

window.addEventListener('message', e=>{
    const d = e.data;
    if(d.action==='openBanking'){ openBanking(d); }
    if(d.action==='closeBanking'){ document.getElementById('banking').style.display='none'; }
    if(d.action==='updateBalances'){
        document.getElementById('bank-amount').textContent = formatMoney(d.bank);
        document.getElementById('cash-amount').textContent = formatMoney(d.cash);
        if(d.transactions) renderTx(d.transactions);
        if(d.black_money!==undefined) document.getElementById('black-amount').textContent = formatMoney(d.black_money);
    }
});
document.addEventListener('keyup', e=>{ if(e.key==='Escape') closeBank(); });
