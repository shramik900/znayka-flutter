#!/usr/bin/env python3
"""Generate the eleven original, self-contained GLB models used by Znayka."""
from pathlib import Path
import math
import trimesh
import numpy as np

ROOT = Path(__file__).resolve().parents[2] / "znayka_flutter" / "assets" / "models"
ROOT.mkdir(parents=True, exist_ok=True)

def paint(mesh, rgba):
    mesh.visual.face_colors = np.tile(np.array(rgba, dtype=np.uint8), (len(mesh.faces), 1))
    return mesh

def add(scene, mesh, name, color):
    scene.add_geometry(paint(mesh, color), node_name=name)

def box(s,n,size,pos,color):
    m=trimesh.creation.box(extents=size); m.apply_translation(pos); add(s,m,n,color)
def sphere(s,n,r,pos,color,sub=2):
    m=trimesh.creation.icosphere(subdivisions=sub,radius=r); m.apply_translation(pos); add(s,m,n,color)
def cylinder(s,n,r,h,pos,color,axis=(0,0,1)):
    m=trimesh.creation.cylinder(radius=r,height=h,sections=24)
    d=np.asarray(axis,dtype=float); d/=np.linalg.norm(d)
    t=trimesh.geometry.align_vectors([0,0,1],d)
    if t is not None: m.apply_transform(t)
    m.apply_translation(pos); add(s,m,n,color)
def rod(s,n,a,b,r,color):
    a=np.asarray(a,dtype=float); b=np.asarray(b,dtype=float); d=b-a
    cylinder(s,n,r,float(np.linalg.norm(d)),(a+b)/2,color,d)
def ring(s,n,major,minor,pos,color,axis=(0,0,1)):
    m=trimesh.creation.torus(major_radius=major,minor_radius=minor,major_sections=36,minor_sections=10)
    d=np.asarray(axis,dtype=float); d/=np.linalg.norm(d)
    t=trimesh.geometry.align_vectors([0,0,1],d)
    if t is not None: m.apply_transform(t)
    m.apply_translation(pos); add(s,m,n,color)
def export(name,fn):
    scene=trimesh.Scene(); fn(scene); data=scene.export(file_type="glb")
    (ROOT/(name+".glb")).write_bytes(data); print(name+".glb",len(data))
def heroes(s):
    b=(55,145,235,255); w=(235,247,255,255); g=(255,190,67,255); d=(24,61,112,255)
    box(s,"torso",(.9,.55,.95),(0,0,0),b); sphere(s,"head",.48,(0,0,.88),w,3)
    box(s,"visor",(.62,.08,.25),(0,.15,.9),d)
    for x in (-.16,.16): sphere(s,"eye",.075,(x,.205,.93),g)
    for x in (-.62,.62):
        rod(s,"arm",(x*.65,0,.25),(x,0,-.25),.14,b); sphere(s,"hand",.16,(x,0,-.32),g)
    for x in (-.25,.25):
        rod(s,"leg",(x*.8,0,-.48),(x,0,-.98),.15,d); box(s,"boot",(.35,.42,.18),(x,.04,-1.03),g)
    rod(s,"antenna",(0,0,1.3),(0,0,1.55),.035,d); sphere(s,"antenna_tip",.1,(0,0,1.58),g)
def chest(s):
    wood=(142,76,42,255); gold=(238,174,70,255)
    box(s,"base",(1.7,1.05,.8),(0,0,0),wood); box(s,"lid",(1.78,1.12,.25),(0,0,.53),gold)
    box(s,"top",(1.65,1,.2),(0,0,.7),wood)
    for x in (-.62,0,.62): box(s,"band",(.12,1.08,.88),(x,0,.1),gold)
    box(s,"lock",(.28,.12,.32),(0,-.58,.18),gold); sphere(s,"gem",.09,(0,-.66,.18),(80,190,255,255))
def flask(s):
    glass=(155,218,244,125); rim=(215,246,255,230); liquid=(45,174,235,235)
    sphere(s,"bulb",.58,(0,0,-.18),glass,3); cylinder(s,"neck",.22,.72,(0,0,.48),glass)
    ring(s,"lip",.23,.055,(0,0,.86),rim); sphere(s,"liquid",.46,(0,0,-.48),liquid,3)
    box(s,"label",(.52,.035,.28),(0,-.57,-.12),rim)
