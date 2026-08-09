// RACKZ DEVELOPMENTS - MULTICHARACTER APP - WATERMARKED
let characters = [];
const maxSlots = 5;

function renderGrid(chars) {
    characters = chars || [];
    document.getElementById('total-chars').textContent = characters.length;
    const grid = document.getElementById('char-grid');
    grid.innerHTML = '';

    // Create map slot->char
    const slotMap = {};
    characters.forEach(c => slotMap[c.slot] = c);

    for(let slot=1; slot<=maxSlots; slot++){
        const char = slotMap[slot];
        if(char){
            const dob = char.dateofbirth || '01/01/2000';
            const initials = (char.firstname[0]||'').toUpperCase() + (char.lastname[0]||'').toUpperCase();
            const sexIcon = char.sex === 'f' ? '♀' : '♂';
            const card = document.createElement('div');
            card.className = 'char-card';
            card.innerHTML = `
                <div>
                    <div class="card-top">
                        <div class="avatar">${initials}</div>
                        <div class="slot-badge">SLOT ${slot} • ${sexIcon} ${char.sex.toUpperCase()}</div>
                    </div>
                    <div class="char-name">${char.firstname} ${char.lastname}</div>
                    <div class="char-meta">${dob} • ${char.job?.toUpperCase() || 'UNEMPLOYED'} • ${char.height || 180}cm</div>
                    <div class="char-stats">
                        <div class="mini-stat"><b>$${(char.bank||0).toLocaleString()}</b><span>BANK</span></div>
                        <div class="mini-stat"><b>${char.phone || 'No Phone'}</b><span>PHONE</span></div>
                    </div>
                </div>
                <div class="card-actions">
                    <button class="btn-play" onclick="selectChar('${char.citizenid}')">▶ PLAY</button>
                    <button class="btn-del" onclick="deleteChar('${char.citizenid}', '${char.firstname}')">🗑</button>
                </div>
            `;
            grid.appendChild(card);
        } else {
            const empty = document.createElement('div');
            empty.className = 'char-card empty';
            empty.onclick = () => createChar(slot);
            empty.innerHTML = `
                <div class="plus">+</div>
                <div style="text-align:center">
                    <div style="font-weight:700;color:#cbd5e1">Empty Slot ${slot}</div>
                    <div style="font-size:12px;color:#7b809e">Create new character</div>
                </div>
                <div style="font-size:11px;background:rgba(0,229,255,0.12);color:#00e5ff;padding:6px 12px;border-radius:20px;border:1px solid rgba(0,229,255,0.25)">＋ CREATE</div>
            `;
            grid.appendChild(empty);
        }
    }
}

function selectChar(citizenid){
    fetch(`https://${GetParentResourceName()}/selectCharacter`, {
        method:'POST',
        headers:{'Content-Type':'application/json'},
        body: JSON.stringify({citizenid})
    });
    document.getElementById('loading').style.display='grid';
    document.getElementById('loading-msg').textContent='Loading character...';
}

function createChar(slot){
    fetch(`https://${GetParentResourceName()}/createCharacter`, {
        method:'POST',
        headers:{'Content-Type':'application/json'},
        body: JSON.stringify({slot})
    });
}

function deleteChar(citizenid, name){
    if(!confirm(`Delete ${name}? This is permanent and will delete vehicles!`)) return;
    fetch(`https://${GetParentResourceName()}/deleteCharacter`, {
        method:'POST',
        headers:{'Content-Type':'application/json'},
        body: JSON.stringify({citizenid})
    });
}

function quitGame(){
    fetch(`https://${GetParentResourceName()}/quit`, {method:'POST',body:JSON.stringify({})});
}

function showError(msg){
    const t = document.getElementById('error-toast');
    t.textContent = msg;
    t.style.display='block';
    setTimeout(()=> t.style.display='none', 4000);
}

window.addEventListener('message', e=>{
    const d = e.data;
    if(d.action === 'showMultichar'){
        document.getElementById('app').style.display='flex';
        document.getElementById('loading').style.display='none';
        renderGrid(d.characters || []);
    }
    if(d.action === 'hideMultichar'){
        document.getElementById('app').style.display='none';
    }
    if(d.action === 'refresh'){
        renderGrid(d.characters || []);
    }
    if(d.action === 'loading'){
        document.getElementById('loading').style.display='grid';
        document.getElementById('loading-msg').textContent = d.msg || 'Loading...';
    }
    if(d.action === 'error'){
        document.getElementById('loading').style.display='none';
        showError(d.msg);
    }
});
