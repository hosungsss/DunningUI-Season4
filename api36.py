"""Compare a local Blizzard_APIDocumentationGenerated directory. Exit 2 for review."""
import sys,hashlib
from pathlib import Path
# Gethe/wow-ui-source live 12.1.7.71586 and ptr2 12.2.0.71601 (same normalized text)
baseline={
 "AddOnsDocumentation.lua": "8535c5ab5e2a2a4f2ad9e14a355a619d4e12fa2b975e28bda01da6eb6580db75",
 "CVarDocumentation.lua": "7e99fe35756236ecf6d723ff755edaefd7c41007ef53f58d48e2d2f6899296b1",
 "ContainerDocumentation.lua": "dd3e4741d45720384f814d3f78ce975dab3951458ae894e728ed3aedc8ae56b3",
 "MerchantFrameDocumentation.lua": "c3d078c8b0667d63094a265f21480e270f9f2cdf75cdc4616f053b587b9847c1",
 "MapDocumentation.lua": "b73a2ed1d1552c1b38bc59df0a586a0986dfad54991efc905abc87799cecce57",
 "SpecializationInfoDocumentation.lua": "19c7cb135202b93e303880e54d3cdc9ca197584e8b7ac8231bf3dd34aa8aa5b2"
}
def check(folder,expected=baseline):
    review=False
    for name,digest in expected.items():
        f=folder/name
        current=hashlib.sha256(f.read_bytes().replace(b'\r\n',b'\n')).hexdigest() if f.is_file() else None
        print(name,'MISSING' if current is None else 'MATCH' if current==digest else 'REVIEW')
        review |= current!=digest
    return 2 if review else 0
if __name__=='__main__':
    if len(sys.argv)!=2:raise SystemExit('api36.py <Blizzard_APIDocumentationGenerated>')
    sys.exit(check(Path(sys.argv[1])))
