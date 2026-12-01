from loguru import logger

EXAMPLE_ANSWER = 4277556
EXAMPLE_BONUS_ANSWER = 3263827


def is_number(val):
    try:
        int(val)
    except ValueError:
        return False
    else:
        return True


class Problem:
    def __init__(self, col_num):
        self.col_num = col_num
        self.values: list[int] = []
        self.operator: str | None = None

    def add_to_values(self, val: int):
        self.values.append(val)

    def __str__(self):
        return f"Column {self.col_num} - operator: [{self.operator}]; values: [{self.values}]"


def solve(input_data: str):
    rows = input_data.split("\n")
    problems: dict[int, Problem] = {}
    for row_num, row in enumerate(rows):
        cols = row.split()
        for col_num, col in enumerate(cols):
            if row_num == 0:
                problems[col_num] = Problem(col_num)
            if not is_number(col):
                problems[col_num].operator = col
            else:
                problems[col_num].add_to_values(int(col))
    total = 0
    for problem in problems.values():
        answer: int = 0
        match problem.operator:
            case "*":
                answer = 1
                for val in problem.values:
                    answer *= val
            case "+":
                answer = sum(problem.values)
            case _:
                logger.error("Not an operator")
                raise ValueError("Not an operator")

        total += answer

    return total


def bonus(input_data: str):
    return 0
