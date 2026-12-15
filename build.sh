set -eu
mkdir 下载
curl -fsSL --retry 3 https://github.com/MKQueen/game/releases/download/arcade-20261215/hill.zip -o 下载/hill.zip
curl -fsSL --retry 3 https://github.com/MKQueen/game/releases/download/arcade-20261215/tide.zip -o 下载/tide.zip
curl -fsSL --retry 3 https://github.com/MKQueen/game/releases/download/arcade-20261215/star.zip -o 下载/star.zip
curl -fsSL --retry 3 https://github.com/MKQueen/game/releases/download/arcade-20261215/cross.zip -o 下载/cross.zip
curl -fsSL --retry 3 https://github.com/MKQueen/game/releases/download/arcade-20261215/down.zip -o 下载/down.zip
curl -fsSL --retry 3 https://github.com/MKQueen/game/releases/download/arcade-20261215/mud.zip -o 下载/mud.zip
curl -fsSL --retry 3 https://github.com/MKQueen/game/releases/download/arcade-20261215/messenger.zip -o 下载/messenger.zip
echo '8b1e08f64353c22ccf917e5d95cffa64938904d09744b2bdaccfa2cb9fce17d4  下载/hill.zip' | sha256sum -c -
echo '69fbefa28d4ffa0b816d86f783cf5f70b3d11161ad63a63a3b59f852739edd84  下载/tide.zip' | sha256sum -c -
echo '6b408a0263bb627c7239941442cdc9478748da28f9c600e09a093d6b24d06eec  下载/star.zip' | sha256sum -c -
echo '50293c7f41872e87718d2a7bb59df225ae49a0aeb5195f016587996a99ed6355  下载/cross.zip' | sha256sum -c -
echo 'e3eccc958e99d22b960749a231a820dfeb3f862a4677e22730f395d1aa29c9be  下载/down.zip' | sha256sum -c -
echo '11494003088e255aa75f41d782e3cebd276f89ea80e064ac3159b6b3dfecfd39  下载/mud.zip' | sha256sum -c -
echo '105a3f5b8aae8f8279a6dea24e4f9629b6fe2db734cedd156d2d3ca8094d2b04  下载/messenger.zip' | sha256sum -c -
cat > catalog.json <<'EOF'
[["萌宠骑行", "骑行", "秘境冒险网页版，安卓为0.7版", [["petride.zip", 88003873], ["petride.apk", 89161394]]], ["山地骑行合集", "骑行", "越野骑行与泥地骑行，含手机手柄服务", [["riding.zip", 225363647], ["riding.apk", 230139746]]], ["体感六项合集", "体感", "球拍、煎锅、滑板、乱斗、Passage、Ghost。安卓测试端需自建服务器", [["motion.zip", 140330526], ["motion.apk", 16870]]], ["球拍对战", "体感", "Poddle，安卓测试端需配套服务器", [["poddle.zip", 34839578], ["poddle.apk", 16870]]], ["山岭小轮车", "骑行", "Hillpass BMX", [["hill.zip", 22751959]]], ["潮汐公园", "骑行", "Tidepark BMX", [["tide.zip", 1728214]]], ["星光小轮车", "骑行", "Starlight BMX", [["star.zip", 15004247]]], ["环球卡丁车", "竞速", "Globie Kart，离线地图版", [["globe.zip", 166797554]]], ["公路之王", "竞速", "Highway King", [["taxi.zip", 178696]]], ["糖果拉力赛", "竞速", "Bonbon Rally", [["rally.zip", 4362479]]], ["越野国度", "骑行", "网页部署版", [["cross.zip", 206948358]]], ["速降", "竞速", "网页部署版", [["down.zip", 109024219]]], ["泥地骑行", "骑行", "MudRider，本地运行版", [["mud.zip", 3962711]]], ["街头滑板", "竞速", "滑板体验版", [["skate.zip", 51051197]]], ["小小魔法", "体感", "摄像头互动", [["magic.zip", 58423696]]], ["蓝星抓娃娃", "休闲", "街机抓取挑战", [["claw.zip", 15080052]]], ["暴富弹球", "休闲", "弹球挑战", [["plink.zip", 10617615]]], ["余晖", "休闲", "Afterlight", [["after.zip", 96362630]]], ["键盘之路", "休闲", "打字挑战", [["keys.zip", 12245366]]], ["Sunwind", "竞速", "自由驾驶", [["sunwind.zip", 12286618]]], ["向日葵兜风", "竞速", "驾驶体验", [["flower.zip", 24011597]]], ["Messenger", "骑行", "骑行试玩版", [["messenger.zip", 41434564]]], ["体感拳击", "体感", "摄像头互动，需联网", [["boxing.zip", 2619]]]]
EOF
python3 - <<'EOF'
import zipfile,json,re
from pathlib import Path
out=Path('websites')
links={}
def extract(game,archive,prefix,repo):
 if repo!="arcade-trails":return
 dest=out/repo/game
 dest.mkdir(exist_ok=True,parents=True)
 base='/'+repo+'/'+game+'/'
 links[game]=base
 z=zipfile.ZipFile('下载/'+archive+'.zip')
 if prefix is None: prefix=min((f for f in z.namelist() if f.endswith('index.html')),key=len)[:-10]
 if game=='hill':prefix='dist/'
 roots={f[len(prefix):].split('/')[0] for f in z.namelist() if f.startswith(prefix)}
 match=re.compile(r"""(["'\x60(])/(?=(?:"""+'|'.join(map(re.escape,filter(bool,roots)))+r""")(?:/|[?#"'\x60)]))""")
 for f in z.namelist():
  if not f.startswith(prefix) or f.endswith('/'):continue
  name=f[len(prefix):]
  if name.endswith(('.py','.command','.map','.sh','.bat','.DS_Store')) or 'node_modules/' in name or 'admin/' in name:continue
  p=dest/name
  p.parent.mkdir(exist_ok=True,parents=True)
  b=z.read(f)
  if p.suffix in ['.html','.js','.css','.mjs']:
   s=b.decode('utf8','replace')
   if game=='mud':s=s.replace('/game/','/')
   if game=='globe':s=s.replace('/30daymapchallenge/2625/','/')
   if game=='keys':s=s.replace('../assets/','./assets/')
   if game=='messenger':s=s.replace('/game/dream','/game/index.html')
   s=match.sub(lambda m:m[1]+base,s)
   b=s.encode()
  p.write_bytes(b)
 (out/repo/'.nojekyll').touch()
