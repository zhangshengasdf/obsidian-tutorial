---
title: React 核心概念
tags:
  - 编程/前端
  - 框架
  - React
created: 2024-01-20
updated: 2024-03-18
aliases:
  - React 学习笔记
  - React 入门
---

# React 核心概念

## 概述

React 是 Facebook（Meta）开发的前端 UI 库，核心思想是**组件化**和**声明式编程**。

```
UI = f(state)
// 界面是状态的函数：给定状态，React 计算出 UI 应该长什么样
```

## 核心特性

### 1. 组件化

React 应用由**组件**组成，每个组件：
- 接收 `props`（输入）
- 管理 `state`（内部状态）
- 返回 JSX（UI 描述）

```jsx
// 函数组件
function Welcome({ name }) {
  return <h1>Hello, {name}!</h1>;
}

// 使用组件
<Welcome name="Alice" />
```

详见 [[组件化设计]]

### 2. JSX

JSX 是 JavaScript 的语法扩展，让你在 JS 中写 HTML：

```jsx
const element = (
  <div className="container">
    <h1>{title}</h1>
    <p>{description}</p>
    {items.map(item => (
      <Item key={item.id} {...item} />
    ))}
  </div>
);
```

### 3. Props 和 State

**Props**（属性）：父组件传递给子组件的数据，只读。

**State**（状态）：组件内部管理的数据，可变。

```jsx
function Counter({ initialCount }) {  // initialCount 是 props
  const [count, setCount] = useState(initialCount);  // count 是 state

  return (
    <div>
      <p>Count: {count}</p>
      <button onClick={() => setCount(count + 1)}>+1</button>
    </div>
  );
}
```

## Hooks

Hooks 是 React 16.8 引入的特性，让函数组件拥有状态和生命周期。

### useState

```jsx
const [state, setState] = useState(initialValue);
```

### useEffect

```jsx
useEffect(() => {
  // 副作用：数据获取、订阅、手动 DOM 操作
  fetchData();

  return () => {
    // 清理函数
    cleanup();
  };
}, [dependencies]);  // 依赖数组
```

### useContext

```jsx
const ThemeContext = createContext('light');

function App() {
  return (
    <ThemeContext.Provider value="dark">
      <Child />
    </ThemeContext.Provider>
  );
}

function Child() {
  const theme = useContext(ThemeContext);  // 'dark'
}
```

### 自定义 Hook

```jsx
function useFetch(url) {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    fetch(url)
      .then(res => res.json())
      .then(setData)
      .catch(setError)
      .finally(() => setLoading(false));
  }, [url]);

  return { data, loading, error };
}
```

## 虚拟 DOM

React 使用**虚拟 DOM** 优化性能：

```
1. 状态变化 → 创建新的虚拟 DOM 树
2. Diff 算法 → 比较新旧虚拟 DOM
3. 最小更新 → 只更新变化的真实 DOM
```

## 与其他技术的关系

### JavaScript 基础
React 基于 [[JavaScript 基础]]，特别是：
- [[闭包]] — Hooks 的实现依赖闭包
- [[Promise 与异步]] — 数据获取常用 async/await
- ES6+ 语法 — 箭头函数、解构、展开运算符

### TypeScript
推荐使用 [[TypeScript 入门]] 来写 React：

```tsx
interface UserCardProps {
  name: string;
  email: string;
  onClick?: () => void;
}

function UserCard({ name, email, onClick }: UserCardProps) {
  return (
    <div onClick={onClick}>
      <h2>{name}</h2>
      <p>{email}</p>
    </div>
  );
}
```

### 状态管理
大型应用需要状态管理方案：
- React Context — 内置方案
- Redux — 经典方案
- Zustand — 轻量方案
- Jotai — 原子化状态

## 学习路径

```
入门：
JSX → 组件 → Props/State → 事件处理 → 条件渲染/列表

进阶：
Hooks → 自定义 Hook → Context → 性能优化

高级：
Suspense → Server Components → 状态管理
```

## 常见面试题

1. **React 和 Vue 的区别？** — React 更灵活，Vue 更易上手
2. **虚拟 DOM 的作用？** — 减少直接 DOM 操作，提升性能
3. **Hooks 解决了什么问题？** — 复用状态逻辑，替代 class 组件
4. **useEffect 的依赖数组？** — 控制副作用的执行时机

## 参考资源

- [React 官方文档](https://react.dev)
- 《React 设计原理》
- [[我的技术书单]] 中的 React 相关书籍

---

> **笔记元信息**
> - 类型：主题笔记
> - 复杂度：中高
> - 前置知识：[[JavaScript 基础]]、[[ES6+ 新特性]]
> - 相关概念：[[闭包]]、[[Promise 与异步]]、[[组件化设计]]
