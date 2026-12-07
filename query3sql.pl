% 导入ODBC库
:- use_module(library(odbc)).

% 建立数据库连接
setup_database_connection(Connection) :-
    odbc_connect('prolog_db', Connection, []).

% 查询所有以指定字母开头的单词
find_words_starting_with(Connection, Letter, Result) :-
    atomic_list_concat(['SELECT * FROM words WHERE word LIKE \'', Letter, '%\''], SQLQuery),
    writeln(SQLQuery),
    odbc_query(Connection, SQLQuery, Result).

% 查询以'a'和'b'开头的单词并计算时间
test_query_with_timing(Connection, AWords, BWords, Time) :-
    statistics(runtime, [Start|_]),                   % 开始计时
    find_words_starting_with(Connection, 'a', AWords), % 查询以'a'开头的单词
    find_words_starting_with(Connection, 'b', BWords), % 查询以'b'开头的单词
    statistics(runtime, [End|_]),                     % 结束计时
    Time is End - Start.                              % 计算运行时间

% 测试所有查询
test_all :-
    setup_database_connection(Connection),
    test_query_with_timing(Connection, AWords, BWords, Time),
    format('Words starting with A: ~w~n', [AWords]),
    format('Words starting with B: ~w~n', [BWords]),
    format('Query Time: ~d ms~n', [Time]).

