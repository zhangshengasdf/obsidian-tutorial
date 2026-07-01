---
title: 闭包
tags:
  - 编程/JS
  - 概念
  - 面试高频
created: 2024-01-17
updated: 2024-03-15
aliases:
  - Closure
  - JavaScript 闭包
---

# 闭包

## 一句话定义

**闭包**是指函数能够访问其词法作用域中的变量，即使该函数在其作用域之外执行。

## 核心理解

```
闭包 = 函数 + 其引用的外部变量
```

JavaScript 中所有函数在创建时都会形成闭包（技术上），但通常我们说的"闭包"是指：
- 内部函数引用了外部函数的变量
- 外部函数已经执行完毕
- 内部函数仍然可以访问那些变量

## 经典示例

### 计数器

```javascript
function createCounter() {
  let count = 0;  // 外部变量

  return {
    increment: () => ++count,
    decrement: () => --count,
    getCount: () => count
  };
}

const counter = createCounter();
console.log(counter.increment()); // 1
console.log(counter.increment()); // 2
console.log(counter.decrement()); // 1
console.log(counter.getCount());  // 1

// count 变量被"封闭"在闭包中，外部无法直接访问
// console.log(count); // ReferenceError: count is not defined
```

### 函数工厂

```javascript
function createMultiplier(multiplier) {
  // multiplier 被闭包捕获
  return function(number) {
    return number * multiplier;
  };
}

const double = createMultiplier(2);
const triple = createMultiplier(3);

console.log(double(5));  // 10
console.log(triple(5));  // 15
```

### 数据封装

```javascript
function createPerson(name, age) {
  // 私有变量
  let _age = age;

  return {
    getName: () => name,
    getAge: () => _age,
    setAge: (newAge) => {
      if (newAge > 0 && newAge < 150) {
        _age = newAge;
      }
    }
  };
}

const person = createPerson('Alice', 25);
console.log(person.getName()); // 'Alice'
console.log(person.getAge());  // 25
person.setAge(26);
console.log(person.getAge());  // 26
```

## 常见陷阱

### 循环中的闭包

```javascript
// ❌ 错误：所有回调共享同一个 i
for (var i = 0; i < 5; i++) {
  setTimeout(() => console.log(i), 100);
}
// 输出：5, 5, 5, 5, 5

// ✅ 正确：用 let 创建块级作用域
for (let i = 0; i < 5; i++) {
  setTimeout(() => console.log(i), 100);
}
// 输出：0, 1, 2, 3, 4

// ✅ 正确：用 IIFE 创建闭包
for (var i = 0; i < 5; i++) {
  (function(j) {
    setTimeout(() => console.log(j), 100);
  })(i);
}
```

## 实际应用场景

### 1. 防抖（Debounce）

```javascript
function debounce(fn, delay) {
  let timer = null;
  return function(...args) {
    clearTimeout(timer);
    timer = setTimeout(() => fn.apply(this, args), delay);
  };
}

const handleSearch = debounce((query) => {
  console.log('搜索:', query);
}, 300);
```

### 2. 模块模式

```javascript
const Module = (function() {
  let privateVar = '私有';

  return {
    publicMethod() {
      return privateVar;
    }
  };
})();
```

### 3. React Hooks

[[React 核心概念]] 中的 Hooks 依赖闭包：

```javascript
function useState(initialValue) {
  let state = initialValue;
  function setState(newValue) {
    state = newValue;
    // 触发重新渲染...
  }
  return [state, setState];
}
```

## 与其他概念的关系

- [[作用域链]] — 闭包的底层机制是词法作用域链
- [[原型链]] — 闭包和原型链是 JS 面向对象的两个支柱
- [[Promise 与异步]] — 回调函数常形成闭包
- [[JavaScript 基础]] — 闭包是 JS 最重要的特性之一
- [[TypeScript 入门]] — TypeScript 中闭包的类型推断更清晰
- [[React 核心概念]] — Hooks 的实现依赖闭包
- [[组件化设计]] — 组件内部状态管理依赖闭包

## 面试常见问题

1. **什么是闭包？** — 函数 + 外部变量的组合
2. **闭包的应用场景？** — 数据封装、函数工厂、防抖节流、模块模式
3. **闭包的缺点？** — 可能导致内存泄漏（变量被引用无法回收）
4. **如何避免闭包陷阱？** — 用 `let` 替代 `var`，理解词法作用域

## 参考资料

- MDN: [闭包](https://developer.mozilla.org/zh-CN/docs/Web/JavaScript/Closures)
- 《JavaScript 高级程序设计》第 7 章
- 《你不知道的 JavaScript》上卷

---

> **笔记元信息**
> - 类型：概念笔记
> - 复杂度：中等
> - 前置知识：[[JavaScript 基础]]、作用域
> - 相关面试题：高频 ⭐⭐⭐
