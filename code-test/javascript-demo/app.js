/**
 * JavaScript 测试代码 - 用于测试 ScanGuard 代码扫描功能
 * 包含一些故意的代码质量问题用于测试
 */

/**
 * 复杂函数 - 参数过多
 * 用于测试 SONAR_JS_MAX_PARAMS 配置
 */
function complexFunction(a, b, c, d, e, f, g, h, i) {
    // 故意的参数过多（超过建议的 7 个）
    let result = 0;
    if (a > 0) {
        if (b > 0) {
            if (c > 0) {
                if (d > 0) {
                    if (e > 0) {
                        if (f > 0) {
                            if (g > 0) {
                                if (h > 0) {
                                    if (i > 0) {
                                        result = a + b + c + d + e + f + g + h + i;
                                    } else {
                                        result = a + b + c + d + e + f + g + h;
                                    }
                                } else {
                                    result = a + b + c + d + e + f + g;
                                }
                            } else {
                                result = a + b + c + d + e + f;
                            }
                        } else {
                            result = a + b + c + d + e;
                        }
                    } else {
                        result = a + b + c + d;
                    }
                } else {
                    result = a + b + c;
                }
            } else {
                result = a + b;
            }
        } else {
            result = a;
        }
    }
    return result;
}

/**
 * 高认知复杂度函数
 * 用于测试 SONAR_JS_COGNITIVE_COMPLEXITY
 */
function calculateDiscount(price, customerType, quantity, isVip, hasCoupon, season) {
    let discount = 0;
    
    if (customerType === 'regular') {
        if (quantity > 10) {
            if (season === 'summer') {
                if (isVip) {
                    discount = 0.25;
                } else {
                    discount = 0.15;
                }
            } else if (season === 'winter') {
                if (isVip) {
                    discount = 0.3;
                } else {
                    discount = 0.2;
                }
            } else {
                discount = 0.1;
            }
        } else if (quantity > 5) {
            if (isVip) {
                discount = 0.15;
            } else {
                discount = 0.1;
            }
        } else {
            if (isVip) {
                discount = 0.05;
            }
        }
    } else if (customerType === 'premium') {
        if (quantity > 10) {
            discount = 0.3;
        } else if (quantity > 5) {
            discount = 0.2;
        } else {
            discount = 0.15;
        }
        
        if (isVip) {
            discount += 0.05;
        }
    } else if (customerType === 'vip') {
        discount = 0.4;
        
        if (quantity > 20) {
            discount = 0.5;
        }
    }
    
    if (hasCoupon) {
        discount += 0.1;
    }
    
    return price * (1 - Math.min(discount, 0.6));
}

/**
 * 用户服务类
 */
class UserService {
    constructor() {
        this.users = new Map();
    }
    
    addUser(userId, name, email) {
        if (!this.users.has(userId)) {
            this.users.set(userId, { name, email });
            return true;
        }
        return false;
    }
    
    getUser(userId) {
        return this.users.get(userId);
    }
    
    updateUser(userId, name, email) {
        if (this.users.has(userId)) {
            const user = this.users.get(userId);
            if (name) user.name = name;
            if (email) user.email = email;
            return true;
        }
        return false;
    }
    
    deleteUser(userId) {
        return this.users.delete(userId);
    }
}

/**
 * 数据处理函数 - 嵌套过深
 */
function processData(data) {
    const results = [];
    
    for (const item of data) {
        if (item && typeof item === 'object') {
            if (item.type === 'user') {
                if (item.active) {
                    if (item.age >= 18) {
                        if (item.country === 'USA') {
                            results.push({
                                id: item.id,
                                name: item.name,
                                status: 'eligible'
                            });
                        }
                    }
                }
            } else if (item.type === 'product') {
                if (item.inStock) {
                    if (item.price > 0) {
                        results.push({
                            id: item.id,
                            name: item.name,
                            price: item.price
                        });
                    }
                }
            }
        }
    }
    
    return results;
}

// 测试代码
if (typeof module !== 'undefined' && module.exports) {
    console.log('JavaScript Demo - ScanGuard Test');
    
    // 测试复杂函数
    const result = complexFunction(1, 2, 3, 4, 5, 6, 7, 8, 9);
    console.log('Complex function result:', result);
    
    // 测试高认知复杂度
    const price = calculateDiscount(100, 'regular', 15, true, true, 'summer');
    console.log('Calculated price:', price);
    
    // 测试用户服务
    const service = new UserService();
    service.addUser(1, 'Alice', 'alice@example.com');
    const user = service.getUser(1);
    console.log('User:', user);
    
    // 测试数据处理
    const testData = [
        { type: 'user', active: true, age: 25, country: 'USA', id: 1, name: 'Bob' },
        { type: 'product', inStock: true, price: 99.99, id: 101, name: 'Widget' }
    ];
    const processed = processData(testData);
    console.log('Processed data:', processed);
}

module.exports = {
    complexFunction,
    calculateDiscount,
    UserService,
    processData
};

