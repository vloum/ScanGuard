"""
Python 测试代码 - 用于测试 ScanGuard 代码扫描功能
包含一些故意的代码质量问题用于测试
"""


def complex_function(a, b, c, d, e, f, g, h):
    """
    故意的复杂函数 - 参数过多（超过建议的 8 个）
    用于测试 SONAR_PYTHON_MAX_PARAMS 配置
    """
    result = 0
    if a > 0:
        if b > 0:
            if c > 0:
                if d > 0:
                    if e > 0:
                        if f > 0:
                            if g > 0:
                                if h > 0:
                                    result = a + b + c + d + e + f + g + h
                                else:
                                    result = a + b + c + d + e + f + g
                            else:
                                result = a + b + c + d + e + f
                        else:
                            result = a + b + c + d + e
                    else:
                        result = a + b + c + d
                else:
                    result = a + b + c
            else:
                result = a + b
        else:
            result = a
    return result


def high_cognitive_complexity(data):
    """
    高认知复杂度函数 - 用于测试 SONAR_PYTHON_COGNITIVE_COMPLEXITY
    """
    total = 0
    for item in data:
        if isinstance(item, dict):
            if 'value' in item:
                if item['value'] > 0:
                    if item['value'] < 100:
                        total += item['value']
                    elif item['value'] < 1000:
                        total += item['value'] * 0.5
                    else:
                        total += item['value'] * 0.1
                else:
                    if 'default' in item:
                        total += item['default']
            elif 'amount' in item:
                if item['amount'] > 0:
                    total += item['amount']
        elif isinstance(item, (int, float)):
            if item > 0:
                total += item
    return total


class UserService:
    """用户服务类"""
    
    def __init__(self):
        self.users = {}
    
    def add_user(self, user_id, name, email):
        """添加用户"""
        if user_id not in self.users:
            self.users[user_id] = {
                'name': name,
                'email': email
            }
            return True
        return False
    
    def get_user(self, user_id):
        """获取用户"""
        return self.users.get(user_id)
    
    def update_user(self, user_id, name=None, email=None):
        """更新用户"""
        if user_id in self.users:
            if name:
                self.users[user_id]['name'] = name
            if email:
                self.users[user_id]['email'] = email
            return True
        return False


def calculate_discount(price, customer_type, quantity, is_vip, coupon_code):
    """
    计算折扣 - 中等复杂度
    """
    discount = 0
    
    if customer_type == 'regular':
        if quantity > 10:
            discount = 0.1
        elif quantity > 5:
            discount = 0.05
    elif customer_type == 'premium':
        if quantity > 10:
            discount = 0.2
        elif quantity > 5:
            discount = 0.15
        else:
            discount = 0.1
    
    if is_vip:
        discount += 0.05
    
    if coupon_code:
        discount += 0.1
    
    return price * (1 - min(discount, 0.5))


if __name__ == '__main__':
    # 测试代码
    print("Python Demo - ScanGuard Test")
    
    # 测试复杂函数
    result = complex_function(1, 2, 3, 4, 5, 6, 7, 8)
    print(f"Complex function result: {result}")
    
    # 测试高认知复杂度
    test_data = [
        {'value': 50},
        {'value': 150},
        {'amount': 30},
        100
    ]
    total = high_cognitive_complexity(test_data)
    print(f"High complexity result: {total}")
    
    # 测试用户服务
    service = UserService()
    service.add_user(1, 'Alice', 'alice@example.com')
    user = service.get_user(1)
    print(f"User: {user}")

