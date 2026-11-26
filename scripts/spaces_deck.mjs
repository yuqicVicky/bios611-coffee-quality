// Companion slide layouts. Run with the presentation object supplied by an
// Artifact Session and results/presentation.json as input.data.
// The portable offline presentation is built by Make from presentation.Rmd.
const C={bg:'#FFFDF9',ink:'#322A25',muted:'#62594F',teal:'#367C89',rust:'#AF623C',grid:'#E6E0D7'};
const source='https://www.kaggle.com/datasets/fatihb/coffee-quality-data-cqi';
function text(s,str,x,y,w,h,size=28,color=C.ink,bold=false){
  const b=s.shapes.add({geometry:'textbox',position:{left:x,top:y,width:w,height:h},fill:'none',line:{fill:'none',width:0}});
  b.text=str;b.text.style={fontFamily:'Arial',fontSize:size,color,bold};return b;
}
function base(p,title,n){const s=p.slides.add({width:1280,height:720});s.background.fill=C.bg;text(s,title,64,42,1150,98,43,C.ink,true);text(s,`${n} / 14`,1150,674,75,24,17,C.muted);return s;}
function table(s,values,x,y,w,h,widths,size=25){
 const t=s.tables.add({rows:values.length,columns:values[0].length,left:x,top:y,width:w,height:h,columnWidths:widths,values});
 t.borders.assign({fill:C.grid,width:0.6});
 for(let i=0;i<values.length;i++)for(let j=0;j<values[i].length;j++){const c=t.getCell(i,j);c.fill=i===0?'#E5EEEA':C.bg;c.text.style={fontFamily:'Arial',fontSize:size,color:i===0?C.teal:C.ink,bold:i===0};}
 return t;
}
function foot(s,str){text(s,str,66,622,1144,45,20,C.muted);}
const axis=(title,more={})=>({title:{text:title,textStyle:{typeface:'Arial',fontSize:19,fill:C.muted}},textStyle:{typeface:'Arial',fontSize:18,fill:C.muted},line:{fill:'#BDB3A5',width:0.7},majorGridlines:{fill:C.grid,width:0.5},...more});
const chartBase={chartFill:C.bg,plotAreaFill:C.bg,chartLine:{fill:'none',width:0},plotAreaLine:{fill:'none',width:0},titlePlacement:'none'};
const fmt=x=>Number(x).toFixed(2);
export async function addSlides({presentation,input}){
 const d=input.data;
 for(const i of input.indices){
  if(presentation.slides.items.length!==i)throw Error(`Expected ${i} existing slides, found ${presentation.slides.items.length}`);
  let s;
  switch(i){
   case 1:
    s=base(presentation,'Data and research questions',2);
    text(s,'207 samples from 22 origins',66,162,1144,65,38,C.teal,true);
    text(s,'One row represents one evaluated coffee sample.\n41 recorded columns include two repeated index columns.',66,248,1110,92,28);
    text(s,'Which recorded characteristics are associated with total quality?',66,365,1100,76,32,C.ink,true);
    text(s,'Do varieties differ in their sensory profiles beyond overall score?',66,468,1100,82,32,C.ink,true);
    foot(s,'Total Cup Points: mean 83.71, range 78.00–89.33. These samples do not establish population rankings.');break;
   case 2:
    s=base(presentation,'Data preparation and analysis samples',3);
    table(s,[['Field','Analysis decision'],['Altitude','Range midpoints; 1 missing and 4 unit-unverified values unavailable'],['Variety','19 missing or unknown labels unavailable for regression'],['Processing','Compare washed, natural and honey; 12 records outside these groups'],['Moisture','One zero value flagged as unresolved'] ],64,155,1152,333,[260,892],25);
    text(s,`207 samples in PCA     ${d.n_altitude} in altitude panels     ${d.n_model} in regression`,66,524,1144,62,30,C.teal,true);
    foot(s,'Exclusion reasons overlap. The original data and a record of every exclusion are retained.');break;
   case 3:{
    s=base(presentation,'Observed median scores vary by origin',4);
    const names=d.origins.map(x=>`${x.group.replace('Tanzania, United Republic Of','Tanzania').replace('United States (Hawaii)','Hawaii, US')} (n=${x.n})`);
    s.charts.add('bar',{...chartBase,position:{left:64,top:145,width:1145,height:455},categories:names,series:[{name:'Median score',values:d.origins.map(x=>x.median),fill:C.teal}],barOptions:{direction:'bar',grouping:'clustered',gapWidth:45},hasLegend:false,xAxis:axis('',{majorGridlines:null}),yAxis:axis('Median Total Cup Points',{min:0,max:100,majorUnit:20,numberFormatCode:'0'}),dataLabels:{showValue:true,position:'outEnd',numberFormatCode:'0.00',textStyle:{fontSize:17,fill:C.ink}}});
    foot(s,'Origins with n ≥ 5; 180 samples. Full distributions overlap in report Figure 1. Taiwan contributes 61 samples.');break;}
   case 4:
    s=base(presentation,'Altitude trends across processing methods',5);
    d.altitude_series.forEach((z,j)=>{
     text(s,`${z.name} (n=${z.n})`,64+j*392,146,374,42,28,z.color,true);
     s.charts.add('scatter',{...chartBase,position:{left:52+j*392,top:198,width:384,height:370},hasLegend:false,scatterOptions:{style:'marker'},series:[{name:z.name,xValues:z.x,values:z.y,line:{fill:'none',width:0},marker:{symbol:'circle',size:5,fill:z.color},trendlines:[{type:'linear',line:{fill:z.color,width:2}}]}],xAxis:axis('Reported altitude',{min:0,max:3200,majorUnit:1000}),yAxis:axis(j===0?'Total Cup Points':'',{min:78,max:90,majorUnit:4})});
    });foot(s,'All three trends slope upward. Unadjusted fits; confidence bands appear in report Figure 2.');break;
   case 5:
    s=base(presentation,'Adjusted regression',6);
    text(s,'Outcome: Total Cup Points',66,158,1140,60,35,C.teal,true);
    text(s,'Altitude + moisture + log(1 + physical defects)\n+ processing + variety + origin',66,245,1140,103,32);
    text(s,'172 complete cases; 19 coefficients including the intercept\nInfrequent origins and varieties pooled using n < 10\nPointwise 95% intervals use HC3 standard errors',66,380,1140,150,28);
    foot(s,'Sensory components are excluded as predictors of their own total. Altitude effects use 500 reported units.');break;
   case 6:
    s=base(presentation,'Adjusted associations with total quality',7);
    table(s,[['Comparison','Estimate','95% HC3 interval'],...d.coefficients.map(x=>[x.label,fmt(x.estimate),`${fmt(x.lower)} to ${fmt(x.upper)}`])],64,150,1152,375,[650,185,317],25);
    text(s,'Processing contrasts remain uncertain; neither interval establishes equivalence.',66,550,1140,65,27,C.teal,true);
    foot(s,'One model, n=172, including origin and other listed predictors. Exploratory associations, not causal effects.');break;
   case 7:
    s=base(presentation,'Relative sensory profiles',8);
    text(s,'Aroma, Flavor, Aftertaste, Acidity, Body and Balance',66,161,1140,80,31,C.teal,true);
    text(s,'1. Subtract each sample’s mean across six traits.\n2. Center each trait across samples.\n3. Apply PCA without variance scaling.',66,284,1130,180,32);
    text(s,'A positive relative score means “above this sample’s own average.”',66,505,1140,82,31,C.ink,true);
    foot(s,'All 207 samples have complete sensory scores. The zero-sum constraint leaves at most five nonzero PCs.');break;
   case 8:{
    s=base(presentation,'Sensory profiles overlap across varieties',9);
    const chosen=['Gesha','Caturra'];const series=chosen.map(g=>d.pca_series.find(x=>x.name===g));const rest=d.pca_series.filter(x=>!chosen.includes(x.name));series.unshift({name:'Other / unknown',x:rest.flatMap(x=>x.x),y:rest.flatMap(x=>x.y),color:'#B6B7B1'});
    s.charts.add('scatter',{...chartBase,position:{left:48,top:154,width:760,height:450},hasLegend:true,legend:{position:'bottom',textStyle:{typeface:'Arial',fontSize:18,fill:C.muted}},scatterOptions:{style:'marker'},series:series.map(z=>({name:z.name,xValues:z.x,values:z.y,line:{fill:'none',width:0},marker:{symbol:'circle',size:6,fill:z.color}})),xAxis:axis(`PC1 (${(100*d.pca_variance[0]).toFixed(1)}%)`,{min:-0.7,max:0.6,majorUnit:0.2,crossesAt:-0.5,tickLabelPosition:'low'}),yAxis:axis(`PC2 (${(100*d.pca_variance[1]).toFixed(1)}%)`,{min:-0.5,max:0.7,majorUnit:0.2,crossesAt:-0.7,tickLabelPosition:'low'})});
    text(s,'PCA loadings',842,158,360,44,27,C.teal,true);
    table(s,[['Trait','PC1','PC2'],...d.pca_loadings.map(z=>[z.trait,fmt(z.PC1),fmt(z.PC2)])],831,217,375,320,[165,105,105],21);
    foot(s,`The first two PCs capture ${(100*(d.pca_variance[0]+d.pca_variance[1])).toFixed(1)}% of relative-profile variation. Colors highlight recorded varieties, not clusters.`);break;}
   case 9:
    s=base(presentation,'Robustness and limits',10);
    text(s,'Sensitivity checks',66,158,1140,50,32,C.teal,true);
    text(s,'Remove altitude; separately omit the largest Cook’s-distance observation.\nDefect and Gesha associations retain their directions.\nProcessing contrasts remain uncertain.',66,234,1140,153,29);
    text(s,'Remaining limits',66,430,1140,48,32,C.teal,true);
    text(s,'Complete-case selection, unresolved units and shared farms\nNo causal identification or out-of-sample prediction validation',66,500,1140,106,29);
    foot(s,'The influential observation remains in the primary model. HC3 does not correct confounding or dependence.');break;
   case 10:
    s=base(presentation,'Conclusions and future directions',11);
    text(s,'Higher reported altitude and fewer physical defects\nare associated with higher evaluated quality.',66,161,1140,118,35,C.teal,true);
    text(s,'Gesha has a higher adjusted score than Caturra in this sample.\nRelative sensory profiles still overlap across varieties.',66,315,1140,108,29);
    text(s,'Next: verify altitude units, improve sampling balance,\nand collect reliable farm and evaluator identifiers.',66,464,1140,107,30,C.ink,true);
    foot(s,'Additional data could support nonlinear models and validation across farms. These are proposed extensions.');break;
   case 11:
    s=base(presentation,'Reproducing the project',12);
    text(s,'Git records the source and changes.\nDocker fixes the software environment.\nMake records computational dependencies.',66,157,1140,168,33);
    text(s,'docker build -t coffee-quality-final:1.1 .\ndocker run --rm --network none -v "$PWD:/project" \\\n  coffee-quality-final:1.1 make -B all check',66,373,1140,140,25,C.teal,true);
    foot(s,'A fresh build generates the report, four figures, analysis tables, local presentation and speaker guide.');break;
   case 12:{
    s=base(presentation,'Backup: sensitivity estimates',13);
    const values=[['Comparison','Primary (172)','No altitude (176)']];
    for(const z of d.coefficients){const q=d.sensitivity.find(x=>x.term===z.term&&x.model==='No altitude adjustment');const k=z.term==='log_defects'?Math.log(3):1;values.push([z.label,`${fmt(z.estimate)} [${fmt(z.lower)}, ${fmt(z.upper)}]`,q?`${fmt(k*q.estimate)} [${fmt(k*q.lower)}, ${fmt(k*q.upper)}]`:'Not included']);}
    table(s,values,64,162,1152,376,[570,291,291],23);
    foot(s,'Total-score point estimates [95% HC3 intervals]. Removing altitude changes both adjustment and the sample.');break;}
   case 13:
    s=base(presentation,'Backup: sources',14);
    text(s,'Data: fatihb, Coffee Quality Data (CQI May-2023), Kaggle\n\nPCA: R stats documentation, prcomp\n\nRobust intervals: sandwich documentation, vcovHC\n\nCourse requirements: Vincent Toups, Outer Planets project rubric',66,167,1140,400,29);
    foot(s,'The report contains full methods, source links and limitations. Speaker notes contain the URLs.');break;
   default:throw Error(`Unknown slide ${i}`);
  }
  let note=input.notes[i]||'';
  if(i===3)note=note.replace('This figure compares origins with at least five observations.', 'These bars summarize median scores for origins with at least five observations.');
  if(i===4)note=note.replace('The confidence bands describe uncertainty in the fitted mean, not a prediction interval for an individual coffee.', 'The full report also includes confidence bands for uncertainty in the fitted mean, not prediction intervals for individual coffees. This slide shows the observations and fitted lines.');
  s.speakerNotes.text=note+'\n\nSources: '+source+'\nhttps://stat.ethz.ch/R-manual/R-devel/library/stats/html/prcomp.html\nhttps://sandwich.r-forge.r-project.org/reference/vcovHC.html\nhttps://gitlab.com/vincent-toups/outer-planets/-/blob/main/project/rubric.md\nAll calculations: preserved raw CSV and R scripts in the coffee-quality project.';
 }
 return {slides:presentation.slides.items.length};
}
