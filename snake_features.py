import numpy as np


def count_next_safe_moves(board):
    _, rows, cols = board.shape

    head_y, head_x = map(int, np.argwhere(board[0] > 0)[0])
    food_y, food_x = map(int, np.argwhere(board[2] > 0)[0])
    food = (food_x, food_y)

    # 身体通道的值越大，这一节越靠近蛇头。
    body_cells = sorted(
        np.argwhere(board[1] > 0),
        key=lambda cell: board[1, cell[0], cell[1]],
        reverse=True,
    )
    snake = [(head_x, head_y)] + [
        (int(x), int(y)) for y, x in body_cells
    ]

    dx = int(board[3, 0, 0])
    dy = int(board[4, 0, 0])

    def directions(dx, dy):
        return (dx, dy), (dy, -dx), (-dy, dx)

    def in_bounds(point):
        x, y = point
        return 0 <= x < cols and 0 <= y < rows

    result = []
    for move_x, move_y in directions(dx, dy):
        new_head = (head_x + move_x, head_y + move_y)

        if not in_bounds(new_head) or new_head in snake[:-1]:
            result.append("HIT")
            continue

        # 吃到食物保留旧尾巴，普通移动去掉旧尾巴。
        next_snake = [new_head] + (
            snake if new_head == food else snake[:-1]
        )

        if len(next_snake) == rows * cols:
            result.append("WIN")
            continue

        # 再往前走一步时，届时的尾格可以腾出来。
        blocked = set(next_snake[:-1])
        count = 0

        for next_dx, next_dy in directions(move_x, move_y):
            target = (new_head[0] + next_dx, new_head[1] + next_dy)
            if in_bounds(target) and target not in blocked:
                count += 1

        result.append(str(count))

    return result