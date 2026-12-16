create database if not exists atlas_fitness_center;

-- mysql 8.0+ recommended. run the entire script in one session.

-- stores each fitness center branch and its contact details.
create table branch (
    branch_id int primary key,
    branch_name varchar(100) not null,
    street varchar(100),
    city varchar(50),
    state varchar(50),
    pin_code varchar(10),
    contact_number varchar(15),
    opening_time time,
    closing_time time
) engine=innodb;

-- stores member profiles and the branch they belong to.
create table member (
    member_id int primary key,
    first_name varchar(50) not null,
    last_name varchar(50) not null,
    date_of_birth date,
    gender varchar(10),
    phone varchar(15),
    email varchar(100) unique,
    join_date date not null,
    branch_id int not null,
    constraint fk_member_branch
        foreign key (branch_id) references branch(branch_id)
) engine=innodb;

-- defines the available membership plans, prices, and access.
create table membership_plan (
    plan_id int primary key,
    plan_name varchar(50) not null,
    duration_months int not null check (duration_months > 0),
    price decimal(10,2) not null check (price >= 0),
    access_type varchar(50),
    class_access boolean
) engine=innodb;

-- links members to plans and records membership validity and status.
create table membership (
    membership_id int primary key,
    start_date date not null,
    end_date date not null,
    status varchar(20) check (status in ('Active', 'Expired', 'Paused', 'Cancelled')),
    discount decimal(5,2) not null default 0.00 check (discount >= 0),
    member_id int not null,
    plan_id int not null,
    constraint chk_membership_dates check (end_date >= start_date),
    constraint fk_membership_member
        foreign key (member_id) references member(member_id),
    constraint fk_membership_plan
        foreign key (plan_id) references membership_plan(plan_id)
) engine=innodb;

-- records payments made against memberships.
create table payment (
    payment_id int primary key,
    payment_date date not null,
    amount decimal(10,2) not null check (amount > 0),
    payment_method varchar(30),
    payment_status varchar(20),
    membership_id int not null,
    constraint fk_payment_membership
        foreign key (membership_id) references membership(membership_id)
) engine=innodb;

-- stores trainer details, qualifications, and assigned branch.
create table trainer (
    trainer_id int primary key,
    first_name varchar(50) not null,
    last_name varchar(50) not null,
    phone varchar(15),
    email varchar(100) unique,
    specialization varchar(100),
    certification varchar(100),
    status varchar(20) check (status in ('Active', 'On Leave', 'Inactive')),
    branch_id int not null,
    constraint fk_trainer_branch
        foreign key (branch_id) references branch(branch_id)
) engine=innodb;

-- stores the types of fitness classes offered.
create table `class` (
    class_id int primary key,
    class_name varchar(50) not null,
    duration int not null check (duration > 0),
    maximum_capacity int not null check (maximum_capacity > 0),
    difficulty_level varchar(20)
) engine=innodb;

-- schedules class sessions and assigns trainers and rooms.
create table class_session (
    session_id int primary key,
    session_date date not null,
    start_time time not null,
    end_time time not null,
    room varchar(30),
    status varchar(20),
    class_id int not null,
    trainer_id int not null,
    constraint chk_class_session_time check (end_time > start_time),
    constraint fk_class_session_class
        foreign key (class_id) references `class`(class_id),
    constraint fk_class_session_trainer
        foreign key (trainer_id) references trainer(trainer_id)
) engine=innodb;

-- records member bookings for scheduled class sessions.
create table class_booking (
    member_id int not null,
    session_id int not null,
    booking_date date not null,
    booking_status varchar(20),
    check_in_time time,
    primary key (member_id, session_id),
    constraint fk_booking_member
        foreign key (member_id) references member(member_id),
    constraint fk_booking_session
        foreign key (session_id) references class_session(session_id)
) engine=innodb;

-- records individual training sessions between members and trainers.
create table training_session (
    training_session_id int primary key,
    session_date date not null,
    start_time time not null,
    end_time time not null,
    fee decimal(10,2) not null check (fee >= 0),
    status varchar(20),
    member_id int not null,
    trainer_id int not null,
    constraint chk_training_session_time check (end_time > start_time),
    constraint fk_training_member
        foreign key (member_id) references member(member_id),
    constraint fk_training_trainer
        foreign key (trainer_id) references trainer(trainer_id)
) engine=innodb;

