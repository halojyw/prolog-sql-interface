:- use_module(library(odbc)).

% Main entry point
start :-
    writeln('Welcome to the Salary Database Manager!'),
    writeln('Please choose an option:'),
    writeln('1. Calculate Average Pay by Job Title'),
    writeln('2. Find and Fill Null Values in TotalPayBenefits'),
    writeln('3. Exit'),
    read_choice(Choice),
    execute_choice(Choice).

% Read user choice and handle invalid input
read_choice(Choice) :-
    read(Choice),
    (   integer(Choice), between(1, 3, Choice) 
    ->  true 
    ;   writeln('Invalid choice. Please enter a number between 1 and 3.'),
        read_choice(Choice)
    ).

% Execute the chosen option
execute_choice(1) :-
    writeln('Enter Job Title:'),
    read(JobTitle),
    calculate_avg_pay(JobTitle),
    start.

% connect to database
connect_db(Connection) :-
    odbc_connect('prolog_db', Connection, 
                            [user('root'), password('123456')]).

% calculate the TotalPayBenefits by JobTitle
calculate_avg_pay(JobTitle) :-
    connect_db(Connection),
    format(atom(SQL), 'SELECT AVG(TotalPayBenefits) as AvgPay FROM salaries WHERE JobTitle = \'~w\' AND TotalPayBenefits IS NOT NULL', [JobTitle]),
    odbc_query(Connection, SQL, row(AvgPay)),
    format('The average pay for ~w is ~w.~n', [JobTitle, AvgPay]),
    odbc_disconnect(Connection).

% find null value of TotalPayBenefits, and fill with average value
find_and_fill_null_values :-
    connect_db(Connection),
    findall(row(Id, JobTitle), 
            (format(atom(SelectSQL), 'SELECT Id, JobTitle FROM salaries WHERE TotalPayBenefits IS NULL', []),
             odbc_query(Connection, SelectSQL, row(Id, JobTitle))),
            Rows),
    fill_null_values(Connection, Rows),
    odbc_disconnect(Connection).

fill_null_values(_, []).

fill_null_values(Connection, [row(Id, JobTitle) | Rest]) :-
    average_pay_by_job(JobTitle, AvgPay),
    format('Filling null TotalPayBenefits for Id: ~w, JobTitle: ~w with Average: ~w~n', [Id, JobTitle, AvgPay]),
    format(atom(UpdateSQL), 'UPDATE salaries SET TotalPayBenefits = ~w WHERE Id = ~w', [AvgPay, Id]),
    odbc_query(Connection, UpdateSQL),
    fill_null_values(Connection, Rest).

% calculate the average TotalPayBenefits by JobTitle
average_pay_by_job(JobTitle, AvgPay) :-
    format(atom(SQL), 'SELECT AVG(TotalPayBenefits) as AvgPay FROM salaries WHERE JobTitle = \'~w\' AND TotalPayBenefits IS NOT NULL', [JobTitle]),
    connect_db(Connection),
    odbc_query(Connection, SQL, row(AvgPay)),
    odbc_disconnect(Connection).
