# KuZOOkA insert

A 3D-printable insert for the board game **KuZOOkA**, designed in plain OpenSCAD.
It is an unofficial fan project. No game artwork or rules are included.

Every animal gets its own push-button dispenser: press the button at the back and one wooden head comes out
at the front. The spring is printed too, there are no metal parts. Cards and tokens have covered trays, and a
lift frame holds everything in place, so the box can be stored upright.

![packed box](preview/packed.png)

## Parts

STLs are in `stl/`. Box inside: 288 x 192 x 66 mm.

| Part | Files | Print |
|---|---|---|
| 10 dispensers, 12 heads each | `<animal>_body`, `_slider`, `_lever`, `_cap` | 1 of each per animal |
| Card trays: play cards, bonus/level/difficulty cards, animal cards in two languages (unsleeved) | `cards_bottom`, `cards_top` | 1 each |
| Token tray: 15 small stars, 5 big stars, megaphone, round marker | `tokens_tray` | 1 |
| Tray covers | `cover_cards`, `cover_tokens` | 1 each |
| Lift frame, two halves | `frame_cards`, `frame_tokens` | 1 each |
| Round marker (a small zoo gate, black with white letters) | `round_marker_black`, `round_marker_white` | 1, both files together as one two-colour object |

Printed on a Bambu Lab P2S (256 x 256 mm plate) with 0.2 mm layers, no supports. Dispensers, trays, covers and frame are
PCTG, the round marker is PLA. Give the dispenser bodies a 5 mm outer brim; they are tall and narrow. Turn the covers by 90
degrees to fit one next to a frame half.

The complete insert fits the box. The seal, chameleon and parrot dispensers in their final version were still
printing when this was written; they use the same mechanism as the other seven.

## Fill a dispenser

Take off the lid and drop in the heads lined up with the opening, then put the lid back on. The openings in the
front show how full it is. Monkey heads go in either way round, the other animals only one way.

## Pack the box

1. Put both frame halves in the box, with the dispenser slots along the same long side.
2. Lay each dispenser on its back: **exit facing up**, button down, **lid end at the box wall**, exit end towards the trays.
   Lower the exit end first. About 4-5 mm stay free between the lid and the wall. If there is no gap, the foot is caught on
   the posts: slide it towards the trays until it drops in.
3. Put the covered trays in the two big sections.
4. Board on top, then the rulebooks. About 2 mm are left for a thin sheet of foam under the lid.

To take a dispenser out, press down on its lid end and the other end tips up.

## Rebuild

The measurements are at the top of each file; check them against your copy of the game.

| File | Parts (`-D 'part="..."'`) |
|---|---|
| `dispenser.scad` | `body`, `slider`, `lever`, `cap`, with `-D 'animal="lion"'` |
| `cards.scad` | `bottom`, `top` |
| `tokens.scad` | `tray` |
| `round_marker.scad` | `plate_black`, `plate_white` |
| `frame.scad` | `left` (cards), `right` (tokens), `cover_cards`, `cover_tokens` |

The `check*` parts look for collisions; the comment next to each says whether it must be empty.
The `all`, `packed` and `check` views of `frame.scad` need the assembled dispensers, which are not in the repo. From the repo root:

```
mkdir -p build/kuzooka/frame
for a in snake eagle parrot elephant seal chameleon monkey rhino sloth lion; do
  openscad -D 'part="rest"' -D "animal=\"$a\"" -o build/kuzooka/frame/${a}_rest.stl designs/kuzooka/dispenser.scad
done
```

`heads.scad` and `stars.scad` are outlines traced from a flatbed scan with `tools/trace_kuzooka_heads.py` and
`tools/trace_kuzooka_stars.py` (the scan itself is not included). `tools/weld_stl.py` cleans up exported STLs.

## License

[CC BY-NC-SA 4.0](../../LICENSE)