-- stores equipment details and the branch where each item is located.
create table equipment (
    equipment_id int primary key,
    equipment_name varchar(100) not null,
    equipment_type varchar(50),
    purchase_date date,
    `condition` varchar(30),
    status varchar(20),
    branch_id int not null,
    constraint fk_equipment_branch
        foreign key (branch_id) references branch(branch_id)
) engine=innodb;

-- records maintenance history and service costs for equipment.
create table maintenance_record (
    equipment_id int not null,
    maintenance_no int not null,
    maintenance_date date not null,
    description text,
    cost decimal(10,2) check (cost >= 0),
    next_service_date date,
    primary key (equipment_id, maintenance_no),
    constraint fk_maintenance_equipment
        foreign key (equipment_id) references equipment(equipment_id)
        on delete cascade
) engine=innodb;

-- sample records used to demonstrate the database.
insert into branch values
(1, 'Atlas Rajpura', 'NH-64', 'Rajpura', 'Punjab', '140401',
 '01762-000001', '06:00:00', '22:00:00');

insert into member values
(101, 'Aman', 'Sharma', '2005-04-12', 'Male', '9876500001',
 'aman@example.com', '2026-01-10', 1);

insert into membership_plan values
(201, 'Standard', 3, 4500.00, 'Gym Floor', true);

insert into trainer values
(301, 'Karan', 'Singh', '9876500011', 'karan@example.com',
 'Strength Training', 'Certified Trainer', 'Active', 1);

insert into `class` values
(401, 'Yoga', 60, 20, 'Beginner');

insert into membership values
(501, curdate(), date_add(curdate(), interval 3 month), 'Active', 0.00, 101, 201);

insert into payment values
(601, curdate(), 4500.00, 'UPI', 'Paid', 501);

insert into class_session values
(701, date_add(curdate(), interval 1 day), '07:00:00', '08:00:00', 'Studio A', 'Scheduled', 401, 301);

-- class booking is created later by book_class_session().
-- this avoids inserting the same (member_id, session_id) twice.

insert into training_session values
(801, date_add(curdate(), interval 2 day), '09:00:00', '10:00:00', 700.00, 'Scheduled', 101, 301);

insert into equipment values
(901, 'Treadmill A', 'Cardio', '2025-06-10', 'Good', 'Available', 1);

insert into maintenance_record values
(901, 1, '2026-01-15', 'Belt inspection', 500.00, '2026-07-15');

-- basic checks and example reports.
show tables;

describe member;

show create table class_booking;

show create table maintenance_record;

select m.member_id, m.first_name, b.branch_name
from member m
join branch b on m.branch_id = b.branch_id;

select m.first_name, p.plan_name, pay.amount, pay.payment_status
from membership ms
join member m on ms.member_id = m.member_id
join membership_plan p on ms.plan_id = p.plan_id
join payment pay on pay.membership_id = ms.membership_id;

select m.first_name, c.class_name, t.first_name as trainer
from class_booking cb
join member m on cb.member_id = m.member_id
join class_session cs on cb.session_id = cs.session_id
join `class` c on cs.class_id = c.class_id
join trainer t on cs.trainer_id = t.trainer_id;

select e.equipment_name, mr.maintenance_date, mr.cost
from equipment e
join maintenance_record mr on e.equipment_id = mr.equipment_id;



drop procedure if exists cursor_membership_status_report;
delimiter $$

-- reports active memberships as valid, expiring soon, or expired.
create procedure cursor_membership_status_report()
begin
    declare v_done int default 0;
    declare v_membership_id int;
    declare v_member_id int;
    declare v_end_date date;
    declare v_status varchar(20);
    declare v_result varchar(30);

    declare membership_cursor cursor for
        select membership_id, member_id, end_date, status
        from membership
        where status = 'Active'
        order by end_date;

    declare continue handler for not found
        set v_done = 1;

    declare exit handler for sqlexception
    begin
        drop temporary table if exists tmp_membership_status;
        resignal;
    end;

    drop temporary table if exists tmp_membership_status;

    create temporary table tmp_membership_status (
        membership_id int,
        member_id int,
        end_date date,
        membership_status varchar(30)
    );

    open membership_cursor;

    membership_loop: loop
        fetch membership_cursor
        into v_membership_id, v_member_id, v_end_date, v_status;

        if v_done = 1 then
            leave membership_loop;
        end if;

        if v_end_date < curdate() then
            set v_result = 'Expired';
        elseif v_end_date <= date_add(curdate(), interval 30 day) then
            set v_result = 'Expiring Soon';
        else
            set v_result = 'Valid';
        end if;

        insert into tmp_membership_status
        values (v_membership_id, v_member_id, v_end_date, v_result);
    end loop;

    close membership_cursor;

    select membership_id, member_id, end_date, membership_status
    from tmp_membership_status
    order by end_date;

    drop temporary table tmp_membership_status;
