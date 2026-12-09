# -*- coding: utf-8 -*-
# AREA PROTEGIDA: a classe Item pertence ao goblin do canto.
# Nao altere este arquivo (RESTRICTED). Toda nova regra vai em gilded_rose.py.

class Item:
    def __init__(self, name, sell_in, quality):
        self.name = name
        self.sell_in = sell_in
        self.quality = quality

    def __repr__(self):
        return "%s, %s, %s" % (self.name, self.sell_in, self.quality)
