package com.example.demo;

import java.util.HashMap;
import java.util.Map;

/**
 * Java 测试代码 - 用于测试 ScanGuard 代码扫描功能
 * 包含一些故意的代码质量问题用于测试
 */
public class UserService {
    
    private Map<Integer, User> users = new HashMap<>();
    
    /**
     * 复杂方法 - 参数过多
     * 用于测试 SONAR_JAVA_MAX_PARAMS 配置
     */
    public String processUser(String name, String email, int age, String address, 
                             String phone, String city, String country, 
                             String zipCode, boolean isActive) {
        // 故意的参数过多
        return String.format("%s|%s|%d|%s|%s|%s|%s|%s|%b", 
            name, email, age, address, phone, city, country, zipCode, isActive);
    }
    
    /**
     * 高认知复杂度方法
     * 用于测试 SONAR_JAVA_COGNITIVE_COMPLEXITY
     */
    public double calculatePrice(String productType, int quantity, 
                                 boolean isVip, String couponCode) {
        double basePrice = 100.0;
        double discount = 0.0;
        
        if (productType.equals("electronics")) {
            if (quantity > 10) {
                if (isVip) {
                    if (couponCode != null && !couponCode.isEmpty()) {
                        discount = 0.3;
                    } else {
                        discount = 0.25;
                    }
                } else {
                    if (couponCode != null && !couponCode.isEmpty()) {
                        discount = 0.2;
                    } else {
                        discount = 0.15;
                    }
                }
            } else if (quantity > 5) {
                if (isVip) {
                    discount = 0.2;
                } else {
                    discount = 0.1;
                }
            } else {
                if (isVip) {
                    discount = 0.1;
                }
            }
        } else if (productType.equals("clothing")) {
            if (quantity > 10) {
                discount = 0.25;
            } else if (quantity > 5) {
                discount = 0.15;
            }
            
            if (isVip) {
                discount += 0.05;
            }
        } else if (productType.equals("books")) {
            if (quantity > 20) {
                discount = 0.3;
            } else if (quantity > 10) {
                discount = 0.2;
            } else if (quantity > 5) {
                discount = 0.1;
            }
        }
        
        return basePrice * quantity * (1 - discount);
    }
    
    /**
     * 添加用户
     */
    public boolean addUser(int userId, String name, String email) {
        if (!users.containsKey(userId)) {
            users.put(userId, new User(userId, name, email));
            return true;
        }
        return false;
    }
    
    /**
     * 获取用户
     */
    public User getUser(int userId) {
        return users.get(userId);
    }
    
    /**
     * 更新用户
     */
    public boolean updateUser(int userId, String name, String email) {
        if (users.containsKey(userId)) {
            User user = users.get(userId);
            user.setName(name);
            user.setEmail(email);
            return true;
        }
        return false;
    }
    
    /**
     * 用户类
     */
    static class User {
        private int id;
        private String name;
        private String email;
        
        public User(int id, String name, String email) {
            this.id = id;
            this.name = name;
            this.email = email;
        }
        
        public int getId() {
            return id;
        }
        
        public String getName() {
            return name;
        }
        
        public void setName(String name) {
            this.name = name;
        }
        
        public String getEmail() {
            return email;
        }
        
        public void setEmail(String email) {
            this.email = email;
        }
    }
    
    public static void main(String[] args) {
        System.out.println("Java Demo - ScanGuard Test");
        
        UserService service = new UserService();
        
        // 测试复杂方法
        String result = service.processUser(
            "Alice", "alice@example.com", 25, "123 Main St",
            "555-1234", "New York", "USA", "10001", true
        );
        System.out.println("Process user result: " + result);
        
        // 测试高认知复杂度
        double price = service.calculatePrice("electronics", 15, true, "SAVE20");
        System.out.println("Calculated price: " + price);
        
        // 测试用户服务
        service.addUser(1, "Bob", "bob@example.com");
        User user = service.getUser(1);
        System.out.println("User: " + user.getName());
    }
}

