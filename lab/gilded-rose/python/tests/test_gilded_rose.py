# -*- coding: utf-8 -*-
import unittest

from gilded_rose import Item, GildedRose


def _tick(name, sell_in, quality):
    """Roda 1 dia e devolve o item atualizado."""
    item = Item(name, sell_in, quality)
    GildedRose([item]).update_quality()
    return item


class CharacterizationTest(unittest.TestCase):
    """Trava o comportamento ATUAL (legado) antes de qualquer mudanca."""

    def test_item_normal_degrada_1(self):
        it = _tick("qualquer", 10, 20)
        self.assertEqual(9, it.sell_in)
        self.assertEqual(19, it.quality)

    def test_normal_degrada_2x_apos_validade(self):
        it = _tick("qualquer", 0, 20)
        self.assertEqual(18, it.quality)

    def test_qualidade_nunca_negativa(self):
        it = _tick("qualquer", 5, 0)
        self.assertEqual(0, it.quality)

    def test_aged_brie_melhora_com_tempo(self):
        it = _tick("Aged Brie", 5, 20)
        self.assertEqual(21, it.quality)

    def test_qualidade_nunca_passa_de_50(self):
        it = _tick("Aged Brie", 5, 50)
        self.assertEqual(50, it.quality)

    def test_sulfuras_nunca_muda(self):
        it = _tick("Sulfuras, Hand of Ragnaros", 0, 80)
        self.assertEqual(0, it.sell_in)
        self.assertEqual(80, it.quality)

    def test_backstage_sobe_2_faltando_10_dias(self):
        it = _tick("Backstage passes to a TAFKAL80ETC concert", 10, 20)
        self.assertEqual(22, it.quality)

    def test_backstage_sobe_3_faltando_5_dias(self):
        it = _tick("Backstage passes to a TAFKAL80ETC concert", 5, 20)
        self.assertEqual(23, it.quality)

    def test_backstage_zera_apos_concerto(self):
        it = _tick("Backstage passes to a TAFKAL80ETC concert", 0, 20)
        self.assertEqual(0, it.quality)


if __name__ == '__main__':
    unittest.main()
