/**
 * 混合语言项目 - JavaScript 部分
 * 用于测试多语言项目的扫描配置
 */

/**
 * 格式化价格
 */
function formatPrice(price, currency = 'USD') {
    const symbols = {
        'USD': '$',
        'EUR': '€',
        'GBP': '£',
        'CNY': '¥'
    };
    
    const symbol = symbols[currency] || '$';
    return `${symbol}${price.toFixed(2)}`;
}

/**
 * 验证邮箱
 */
function validateEmail(email) {
    const regex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return regex.test(email);
}

/**
 * 计算总价
 */
function calculateTotal(items) {
    let total = 0;
    
    for (const item of items) {
        if (item && item.price && item.quantity) {
            total += item.price * item.quantity;
        }
    }
    
    return total;
}

/**
 * 产品服务
 */
class ProductService {
    constructor() {
        this.products = new Map();
    }
    
    addProduct(id, name, price) {
        this.products.set(id, { id, name, price });
    }
    
    getProduct(id) {
        return this.products.get(id);
    }
    
    getAllProducts() {
        return Array.from(this.products.values());
    }
}

if (typeof module !== 'undefined' && module.exports) {
    console.log('Mixed Demo - JavaScript Part');
    
    const service = new ProductService();
    service.addProduct(1, 'Widget', 99.99);
    console.log('Product added:', service.getProduct(1));
}

module.exports = {
    formatPrice,
    validateEmail,
    calculateTotal,
    ProductService
};

