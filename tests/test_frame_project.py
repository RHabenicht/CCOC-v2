import unittest
from rules.frame_project import *
from rules.frames import frame,construct

class FrameProjectTests(unittest.TestCase):
    def test_dumb_core(self):
        f=frame("Dumb",4,4,(1,1,1,1),0,0,8,core_options=(("Optimization",None),("Squeeze",None)))
        self.assertEqual((f.core_mp,f.design_mp,f.upload_mp),(24,150,12))
        self.assertEqual(f.core_price,30000)
    def test_agent_core(self):
        f=frame("Agent",4,4,(1,1,1,1),1,0,4,core_options=(("Armor",None),))
        self.assertEqual((f.core_mp,f.design_mp,f.availability),(360,360,8))
        with self.assertRaises(ValueError):
            frame("Agent",4,4,(1,1,1,1),1,0,4,core_options=(("Trap",1),))
    def test_construct_options(self):
        c=construct(4,6,6,"Orange",[("Killer",4)],(("Optimization",None),))
        self.assertEqual((c.core_mp,c.total_mp,c.design_mp),(24,152,96))
    def test_roundtrip(self):
        p=FrameProject("Test","Smart",4,4,(1,1,1,1),1,0,5,
            parse_payload("Browse=4[Optimization]"),(("Squeeze",None),))
        self.assertEqual(loads(dumps(p)),p)
        self.assertEqual(parse_payload(format_payload(p.programs)),p.programs)
        self.assertEqual(p.calculate().payload_price,6400)
    def test_construct_payload_options(self):
        p=FrameProject("Test","IC construct",4,4,programs=(Payload("Killer",4,(("Armor",None),)),),host_security=4)
        with self.assertRaises(ValueError): p.calculate()
