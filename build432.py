from pathlib import Path
import maintain
p=Path("out/DunningUI_Season4_4.4.2.zip")
p.parent.mkdir(exist_ok=True)
maintain.buildzip(p)
