create database LibraryManagementSystem;
use LibraryManagementSystem;

-- PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU
-- 1.1 Thiết kế bảng
create table Readers(
reader_id varchar(10) primary key,
full_name varchar(25) not null,
email varchar(50) not null unique,
phone_number varchar(15) not null unique,
created_at date default(current_date)
);

create table Membership_Details(
card_id varchar(10) primary key,
reader_id varchar(10) not null,
foreign key (reader_id) references Readers(reader_id),
card_rank varchar(25),
expiry_date date not null,
citizen_id varchar(25) not null unique
);

create table Categories(
category_id varchar(10) primary key,
category_name varchar(25) not null unique,
description varchar(50) not null
);

create table Books(
book_id varchar(10) primary key,
title varchar(25) not null unique,
author varchar(50) not null,
category_id varchar(10),
foreign key (category_id) references Categories(category_id),
price decimal(10,2) not null check(price>0),
stock_quantity int not null check(stock_quantity>=0)
);

create table Loan_Records(
loan_id varchar(10) primary key,
reader_id varchar(10) not null,
foreign key (reader_id) references Readers(reader_id),
book_id varchar(10),
foreign key (book_id) references Books(book_id),
borrow_date date not null,
due_date date not null,
return_date date
);

-- 1.2 Thao tác dữ liệu DML
insert into Readers (reader_id, full_name, email, phone_number, created_at)
values
(1, 'Nguyen Van A', 'anv@gmail.com', '901234567', '2022-1-15'), 
(2, 'Tran Thi B', 'btt@gmail.com', '912345678', '2022-5-20'),
(3, 'Le Van C', 'cle@yahoo.com', '922334455', '2023-2-10'),
(4, 'Pham Minh D', 'dpham@hotmail.com', '933445566', '2023-11-5'), 
(5, 'Hoang Anh E', 'ehoang@gmail.com', '944556677', '2023-1-12');

insert into Membership_Details (card_id, reader_id, card_rank, expiry_date, citizen_id)
values
('CARD-001', 1, 'Standard', '2025-1-15', '123456789'),
('CARD-002', 2, 'VIP', '2025-5-20', '234567890'),
('CARD-003', 3, 'Standard', '2024-2-10', '345678901'),
('CARD-004', 4, 'VIP', '2025-11-5', '456789012'),
('CARD-005', 5, 'Standard', '2026-1-12', '567890123');

insert into Categories (category_id, category_name, description)
values
(1, 'IT', 'Sách về công nghệ thông tin và lập trình'),
(2, 'Kinh Te', 'Sách kinh doanh, tài chính, khởi nghiệp'),
(3, 'Van Hoc', 'Tiểu thuyết, truyện ngắn, thơ'),
(4, 'Ngoai Ngu', 'Sách học tiếng Anh, Nhật, Hàn'),
(5, 'Lich Su', 'Sách nghiên cứu lịch sử, văn hóa');

insert into Books (book_id, title, author, category_id, price, stock_quantity)
values
(1, 'Clean Code', 'Robert C. Martin', 1, '450000', '10'),
(2, 'Dac Nhan Tam', 'Dale Carnegie', 2, '150000', '50'),
(3, 'Harry Potter 1', 'J.K. Rowling', 3, '250000', '5'),
(4, 'IELTS Reading', 'Cambridge', 4, '180000', '0'),
(5, 'Dai Viet Su Ky', 'Le Van Huu', 5, '300000', '20');

insert into Loan_Records (loan_id, reader_id, book_id, borrow_date, due_date, return_date)
values
('101', 1, 1, '2023-11-15', '2023-11-22', '2023-11-20'),
('102', 2, 2, '2023-12-1', '2023-12-8', '2023-12-5'),
('103', 1, 3, '2024-1-10', '2024-1-17', NULL),
('104', 3, 4, '2023-5-20', '2023-5-27', NULL),
('105', 4, 1, '2023-1-18', '2024-1-25', NULL);

-- 1. Viết script INSERT để chèn dữ liệu mẫu vào 5 bảng (Sử dụng dữ liệu mẫu ở trên hoặc tự thêm sao cho đủ tối thiểu 5 bản ghi mỗi bảng).

