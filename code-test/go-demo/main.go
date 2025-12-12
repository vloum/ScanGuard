package main

import "fmt"

// Go 测试代码 - 用于测试 ScanGuard 代码扫描功能
// 包含一些故意的代码质量问题用于测试

// User 用户结构
type User struct {
	ID    int
	Name  string
	Email string
}

// UserService 用户服务
type UserService struct {
	users map[int]User
}

// NewUserService 创建用户服务
func NewUserService() *UserService {
	return &UserService{
		users: make(map[int]User),
	}
}

// ComplexFunction 复杂函数 - 参数过多
// 用于测试 SONAR_GO_MAX_PARAMS 配置
func ComplexFunction(a, b, c, d, e, f, g, h, i, j int) int {
	// 故意的参数过多
	result := 0
	if a > 0 {
		if b > 0 {
			if c > 0 {
				if d > 0 {
					if e > 0 {
						if f > 0 {
							if g > 0 {
								if h > 0 {
									if i > 0 {
										if j > 0 {
											result = a + b + c + d + e + f + g + h + i + j
										} else {
											result = a + b + c + d + e + f + g + h + i
										}
									} else {
										result = a + b + c + d + e + f + g + h
									}
								} else {
									result = a + b + c + d + e + f + g
								}
							} else {
								result = a + b + c + d + e + f
							}
						} else {
							result = a + b + c + d + e
						}
					} else {
						result = a + b + c + d
					}
				} else {
					result = a + b + c
				}
			} else {
				result = a + b
			}
		} else {
			result = a
		}
	}
	return result
}

// CalculatePrice 计算价格 - 高认知复杂度
// 用于测试 SONAR_GO_COGNITIVE_COMPLEXITY
func CalculatePrice(productType string, quantity int, isVip bool, couponCode string) float64 {
	basePrice := 100.0
	discount := 0.0

	if productType == "electronics" {
		if quantity > 10 {
			if isVip {
				if couponCode != "" {
					discount = 0.3
				} else {
					discount = 0.25
				}
			} else {
				if couponCode != "" {
					discount = 0.2
				} else {
					discount = 0.15
				}
			}
		} else if quantity > 5 {
			if isVip {
				discount = 0.2
			} else {
				discount = 0.1
			}
		} else {
			if isVip {
				discount = 0.1
			}
		}
	} else if productType == "clothing" {
		if quantity > 10 {
			discount = 0.25
		} else if quantity > 5 {
			discount = 0.15
		}

		if isVip {
			discount += 0.05
		}
	} else if productType == "books" {
		if quantity > 20 {
			discount = 0.3
		} else if quantity > 10 {
			discount = 0.2
		} else if quantity > 5 {
			discount = 0.1
		}
	}

	return basePrice * float64(quantity) * (1 - discount)
}

// AddUser 添加用户
func (s *UserService) AddUser(userID int, name, email string) bool {
	if _, exists := s.users[userID]; !exists {
		s.users[userID] = User{
			ID:    userID,
			Name:  name,
			Email: email,
		}
		return true
	}
	return false
}

// GetUser 获取用户
func (s *UserService) GetUser(userID int) (User, bool) {
	user, exists := s.users[userID]
	return user, exists
}

// UpdateUser 更新用户
func (s *UserService) UpdateUser(userID int, name, email string) bool {
	if user, exists := s.users[userID]; exists {
		user.Name = name
		user.Email = email
		s.users[userID] = user
		return true
	}
	return false
}

func main() {
	fmt.Println("Go Demo - ScanGuard Test")

	// 测试复杂函数
	result := ComplexFunction(1, 2, 3, 4, 5, 6, 7, 8, 9, 10)
	fmt.Printf("Complex function result: %d\n", result)

	// 测试高认知复杂度
	price := CalculatePrice("electronics", 15, true, "SAVE20")
	fmt.Printf("Calculated price: %.2f\n", price)

	// 测试用户服务
	service := NewUserService()
	service.AddUser(1, "Alice", "alice@example.com")
	user, exists := service.GetUser(1)
	if exists {
		fmt.Printf("User: %s\n", user.Name)
	}
}

