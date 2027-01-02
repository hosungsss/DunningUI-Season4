"""Season 4 package and API checks. Run from the project root with Python 3.12."""
import argparse, hashlib, json, os, re, sys, tempfile, zipfile
from pathlib import Path

root=Path("DunningMinimalT1")
out=Path("out")
package="DunningUI_Season4_4.5.2.zip"
def require(ok,msg):
    if not ok: raise ValueError(msg)
def tables():
    src=(root/("API.lua" if (root/"API.lua").exists() else "Loader.lua")).read_text(encoding="utf8")+Path("DunningMinimalT1_Diagnostics/Metrics.lua").read_text(encoding="utf8")
    if "local registry={" not in src:
        cold=re.search(r'="(\|addons:[^"]+)"',src)[1]
        groups=re.search(r'="(addons:Core [^"]+)"',src)[1]
        registry={k:v.split(",") for k,v in re.findall(r"\|(\w+):([^|]+)",cold)}
        owners=dict(pair.split(":") for pair in groups.split())
        require(len(registry)>30 and set(owners)==set(registry),"packed inventory")
        return registry,owners
    def read(name):
        body=src.split("local "+name+"={",1)[1].split("\n}",1)[0]
        require(re.fullmatch(r'[\s\w=,."{}]+',body),"unexpected registry syntax")
        result={}
        pairs=re.compile(r'(\w+)\s*=\s*\{([^{}]+)\}')
        require(not pairs.sub('',body).strip(' ,\n\t\r'),"registry structure")
        for key,items in pairs.findall(body):
            paths=re.findall(r'"([\w.]+)"',items)
            require(key not in result and paths and len(paths)==len(items.split(',')),"registry entry")
            result[key]=paths
        return result
    registry=read("registry")
    owners={k:owner for owner,keys in read("owners").items() for k in keys}
    require(set(owners)==set(registry),"owner coverage")
    return registry,owners
registry,owners=tables()
names={n for candidates in registry.values() for n in candidates}
def parse(text):
    require(0<len(text)<8192,"empty or oversize inventory")
    parts=text.strip().split(";")
    require(len(parts)>=3 and parts[0]=="DM1" and re.fullmatch(r"(unknown|[0-9]{1,9}/[0-9]{1,12})",parts[1]),"invalid DM1 header")
    data={}
    for row in parts[2:]:
        k,_,v=row.partition("=")
        require(k in names and k not in data and v in {"fn","absent","other","unknown"},"invalid or duplicate API")
        data[k]=v
    require(set(data)==names,"incomplete inventory or registry mismatch")
    return parts[1],data
def compare(old,new):
    rows=[]
    for k,paths in sorted(registry.items()):
        a,b=[next((p for p in paths if data[p]=="fn"),None) for data in [old,new]]
        changed=[p for p in paths if old[p]!=new[p]]
        if not b: state="BLOCK" if k in {"frame","addons","combat","secret"} else "UNAVAILABLE"
        elif a!=b: state="SWITCH" if a else "RESTORED"
        elif changed: state="CANDIDATE_CHANGED"
        else: state="STABLE"
        detail=", ".join(f"{p} {old[p]} -> {new[p]}" for p in changed)
        rows.append(dict(owner=owners[k],key=k,before=a,after=b,state=state,changes=detail))
    return rows
def fixtures():
    def make(build,edits):
        return 'DM1;'+build+';'+';'.join(k+'='+edits.get(k,'fn') for k in sorted(names))
    return make("120107/71586",{}),make("130000/99999",{"C_AddOns.IsAddOnLoaded":"absent","GetNetStats":"other","GetFramerate":"absent"})
def selftest():
    a,b=fixtures()
    rows={r["key"]:r for r in compare(parse(a)[1],parse(b)[1])}
    require(rows["addons"]["after"]=="IsAddOnLoaded" and rows["addons"]["state"]=="SWITCH","fallback")
    require(rows["fps"]["state"]=="UNAVAILABLE" and rows["latency"]["owner"]=="Display","impact")
    for invalid in ["",a+";GetNetStats=fn",a.rsplit(";",1)[0],a.replace("=fn","=bad"),a.replace("DM1","run")]:
        try: parse(invalid)
        except ValueError: continue
        raise ValueError("accepted malformed snapshot")
    for n in names:
        baseline=parse(a)[1]
        for value in ("absent","unknown","other"):
            rows=compare(baseline,{**baseline,n:value})
            require(any(n+" fn ->" in r["changes"] for r in rows),"unmapped change")
    print("PASS",len(names)*3,"binding mutations, invalid inputs and fallback")
