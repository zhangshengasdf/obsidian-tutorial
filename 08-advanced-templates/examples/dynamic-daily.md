<%*
// =============================================================================
// 动态日记模板（Templater 语法）
// 文件: templates/daily.md
// 说明: 创建日记时自动填入日期、心情、天气，并生成任务区域
// =============================================================================

// 弹窗选择心情
let mood = await tp.system.suggester(
  ["😊 开心", "😐 一般", "😴 疲惫", "🔥 充满干劲", "😤 焦虑"],
  ["happy", "normal", "tired", "motivated", "anxious"]
);

// 弹窗选择天气
let weather = await tp.system.suggester(
  ["☀️ 晴", "☁️ 阴", "🌧️ 雨", "❄️ 雪", "🌈 彩虹"],
  ["sunny", "cloudy", "rainy", "snowy", "rainbow"]
);

// 弹窗选择能量等级
let energy = await tp.system.suggester(
  ["⚡ 高", "🔋 中", "🪫 低"],
  ["high", "medium", "low"]
);
%>
---
date: <% tp.date.now("YYYY-MM-DD") %>
day: <% tp.date.now("dddd") %>
mood: <% mood %>
weather: <% weather %>
energy: <% energy %>
created: <% tp.date.now("HH:mm") %>
tags:
  - daily
---

# 📅 <% tp.date.now("YYYY-MM-DD dddd") %> 日记

> **心情**: <% mood %> | **天气**: <% weather %> | **能量**: <% energy %>

---

## 📋 今日任务

<%*
// 根据能量等级生成不同数量的任务
let taskCount = energy === "high" ? 5 : energy === "medium" ? 3 : 2;
let taskLines = "";
for (let i = 0; i < taskCount; i++) {
  taskLines += "- [ ] \n";
}
%>
<% taskLines %>

## 📝 今日记录

### 🌅 上午

- 

### 🌤️ 下午

- 

### 🌙 晚上

- 

## 💡 今日灵感

> 

## 📖 今日阅读

- 书名: 
- 进度: 
- 笔记: 

## 🏃 今日运动

- 运动类型: 
- 时长: 
- 感受: 

## ✅ 完成情况

<%*
// 生成任务完成统计区域
let dayOfWeek = tp.date.now("d"); // 0=周日, 1=周一...
let isWeekend = (dayOfWeek === "0" || dayOfWeek === "6");
%>
<%* if (isWeekend) { %>
> 🎉 今天是周末，放松一下！
<%* } else { %>
- 完成任务: 
- 未完成: 
- 明日计划: 
<%* } %>

## 🌟 今日感恩

1. 
2. 
3. 

## 📊 今日评分

- 生产力: /10
- 心情: /10
- 健康: /10

---

<%*
// 根据星期几生成不同的结束语
let dayName = tp.date.now("dddd");
let endMsg = "";
switch(dayName) {
  case "Monday": endMsg = "新的一周，新的开始！💪"; break;
  case "Tuesday": endMsg = "周二加油，保持节奏！🚀"; break;
  case "Wednesday": endMsg = "周三了，坚持就是胜利！⭐"; break;
  case "Thursday": endMsg = "周四，快到周末了！🎯"; break;
  case "Friday": endMsg = "周五啦，明天就是周末！🎉"; break;
  case "Saturday": endMsg = "周六愉快，好好休息！🌿"; break;
  case "Sunday": endMsg = "周日，为新的一周做准备！📝"; break;
}
%>
> *<% endMsg %>*

---
*创建于 <% tp.date.now("HH:mm") %> | <% tp.user.greeting() %>！*

<% tp.file.cursor(1) %>
