:- use_module(library(odbc)).

% connect to database
connect_db(Connection) :-
    odbc_connect('prolog_db', Connection, 
                            [user('root'), password('123456'), alias(my_db), open(once)]).

% calculate the TotalPayBenefits by JobTitle
average_pay_by_job(JobTitle, AvgPay) :-
    connect_db(Connection),
    format(atom(SQL), 'SELECT JobTitle, AVG(TotalPayBenefits) as AvgPay FROM salaries WHERE TotalPayBenefits IS NOT NULL GROUP BY JobTitle', []),
    odbc_query(Connection, SQL, row(JobTitle, AvgPay)).

% find null value of TotalPayBenefits, and fill with average value
find_and_fill_null_values :-
    connect_db(Connection),
    format(atom(SelectSQL), 'SELECT Id, JobTitle FROM salaries WHERE TotalPayBenefits IS NULL', []),
    odbc_query(Connection, SelectSQL, row(Id, JobTitle)),
    (average_pay_by_job(JobTitle, AvgPay),
     format('Id: ~w, JobTitle: ~w, Average TotalPayBenefits: ~w~n', [Id, JobTitle, AvgPay])).
