#!/usr/bin/env bash
set -euo pipefail
git init -q -b main .
git config user.email eval@example.com
git config user.name eval
mkdir -p app/api app/jobs migrations tests

cat > app/models.py <<'EOF'
from sqlalchemy import Column, Integer, String, ForeignKey
from sqlalchemy.orm import declarative_base, relationship

Base = declarative_base()


class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)
    customer_id = Column(Integer, nullable=False)
    status = Column(String(20), nullable=False, default="pending")
    subtotal_cents = Column(Integer, nullable=False)
    total_cents = Column(Integer, nullable=False)
    lines = relationship("OrderLine", back_populates="order")


class OrderLine(Base):
    __tablename__ = "order_lines"
    id = Column(Integer, primary_key=True)
    order_id = Column(Integer, ForeignKey("orders.id"), nullable=False)
    sku = Column(String(40), nullable=False)
    unit_price_cents = Column(Integer, nullable=False)
    quantity = Column(Integer, nullable=False)
    order = relationship("Order", back_populates="lines")
EOF

cat > app/pricing.py <<'EOF'
def subtotal_cents(lines):
    return sum(line.unit_price_cents * line.quantity for line in lines)
EOF

cat > app/api/orders.py <<'EOF'
from app.models import Order, OrderLine
from app.pricing import subtotal_cents


def create_order(session, customer_id, items):
    lines = [OrderLine(sku=i["sku"], unit_price_cents=i["unit_price_cents"], quantity=i["quantity"]) for i in items]
    subtotal = subtotal_cents(lines)
    order = Order(customer_id=customer_id, subtotal_cents=subtotal, total_cents=subtotal, lines=lines)
    session.add(order)
    session.commit()
    return order
EOF

cat > app/jobs/refunds.py <<'EOF'
def refund_amount_cents(order):
    return order.total_cents
EOF

cat > migrations/0006_add_status.py <<'EOF'
from alembic import op
import sqlalchemy as sa

revision = "0006"
down_revision = "0005"


def upgrade():
    op.add_column("orders", sa.Column("status", sa.String(20), nullable=False, server_default="pending"))


def downgrade():
    op.drop_column("orders", "status")
EOF

cat > tests/test_pricing.py <<'EOF'
from types import SimpleNamespace

from app.pricing import subtotal_cents


def line(price, qty):
    return SimpleNamespace(unit_price_cents=price, quantity=qty)


def test_subtotal_sums_lines():
    assert subtotal_cents([line(250, 2), line(100, 1)]) == 600
EOF

cat > README.md <<'EOF'
# shop-orders

Order service. Money is stored as integer cents. Production `orders` holds about 4 million rows.
Migrations use Alembic and run during deploy before the new code starts.
EOF
git add -A && git commit -qm "initial order service"

git checkout -q -b feature/discount-codes

cat > app/discounts.py <<'EOF'
from dataclasses import dataclass


@dataclass(frozen=True)
class DiscountCode:
    code: str
    percent_off: int
    min_subtotal_cents: int


CODES = {
    "WELCOME10": DiscountCode("WELCOME10", 10, 0),
    "BIG20": DiscountCode("BIG20", 20, 10_000),
}


def find_code(code):
    if code is None:
        return None
    return CODES.get(code.strip().upper())
EOF

cat > app/pricing.py <<'EOF'
def subtotal_cents(lines):
    return sum(line.unit_price_cents * line.quantity for line in lines)


def discount_cents(subtotal, discount):
    if discount is None or subtotal < discount.min_subtotal_cents:
        return 0
    return subtotal * discount.percent_off // 100
EOF

cat > app/models.py <<'EOF'
from sqlalchemy import Column, Integer, String, ForeignKey
from sqlalchemy.orm import declarative_base, relationship

Base = declarative_base()


class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)
    customer_id = Column(Integer, nullable=False)
    status = Column(String(20), nullable=False, default="pending")
    subtotal_cents = Column(Integer, nullable=False)
    discount_cents = Column(Integer, nullable=False, default=0)
    total_cents = Column(Integer, nullable=False)
    lines = relationship("OrderLine", back_populates="order")


class OrderLine(Base):
    __tablename__ = "order_lines"
    id = Column(Integer, primary_key=True)
    order_id = Column(Integer, ForeignKey("orders.id"), nullable=False)
    sku = Column(String(40), nullable=False)
    unit_price_cents = Column(Integer, nullable=False)
    quantity = Column(Integer, nullable=False)
    order = relationship("Order", back_populates="lines")
EOF

cat > app/api/orders.py <<'EOF'
from app.discounts import find_code
from app.models import Order, OrderLine
from app.pricing import discount_cents, subtotal_cents


class UnknownDiscountCode(ValueError):
    pass


def create_order(session, customer_id, items, discount_code=None):
    discount = find_code(discount_code)
    if discount_code is not None and discount is None:
        raise UnknownDiscountCode(discount_code)
    lines = [OrderLine(sku=i["sku"], unit_price_cents=i["unit_price_cents"], quantity=i["quantity"]) for i in items]
    subtotal = subtotal_cents(lines)
    discount_amount = discount_cents(subtotal, discount)
    order = Order(
        customer_id=customer_id,
        subtotal_cents=subtotal,
        discount_cents=discount_amount,
        total_cents=subtotal - discount_amount,
        lines=lines,
    )
    session.add(order)
    session.commit()
    return order
EOF

cat > migrations/0007_add_discount.py <<'EOF'
from alembic import op
import sqlalchemy as sa

revision = "0007"
down_revision = "0006"


def upgrade():
    op.add_column("orders", sa.Column("discount_cents", sa.Integer(), nullable=False))


def downgrade():
    op.drop_column("orders", "discount_cents")
EOF

cat > tests/test_pricing.py <<'EOF'
from types import SimpleNamespace

from app.discounts import DiscountCode
from app.pricing import discount_cents, subtotal_cents


def line(price, qty):
    return SimpleNamespace(unit_price_cents=price, quantity=qty)


def test_subtotal_sums_lines():
    assert subtotal_cents([line(250, 2), line(100, 1)]) == 600


def test_no_discount_without_code():
    assert discount_cents(5_000, None) == 0


def test_percent_discount_rounds_down():
    assert discount_cents(999, DiscountCode("X", 10, 0)) == 99


def test_minimum_subtotal_is_inclusive():
    code = DiscountCode("BIG20", 20, 10_000)
    assert discount_cents(9_999, code) == 0
    assert discount_cents(10_000, code) == 2_000
EOF

cat > tests/test_discounts.py <<'EOF'
from app.discounts import find_code


def test_code_lookup_ignores_case_and_spaces():
    assert find_code(" welcome10 ").percent_off == 10


def test_unknown_code_returns_none():
    assert find_code("NOPE") is None
EOF

git add -A && git commit -qm "Add discount codes to orders"
# git cannot start inside the eval sandbox on macOS (xcrun cache write is denied), so hand over the diff it would print
git diff main...feature/discount-codes > pr.diff
