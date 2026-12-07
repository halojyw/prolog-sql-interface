# Prolog–SQL 接口：查询效率对比与空值估算工具
 
通过 ODBC 将 **SWI-Prolog** 与 **MySQL** 连接的命令行项目。包含两部分：
 
1. **效率对比：** 比较"仅用 Prolog 事实"与"Prolog + MySQL"两种方式的查询耗时。
2. **薪资工具：** 识别薪资表中的空值，并按相同职位的平均薪资估算每个空值。
 
## 环境
 
Windows 10 · SWI-Prolog 9.0.4 · MySQL 8.0 · MySQL Connector/ODBC 8.4.0 · Python（pandas，用于数据清洗）
 
## 数据（未包含，请从 Kaggle 下载）
 
- [English Words CEFR Labelled](https://www.kaggle.com/datasets/nezahatkk/10-000-english-words-cerf-labelled)：清洗后保留 8,650 个不重复单词
- [SF City Employee Salaries](https://www.kaggle.com/datasets/kaggle/sf-salaries/code)：清洗后 148,620 行，随机将 100 个值设为 NULL 用于测试
 
## 配置
 
1. 安装 SWI-Prolog、MySQL 和 MySQL Connector/ODBC。
2. 创建数据库 `prolog_db`，将清洗后的 CSV 导入表 `words` 和 `salaries`。
3. 在 ODBC 数据源管理器（64 位）中添加名为 `prolog_db` 的系统 DSN，并点击"Test"确认连接成功。
4. 在 `odbc_connect` 中填入你自己的 MySQL 用户名和密码。
 
## 使用
 
```prolog
?- start.
1. Calculate Average Pay by Job Title
2. Find and Print Null Values in TotalPayBenefits
3. Exit
|: 1.
|: 'Police Officer 3'.
The average pay for Police Officer 3 is 167931.82.
```
 
选项 2 会打印每个空值的估算结果，不会写回数据库。
 
## 效率测试结果
 
| 查询 | 仅 Prolog | Prolog + MySQL |
|---|---|---|
| 600 个单词，找出缺失词 | 0.0024 秒 | 4.96 秒 |
| 600 个相同单词 | 0.0024 秒 | 6.38 秒 |
| 查找以 a、b 开头的单词 | 0.0051 秒 | 约 0 秒 |
 
前两个查询中仅用 Prolog 更快，按首字母前缀查找时 SQL 更快。数据集较小且每个查询只计时一次，结果仅反映趋势，不是严格的基准测试。
 
## 局限
 
数据集较小、单次计时、仅用均值填补、界面为纯文本。
 
