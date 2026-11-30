#!/usr/bin/env python3
"""Decode RGI_CAPTURE lines from the K3663 bundle log, and build rgi-table.txt.

  rgi_decode.py show  rgi-capture.txt          -> each distinct array, plus a triple view
  rgi_decode.py table rgi-capture.txt > rgi-table.txt
      Annotate capture lines first by appending "type=<CarPlay maneuver type>"
      (ManeuverMapper: 1 left, 2 right, 3 straight, 4 U-turn, 6/7 roundabout, 8 off-ramp, 10-12 arrive).
      The first annotated array per type wins.
  rgi_decode.py test

ponytail: the triple view is the c-rgi hypothesis ([element, direction, attribute] per
ManeuverElement; element numbering = BAP MainElement, direction 0..255 = 360 deg, 0x40 left,
0xC0 right). It is a reading aid, not a decoder; the table only replays captured arrays.
"""
import re, sys

ELEMENT = {0: 'NoSymbol', 1: 'NoInfo', 2: 'DirToDest', 3: 'Arrived', 4: 'NearDest', 5: 'ArrivedOffroad',
           6: 'OffRoad', 7: 'OffMap', 8: 'NoRoute', 9: 'CalcRoute', 10: 'RecalcRoute', 11: 'FollowStreet',
           12: 'ChangeLane', 13: 'Turn', 14: 'TurnOnMainroad', 15: 'ExitRight', 16: 'ExitLeft',
           19: 'Fork2', 20: 'Fork3', 21: 'RoundaboutRight', 22: 'RoundaboutLeft', 25: 'UTurn',
           26: 'ExitRoundaboutRight', 27: 'ExitRoundaboutLeft'}
LINE = re.compile(r'RGI_CAPTURE .*?dist=(-?\d+) rgi=\[([-\d ]*)\](?:.*?type=(\d+))?')


def parse(lines):
    for l in lines:
        m = LINE.search(l)
        if m:
            yield int(m.group(1)), [int(x) for x in m.group(2).split()], (int(m.group(3)) if m.group(3) else None)


def when(l):
    # persistent log lines start with epoch ms + MMI local time (BAPBridge.persist)
    m = re.match(r'(\d{12,}) (.*?) (RGI_CAPTURE|CARPLAY)', l)
    return m.group(2) if m else ''


def triples(a):
    if not a or len(a) % 3:
        return None
    return ['%s(%d) dir=%d(%.0fdeg) attr=%d' % (ELEMENT.get(a[i], '?'), a[i], a[i + 1], (a[i + 1] & 0xff) * 360 / 256, a[i + 2])
            for i in range(0, len(a), 3)]


def table(rows):
    seen = {}
    for _, a, t in rows:
        if t is not None and a and t not in seen:
            seen[t] = a
    return ['%d %s' % (t, ' '.join(map(str, a))) for t, a in sorted(seen.items())]


def test():
    cap = ['x RGI_CAPTURE dist=300 rgi=[13 192 0] type=2', 'RGI_CAPTURE dist=120 rgi=[13 64 0 128 0 0]  type=1',
           'RGI_CAPTURE dist=90 rgi=[13 192 0 5] type=2', 'RGI_CAPTURE dist=-1 rgi=[]', 'noise']
    rows = list(parse(cap))
    assert len(rows) == 4 and rows[0] == (300, [13, 192, 0], 2) and rows[3] == (-1, [], None)
    assert triples([13, 192, 0])[0].startswith('Turn(13) dir=192(270deg)') and triples([1, 2]) is None
    assert table(rows) == ['1 13 64 0 128 0 0', '2 13 192 0'], table(rows)
    assert when('1792500000000 Tue Oct 20 18:01:02 CEST 2026 RGI_CAPTURE dist=1 rgi=[1]') == 'Tue Oct 20 18:01:02 CEST 2026'
    print('rgi_decode test PASS')


if __name__ == '__main__':
    cmd = sys.argv[1] if len(sys.argv) > 1 else 'test'
    if cmd == 'test':
        test()
    elif cmd == 'show':
        for l in open(sys.argv[2]):
            r = list(parse([l]))
            if not r:
                continue
            d, a, t = r[0]
            print('%s dist=%-6d len=%-3d %s%s' % (when(l), d, len(a), a, '' if t is None else '  type=%d' % t))
            for x in triples(a) or ['(length not divisible by 3: triple hypothesis does not fit)']:
                print('    ' + x)
    elif cmd == 'table':
        print('# <CarPlay maneuver type> <rgi shorts>  (from', sys.argv[2] + ')')
        print('\n'.join(table(parse(open(sys.argv[2])))))
