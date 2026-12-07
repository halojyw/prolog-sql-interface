% read words from facts and stored in Words
read_words_from_facts(Words) :-
    findall(Word, word(Word), Words).

% check whether word in list of facts
word_in_facts(Word) :- word(Word).

% extract missing words in the database: if word is in the database, 
% keep the original results;
% if not in database, record as Missing.
% define the base case for recursive definition  
extract_missing_words([], []).
extract_missing_words([H|T], [H|Missing]) :-
    \+ word_in_facts(H),
    extract_missing_words(T, Missing).
extract_missing_words([H|T], Missing) :-
    word_in_facts(H),
    extract_missing_words(T, Missing).

% generate word list that contains Word with Count words
generate_word_list(Word, Count, List) :-
    length(List, Count),
    maplist(=(Word), List).

% calculate enquiry time of QueryGoal
time_query(QueryGoal, Time) :-
    get_time(T1),
    call(QueryGoal),
    get_time(T2),
    Time is T2 - T1.

% run all the predicate
run:-
    generate_word_list('tranquilize', 600, WordList),
    time_query(extract_missing_words(WordList, MissingWords), Time),
    format('Query Time: ~f ms~n', [Time]),
    format('Missing Words: ~w~n', [MissingWords]).


