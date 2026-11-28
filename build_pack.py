import argparse,json,zipfile
from pathlib import Path
p=argparse.ArgumentParser(description="Package locally supplied authorized icons; does not download artwork")
p.add_argument("--icons",required=True,type=Path);p.add_argument("--output",required=True,type=Path);a=p.parse_args()
catalog=json.loads(Path(__file__).with_name("catalog.json").read_text(encoding="utf-8-sig"))
entries=[]
for item in catalog:
 source=a.icons/(item["Id"]+".png")
 if source.is_file():entries.append({"Id":item["Id"],"Name":item.get("Name",item["Id"]),"NameZh":item.get("NameZh",item["Id"]),"Aliases":item.get("Aliases",[]),"File":source.name})
if not entries:raise SystemExit("No matching local PNG files found. No files were downloaded.")
if len(entries)>512:raise SystemExit("Too many icons")
if sum((a.icons/e["File"]).stat().st_size for e in entries)>64*1024*1024:raise SystemExit("Pack exceeds 64MB")
with zipfile.ZipFile(a.output,"w",zipfile.ZIP_DEFLATED) as z:
 z.writestr("manifest.json",json.dumps({"SchemaVersion":1,"Id":"apple-local","Name":"Local application icons","Icons":entries},ensure_ascii=False))
 for entry in entries:z.write(a.icons/entry["File"],entry["File"])
print("Packaged",len(entries),"locally supplied icons; no images downloaded.")
