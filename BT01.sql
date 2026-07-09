create schema InventoryManagement;
use InventoryManagement;

-- Bài làm tổng hợp của BT01 - 02 - 03:

create table Products (
id int auto_increment primary key,
name varchar(100) not null,
quantity int not null
);

create table InventoryChanges (
id int auto_increment primary key,
product_id int not null,
old_quantity int not null,
new_quantity int not null,
change_time datetime,
foreign key (product_id) references Products(id)
);

insert into Products (name, quantity) 
values
('tomato', 10),
('carrot', 30),
('broccoli', 13),
('spinach', 52),
('cucumber', 26);

alter table InventoryChanges
modify change_time datetime default current_timestamp;

-- BT01
DELIMITER //
create trigger AfterProductUpdate
after update on Products
for each row
begin
insert into InventoryChanges (product_id, old_quantity, new_quantity)
values (new.id, old.quantity, new.quantity);
end 
// DELIMITER ;

update Products set quantity = 12 where name = 'carrot';
update Products set quantity = 42 where name = 'cucumber';

select * from InventoryChanges;

-- BT02
DELIMITER //
create trigger BeforeProductDelete
before delete on Products
for each row
begin
    
if old.quantity > 20 then
signal sqlstate '45000' 
set message_text = 'Không thể xóa sản phẩm có số lượng lớn hơn 10';
end if;
end 
// DELIMITER ;

delete from Products where name = 'broccoli'; -- số lượng <20
delete from Products where name = 'spinach'; -- số lượng >20

-- BT03
DELIMITER //
create trigger BeforeInsertProduct  
before insert on products
for each row
begin
if new.quantity < 0 
then signal sqlstate '45000'
set message_text = 'Không thể thêm mới sản phâm có số lượng bé hơn 0';
end if;
end;
// DELIMITER ;

insert into Products (name, quantity)
 values ('pumpkin', -1);