-- 2. Gia hạn thêm 7 ngày cho due_date (Ngày dự kiến trả) đối với tất cả các phiếu mượn sách thuộc danh mục 'Van Hoc' mà chưa được trả (return_date IS NULL).
update Loan_Records
set due_date = date_add(due_date, interval 7 day)
where book_id in (
    select book_id from Books b
    join Categories c on b.category_id = c.category_id
    where c.category_name = 'Van Hoc'
)
and return_date is null;
-- 3. Xóa các hồ sơ mượn trả (Loan_Records) đã hoàn tất trả sách (return_date KHÔNG NULL) và có ngày mượn trước tháng 10/2023. 
delete from Loan_Records
where return_date is not null
and borrow_date < '2023-10-01';
-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN
-- Câu 1: Viết câu lệnh lấy ra danh sách các cuốn sách (book_id, title, price) thuộc danh mục 'IT' và có giá bán lớn hơn 200.000 VNĐ.
select book_id, title, price
from Books b
join Categories c on b.category_id = c.category_id
where c.category_name = 'IT' and b.price > 200000;
-- Câu 2: Lấy ra thông tin độc giả (reader_id, full_name, email) đã đăng ký tài khoản trong năm 2022 và có địa chỉ Email thuộc tên miền '@gmail.com'.
select reader_id, full_name, email
from Readers
where year(created_at) = 2022
and email like '%@gmail.com';
-- Câu 3: Hiển thị danh sách 5 cuốn sách có giá trị cao nhất, sắp xếp theo thứ tự giảm dần. Yêu cầu sử dụng LIMIT và OFFSET để bỏ qua 2 cuốn sách đắt nhất đầu tiên (lấy từ cuốn thứ 3 đến thứ 7).
select book_id, title, price
from Books
order by price desc
limit 5 offset 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
-- Câu 1: Viết truy vấn để hiển thị các thông tin gồm: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày trả. Chỉ hiển thị các đơn mượn chưa trả sách.
select l.loan_id, r.full_name, b.title, l.borrow_date, l.return_date
from Loan_Records l
join Readers r on l.reader_id = r.reader_id
join Books b on l.book_id = b.book_id
where l.return_date is null;

-- Câu 2: Tính tổng số lượng sách đang tồn kho (stock_quantity) của từng danh mục (category_name). Chỉ hiển thị những danh mục có tổng tồn kho lớn hơn 10.
select c.category_name, sum(b.stock_quantity) as total_stock
from Books b
join Categories c on b.category_id = c.category_id
group by c.category_name
having sum(b.stock_quantity) > 10;

-- Câu 3): Tìm ra thông tin độc giả (full_name) có hạng thẻ là 'VIP' nhưng chưa từng mượn cuốn sách nào có giá trị lớn hơn 300.000 VNĐ.

select r.full_name
from Readers r
join Membership_Details m on r.reader_id = m.reader_id
where m.card_rank = 'VIP'
and r.reader_id not in (
    select l.reader_id
    from Loan_Records l
    join Books b on l.book_id = b.book_id
    where b.price > 300000
);

-- PHẦN 4: INDEX VÀ VIEW
-- Câu 1: Tạo một Composite Index đặt tên là idx_loan_dates trên bảng Loan_Records bao gồm hai cột: borrow_date và return_date để tăng tốc độ truy vấn lịch sử mượn.
create index idx_loan_dates on Loan_Records(borrow_date, return_date)
-- Câu 2: Tạo một View tên là vw_overdue_loans hiển thị: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày dự kiến trả. View này chỉ chứa các bản ghi mà ngày hiện tại (CURDATE) đã vượt quá ngày dự kiến trả và sách chưa được trả.
create view vw_overdue_loans as
select l.loan_id, r.full_name, b.title, l.borrow_date, l.due_date
from Loan_Records l
join Readers r on l.reader_id = r.reader_id
join Books b on l.book_id = b.book_id
where l.return_date is null
and curdate() > l.due_date;


-- PHẦN 5: TRIGGER
-- Câu 1: Viết Trigger trg_after_loan_insert. Khi một phiếu mượn mới được thêm vào bảng Loan_Records, hãy tự động trừ số lượng tồn kho (stock_quantity) của cuốn sách tương ứng trong bảng Books đi 1 đơn vị.
delimiter //
create trigger trg_after_loan_insert
after insert on Loan_Records
for each row
begin
    update Books
    set stock_quantity = stock_quantity - 1
    where book_id = new.book_id;
end;
//
delimiter ;

-- Câu 2: Viết Trigger trg_prevent_delete_active_reader. Ngăn chặn việc xóa thông tin độc giả trong bảng Readers nếu độc giả đó vẫn còn sách đang mượn (tức là tồn tại bản ghi trong Loan_Records mà return_date là NULL). Gợi ý: Sử dụng SIGNAL SQLSTATE.
delimiter //
create trigger trg_prevent_delete_active_reader
before delete on Readers
for each row
begin
    if exists (
        select 1 from Loan_Records
        where reader_id = old.reader_id
        and return_date is null
    ) then
        signal sqlstate '45000'
        set message_text = 'Cannot delete reader with active loans';
    end if;
end;
//
delimiter ;
