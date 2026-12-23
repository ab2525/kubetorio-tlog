"""Generate the mock floor fixture (render-fixture YAML; JSON is valid YAML)."""
import json
CTX="factory-mock"; W,H=44,34; X=[-134+i*56 for i in range(5)]; TOP,BOT=-60,8
zones=[];ents=[];links=[]
def zone(i,label,y0,t): zones.append(dict(id="dept/"+i,kind="department",rect=dict(x=X[t[0]],y=y0,w=W,h=H),label=label,tint=dict(zip("rgba",(*t[1],1))),flags=[]))
def ent(key,proto,x,y,d=0,label="",status="running",badges=()):
    ents.append(dict(key=key,proto=proto,pos=dict(x=x,y=y),dir=d,label=label or key,status=status,badges=list(badges),tags={}))
def link(a,b,style): links.append(dict(id=f"link/{a}>{b}",**{"from":a,"to":b},style=style))
def machines(dept,col,y0,proto,above,below,states={}):
    n=0
    for side,count in(("a",above),("b",below)):
        for k in range(count):
            m=max(above,below); step=min(8,36/m); x=X[col]+22.5+round((k-(count-1)/2)*step)
            st,b=states.get(n,("running",["ready"])); n+=1
            key=f"{dept}/{side}{k}"
            ent(key,proto,x,y0+(15.5 if side=="a" else 21.5),label=key,status=st,badges=b)
            ent(f"arm/{key}","kt-inserter",x,y0+(17.5 if side=="a" else 19.5),d=8 if side=="a" else 0)
def lead(dept,col,y0,name): ent("lead/"+dept,"kt-workload-header",X[col]+6.5,y0+6.5,4,name,badges=["ready"])
gold,blue,green,red,purp=(1,.8,.3),(.3,.7,1),(.4,.9,.5),(1,.4,.3),(.8,.5,1)
top=[("ship","SHIP",0,green),("review","REVIEW",1,red),("build","IMPLEMENTATION",2,blue),("plan","PLANNING",3,purp),("intake","INTAKE",4,gold)]
bot=[("front","FRONT DOOR + POLICY",0,gold),("clerks","CLERKS (small models)",1,green),("senior","SENIOR CLERKS (mid models)",2,blue),("spec","SPECIALISTS (frontier models)",3,purp),("principal","THE PRINCIPAL (human)",4,red)]
for row,y0 in((top,TOP),(bot,BOT)):
    for i,l,c,t in row: zone(i,l,y0,(c,t)); lead(i,c,y0,l+" lead")
idle=("running",["not-ready"]); ghost=("pending",["pending"])
machines("ship",0,TOP,"kt-job",2,0); ent("prod","kt-node",X[0]+22.5,TOP+26.5,label="Production",badges=["ready"])
machines("review",1,TOP,"kt-pod-3",2,2,{1:idle,2:ghost,3:ghost})
machines("build",2,TOP,"kt-pod-2",4,4,{2:("running",["crash-loop","restarts-6"]),5:("running",["ready","new-revision"])})
machines("plan",3,TOP,"kt-pod-3",2,1)
machines("intake",4,TOP,"kt-pod-2",1,1)
for k in range(6): ent(f"pattern/{k}","kt-chest-config",X[4]+24.5+2*k,TOP+7.5,label="Failure pattern")
for r in range(3):
    for k in range(8): ent(f"policy/{r}{k}","kt-chest-config",X[0]+18.5+3*k,BOT+5.5+3*r,label="Policy row")
ent("gateway","kt-service-hub",X[0]+12,BOT+25,label="PII gateway",badges=["ready"])
ent("vault","kt-tank",X[0]+30.5,BOT+25.5,label="PII vault")
machines("clerks",1,BOT,"kt-pod-1",6,6,{8:("running",["waiting"])})
machines("senior",2,BOT,"kt-pod-2",3,3)
machines("spec",3,BOT,"kt-pod-3",1,1)
ent("desk","kt-service-hub",X[4]+22,BOT+12,label="Principal's desk",badges=["ready"])
for k in range(5): ent(f"exception/{k}","kt-chest-secret",X[4]+15.5+3*k,BOT+20.5,label="Exception queue")
for a,b in(("lead/clerks","lead/senior"),("lead/senior","lead/spec"),("lead/spec","desk")): link(a,b,"warning")
link("desk","lead/intake","service"); link("lead/review","review/a0","danger")
# one belt loop, broken inside Review so work really does pile up there
L,Rx,TY,BY=-141,140,TOP+18,BOT+18; path=[]
path+=[(x,TY,12) for x in range(-58,L,-1)]+[(L,y,8) for y in range(TY,BY)]
path+=[(x,BY,4) for x in range(L,Rx)]+[(Rx,y,0) for y in range(BY,TY,-1)]+[(x,TY,12) for x in range(Rx,-56,-1)]
for n,(x,y,d) in enumerate(path): ent(f"belt/{n:04}","kt-belt",x+.5,y+.5,d)
assert len({(p[0],p[1]) for p in path})==len(path) and len({e["key"] for e in ents})==len(ents)
json.dump(dict(ctx=CTX,label="Mock floor: software factory + counting house",zones=zones,entities=ents,links=links),open("floor.yaml","w"))
print(len(zones),len(ents),len(links))
