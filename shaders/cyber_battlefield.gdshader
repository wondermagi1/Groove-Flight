shader_type canvas_item;
render_mode unshaded;
// Planet-specific orbital surfaces on the original right-hand silhouette.
uniform float travel=0.;
uniform float music_pulse=0.;
uniform float overdrive=0.;
uniform vec2 world_position=vec2(0.);
uniform int planet_style=0;
uniform vec4 planet_color : source_color=vec4(.6,.3,.95,1.);
uniform vec4 sky_tint : source_color=vec4(.02,.01,.04,1.);
uniform int quality_level=2;
uniform float background_exposure=.9;
uniform bool deep_space=false;
uniform bool title_scene=false;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
mat2 turn(float a){return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));}
float stroke(float d,float width,float aa){return 1.-smoothstep(width,width+aa,abs(d));}

// Smooth lattice noise for broad gas clouds. Hash all four corners together.
float gas(vec2 pt){
 vec2 cell=floor(pt),f=fract(pt);
 f=f*f*(3.-2.*f);
 vec4 x=fract(vec4(cell.x,cell.x+1.,cell.x,cell.x+1.)*.1031);
 vec4 y=fract(vec4(cell.y,cell.y,cell.y+1.,cell.y+1.)*.11369);
 vec4 z=fract((x+y)*(x*y+19.19));
 vec4 v=fract((x+z)*(y+z)*17.3);
 return mix(mix(v.x,v.y,f.x),mix(v.z,v.w,f.x),f.y);
}

// A projected city grid with lit quays and nested street blocks.
vec3 night_city(vec2 uv,vec3 n,float light){
 vec2 borough=uv*vec2(65.,38.);
 vec2 seam=abs(fract(borough)-.5);
 float id=hash(floor(borough));
 float wharf=stroke(seam.y-.38,.013,.04)*smoothstep(.3,.45,seam.x);
 float terrace=stroke(max(seam.x,seam.y)-.39,.008,.035)*step(.28,id);
 vec2 window=borough*vec2(8.,5.);
 vec2 pos=abs(fract(window)-.5);
 float lamp=hash(floor(window)+16.);
 float circuit=1.-smoothstep(.15,.36,max(pos.x*.9,pos.y*1.4));
 float district=gas(uv*vec2(19.,15.))+.22*id;
 float night=(1.-.76*light)*smoothstep(.04,.45,n.z);
 float windows=circuit*step(.70,lamp)*smoothstep(.47,.77,district);
 vec3 lights=mix(vec3(.34,.85,1.),vec3(1.,.68,.33),step(.59,id));
 return night*(lights*(windows*.84+wharf*.65)+vec3(.15,.32,.46)*terrace*.36);
}

// A thin tilted orbital record. The far side is occulted by the planet.
vec3 title_rings(vec2 q,float radius,float body,float aa){
 vec2 v=turn(.46)*q;
 vec2 disk=vec2(v.x,v.y*3.9);
 float r=length(disk)/radius;
 float phi=atan(disk.y,disk.x);
 float px=max(aa/radius,fwidth(r));
 float mask=smoothstep(1.08,1.10,r)*(1.-smoothstep(1.63,1.68,r));
 float grain=.5+.5*sin(r*132.);
 float belts=mask*(.08+.10*grain+.07*sin(r*53.));
 belts*=1.-smoothstep(1.33,1.35,r)*(1.-smoothstep(1.41,1.43,r));
 float groove=stroke(r-1.12,.001,px)*.36+stroke(r-1.34,.001,px)*.27;
 groove+=stroke(r-1.57,.001,px)*.29+stroke(r-1.69,.001,px)*.48;
 float ticks=step(.8,fract(phi*67.))*stroke(r-1.73,.018,px);
 float visible=(1.-body*step(v.y,0.))*(.46+.54*smoothstep(-.15,.15,v.y));
 vec3 ink=mix(vec3(.12,.44,.64),vec3(.55,.83,1.),grain);
 float glint=pow(max(0.,dot(normalize(disk+vec2(.00001)),vec2(-.76,.65))),7.);
 vec3 rings=(ink*(belts+groove)+vec3(.93,.68,.45)*ticks*.50)*(1.+glint*.9);
 return rings*visible;
}

