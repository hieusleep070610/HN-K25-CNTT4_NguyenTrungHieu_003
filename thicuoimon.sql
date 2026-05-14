create database hotel_db;
use hotel_db;

-- 1.1 tạo bảng
create table Guests (
	guest_id int primary key auto_increment,
    full_name varchar(30) not null,
    email varchar(30) not null unique,
    phone varchar (15) not null unique,
    loyalty_points int check (loyalty_points >= 0) default 0
);
create table Rooms (
	room_id int primary key auto_increment,
	room_name varchar(10) not null,
    room_type varchar(30),
    price_per_night decimal(10,2) not null check (price_per_night > 0),
    room_status varchar(30)
);

create table Guest_Profiles (
	profile_id int primary key auto_increment,
    guest_id int ,
    address varchar(30) not null,
    birthday date not null,
    national_id varchar(30) not null unique,
    foreign key (guest_id) references Guests(guest_id)
);
create table Bookings (
	booking_id int primary key auto_increment,
    guest_id int,
    check_in_date datetime not null,
    check_out_date datetime not null ,
    total_charge decimal(10,2) not null check (total_charge > 0 ),
    booking_status varchar(30),
    room_id int,
    foreign key (guest_id) references Guests(guest_id),
    foreign key (room_id) references Rooms(room_id)
);

create table Room_Log (
	log_id int primary key auto_increment,
    room_id int,
    action_type varchar(30),
    change_note varchar(50) not null,
    logged_at datetime default current_timestamp(),
    foreign key (room_id) references Rooms(room_id)
);

-- 1.2 DML
insert into Guests values
(1,'Nguyen Van A','anv@gmail.com','901234567',150),
(2,'Tran Thi B','btt@gmail.com','912345678',500),
(3,'Le Van C','cle@yahoo.com','922334455',0),
(4,'Pham Minh D','dpham@hotmail.com','933445566',1000),
(5,'Hoang Anh E','ehoang@gmail.com','944556677',20);

insert into Guest_Profiles values
(101,1,'123 Le Loi, Q1, HCM','1990-5-15','12345'),
(102,2,'456 Nguyen Hue, Q1, HCM','1985-10-20','23456'),
(103,3,'789 Phan Chu Trinh, Da Nang','1995-12-1','34567'),
(104,4,'101 Hoang Hoa Tham, Ha Noi','1988-3-25','45678'),
(105,5,'202 Tran Hung Dao, Can Tho','2000-7-10','56789');

insert into Rooms values 
(1,'Room 101','Standard',100000,'Available'),
(2,'Room 202','Deluxe',5000000,'Occupied'),
(3,'Room 303','Suite',300000,'Available'),
(4,'Room 104','Standard',200000,'Occupied'),
(5,'Room 205','Deluxe',2000000,'Maintenance');

insert into Bookings values 
(1001,1,'2023-11-15 10:30','2023-11-18 12:00',300000,'Completed',1),
(1002,2,'2023-12-1 14:20','2023-12-4 12:00',20000000,'Completed',2),
(1003,1,'2021-1-10 9:15','2021-1-11 12:00',5000000,'Pending',2),
(1004,3,'2023-5-20 16:45','2023-5-22 12:00',900000,'Cancelled',3),
(1005,4,'2024-1-18 11:00','2024-1-20 12:00',8000000,'Completed',4);

insert into Room_Log values 
(1,1,'Check-in','Guest checked in','2023-10-1 8:00'),
(2,1,'Check-out','Guest checked out','2023-11-15 10:35'),
(3,4,'Maintenance','Room reported as damaged','2023-11-20 15:00'),
(4,2,'Check-in','New guest arrival','2023-11-25 9:00'),
(5,3,'Maintenance','Schedule maintenance','2023-12-1 13:00');