def report(a,b,mode):
    old,first=parse(a);new,second=parse(b)
    rows=compare(first,second)
    flags=[r for r in rows if r['state']!='STABLE']
    review=bool(flags or new!="120107/71586" or old!=new)
    summary={"source":mode,"from":old,"to":new,"review":review,"bindings":rows}
    (out/"impact.json").write_text(json.dumps(summary,indent=2),encoding="utf8")
    lines=["# Minimal Alpha2 · API 영향 분석 / Impact", "", mode, "", f"{old} → {new}", "",
           "수동 검토 필요 / REVIEW" if review else "등록 경로 변동 없음 / NO BINDING CHANGE",
           "", "함수 존재와 형식만 비교합니다. 인자, 반환값, 보호 정책은 실전 검증이 필요합니다.",
           "Presence only. No signature, behavior or combat-safety guarantee.","",
           "| Module | Key | Before | After | Status | Changes |","|---|---|---|---|---|---|"]
    for r in rows:
        lines.append("| "+" | ".join(str(v or "-") for v in r.values())+" |")
    lines+=["","## 검토 순서 / Review","",
            "1. BLOCK이면 시작 조건을 점검하고 배포를 보류합니다.",
            "2. SWITCH는 대체 API의 반환 의미를 확인합니다. UNAVAILABLE은 해당 기능만 분리해 재시험합니다.",
            "3. 변경한 API.lua와 관련 모듈을 검토하고 테스트 후 실제 게임에서 전투 전후를 확인합니다."]
    (out/"impact.md").write_text("\n".join(lines)+"\n",encoding="utf8")
    return review
def payload(f,source=None):
    data=f.read_bytes() if source is None else source.encode('utf8')
    if f.suffix!=".lua":return data
    # Only remove indentation and full-line comments outside long strings.
    lines=[]
    inside=False
    for line in data.splitlines(keepends=True):
        if not inside:
            line=line.lstrip(b" \t")
            if line.startswith(b"--"):line=b"\n"
            if b"[=[" in line:inside=True
        if b"]=]" in line:inside=False
        lines.append(line)
    require(not inside,"unterminated data")
    from compact import shrink;return shrink(b"".join(lines))
