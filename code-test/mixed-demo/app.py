"""
混合语言项目 - Python 部分
用于测试多语言项目的扫描配置
"""


def process_order(customer_id, product_id, quantity, price, discount_code):
    """处理订单"""
    total = quantity * price
    
    if discount_code == 'SAVE10':
        total *= 0.9
    elif discount_code == 'SAVE20':
        total *= 0.8
    elif discount_code == 'SAVE30':
        total *= 0.7
    
    return {
        'customer_id': customer_id,
        'product_id': product_id,
        'quantity': quantity,
        'total': total
    }


class OrderService:
    """订单服务"""
    
    def __init__(self):
        self.orders = []
    
    def create_order(self, customer_id, items):
        """创建订单"""
        order = {
            'customer_id': customer_id,
            'items': items,
            'status': 'pending'
        }
        self.orders.append(order)
        return order
    
    def get_orders(self, customer_id):
        """获取订单"""
        return [o for o in self.orders if o['customer_id'] == customer_id]


if __name__ == '__main__':
    print("Mixed Demo - Python Part")
    
    service = OrderService()
    order = service.create_order(1, [{'product_id': 101, 'quantity': 2}])
    print(f"Order created: {order}")

