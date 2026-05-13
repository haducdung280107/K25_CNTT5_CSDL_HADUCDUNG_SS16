CREATE DATABASE CarRentalManagement;
USE CarRentalManagement;
CREATE TABLE Vehicles (
	vehicle_id VARCHAR(5) primary KEY,
    vehicle_name VARCHAR (100) NOT NULL UNIQUE,
    vehicle_type VARCHAR (100) NOT NULL ,
    daily_rate DECIMAL(10,2) CHECK (daily_rate>0),
    status VARCHAR (100) NOT NULL DEFAULT ('Available')
);
CREATE TABLE Clients (
	client_id VARCHAR(5) primary KEY,
    full_name VARCHAR (100) NOT NULL UNIQUE,
    citizen_id VARCHAR (50) NOT NULL UNIQUE,
    phone_number VARCHAR (15) NOT NULL UNIQUE,
    register_date DATE NOT NULL DEFAULT(NOW())
);
CREATE TABLE Rentals (
	rental_id VARCHAR(5) primary KEY,
	client_id VARCHAR(5),
    vehicle_id VARCHAR(5),
    start_date DATE NOT NULL,
    expected_return_date DATE NOT NULL,
    total_amount DECIMAL(10,2) CHECK (total_amount>0),
    status VARCHAR (100) NOT NULL DEFAULT ('Active'),
    foreign key (client_id) references Clients (client_id),
    foreign key (vehicle_id) references Vehicles (vehicle_id)
);
CREATE TABLE Payments (
	payment_id VARCHAR(5) primary KEY,
    rental_id VARCHAR(5),
    payment_date DATE NOT NULL,
    amount DECIMAL(10,2) CHECK (amount>0),
    method VARCHAR (100) NOT NULL,
    foreign key (rental_id) references Rentals(rental_id)
);
CREATE TABLE Maintenance_Logs(
	log_id INT primary KEY auto_increment,
    vehicle_id VARCHAR(5),
    description VARCHAR (100) NOT NULL,
    maintenance_date DATE NOT NULL,
    cost DECIMAL(10,2) CHECK (cost>0),
    foreign key(vehicle_id) references Vehicles(vehicle_id)
);
INSERT INTO Vehicles(vehicle_id,vehicle_name,vehicle_type,daily_rate,status)
VALUES
		('V001','Toyota Vios','Sedan',700000,'Available'),
        ('V002','Hyundai Tucson','SUV',1200000,'Rented'),
        ('V003','Ford Transit','Van',1800000,'Available'),
        ('V004','Mazda CX5','SUV',1300000,'Maintenance'),
        ('V005','Kia Morning','Hatchback',700000,'Available');
INSERT INTO Clients(client_id,full_name,citizen_id,phone_number,register_date)
VALUES 
		('C001','Nguyen Van An','001199900001','0901112223','2024-01-15'),
        ('C002','Tran Thi Bich','001198800002','0988877766','2024-06-20'),
        ('C003','Le Hoang Nam','001200000003','0903334445','2025-03-10'),
        ('C004','Nguyen Minh Duc','001199500004','0355556667','2023-12-05'),
        ('C005','Pham Thu Ha','001200100005','0779998881','2026-01-01');
INSERT INTO Rentals (rental_id,client_id,vehicle_id,start_date,expected_return_date,total_amount,status)
VALUES 
		('R001','C001','V002','2025-01-10','2025-01-15',6000000,'Active'),
		('R002','C002','V001','2025-02-05','2025-02-08',2100000,'Completed'),
        ('R003','C003','V003','2025-03-12','2025-03-15',5400000,'Completed'),
        ('R004','C004','V005','2024-12-20','2024-12-22',1000000,'Completed'),
        ('R005','C005','V004','2026-01-05','2026-01-10',6500000,'Cancelled');
INSERT INTO Payments(payment_id,rental_id,payment_date,amount,method)
VALUES 
		('P001','R002','2025-02-08',2100000,'Cash'),
        ('P002','R003','2025-03-15',5400000,'Transfer'),
        ('P003','R004','2024-12-22',1000000,'Cash'),
        ('P004','R001','2025-01-10',3000000,'Transfer'),
        ('P005','R005','2026-01-05',2000000,'Cash');
INSERT INTO Maintenance_Logs (vehicle_id,description,maintenance_date,cost)
VALUES 
		('V004','Bao duong dong co','2025-12-01',1500000),
        ('V001','Thay dau may','2023-11-15',300000),
        ('V003','Kiem tra phanh','2024-05-20',700000),
        ('V005','Ve sinh noi that','2023-10-10',200000),
        ('V002','Sua dieu hoa','2025-01-05',900000);
set sql_safe_updates =0;
-- câu update
update Vehicles
set daily_rate= daily_rate *1.1
where vehicle_type='SUV';
-- câu delete
delete from Maintenance_Logs
where maintenance_date <'2024-01-01';
-- Truy vấn cơ bản
-- câu 1
select * from Rentals
where start_date between '2025-01-01' and '2025-03-31';
-- câu 2
select full_name,phone_number
from Clients
where full_name like 'Nguyen%' and register_date < '2025-01-01';
-- câu 3
select * from Payments
limit 4 offset 2;

-- câu truy vấn nâng cao
-- câu 1
select v.vehicle_name,v.vehicle_type,r.start_date,r.total_amount
from Vehicles v
left join Rentals r
on v.vehicle_id=r.vehicle_id;
-- câu 2
select c.full_name,sum(r.total_amount)as 'tổng tiền '
from Clients c
join Rentals r
on c.client_id=r.client_id
join Payments p 
on r.rental_id=p.rental_id
group by c.client_id
having r.total_amount >20000000;
-- index và view
-- câu 1
create index idx_rental_dates on  Rentals(start_date,expected_return_date);
-- câu 2
CREATE VIEW vw_vehicle_status_summary AS
SELECT 
    V.vehicle_name, 
    V.vehicle_type, 
    COUNT(R.rental_id) AS total_rentals,
    IFNULL(SUM(R.total_amount), 0) AS total_revenue
	FROM Vehicles V
	LEFT JOIN Rentals R ON V.vehicle_id = R.vehicle_id
	GROUP BY V.vehicle_id, V.vehicle_name, V.vehicle_type;
-- trigger
-- câu 1
DELIMITER //
CREATE TRIGGER trg_after_payment_insert
after INSERT ON Payments 
for each row
BEGIN
	UPDATE Rentals
    SET status ='Completed'
	WHERE rental_id=new.rental_id;
    
	UPDATE Vehicles
    SET status ='Available'
    WHERE vehicle_id=(
    SELECT vehicle_id
    from Rentals
    where rental_id=new.rental_id);
END //
DELIMITER ;