def packed():
    from pack421 import build,catalog
    ui=dict(build())
    layout=Path("DunningMinimalT1_Shared/Layout.lua")
    ui[layout]=catalog(ui[layout],ui[None])
    loader=root/"Loader.lua"
    source=loader.read_text("utf8")
    a=source.index("-- BEGIN UNPACKED STAGING")
    b=source.index("-- END UNPACKED STAGING")
    staging=source[a:b].split("local function stageModule()\n",1)[1].removesuffix("end\n")
    ui[loader]=source[:a]+source[b:].replace(" stageModule()","")
    core=(root/"Core.lua").read_text("utf8")
    listener=core[core.index("function C.listen("):core.index("local function dispatch(")]
    require(listener.replace("function C.listen(","local function listen(") in staging,"listener implementations diverged")
    result={}
    for rootdir in sorted(Path(".").glob("DunningMinimalT1*")):
        if not rootdir.is_dir(): continue
        toc=rootdir/(rootdir.name+".toc")
        lines=toc.read_text(encoding="utf8").splitlines()
        files=[rootdir/n for n in lines if n.endswith(".lua")]
        require(len(files)==len(set(files)) and set(files)==set(rootdir.glob("*.lua")),"TOC mismatch")
        target=rootdir/("Loader.lua" if rootdir==root else "Windows.lua" if rootdir.name=="DunningMinimalT1_Utility" else files[0].name)
        result[toc]=("\n".join(line for line in lines if not line.endswith(".lua"))+"\n"+target.name+"\n").encode()
        # Share a single namespace upvalue per package. File-local variables
        # retain their lexical scopes, and the registration transaction stays separate.
        header=b"local _,C=...\n" if rootdir==root else b"local C=DunningMinimalT133Bridge\nif not C then return end\nlocal A=C.api\n"
        # Link private names across the lexical file blocks, without publishing
        # startup-only closures or internal callbacks on the addon namespace.
        private="initLanguage initProfiles initPrefs initLoad restore historyInit startWatch endWatch remember observe isolate clearIsolation protect sampleLoad rebind change collect retry needsProtection".split()
        guards=b"local inCombat,restrictedValue=A.combat,A.restricted\n"
        chunks=[header]
        if rootdir!=root:chunks.append(guards)
        if rootdir==root:
            chunks.append(("local "+",".join("_"+k for k in private)+"\n").encode())
        for f in files:
            source=ui.get(f)
            # Build the immutable path and ownership inventories once, outside WoW.
            if f.name in ("API.lua","Metrics.lua"):
                if source is None: source=f.read_text("utf8")
                if f.name=="API.lua":
                    cold="".join("|"+k+":"+",".join(registry[k]) for k in sorted(registry))+"|"
                    source=source[:source.index("local registry={")]+'local cold="'+cold+'"\n'+source[source.index("local function binding"):]
                else:
                    groups=" ".join(k+":"+owners[k] for k in sorted(owners))
                    source=source[:source.index("local owners={")]+'groups="'+groups+'"\n'+source[source.index("function L.impact"):]
            part=payload(f,source)
            pattern=rb"(?m)^local _, *C *= *\.\.\. *$" if rootdir==root else rb"(?m)^local C=DunningMinimalT133Bridge *$"
            part,n=re.subn(pattern,b"",part,count=1)
            require(n==1,str(f))
            if rootdir!=root:part=part.replace(b"if not C then return end\n",b"\n",1)
            if f!=root/"API.lua":
                part=re.sub(rb"(?m)^local A=C\.api *$",b"",part,count=1)
            if rootdir==root:
                part=re.sub(rb"\bC\.("+b"|".join(k.encode() for k in private)+rb")\b",rb"_\1",part)
            if f!=root/"API.lua":
                part=part.replace(b"A.combat(",b"inCombat(").replace(b"A.restricted(",b"restrictedValue(")
            chunks.extend([b"do\n",part,b"\nend\n"])
            if f==root/"API.lua":chunks.append(b"local A=C.api\n"+guards)
        result[target]=b"".join(chunks)
        if rootdir!=root:
            stage=staging
            sources="\n".join(f.read_text("utf8") for f in files)
            if not re.search(r"\b(?:listen|register)\b",sources):
                i=stage.index(" local callbacks,")
                j=stage.index(" if not C.vendorBlock",i)
                stage=stage[:i]+stage[j:]
                i=stage.index("C.installing=true")
                j=stage.index("C.installing=nil",i)+len("C.installing=nil")
                stage=stage[:i]+stage[j:]
            if rootdir.name.split("_")[-1] not in ("Utility","Shared","Bags"):
                stage=stage[:stage.index(" if not C.vendorBlock")]+stage[stage.index(" staged.finishLoad="):]
            result[target]=payload(loader,stage)+result[target]
        if rootdir.name=="DunningMinimalT1_Shared":result[target]=ui[None].encode()+result[target]
    for f in [root/"Icon.tga",root/"README.txt",Path("DunningMinimalT1_Studio/Grid.tga")]:
        result[f]=f.read_bytes()
    return result
def buildzip(path):
    path=Path(path)
    with tempfile.TemporaryDirectory(dir=path.parent) as tmp:
        candidate=Path(tmp)/path.name
        _writezip(candidate)
        with zipfile.ZipFile(candidate) as z:
            require(z.testzip() is None,"archive CRC error")
        candidate.replace(path)

def _writezip(path):
    with zipfile.ZipFile(path,"w") as z:
        for f,data in sorted(packed().items()):
            info=zipfile.ZipInfo(f.as_posix(),(2026,1,1,0,0,0))
            info.create_system=3
            info.external_attr=0o100644<<16
            z.writestr(info,data,zipfile.ZIP_DEFLATED,compresslevel=9)
