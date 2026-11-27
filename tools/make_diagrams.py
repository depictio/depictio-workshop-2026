# One-off generator: writes plain, hand-editable SVG layers into assets/diagrams/.
H='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" font-family="Inter, Helvetica, Arial, sans-serif" font-size="{fs}" font-weight="600" text-anchor="middle">\n'
ST={'in':('#F2F3F3','#B5BAB8','#3E3E3E'),'qc':('#FBC96B','#C97F00','#4A2E00'),'al':('#8FD1B0','#007B53','#00402B'),'out':('#007B53','#007B53','#FFFFFF'),
    'run':('#FEF4E2','#F49E17','#6B4300'),'keep':('#F2F3F3','#B5BAB8','#8A9391'),'drop':('#FBE7EC','#D41645','#D41645')}
def box(x,y,w,h,t,s,dash=False):
    f,st,c=ST[s]; d=' stroke-dasharray="7 5"' if dash else ''
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="10" fill="{f}" stroke="{st}" stroke-width="2.5"{d}/><text x="{x+w/2}" y="{y+h/2+8}" fill="{c}">{t}</text>\n'
def arrow(d,c='#707372'):
    return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="3"/>\n'
def tip(x,y,c='#707372'):
    return f'<path d="M{x-11} {y-7}L{x} {y}L{x-11} {y+7}z" fill="{c}"/>\n'
def write(name,body,w=760,h=470,fs=23):
    open('assets/diagrams/'+name+'.svg','w').write(H.format(w=w,h=h,fs=fs)+body+'</svg>\n')
def data(x,y,w,h,t,kind=None):
    f,st,c=ST[kind or 'in']
    return f'<path d="M{x} {y+8}a8 8 0 0 1 8-8h{w-34}l26 26v{h-34}a8 8 0 0 1-8 8h-{w-16}a8 8 0 0 1-8-8z" fill="{f}" stroke="{st}" stroke-width="2.5"/><text x="{x+w/2}" y="{y+h/2+8}" fill="{c}" font-weight="400">{t}</text>\n'
def head(x,t):
    return f'<text x="{x}" y="22" fill="#00402B" font-size="24" font-weight="800">{t}</text>\n'
Y={'A':60,'B':215,'C':370}; BH=60
def row(k,upto,kind=None):
    y=Y[k]; b=''
    cy=y+BH/2
    b+=data(10,y,130,BH,f'sample {k}',kind)
    if upto>=1:
        b+=arrow(f'M140 {cy}H192')+tip(202,cy)+box(204,y,110,BH,'qc',kind or 'qc')
    if upto>=2:
        b+=arrow(f'M314 {cy}H366')+tip(376,cy)+box(378,y,120,BH,'align',kind or 'al')
    return b
def tosum(k,c='#707372'):
    cy=Y[k]+BH/2
    return arrow(f'M498 {cy}C560 {cy} 540 245 592 245',c)
SUM=lambda s='out':box(604,200,146,70,'merge',s)
# What is a workflow: seven steps, built up in four layers
WY={'A':66,'B':166,'C':266}; WH=56
WX=[('qc',150,'qc'),('trim',276,'qc'),('align',402,'al'),('sort',528,'al')]
def wrow(k,a,b):
    y=WY[k]; cy=y+WH/2; s=''
    if a==0: s+=data(10,y,112,WH,f'sample {k}')
    for i in range(a,b):
        n,x,st=WX[i]; px=122 if i==0 else WX[i-1][1]+96
        s+=arrow(f'M{px} {cy}H{x-11}')+tip(x,cy)+box(x,y,96,WH,n,st)
    return s
def wmerge(k):
    cy=WY[k]+WH/2
    return arrow(f'M624 {cy}C664 {cy} 650 194 690 194')