def atom(s):
    red=(239,83,91,255); gray=(150,170,190,255); blue=(62,171,255,255); orbit=(150,210,255,220)
    for i in range(8):
        a=i*math.tau/8; sphere(s,"nucleus",.2,(.28*math.cos(a),.28*math.sin(a),.15*math.sin(2*a)),red if i%2==0 else gray)
    for axis in ((1,0,0),(0,1,0),(.7,.7,.2)): ring(s,"orbit",.95,.025,(0,0,0),orbit,axis)
    for a in (0,math.pi/2,math.pi,3*math.pi/2): sphere(s,"electron",.105,(.95*math.cos(a),.95*math.sin(a),.12),blue)
def planet(s):
    sphere(s,"earth",.85,(0,0,0),(48,133,220,255),4)
    for p in ((.35,.1,.62),(-.48,-.18,.5),(.1,-.58,.48)): sphere(s,"continent",.28,p,(83,183,116,255))
    ring(s,"planet_ring",1.25,.09,(0,0,.05),(238,196,105,255),(.2,.9,.35))
def shapes(s):
    box(s,"cube",(.9,.9,.9),(-.95,0,0),(68,153,238,255))
    cylinder(s,"pyramid",.72,1.05,(.1,0,.1),(255,167,73,255))
    for i in range(5):
        a=i*math.tau/5; sphere(s,"star_point",.22,(1.05+.48*math.cos(a),.48*math.sin(a),.1),(255,205,72,255))
    sphere(s,"star_center",.34,(1.05,0,.1),(255,205,72,255))
def dna(s):
    for i in range(18):
        t=i*.42; z=-1.25+i*.15; a=(.52*math.cos(t),.52*math.sin(t),z); b=(-.52*math.cos(t),-.52*math.sin(t),z)
        sphere(s,"strand_blue",.09,a,(65,154,239,255)); sphere(s,"strand_red",.09,b,(239,105,129,255))
        if i%2==0: rod(s,"base_pair",a,b,.035,(244,205,104,255))
def castle(s):
    stone=(192,207,225,255); roof=(224,89,87,255)
    box(s,"keep",(1.5,.75,1.35),(0,0,0),stone)
    for x in (-.85,.85):
        for y in (-.42,.42):
            cylinder(s,"tower",.28,1.7,(x,y,.2),stone); cylinder(s,"roof",.36,.55,(x,y,1.32),roof)
    box(s,"gate",(.42,.08,.7),(0,-.39,-.3),(100,69,55,255)); box(s,"battlement",(1.8,.85,.18),(0,0,.78),stone)
def book(s):
    box(s,"left_pages",(.92,1.2,.12),(-.48,0,0),(255,248,220,255)); box(s,"right_pages",(.92,1.2,.12),(.48,0,0),(255,248,220,255))
    box(s,"left_cover",(.98,1.28,.12),(-.48,0,-.12),(36,87,157,255)); box(s,"right_cover",(.98,1.28,.12),(.48,0,-.12),(36,87,157,255))
    box(s,"spine",(.16,1.28,.2),(0,0,-.08),(237,188,82,255))
    for x in (-.48,.48):
        for z in (-.01,.02,.05): box(s,"page_line",(.68,.012,.008),(x,.1,z),(237,188,82,255))
def laptop(s):
    box(s,"base",(1.8,1.2,.12),(0,0,0),(177,194,211,255)); box(s,"keyboard",(1.48,.78,.025),(0,.05,.075),(48,62,82,255))
    for row in range(4):
        for col in range(8): box(s,"key",(.12,.1,.018),(-.62+col*.18,-.2+row*.17,.1),(229,238,247,255))
    box(s,"display_frame",(1.8,.12,1.15),(0,.55,.65),(48,62,82,255)); box(s,"display",(1.62,.035,.96),(0,.48,.66),(62,157,218,255))
def trophy(s):
    gold=(245,183,49,255); dark=(177,119,25,255)
    cylinder(s,"stem",.16,.75,(0,0,-.2),dark); cylinder(s,"base",.58,.18,(0,0,-.68),gold)
    cylinder(s,"cup",.55,.75,(0,0,.35),gold); ring(s,"rim",.55,.07,(0,0,.74),gold)
    ring(s,"left_handle",.38,.07,(-.56,0,.42),dark,(0,1,0)); ring(s,"right_handle",.38,.07,(.56,0,.42),dark,(0,1,0))
    sphere(s,"star",.16,(0,-.58,.35),(255,239,170,255))
for n,f in [("heroes",heroes),("chest",chest),("flask",flask),("atom",atom),("planet",planet),("shapes",shapes),("dna",dna),("castle",castle),("book",book),("laptop",laptop),("trophy",trophy)]:
    export(n,f)
