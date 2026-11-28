import hashlib,json,struct,subprocess,tempfile,zlib,zipfile
from pathlib import Path
root=Path(__file__).resolve().parents[1]
def chunk(kind,data):
 return struct.pack(">I",len(data))+kind+data+struct.pack(">I",zlib.crc32(kind+data)&0xffffffff)
png=b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",struct.pack(">IIBBBBB",1,1,8,6,0,0,0))+chunk(b"IDAT",zlib.compress(b"\x00\x28\x50\x78\xff"))+chunk(b"IEND",b"")
with tempfile.TemporaryDirectory(prefix="nexa-icon-test-") as directory:
 base=Path(directory);icons=base/"icons";icons.mkdir();(icons/"test-original.png").write_bytes(png)
 catalog=base/"catalog.json";entry={"Id":"test-original","Name":"Original test pixel","NameZh":"Test","Category":"Apple","Aliases":["test.exe"],"Sha256":hashlib.sha256(png).hexdigest(),"Url":"https://invalid.example/no-network-needed","SourcePage":"https://example.invalid"}
 catalog.write_text(json.dumps([entry]),encoding="utf-8")
 args=["powershell.exe","-NoProfile","-File",str(root/"Download-Icons.ps1"),"-CatalogPath",str(catalog),"-LocalIconsDirectory",str(icons),"-OutputDirectory",str(base/"output")]
 result=subprocess.run(args,capture_output=True,text=True,timeout=30);assert result.returncode==0,result.stdout+result.stderr
 with zipfile.ZipFile(base/"output/NEXA-Apple-Icons.zip") as z:
  assert z.testzip() is None
  manifest=json.loads(z.read("manifest.json").decode("utf-8-sig"));assert manifest["SchemaVersion"]==1 and len(manifest["Icons"])==1
  assert z.read("test-original.png")==png
  assert "SOURCES.json" in z.namelist() and "NOTICE.txt" in z.namelist()
 entry["Id"]="../outside";catalog.write_text(json.dumps([entry]),encoding="utf-8")
 bad=args[:-1]+[str(base/"rejected-output")]
 result=subprocess.run(bad,capture_output=True,text=True,timeout=30);assert result.returncode!=0
 assert not (base/"rejected-output/NEXA-Apple-Icons.zip").exists()
print("PASS: offline ZIP, manifest, exact image, source notices and invalid path rejection; no network used.")
