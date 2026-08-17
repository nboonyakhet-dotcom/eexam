SET @shift_date = '2026-03-19';

SELECT 
    employee_id,
    shift,
    clock_in
FROM attendance
WHERE shift = 'Night'
  AND clock_in >= DATE_SUB(@shift_date, INTERVAL 5 MINUTE)
  AND clock_in <=  DATE_ADD(@shift_date, INTERVAL 8 HOUR)
  AND clock_in >  DATE_ADD(@shift_date, INTERVAL 5 MINUTE);