-- Viết câu lệnh UPDATE cộng 200 điểm tích lũy cho các khách hàng có email là đuôi '@gmail.com'
update Guests
set loyalty_points = loyalty_points + 200 
where email like ('%@gmail.com');

-- Viết câu lệnh DELETE xóa các bản ghi trong Room_Log có logged_at trước ngày 10/11/2023.
delete from Room_Log
where logged_at < '2023-11-10';

-- 2 truy vấn cơ bản
-- C1: Lấy danh sách phòng (room_name, price_per_night, room_status)
-- có giá thuê > 1.000.000 hoặc room_status = 'Maintenance' hoặc room_type = 'Suite'.

select room_name,price_per_night,room_status 
from Rooms
Where price_per_night > 1000000 or room_status = 'Maintenance' or room_type = 'Suite';

-- C2 : Lấy thông tin khách (full_name, email) có email thuộc domain '@gmail.com' và loyalty_points nằm trong khoảng từ 50 đến 300.
select full_name,email 
from Guests
where email like ('%@gmail.com') and (loyalty_points >= 50 and loyalty_points <= 300);

-- C3 : Câu 3 (5đ): Hiển thị 3 booking có total_charge cao nhất, sắp xếp giảm dần, 
-- và bỏ qua booking cao nhất (chỉ lấy từ booking thứ 2 → thứ 4). Yêu cầu dùng LIMIT + OFFSET

select * 
from Bookings
order by total_charge desc
limit 3 offset 1;

-- truy vấn nâng cao
-- C1:  Viết câu lệnh truy vấn lấy ra các thông tin lịch đặt phòng gồm :full_name,national_id,booking_id,check_in_date,total_charge

select full_name,national_id,booking_id,check_in_date,total_charge 
from Guests g
join Guest_profiles gp on g.guest_id = gp.guest_id
join Bookings b on b.guest_id = g.guest_id;

-- C2 Tính tổng số tiền thanh toán của mỗi khách. Chỉ hiển thị các khách có tổng chi tiêu của booking đã hoàn thành > 20.000.000 VNĐ.
select full_name, SUM(total_charge) as 'Tổng chi tiêu'
from Guests g
join Bookings b on b.guest_id = g.guest_id
Group by full_name
Having SUM(total_charge) > 20000000;


-- index , view
-- C1: Tạo Composite Index tên idx_booking_status_cgh trên bảng Bookings gồm 2 cột:booking_status,check_in_date
create index idx_booking_status_cgh on Bookings (booking_status,check_in_date);

-- C2: Tạo View vw_guest_booking_stats hiển thị:Guest Name ,Tổng số booking đã đặt,
-- Tổng số tiền đã thanh toán (chỉ lấy booking không bị hủy)

create view vw_guest_booking_stats as
select full_name, COUNT( b.guest_id) as 'số booking', SUM(total_charge) as 'Tổng số tiền đã thanh toán'
from Guests g
join Bookings b on b.guest_id = g.guest_id
where booking_status = 'Completed' 
Group by full_name

-- trigger

-- C1;
drop trigger trg_after_update_booking_status
Delimiter //
create trigger trg_after_update_booking_status
after update on Bookings
for each row
begin
	if booking_status = 'Completed' then
		insert into Room_Log(action_type,change_note,room_id) values
        ('Check-out','Booking Completed',old.room_id);
	end if ;
end //
Delimiter ;
-- test case c1 trigger


-- C1
Delimiter //
create Procedure sp_get_room_status (in room_id int)
begin
	if room_status = 'Available' then
		SIGNAL SQLSTATE '45000' 
        set message_text = 'Phòng trống';
	end if;
	if room_status = 'Occupied' then 
		SIGNAL SQLSTATE '45000' 
        set message_text = 'Đang có khách';
	end if;
    if room_status = 'Maintenance' then
		SIGNAL SQLSTATE '45000' 
        set message_text = 'Bảo trì';
	end if ;
end //
Delimiter ;

call sp_get_room_status (1);