void fragment(){
 vec2 aspect=vec2(SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,1.);
 vec2 p=(UV-.5)*aspect;
 vec3 pink=vec3(.78,.15,.49),ice=vec3(.18,.56,.78);
 vec3 accent=vec3(.18,.49,1.);
 if(planet_style==1)accent=vec3(.93,.66,.20);
 if(planet_style==2)accent=vec3(.12,.77,.57);
 if(planet_style==3)accent=vec3(1.,.20,.20);
 if(planet_style==4)accent=vec3(.97,.46,.21);
 if(planet_style==5)accent=vec3(.80,.64,.95);
 if(planet_style==6)accent=vec3(.20,.85,.88);
 if(planet_style==7)accent=vec3(.38,.29,1.);
 if(deep_space)accent=vec3(.42,.37,.91);
 if(title_scene)accent=vec3(.12,.65,.96);
 vec2 sky=turn(-.43+float(planet_style)*.07)*(p+vec2(.13,-.05))+world_position*.0000015;
 // One broad luminous cloud. Avoid crossing multi-frequency dark masks:
 // their valleys read as stacked shadows behind the game, rather than gas.
 if(title_scene)sky=turn(.48)*(p+vec2(-.22,-.05));
 float lane=(sky.y+.04*sin(sky.x*2.4))*3.1;
 float band=exp(-lane*lane);
 float cloud=.5+.08*sin(sky.x*3.3+sky.y*.6)+.04*sin(sky.y*4.1);
 vec3 col=vec3(.026,.030,.065)+accent*.016+mix(vec3(.035,.048,.10),accent*.19,cloud+.23)*band*(.72+cloud*.40);
 float edge=smoothstep(.18,.80,length(p));
 float flank=title_scene?smoothstep(.19,.63,UV.x):(.11+.89*edge);
 if(quality_level>0){
  vec2 gas_uv=sky*vec2(4.,8.)+vec2(8.12,2.43);
  float wisp=gas(gas_uv)+.5*gas(gas_uv*2.16+2.);
  if(quality_level>1)wisp+=.24*gas(gas_uv*4.39+11.)+.12*gas(gas_uv*9.1+12.);
  float arc=sky.y+.17*sin(1.7*sky.x)+.11*(wisp-.95);
  float crest=1./(1.+68.*arc*arc);
  float veil=crest*smoothstep(.36,1.47,wisp);
  vec3 nebula=mix(accent,vec3(.09,.79,.86),smoothstep(-.03,.22,arc));
  vec3 haze=mix(nebula,vec3(.42,.38,.91),smoothstep(.35,.87,wisp)*.46);
  col+=haze*veil*flank*(title_scene?.53:.27);
  col+=vec3(.21,.67,.88)*flank*band*(.035+.050*wisp);
 }
 // Analytic star discs remain crisp at720p/4K, with quiet parallax and no blink.
 vec2 stars=(p+world_position*.000002)*vec2(150.,114.);
 vec2 star_id=floor(stars),star_local=fract(stars)-.5;
 float star_seed=hash(star_id+1.7);
 float star=exp(-dot(star_local,star_local)*370.)*step(.90,star_seed)*.66;
 col+=mix(vec3(.42,.62,.93),vec3(1.,.85,.97),star_seed)*star*(.55+band*.50);
 if(quality_level>0){
  // Nearby stars drift over the fine dust field. The galactic belt determines density.
  vec2 field=(p+world_position*.000006)*29.;
  vec2 cell=floor(field);
  float seed=hash(cell+11.3);
  vec2 offset=fract(field)-(.20+.60*vec2(hash(cell+8.9),hash(cell-2.7)));
  float footprint=max(fwidth(field.x),.008);
  float disc=1.-smoothstep(.014,.018+footprint,length(offset));
  float bloom=exp(-dot(offset,offset)*175.);
  vec3 starlight=mix(vec3(.56,.70,.97),vec3(.95,.80,.64),seed);
  col+=starlight*(disc*.58+bloom*.13)*step(.984-band*.12,seed);
  if(quality_level>1){
   vec2 spark=abs(offset);
   float spikes=exp(-min(spark.x,spark.y)*65.-max(spark.x,spark.y)*11.);
   col+=starlight*(spikes*.67+bloom*.38)*step(.991,seed)*flank;
  }
 }
 if(title_scene)col*=.58+.42*flank;
 col+=(hash(FRAGCOORD.xy)-.5)*.003; // static sublevel dither avoids dark-sky banding
 // Quiet circuit plane; narrow high-contrast game projectiles remain foreground.
 vec2 grid=(p+world_position*.000006)*12.;
 vec2 g=abs(fract(grid)-.5);vec2 ga=max(fwidth(grid),vec2(.0001));
 float lines=(1.-smoothstep(.006,.006+ga.x,g.x))+(1.-smoothstep(.006,.006+ga.y,g.y));
 col+=accent*lines*.011*edge;
 // Endless has no planet. Skip projection, orbital arcs and limb scattering.
 float body=0.;
 if(!deep_space || title_scene){
 vec2 center=vec2(.59,-.31);float radius=.47;
 if(planet_style==1){radius=.44;center=vec2(.67,-.28);}
 if(planet_style==2){radius=.45;center=vec2(.65,-.33);}
 if(planet_style==3){radius=.49;center=vec2(.66,-.35);}
 if(planet_style==4){radius=.55;center=vec2(.72,-.40);}
 if(planet_style==5){radius=.34;center=vec2(.62,-.32);}
 if(planet_style==6){radius=.42;center=vec2(.66,-.34);}
 if(planet_style==7){radius=.51;center=vec2(.73,-.36);}
 if(title_scene){center=vec2(.305*aspect.x,-.355);radius=min(.44,aspect.x*.261);}
 vec2 q=p-center-world_position*.000001;
 float d=length(q),aa=max(fwidth(d),.0005);
 body=1.-smoothstep(radius-aa,radius+aa,d);
 if(d<radius+aa){
  vec2 s=q/radius;
  if(title_scene)s=turn(.46)*s;
  vec3 n=vec3(s,sqrt(max(0.,1.-dot(s,s))));
  vec2 uv=vec2(atan(n.x,n.z)/TAU+.5+travel*.0001,asin(clamp(n.y,-1.,1.))/PI+.5);
  float style=title_scene?0.:float(planet_style);
  vec2 axes=vec2(48.-style*2.,26.+mod(style,3.)*5.);
  vec2 tiles=uv*axes;vec2 cell=floor(tiles);vec2 local=fract(tiles);
  float value=hash(cell+style*17.);
  float light=max(dot(normalize(n),normalize(vec3(-.5,-.7,.6))),0.);
  if(title_scene)light=smoothstep(.04,.80,dot(n,vec3(-.88,.38,-.24)));
  vec3 plate=mix(vec3(.012,.014,.028),accent*.17,light*.80);
  plate*=.78+floor(value*3.)*.10;
  float terrain=.0;
  if(title_scene){
   plate=mix(vec3(.012,.023,.065),vec3(.055,.26,.41),light)*(.72+.28*value);
   if(quality_level>0)plate+=night_city(uv,n,light);
  }else if(planet_style==0 || planet_style==3){
   vec2 crater_uv=uv*vec2(18.,13.);
   vec2 cell2=floor(crater_uv);
   vec2 crater=fract(crater_uv)-vec2(.24+.52*hash(cell2+3.),.24+.52*hash(cell2-5.));
   float rim=stroke(length(crater)-(.16+hash(cell2+7.)*.13),.02,.05);
   terrain=rim*.25*step(.27,hash(cell2));
   if(planet_style==3)terrain+=stroke(n.y+.19*sin(n.x*7.)+.12,.016,.05)*.38;
  }else if(planet_style==2){
   float coast=sin(n.x*8.+sin(n.y*9.)*1.2)+cos(n.y*10.+sin(n.x*11.)*.6);
   terrain=smoothstep(.05,.66,coast)*.26+stroke(coast-.34,.05,.14)*.22;
  }else{
   float drift=sin(n.x*5.+n.y*2.);
   terrain=(.5+.5*sin(n.y*(planet_style==1?29.:44.)+drift*1.9))*.28;
   if(planet_style==4 || planet_style==7){
    vec2 eye=(n.xy-vec2(-.20,.26))*vec2(3.8,8.8);
    terrain+=stroke(length(eye)-.77,.08,.23)*.53;
   }
   if(planet_style==6)terrain+=stroke(n.x*.30+n.y+.33,.015,.055)*.45;
  }
  plate+=accent*terrain*(.10+light*.18);
  // Keep the map quiet around the player. These details follow the curved surface.
  if(!title_scene && planet_style==1){
   float latitude=n.y+.18*abs(n.x+.20)+.044*sin(n.x*8.+n.y*3.);
   float clouds=.5+.5*cos(latitude*18.);
   plate+=mix(vec3(.18,.042,.065),vec3(.37,.21,.055),clouds)*(.18+.30*light);
   if(quality_level>0)plate+=vec3(.29,.16,.07)*stroke(sin(latitude*31.+n.x),.09,.15)*.27;
  }else if(!title_scene && planet_style==2){
   float land=sin(n.x*8.+sin(n.y*9.)*1.2)+cos(n.y*10.+sin(n.x*11.)*.6);
   plate+=mix(vec3(.025,.085,.23),vec3(.08,.24,.18),smoothstep(.05,.66,land))*(.32+.26*light);
   if(quality_level>0){
    float harbor=stroke(land-.38,.16,.22)*smoothstep(.57,.90,value);
    plate+=vec3(.59,.43,.21)*harbor*(.18+.28*(1.-light));
   }
  }else if(!title_scene && planet_style==3){
   float canyon=n.y+.15+.13*sin(n.x*6.6)+.031*sin(n.x*19.);
   float tributary=canyon+.27*(n.x+.16)+.023*sin(n.x*14.);
   plate+=vec3(.26,.063,.035)*(.27+.33*light);
   plate*=1.-.42*stroke(canyon,.026,.025);
   plate+=vec3(.72,.22,.075)*stroke(canyon+.043,.008,.014)*.40;
   if(quality_level>0)plate+=vec3(.54,.15,.08)*stroke(tributary,.006,.014)*smoothstep(-.10,.42,n.x)*.31;
  }
  vec2 seam=min(local,1.-local);vec2 width=max(fwidth(tiles),vec2(.002));
  float road=1.-smoothstep(.018,.018+width.x,seam.x);
  road=max(road,1.-smoothstep(.018,.018+width.y,seam.y));
  plate=mix(plate,vec3(.007,.009,.018),road*.60);
  if(quality_level>0){
   float trace=stroke(local.y-.20,.012,width.y)*step(.67,value)*step(.12,local.x)*step(local.x,.80);
   trace+=stroke(local.x-.18,.012,width.x)*step(.81,value)*step(.20,local.y)*step(local.y,.60);
   plate+=mix(accent,vec3(.67,.80,1.),.16)*trace*.35;
   if(quality_level>1){
    float nodes=step(.89,value)*(1.-smoothstep(.04,.04+width.x,abs(local.x-.72)))*(1.-smoothstep(.035,.035+width.y,abs(local.y-.68)));
    plate+=accent*nodes*.48;
   }
  }
  float belt=stroke(n.y+.15,.028,aa*4.);plate+=accent*belt*.12;
 float rim=pow(1.-n.z,4.);
 // Thin sunlit crescent. The dark limb keeps the planet's silhouette in space.
 float sunward=smoothstep(-.38,.89,dot(n.xy,vec2(-.84,.54)));
 plate+=mix(accent,vec3(.88,.87,1.),sunward*.44)*rim*(.16+.58*sunward);
 if(title_scene){
  float scatter=pow(1.-n.z,1.55);
  plate+=mix(vec3(.11,.36,.88),vec3(.4,.96,1.),sunward)*scatter*(.1+.42*sunward);
 }else if(quality_level>1){
  // Small groups of dim lights stay well below the brightness of the ships.
  plate+=night_city(uv,n,light)*mix(accent,vec3(1.),.37)*.30;
  plate*=.75+.25*smoothstep(.07,.23,UV.y);
 }
  col=mix(col,plate,body);
 }
 // Printed orbital rings with deliberate gaps and a very restrained halo.
 vec2 orbit=turn(planet_style==6?-.85:-.33)*q;float od=length(vec2(orbit.x,orbit.y*2.7));
 float ring_radius=radius*(1.32+float(planet_style==5)*.12);
 float ring=stroke(od-ring_radius,.0007,max(fwidth(od),.0006));
 float angle=atan(orbit.y*2.7,orbit.x);float gaps=step(.16,fract(angle*2.9+1.));
 if(title_scene){
  float scatter=exp(-max(d-radius,0.)*24.)*(1.-body);
  col+=vec3(.08,.51,.92)*scatter*.44;
  if(quality_level>0)col+=title_rings(q,radius,body,aa)*smoothstep(.44,.62,UV.x);
 }else col+=accent*ring*gaps*.18*(1.-body*.87);
 if(!title_scene && planet_style==5){
  float belts=smoothstep(radius*1.25,radius*1.32,od)*(1.-smoothstep(radius*1.89,radius*1.98,od));
  belts*=.45+.36*sin(od*172.)+.14*sin(od*431.);
  col+=mix(accent,vec3(.97,.79,.55),.43)*belts*.26*(1.-body*.91);
 }
 if(quality_level>0){
  float halo=exp(-abs(d-radius)*170.)*(1.-body);
  float sunward=smoothstep(-.38,.89,dot(q/max(d,.0001),vec2(-.84,.54)));
  col+=mix(accent,vec3(.83,.84,1.),sunward*.27)*halo*(.07+.22*sunward);
  float rimline=stroke(d-radius*1.055,.0007,aa)*step(.24,fract(atan(q.y,q.x)*3.+.4));
  col+=accent*rimline*.16;
 }
 }
 // Sparse data beacons, no whole-screen flash or animated scanline strobing.
 vec2 beacons=(p+world_position*.000004)*vec2(34.,27.);
 vec2 bid=floor(beacons),bp=fract(beacons)-.5;
 float dot_value=exp(-dot(bp,bp)*1700.)*step(.975,hash(bid));
 col+=mix(ice,pink,hash(bid+2.))*dot_value*(.17+music_pulse*.025)*(1.-body);
 // Only the far stars and the two outer edges respond to the song.
 if(overdrive>0.){
  float halo=exp(-dot(bp,bp)*48.)*step(.975,hash(bid))*edge;
  col+=vec3(.99,.56,.24)*overdrive*(star*.8+dot_value*.62+halo*.28+band*edge*.15)*(1.-body);
 }
 float vignette=1.-smoothstep(.45,1.22,length(p))*.14;
 COLOR=vec4(max(col*vignette*background_exposure,vec3(0.)),1.);
}
