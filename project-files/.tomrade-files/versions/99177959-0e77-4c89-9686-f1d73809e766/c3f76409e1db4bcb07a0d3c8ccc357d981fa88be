"""Stage belt items + big captions by console (NOT part of the Kubetorio protocol), then screenshot from the real client."""
import subprocess,sys,json
def rc(l): 
    r=subprocess.run(["python3","rcon.py","127.0.0.1","27030","kubetorio","/sc "+" ".join(l.split("\n"))],capture_output=True,text=True); 
    o=(r.stdout+r.stderr).strip(); 
    if o: print(o[:400])
STAGE='''local s=game.surfaces["kt:factory-mock"]; s.always_day=true;
local slots={0.05,0.33,0.61,0.89};
local n=0;
for _,b in pairs(s.find_entities_filtered{name="kt-belt"}) do
 local x,y=b.position.x,b.position.y; local item,den="blueprint",0;
 b.get_transport_line(1).clear(); b.get_transport_line(2).clear();
 if y>20 then
  if x<-78 then item,den="iron-plate",4 elseif x<-22 then item,den="iron-plate",4 elseif x<34 then item,den="copper-plate",2 elseif x<90 then item,den="copper-plate",0.6 else item,den="copper-plate",0.2 end;
  if x<-134 then den=0 end;
 elseif x>135 then item,den="blueprint",0.25
 elseif x<-138 then item,den="automation-science-pack",0.5
 elseif y<-30 then
  if x>90 then item,den="blueprint",0.3 elseif x>34 then item,den="blueprint",0.5 elseif x>-22 then item,den="electronic-circuit",2 elseif x>-57 then item,den="electronic-circuit",8 else item,den="automation-science-pack",0.4 end;
 end;
 local h=(math.floor(x)*7+math.floor(y)*13)%20;
 for lane=1,2 do local line=b.get_transport_line(lane);
  if den>=1 then local per=math.min(4,den/2); for i=1,per do local p=slots[math.floor((i-1)*4/per)+1]; if line.insert_at(p,{name=item,count=1}) then n=n+1 end end;
  elseif den>0 and lane==1 and h<den*20 then if line.insert_at(0.5,{name=item,count=1}) then n=n+1 end end;
 end;
end;'''
rows=[("SHIP",0,-60),("REVIEW",1,-60),("IMPLEMENTATION",2,-60),("PLANNING",3,-60),("INTAKE",4,-60),("FRONT DOOR + POLICY",0,8),("CLERKS",1,8),("SENIOR CLERKS",2,8),("SPECIALISTS",3,8),("THE PRINCIPAL",4,8)]
T='for _,o in pairs(rendering.get_all_objects("")) do o.destroy() end; local s=game.surfaces["kt:factory-mock"]; local function t(x,y,m,z,c) rendering.draw_text{text=m,surface=s,target={x,y},color=c or {1,1,1},scale=z,alignment="center",vertical_alignment="bottom"} end;'
for l,c,y in rows: T+=f't({-134+c*56+22},{y-1},"{l}",5);'
T+='t(0,-70,"SOFTWARE FACTORY",11,{.4,.75,1}); t(0,56,"COUNTING HOUSE",11,{1,.8,.3});'
caps=[(-68,-55.5,"department lead"),(-49,-49.5,"idle"),(-60,-49.5,"working"),(-54.5,-33.5,"more reviewers: requested, not running"),(-44,-38.8,"finished PRs pile up here"),
(3,-49.8,"crash-looping agent"),(-3.3,-33.8,"new version rolling out"),(98,-55.5,"department lead"),(119,-56,"failure patterns, grouped by cause"),
(-105,8+2.6,"policy rows: model, tools, autonomy, approvers"),(-122,30,"PII gateway"),(-103.5,30,"PII vault"),
(112,17.2,"decision desk"),(111.5,31.5,"exception queue"),(116.5,25.2,"a person decides")]
for x,y,m in caps:
    if m: T+=f't({x},{y},"{m}",1.8,{{1,.95,.7}});'
def shot(name,x,y,z,w,h): return f'game.take_screenshot{{player=p,by_player=p,surface=s,path="{name}.png",resolution={{x={w},y={h}}},zoom={z},position={{x={x},y={y}}},show_gui=false,show_entity_info=true,anti_alias=true}};'
shots=dict(overview=(0,-8,.44,4096,2048),clerks=(-56,22.5,1.3,2048,1536),escalation=(28,25,.62,2560,1000),review=(-54,-45.5,1.3,2048,1536),build=(0,-45.5,1.3,2048,1536),principal=(112,22.5,1.3,2048,1536),policy=(-112,22.5,1.3,2048,1536),intake=(112,-45.5,1.3,2048,1536))
if __name__=="__main__":
    want=sys.argv[1:] or list(shots)
    rc('local p=game.connected_players[1]; if p.controller_type==defines.controllers.cutscene then p.exit_cutscene() end; local s=game.surfaces["kt:factory-mock"]; if p.controller_type~=defines.controllers.character then p.teleport({116,22},s); local c=s.create_entity{name="character",position={116,22},force="player"}; p.set_controller{type=defines.controllers.character,character=c} else p.teleport({100,38},s) end; if s.count_entities_filtered{name="character",area={{114.5,20.5},{117.5,23.5}}}==0 then local c=s.create_entity{name="character",position={116,22},force="player",direction=defines.direction.south}; c.color={1,.5,.1,1} end; rcon.print("controller "..p.controller_type.." on "..p.surface.name)')
    rc(T)
    rc(STAGE+'local p=game.connected_players[1];'+"".join(shot("jc-"+n,*shots[n]) for n in want)+'rcon.print("items "..n)')
