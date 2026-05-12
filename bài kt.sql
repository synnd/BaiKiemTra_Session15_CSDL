create database session_15;
use session_15;

create table students(
	student_id varchar(5)  primary key ,
    full_name varchar(50) not null,
    total_debt decimal(10,2) default 0
);

create table subjects(
	subject_id varchar(5) primary key,
    subject_name varchar(50) not null,
    credits int check(credits > 0)
);

create table  grades(
	grade_id int auto_increment primary key,
	student_id varchar(5) not null,
    subject_id varchar(5) not null,
    score decimal(4,2) check(score between 0 and 10),
    foreign key(student_id) REFERENCES students(student_id),
	foreign key(subject_id) REFERENCES subjects(subject_id)
);

create table grade_log(
	log_id int auto_increment primary key,
	student_id varchar(5) not null,
	old_score decimal(4,2),
    new_score decimal(4,2),
    change_date datetime default CURRENT_TIMESTAMP,
    foreign key(student_id) REFERENCES students(student_id)
 );
 -- 1 
 delimiter // 
 create trigger tg_check_score
 before insert on grades 
 for each row
 begin
	if new.score < 0 then 
     set new.score = 0;
	elseif new.score > 10 then
		set new.score = 10;
	end if;
 end // 
 delimiter;
 
 -- 2 
 start transaction ;
 insert into students(student_id, full_name) values
 ('SV02','Ha Bich Ngoc');
 update students
 set total_debt = 5000000
 where student_id = 'SV02';
 commit;
 
 -- 3 
 drop trigger tg_check_score;
  delimiter // 
 create trigger tg_check_score
 after update on grades 
 for each row
 begin
	insert into grade_log(student_id, old_score,new_score, change_date) values
    (old.student_id, old.score, new.score, now());
 end //
delimiter ;
 
 insert into grades (student_id,subject_id,score)
		values ('SV02', 'S01', 10);
 -- 4
 delimiter //
 create procedure sp_pay_tuition()
 begin 
	declare v_total_debt decimal(10,2);
	start transaction;
    
    update students 
    set total_debt = total_debt - 2000000
    where student_id = 'SV01';
    
    select total_debt into v_total_debt
    from students
    where student_id = 'SV01';

	if v_total_debt< 0 THEN 
		rollback;
	else 
		commit;
	end if;
 end // 
 delimiter ;
 call sp_pay_tuition();
 
 -- 5
 delimiter // 
 create trigger tg_prevent_pass_update
 before  update on grades 
 for each row
 begin
	
	 if old.score >= 4  then 
		signal sqlstate '450000' set message_text = 'Không thể xóa sinh viên đã qua môn';
	end if;
 end //
delimiter ;
 