end$$

delimiter ;


drop procedure if exists cursor_equipment_maintenance_cost;
delimiter $$

-- calculates the total maintenance cost for each equipment item.
create procedure cursor_equipment_maintenance_cost()
begin
    declare v_done int default 0;
    declare v_equipment_id int;
    declare v_equipment_name varchar(100);
    declare v_total_cost decimal(10,2);

    declare equipment_cursor cursor for
        select equipment_id, equipment_name
        from equipment
        order by equipment_id;

    declare continue handler for not found
        set v_done = 1;

    declare exit handler for sqlexception
    begin
        drop temporary table if exists tmp_equipment_cost;
        resignal;
    end;

    drop temporary table if exists tmp_equipment_cost;

    create temporary table tmp_equipment_cost (
        equipment_id int,
        equipment_name varchar(100),
        total_maintenance_cost decimal(12,2)
    );

    open equipment_cursor;

    equipment_loop: loop
        fetch equipment_cursor
        into v_equipment_id, v_equipment_name;

        if v_done = 1 then
            leave equipment_loop;
        end if;

        select coalesce(sum(cost), 0.00)
        into v_total_cost
        from maintenance_record
        where equipment_id = v_equipment_id;

        insert into tmp_equipment_cost
        values (v_equipment_id, v_equipment_name, v_total_cost);
    end loop;

    close equipment_cursor;

    select equipment_id, equipment_name, total_maintenance_cost
    from tmp_equipment_cost
    order by total_maintenance_cost desc;

    drop temporary table tmp_equipment_cost;
end$$

delimiter ;


drop procedure if exists add_membership_payment;
delimiter $$

-- validates and records a payment within a transaction.
create procedure add_membership_payment(
    in p_payment_id int,
    in p_membership_id int,
    in p_amount decimal(10,2),
    in p_payment_method varchar(30),
    in p_payment_status varchar(20)
)
begin
    declare v_membership_count int default 0;

    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;

    start transaction;

    if p_payment_id is null or p_membership_id is null then
        signal sqlstate '45000'
            set message_text = 'Payment ID and Membership ID are required';
    end if;

    if p_amount is null or p_amount <= 0 then
        signal sqlstate '45000'
            set message_text = 'Payment amount must be greater than zero';
    end if;

    select count(*)
    into v_membership_count
    from membership
    where membership_id = p_membership_id;

    if v_membership_count = 0 then
        signal sqlstate '45000'
            set message_text = 'Membership does not exist';
    end if;

    insert into payment (
        payment_id,
        payment_date,
        amount,
        payment_method,
        payment_status,
        membership_id
    )
    values (
        p_payment_id,
        curdate(),
        p_amount,
        p_payment_method,
        p_payment_status,
        p_membership_id
    );

    commit;
end$$

delimiter ;



drop procedure if exists book_class_session;
delimiter $$

-- checks eligibility and capacity before booking a class session.
create procedure book_class_session(
    in p_member_id int,
    in p_session_id int,
    in p_booking_date date
)
begin
    declare v_count int default 0;
    declare v_capacity int default 0;
    declare v_booked int default 0;

    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;

    start transaction;

    select count(*)
    into v_count
    from member
    where member_id = p_member_id;

    if v_count = 0 then
        signal sqlstate '45000'
            set message_text = 'Member does not exist';
    end if;

    select count(*)
    into v_count
    from class_session
    where session_id = p_session_id
      and session_date >= curdate()
      and status = 'Scheduled';

    if v_count = 0 then
        signal sqlstate '45000'
            set message_text = 'Class session does not exist or is not available';
    end if;

    select count(*)
    into v_count
    from membership
    where member_id = p_member_id
      and status = 'Active'
      and start_date <= curdate()
      and end_date >= curdate();

    if v_count = 0 then
        signal sqlstate '45000'
            set message_text = 'Member does not have a currently valid membership';
    end if;

    select c.maximum_capacity
    into v_capacity
    from class_session cs
    join `class` c on c.class_id = cs.class_id
    where cs.session_id = p_session_id;

    select count(*)
    into v_booked
    from class_booking
    where session_id = p_session_id
      and booking_status <> 'Cancelled';

    if v_booked >= v_capacity then
        signal sqlstate '45000'
            set message_text = 'Class session is full';
    end if;

    insert into class_booking (
        member_id,
        session_id,
        booking_date,
        booking_status,
        check_in_time
    )
    values (
        p_member_id,
        p_session_id,
        coalesce(p_booking_date, curdate()),
        'Booked',
        null
    );

    commit;
