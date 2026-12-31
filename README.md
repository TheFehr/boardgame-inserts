# Boardgame inserts

3D-printable storage inserts for board games, designed in OpenSCAD, some of them with the
[Boardgame Insert Toolkit](https://github.com/dppdppd/The-Boardgame-Insert-Toolkit) (BIT).
Unofficial fan projects; no game artwork or rules are included.

**Try it live:** [thefehr.github.io/boardgame-inserts](https://thefehr.github.io/boardgame-inserts/)
(view the parts in 3D, see how to pack the box, download STLs)

## Layout

```
lib/                  the BIT library (shared)
docs/                 BIT quick references
designs/<game>/       one folder per game
  <game>.scad           the design, measurements at the top
  preview/              ready-made STLs, layout check, packing guide
```

## Designs

### homestead_hyperjump

`designs/homestead_hyperjump/`: 14 trays with sliding lids that fill the box in layers.
See [its README](designs/homestead_hyperjump/README.md) for the packing guide and print settings.

### kuzooka

`designs/kuzooka/`: a push-button dispenser per animal, covered card and token trays, and a frame that keeps it all in place when the box stands upright.
See [its README](designs/kuzooka/README.md) for the packing guide and print settings.

## License

[CC BY-NC-SA 4.0](LICENSE), same as the BIT library.
