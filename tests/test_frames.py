import unittest
from rules.frames import frame,construct
from rules.program_design import design_utility

class FrameTests(unittest.TestCase):
    def test_bandit(self):
        u=[design_utility(n,5) for n in ("Deception","Sleaze","Browse","Attack-D")]
        f=frame("Agent",8,8,(4,4,5,3),8,4,20,u)
        self.assertEqual((f.core_mp,f.persona_remaining,f.frame_remaining),(640,0,0))
        self.assertEqual((f.reaction,f.initiative_dice,f.hacking_pool),(8,5,8))
        self.assertEqual((f.load_target,f.load_days),(5,50))
        self.assertEqual(f.total_mp,915)
    def test_dumb_pilot(self):
        with self.assertRaises(ValueError):
            frame("Dumb",4,4,(1,1,1,1),1,0,1)
    def test_smart_limit(self):
        with self.assertRaises(ValueError):
            frame("Smart",7,4,(0,0,0,0),1,0,0)
    def test_payload(self):
        with self.assertRaises(ValueError):
            frame("Dumb",4,4,(0,0,0,0),0,0,1,[design_utility("Browse",2)])
    def test_construct(self):
        c=construct(4,6,5,"Orange",[("Killer",4),("Probe",4)])
        self.assertEqual((c.core_mp,c.total_mp,c.payload_remaining,c.hacking_pool),(48,224,0,2))
