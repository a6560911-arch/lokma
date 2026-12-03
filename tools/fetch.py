import urllib.request,urllib.parse,json,re,sys,time,os
UA={'User-Agent':'LokmaStudentApp/1.0 (educational project)'}
ok_lic=re.compile(r'^(CC0|Public domain|PD|CC BY(-SA)? [0-9.]+|CC-BY(-SA)?-[0-9.]+|Attribution|CC BY)',re.I)
def api(p):
    u='https://commons.wikimedia.org/w/api.php?'+urllib.parse.urlencode(p)
    for i in range(3):
        try: return json.load(urllib.request.urlopen(urllib.request.Request(u,headers=UA),timeout=20))
        except Exception as e: time.sleep(2)
    return {}
credits={}
for line in open('tools/dishes.txt'):
    id,q=line.strip().split('|')
    out=f'assets/food/{id}.jpg'
    if os.path.exists(out) or os.path.exists('tools/miss_'+id): continue
    d=api({'action':'query','generator':'search','gsrsearch':q+'','gsrnamespace':6,'gsrlimit':8,'prop':'imageinfo','iiprop':'url|extmetadata|size','iiurlwidth':520,'format':'json'})
    pages=sorted((d.get('query',{}).get('pages',{})).values(),key=lambda p:p.get('index',99))
    done=False
    for p in pages:
        ii=p.get('imageinfo',[{}])[0]
        m=ii.get('extmetadata',{})
        lic=m.get('LicenseShortName',{}).get('value','')
        if not ok_lic.match(lic) or 'NC' in lic or 'ND' in lic: continue
        if ii.get('width',0)<500 or ii.get('width',0)<ii.get('height',1)*0.9: continue
        t=ii.get('thumburl')
        if not t: continue
        try:
            data=urllib.request.urlopen(urllib.request.Request(t,headers=UA),timeout=30).read()
        except Exception as e: continue
        open(out,'wb').write(data)
        artist=re.sub('<[^>]+>','',m.get('Artist',{}).get('value','?'))[:80]
        credits[id]={'title':p['title'],'license':lic,'artist':artist,'page':ii.get('descriptionurl')}
        open('tools/credits.jsonl','a').write(json.dumps({'id':id,**credits[id]},ensure_ascii=False)+'\n')
        done=True;break
    print(id,'OK' if done else 'MISS',flush=True)
    if not done: open('tools/miss_'+id,'w').write('')
    time.sleep(0.3)
json.dump(credits,open('tools/credits_new.json','w'),ensure_ascii=False,indent=1)
