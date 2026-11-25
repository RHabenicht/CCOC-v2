import unittest
from tempfile import TemporaryDirectory
from pathlib import Path
from rules.legacy_frames import records,convert_frame
from rules.legacy_groups import convert
from rules.project import Project,dumps,loads
from rules.stock import stock_config

FIXTURE=Path(__file__).resolve().parents[1]/"upstream"/"1.61"/"test.xml"
class LegacyFrameTests(unittest.TestCase):
    def test_actual_fixture(self):
        r=records(FIXTURE)
        self.assertEqual([x.kind for x in r],["Agent","IC construct"])
        with self.assertRaises(ValueError):convert_frame(FIXTURE,r[0].group,r[0].index,6,extra_dice=0)
        p,w=convert_frame(FIXTURE,r[1].group,r[1].index,6,host_security=6,host_color="Orange")
        self.assertEqual(p.calculate().total_mp,116)
        self.assertEqual(p.programs[0].name,"Ripper (Acid-rip)")
    def test_valid_frame(self):
        raw='<paydata><SRItems><program itemid="Agent" type="frame" Rating="4"><core Bod="2" Evasion="2" Masking="2" Sensor="2" Pilot="2"/><loaded-programs><program itemid="Browse" type="utility" Rating="4"><Optimization/></program></loaded-programs></program></SRItems></paydata>'
        with TemporaryDirectory() as d:
            p=Path(d)/"x.xml";p.write_text(raw)
            f,w=convert_frame(p,0,0,4,extra_dice=1)
            self.assertEqual(f.calculate().total_mp,168)
            self.assertTrue(any("Payload capacity" in s for s in w))
    def test_ic_metadata(self):
        r=convert(FIXTURE,[4])
        self.assertEqual(len(r.programs),1)
        p=r.programs[0]
        self.assertIn(("Effect.Description","AHHHHH"),p.details)
        self.assertIn(("Psychotropy.Type","Frenzy"),p.details)
        q=Project("Test",stock_config("CMT Portal"),(p,))
        self.assertEqual(loads(dumps(q)),q)
