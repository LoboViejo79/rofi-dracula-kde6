document.querySelectorAll('pre').forEach(pre=>{
  const btn=document.createElement('button');
  btn.className='copy'; btn.textContent='Copiar';
  btn.addEventListener('click',async()=>{
    await navigator.clipboard.writeText(pre.innerText.replace(/^Copiar\s*/,''));
    btn.textContent='Copiado'; setTimeout(()=>btn.textContent='Copiar',1200);
  });
  pre.prepend(btn);
});
const links=[...document.querySelectorAll('nav a')];
const sections=[...document.querySelectorAll('main section[id]')];
const io=new IntersectionObserver(entries=>{
  entries.forEach(e=>{if(e.isIntersecting){
    links.forEach(a=>a.classList.toggle('active',a.getAttribute('href')==='#'+e.target.id));
  }});
},{rootMargin:'-20% 0px -70%'});
sections.forEach(s=>io.observe(s));
