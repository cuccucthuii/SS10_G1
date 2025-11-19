CREATE TABLE employees (
                           id SERIAL PRIMARY KEY,
                           name VARCHAR(100) NOT NULL,
                           position VARCHAR(100) NOT NULL,
                           salary NUMERIC(12,2) NOT NULL
);
INSERT INTO employees (name, position, salary)
VALUES
    ('Nguyen Van A', 'Manager', 25000000),
    ('Tran Thi B', 'Sales Staff', 15000000),
    ('Le Van C', 'IT Support', 18000000),
    ('Pham Thi D', 'Accountant', 20000000),
    ('Hoang Minh E', 'HR Officer', 17000000);

CREATE TABLE employees_log (
       id SERIAL PRIMARY KEY,
       employee_id INT,
       operation VARCHAR(10),
       old_data JSONB,
       new_data JSONB,
       change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

create or replace function log_employee()
returns trigger
language plpgsql
as $$
    begin
        if (tg_op = 'INSERT') then
            insert into employees_log (employee_id, operation, old_data, new_data)
            values (new.id,'I',NULL,to_json(new));
        elsif (tg_op = 'UPDATE') then
            insert into employees_log (employee_id, operation, old_data, new_data)
            values (new.id,'U',to_json(old), to_json(new));
        elsif ( tg_op = 'DELETE') then
            insert into employees_log (employee_id, operation, old_data)
            values (new.id, 'D', to_json(old));
        end if;
        return null;
    end;
$$;

create trigger tg_log_employee AFTER INSERT or UPDATE  or DELETE ON employees
    for each row
    execute function log_employee();

INSERT INTO employees (name, position, salary)
VALUES
    ('Nguyen Van ABCEX', 'Manager', 25000000);

UPDATE employees
set name = 'PCK'
where id = 7;

delete FROM employees where id = 8;

select * from employees_log;

select * from employees;