end$$

delimiter ;



drop function if exists fn_total_payments;
delimiter $$

-- returns the total of paid payments for a membership.
create function fn_total_payments(p_membership_id int)
returns decimal(12,2)
not deterministic
reads sql data
begin
    declare v_exists int default 0;
    declare v_total decimal(12,2) default 0.00;

    if p_membership_id is null then
        signal sqlstate '45000'
            set message_text = 'Membership ID cannot be NULL';
    end if;

    select count(*)
    into v_exists
    from membership
    where membership_id = p_membership_id;

    if v_exists = 0 then
        signal sqlstate '45000'
            set message_text = 'Membership does not exist';
    end if;

    select coalesce(sum(amount), 0.00)
    into v_total
    from payment
    where membership_id = p_membership_id
      and payment_status = 'Paid';

    return v_total;
end$$

delimiter ;



drop function if exists fn_equipment_maintenance_cost;
delimiter $$

-- returns the total maintenance cost for one equipment item.
create function fn_equipment_maintenance_cost(p_equipment_id int)
returns decimal(12,2)
not deterministic
reads sql data
begin
    declare v_exists int default 0;
    declare v_total decimal(12,2) default 0.00;

    if p_equipment_id is null then
        signal sqlstate '45000'
            set message_text = 'Equipment ID cannot be NULL';
    end if;

    select count(*)
    into v_exists
    from equipment
    where equipment_id = p_equipment_id;

    if v_exists = 0 then
        signal sqlstate '45000'
            set message_text = 'Equipment does not exist';
    end if;

    select coalesce(sum(cost), 0.00)
    into v_total
    from maintenance_record
    where equipment_id = p_equipment_id;

    return v_total;
end$$

delimiter ;



drop trigger if exists trg_validate_class_booking;
delimiter $$

-- validates membership and session eligibility before a class booking.
create trigger trg_validate_class_booking
before insert on class_booking
for each row
begin
    declare v_valid_membership int default 0;
    declare v_session_count int default 0;

    select count(*)
    into v_valid_membership
    from membership
    where member_id = new.member_id
      and status = 'Active'
      and start_date <= curdate()
      and end_date >= curdate();

    if v_valid_membership = 0 then
        signal sqlstate '45000'
            set message_text = 'Booking rejected: member has no valid active membership';
    end if;

    select count(*)
    into v_session_count
    from class_session
    where session_id = new.session_id
      and session_date >= curdate()
      and status = 'Scheduled';

    if v_session_count = 0 then
        signal sqlstate '45000'
            set message_text = 'Booking rejected: class session is not scheduled or is in the past';
    end if;
end$$

delimiter ;



drop trigger if exists trg_validate_maintenance_record;
delimiter $$

-- validates maintenance cost and the next service date before insertion.
create trigger trg_validate_maintenance_record
before insert on maintenance_record
for each row
begin
    if new.cost is not null and new.cost < 0 then
        signal sqlstate '45000'
            set message_text = 'Maintenance cost cannot be negative';
    end if;

    if new.next_service_date is not null
       and new.next_service_date < new.maintenance_date then
        signal sqlstate '45000'
            set message_text = 'Next service date cannot be before maintenance date';
    end if;
end$$

delimiter ;

-- run the procedures and functions with the sample records.
call cursor_membership_status_report();

call cursor_equipment_maintenance_cost();

call add_membership_payment(9001, 501, 2500.00, 'UPI', 'Paid');

call book_class_session(101, 701, curdate());

select fn_total_payments(501);

select fn_equipment_maintenance_cost(901);

