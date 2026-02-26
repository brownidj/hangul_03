import tkinter as tk

from ui.layout import HangulLayout


def main() -> None:
    root = tk.Tk()
    HangulLayout().build(root)
    root.mainloop()


if __name__ == "__main__":
    main()
