import tkinter as tk


class HangulLayout:
    """Builds the main Hangul UI layout on a Tk root."""

    def __init__(self, *, scale: float = 1.0, pad: int = 10, border: int = 2, gap: int = 8) -> None:
        self.scale = scale
        self.pad = pad
        self.border = border
        self.gap = gap

    def build(self, root: tk.Tk) -> None:
        root.title("Hangul_02")
        root.resizable(False, False)

        base_w = 1488
        base_h = 2266

        window_w = int(base_w * self.scale) + (self.pad * 2)
        window_h = int(base_h * self.scale) + (self.pad * 2)
        root.geometry(f"{window_w}x{window_h}")

        square_size = int(base_w * self.scale)

        # Align the square panel to the top, honoring padding.
        square_x = self.pad
        square_y = self.pad

        root.configure(bg="#ffffff")
        square = tk.Canvas(
            root,
            width=square_size,
            height=square_size,
            bg="#f2f2f2",
            highlightthickness=0,
        )
        square.place(x=square_x, y=square_y)

        title_height = 0

        inner_size = square_size - (self.pad * 2) - title_height
        available_height = inner_size - self.gap
        top_height = (available_height * 5) // 8
        bottom_height = available_height - top_height  # 3/8
        top_row_width = inner_size - self.gap
        leading_width = top_row_width // 2
        vowel_width = top_row_width - leading_width

        # Draw panels as rectangles to avoid border clipping.
        square.create_rectangle(
            0,
            0,
            square_size,
            square_size,
            fill="#f2f2f2",
            outline="#1a1a1a",
            width=self.border,
        )
        leading_x0 = self.pad
        leading_y0 = self.pad + title_height
        leading_x1 = leading_x0 + leading_width
        leading_y1 = leading_y0 + top_height
        vowel_x0 = leading_x1 + self.gap
        vowel_y0 = leading_y0
        vowel_x1 = vowel_x0 + vowel_width
        vowel_y1 = leading_y1
        bottom_x0 = self.pad
        bottom_y0 = leading_y1 + self.gap
        bottom_x1 = bottom_x0 + inner_size
        bottom_y1 = bottom_y0 + bottom_height

        square.create_rectangle(
            leading_x0,
            leading_y0,
            leading_x1,
            leading_y1,
            fill="#dce8f2",
            outline="#1a1a1a",
            width=self.border,
        )
        square.create_rectangle(
            vowel_x0,
            vowel_y0,
            vowel_x1,
            vowel_y1,
            fill="#e6f2dc",
            outline="#1a1a1a",
            width=self.border,
        )
        square.create_rectangle(
            bottom_x0,
            bottom_y0,
            bottom_x1,
            bottom_y1,
            fill="#f2e6dc",
            outline="#1a1a1a",
            width=self.border,
        )

        square.create_text(
            (leading_x0 + leading_x1) / 2,
            (leading_y0 + leading_y1) / 2,
            text="Leading Consonant",
            font=("Helvetica", 28, "bold"),
            fill="#1a1a1a",
        )
        square.create_text(
            (vowel_x0 + vowel_x1) / 2,
            (vowel_y0 + vowel_y1) / 2,
            text="Vowel",
            font=("Helvetica", 28, "bold"),
            fill="#1a1a1a",
        )
        square.create_text(
            (bottom_x0 + bottom_x1) / 2,
            (bottom_y0 + bottom_y1) / 2,
            text="Terminating Consonant",
            font=("Helvetica", 28, "bold"),
            fill="#1a1a1a",
        )
