"""Run directly on a desktop-enabled Windows CI runner."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from app import App
from desktop_theme import GROUPS
from rules.hardware import Hardware

def main():
    app=App()
    errors=[]
    app.report_callback_exception=lambda kind,value,tb:errors.append(str(value))
    try:
        app.update()
        expected={section for _,sections in GROUPS for section in sections}
        assert len(app.tabs.tabs())==len(expected)
        assert set(app.workspace.buttons)==expected
        assert app.metrics["total"].get().startswith("¥")
        assert app.project().name=="Untitled"
        assert app.project().totals().active_used==0
        for size in ("1260x840","880x620"):
            app.geometry(size)
            for section,button in app.workspace.buttons.items():
                button.invoke()
                app.update()
                assert app.tabs.tab(app.tabs.select(),"text")==section
                assert app.workspace.pages[section].winfo_ismapped()
                assert app.workspace.heading.get()
                assert button.cget("style")=="ActiveNav.TButton"
                page=app.workspace.pages[section]
                assert page.canvas.winfo_width()>0
                assert page.canvas.winfo_height()>0
                assert page.canvas.cget("scrollregion")
        app.hardware.append(Hardware("radio",4))
        app.refresh_hardware()
        assert app.project().totals().hardware_cost==1560
        assert app.current_character().name=="Unnamed"
        from rules.deck_metadata import DeckMetadata
        app.metadata=DeckMetadata(2,'Example systems')
        app.calculate()
        assert app.project().metadata.icon_rating==2
        app.edit_metadata()
        app.update()
        for w in app.winfo_children():
            if w.winfo_class()=='Toplevel':w.destroy()
        assert not errors, errors
        assert not errors, errors
        print(f"Desktop layout passed: {len(expected)} sections at both window sizes; inventory and character checks passed.")
    finally:
        app.destroy()

if __name__=="__main__":
    main()
