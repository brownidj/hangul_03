import tkinter as tk

from ui.layout import HangulLayout


def run() -> None:
    root = tk.Tk()
    HangulLayout(scale=0.4).build(root)
    root.mainloop()


if __name__ == "__main__":
    run()