for title,group,note,files in json.load(open('catalog.json')):
 g=files[0][0][:-4]
 if g in ['motion','riding','boxing']:continue
 repo='arcade-trails' if g in ['cross','hill','messenger','mud','star','tide','down'] else 'arcade-speed' if g in ['globe','after','skate','flower','rally','taxi','sunwind'] else 'arcade-play'
 extract(g,g,None,repo)
for g,sub in zip(['butter','coast','brawl','passage','ghost'],['frypan-butter-local','suncoast-skate-local','abstract-brawl-web-v1.2.0','passage-web','pose-ghost-demo/dist']):
 extract(g,'motion','game-collection/games/'+sub+'/','arcade-play')
Path('links.json').write_text(json.dumps(links))
for d in out.iterdir():print(d,sum(p.stat().st_size for p in d.rglob('*') if p.is_file())>>20)

EOF
node <<'EOF'
const fs=require('fs'),links=require('./links.json')
for(let id of ['cross','mud','globe','after']){
 if(!links[id])continue;const base=links[id],root='websites'+base
 const dirs=fs.readdirSync(root).filter(s=>fs.statSync(root+s).isDirectory())
 for(let name of fs.readdirSync(root,{recursive:true}).filter(x=>/\.(js|html|css|mjs)$/.test(x))){
 let str=fs.readFileSync(root+name,'utf8')
 let fixed=str.replace(new RegExp('(["\\x60\\x27(])(?:\\.\\./|/|\\./)('+dirs.join('|')+')/','g'),('$1'+base+'$2/'))
 if(name==='index.html'){
 let patch='<script>(()=>{const base="'+base+'";function url(s){if(typeof s!=="string"||!s.startsWith("/")||s.startsWith("//")||s.startsWith(base))return s;return base+s.slice(1)}const f=window.fetch;window.fetch=(s,...a)=>f(url(s),...a);const x=XMLHttpRequest.prototype.open;XMLHttpRequest.prototype.open=function(m,s,...a){return x.call(this,m,url(s),...a)};for(const [p,n] of [[HTMLImageElement,"src"],[HTMLScriptElement,"src"],[HTMLLinkElement,"href"]]){let d=Object.getOwnPropertyDescriptor(p.prototype,n);Object.defineProperty(p.prototype,n,{...d,set(v){d.set.call(this,url(v))}})}})()</script>'
 if(!fixed.includes('function url(s)'))fixed=fixed.replace(/<head[^>]*>/i,m=>m+patch)
 }
 if(id==='cross'&&fixed.includes('modulepreload'))fixed=fixed.replaceAll('return`/`+e','return`/arcade-trails/cross/`+e')
 if(id==='after')fixed=fixed.replaceAll('./arcade-speed/after/surface/','./surface/').replaceAll('.surface/','./surface/')
 if(fixed!==str)fs.writeFileSync(root+name,fixed)
 }
}
if(links.globe){
 const root='websites'+links.globe,cache={}
 for(const f of fs.readdirSync(root+'offline-cache',{recursive:true}).filter(f=>f.endsWith('.json'))){
  const info=JSON.parse(fs.readFileSync(root+'offline-cache/'+f))
  if(info.url)cache[info.url.replace(/^https?:/,'')]='offline-cache/'+f.slice(0,-5)
 }
 const script='function tile(s){if(typeof s!=="string"||!s.includes("/offline/"))return s;let u=new URL("https://"+s.split("/offline/")[1]);for(let k of ["_","ts","callback"])u.searchParams.delete(k);u.searchParams.sort();return tiles[u.href.slice(6)]?base+tiles[u.href.slice(6)]:s}const tiles='+JSON.stringify(cache).replaceAll('<','\\u003c')+';'
 let f=root+'index.html',s=fs.readFileSync(f,'utf8')
 if(!s.includes('function tile(s)'))fs.writeFileSync(f,s.replace('function url(s){',()=>script+'function url(s){s=tile(s);'))
}

EOF
true