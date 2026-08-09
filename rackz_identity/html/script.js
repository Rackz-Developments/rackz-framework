// RACKZ DEVELOPMENTS - IDENTITY SCRIPT - WATERMARKED
let currentSex = 'm';

function setSex(sex) {
    currentSex = sex;
    document.getElementById('sex-m').classList.toggle('active', sex === 'm');
    document.getElementById('sex-f').classList.toggle('active', sex === 'f');
    fetch(`https://${GetParentResourceName()}/updatePreview`, {
        method: 'POST',
        headers: {'Content-Type':'application/json'},
        body: JSON.stringify({sex})
    });
}

document.getElementById('height').addEventListener('input', e=>{
    document.getElementById('height-val').textContent = e.target.value;
});

function showError(msg){
    const box = document.getElementById('error-box');
    box.textContent = msg;
    box.style.display = 'block';
    setTimeout(()=> box.style.display='none', 4000);
}

function submitIdentity(){
    const data = {
        firstname: document.getElementById('firstname').value.trim(),
        lastname: document.getElementById('lastname').value.trim(),
        dateofbirth: document.getElementById('dob').value.trim(),
        sex: currentSex,
        height: document.getElementById('height').value
    };
    if(!data.firstname || !data.lastname){ showError('Fill all names'); return; }
    fetch(`https://${GetParentResourceName()}/createCharacter`, {
        method:'POST',
        headers:{'Content-Type':'application/json'},
        body: JSON.stringify(data)
    });
}

function closeIdentity(){
    fetch(`https://${GetParentResourceName()}/closeIdentity`, {method:'POST',body:JSON.stringify({})});
}

window.addEventListener('message', e=>{
    const d = e.data;
    if(d.action === 'showIdentity'){
        document.getElementById('identity-wrapper').style.display='flex';
    }
    if(d.action === 'hideIdentity'){
        document.getElementById('identity-wrapper').style.display='none';
    }
    if(d.action === 'error'){
        showError(d.msg);
    }
});
