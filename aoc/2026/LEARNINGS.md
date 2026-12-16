## new things i didnt know

1. `day 3`: to find a rotated square in a grid: (indirectly a rhombus with equal sides)
- take 2 pts into consideration let say p1(x1, y1), p2(x2, y2)
- find: **dx = x2-x2, dy = y2-y1**
- now we dont know dont which pts are the ones we found out belong is there rhombus above us or below us.. where
- so we do explore diff things
- as its rotated square each side should be **perpedicular**
- so:
   1. bottom: x + -dy , y + dx
   2. top: x + dy, y + -dx

