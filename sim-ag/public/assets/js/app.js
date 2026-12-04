document.addEventListener('DOMContentLoaded',()=>{
 const method=document.querySelector('#metode'), shipping=document.querySelector('#shipping');
 if(method&&shipping){const sync=()=>{const on=method.value==='KIRIM';shipping.hidden=!on;shipping.querySelectorAll('input').forEach(i=>i.required=on)};method.addEventListener('change',sync);sync();}
 const form=document.querySelector('#checkForm');
 if(form){let timer=null,lastCode='',lastData=null;const out=document.querySelector('#checkResult');
  const render=(data,connection='Terhubung')=>{out.replaceChildren();const card=document.createElement('div');card.className='status-result';const pill=document.createElement('span');pill.className='pill '+(data.status==='Siap Diambil'?'good':'warn');pill.textContent=data.status;const code=document.createElement('p');code.textContent='Kode: '+data.kode;const updated=document.createElement('small');updated.textContent='Diperbarui: '+data.updated;const net=document.createElement('p');net.className='muted';net.textContent='Koneksi: '+connection;card.append(pill,code,updated,net);out.append(card);};
  const run=async()=>{const code=form.elements.kode.value.trim().toUpperCase();if(code.length!==12)return;if(code!==lastCode){lastCode=code;lastData=null;out.textContent='Memeriksa kode servis...';}
   try{const r=await fetch(`api.php?kode=${encodeURIComponent(code)}`,{cache:'no-store'});const d=await r.json();if(d.ok){lastData=d;render(d,'Terhubung');}else{lastData=null;out.textContent=d.message||'Kode cek tidak ditemukan.';}}
   catch(e){if(lastData)render(lastData,'Koneksi terganggu. Status terakhir ditampilkan; mencoba kembali.');else out.textContent='Koneksi terganggu. Periksa jaringan lalu coba kembali.';}
  };
  form.addEventListener('submit',e=>{e.preventDefault();if(timer)clearInterval(timer);run();timer=setInterval(()=>{if(!document.hidden)run()},10000);});
 }
 const openWa=document.querySelector('#openWa');if(openWa)openWa.addEventListener('click',()=>{const n=document.querySelector('#waContact').value;const m=openWa.dataset.message;window.open(`https://wa.me/${n}?text=${encodeURIComponent(m)}`,'_blank','noopener,noreferrer');});
 const add=document.querySelector('#addLine');if(add)add.addEventListener('click',()=>{const wrap=document.querySelector('#saleLines');const first=wrap.querySelector('.sale-line');const clone=first.cloneNode(true);clone.querySelector('select').value='';clone.querySelector('input').value='1';wrap.append(clone)});
});