ref=data(330,342,132,50,'reference')+arrow('M384 342V94')
def whead(i,x): return head(x,f'Step {i}')
write('dag-1',head(66,'Input')+whead(1,198)+whead(2,324)+wrow('A',0,2),1040,400,22)
write('dag-2',whead(3,450)+whead(4,576)+ref+wrow('A',2,4),1040,400,22)
write('dag-3',wrow('B',0,4)+wrow('C',0,4),1040,400,22)
fin=wmerge('A')+wmerge('B')+wmerge('C')+tip(700,194)+box(702,166,92,56,'merge','al')
fin+=arrow('M794 194H820')+tip(830,194)+box(832,166,84,56,'call','al')
fin+=arrow('M916 194H930')+tip(940,194)+box(942,166,90,56,'report','out')
fin+=f'<path d="M198 66V44H987V166" fill="none" stroke="#C97F00" stroke-width="2.5" stroke-dasharray="7 6"/>'+'<path d="M980 156L987 168L994 156z" fill="#C97F00"/>'
fin+='<text x="860" y="70" fill="#8A5A00" font-size="19" font-weight="600" text-anchor="middle">QC metrics</text>'
write('dag-4',whead(5,748)+whead(6,874)+whead(7,987)+fin,1040,400,22)
# Only what changed
base=row('A',2)+row('B',2)+row('C',2)+tosum('A')+tosum('B')+tosum('C')+tip(604,245)+SUM()
write('rerun-1',base)
write('rerun-2',data(10,Y['B'],130,BH,'sample B*','run'))
write('rerun-3',row('A',2,'keep')+row('C',2,'keep')+arrow('M140 245H192','#F49E17')+tip(202,245,'#F49E17')+box(204,215,110,BH,'qc','run')+arrow('M314 245H366','#F49E17')+tip(376,245,'#F49E17')+box(378,215,120,BH,'align','run')+tosum('A','#C9CFCD')+tosum('C','#C9CFCD')+arrow('M498 245H592','#F49E17')+tip(604,245,'#F49E17')+SUM('run'))
# Conditional execution
cy=[47,129,211,293,375]
SC=['0.92','0.12','0.87','0.31','0.78']
cells=''.join(data(10,y-27,120,54,f'cell {i+1}: {SC[i]}') for i,y in enumerate(cy))
cells+=''.join(arrow(f'M130 {y}C170 {y} 170 205 212 205') for y in cy)+tip(224,205)
cells+=box(226,150,170,110,'QC: score ≥ 0.5','qc')
S0='<g transform="translate(214 0)">'
pre=box(10,40,170,60,'images','in')+arrow('M95 100V138')+'<path d="M88 136L95 148L102 136z" fill="#707372"/>'+box(10,150,170,110,'classifier','al')+'<text x="95" y="292" fill="#00402B" font-size="19" font-weight="600">gives each cell</text><text x="95" y="316" fill="#00402B" font-size="19" font-weight="600">a probability</text>'
fan=''.join(arrow(f'M180 205C200 205 195 {y} 224 {y}') for y in cy)
cellsonly=''.join(data(10,y-27,120,54,f'cell {i+1}: {SC[i]}') for i,y in enumerate(cy))
write('adapt-0',pre+fan+S0+cellsonly+'</g>',994,430,22)
gate=''.join(arrow(f'M130 {y}C170 {y} 170 205 212 205') for y in cy)+tip(224,205)+box(226,150,170,110,'QC: score ≥ 0.5','qc')
write('adapt-1',S0+gate+'</g>',994,430,22)
keep=[0,2,4]; L=''
for i,y in enumerate(cy):
    if i in keep:
        L+=arrow(f'M396 205C440 205 430 {y} 470 {y}')+tip(482,y)+box(484,y-27,130,54,f'analyse {i+1}','al')
    else:
        L+=box(484,y-27,130,54,f'cell {i+1} ✗','drop',True)
write('adapt-2',S0+L+'</g>',994,430,22)
M=''.join(arrow(f'M614 {cy[i]}C660 {cy[i]} 650 205 684 205') for i in keep)+tip(694,205)+box(696,160,76,90,'merge','out').replace('font-size','font-size')
write('adapt-3',S0+M+'</g>',994,430,20)
