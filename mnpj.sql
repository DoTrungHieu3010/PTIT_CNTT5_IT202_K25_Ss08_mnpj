create database Ss08_mnpj;
use Ss08_mnpj;

create table patients (
    patient_id varchar(10) primary key,
    patient_name varchar(100) not null,
    patient_dob date not null,
    patient_phone varchar(15) unique,
    patient_address varchar(255)
);

create table doctors (
    doctor_id varchar(10) primary key,
    doctor_name varchar(100) not null,
    doctor_specialty varchar(100),
    doctor_experience int,
    doctor_status tinyint
);

create table appointments (
    app_id varchar(10) primary key,
    patient_id varchar(10),
    doctor_id varchar(10),
    app_date date,
    app_cost decimal(15,2),
    app_status varchar(20),
    foreign key (patient_id) references patients(patient_id),
    foreign key (doctor_id) references doctors(doctor_id)
);

create table prescriptions (
    pres_id int primary key auto_increment,
    app_id varchar(10) unique,
    pres_medicine_details text,
    pres_total_meds_cost decimal(15,2),
    foreign key (app_id)
    references appointments(app_id)
);

insert into patients
values
('bn001','nguyễn thị hà','2000-05-15','0901111222','hà nội'),
('bn002','trần thu bình','1998-08-20','0912222333','hải phòng'),
('bn003','lê văn chiến','1999-07-26','0983333444','hà nội'),
('bn004','nguyễn xuân bách','1998-03-31','0964444555','đà nẵng'),
('bn005','trần minh cường','1995-02-19','0975555666','hà nội');

insert into doctors
values
('bs001','nguyễn lân việt','tim mạch',18,1),
('bs002','trần ngọc lương','ngoại khoa',15,1),
('bs003','nguyễn chấn hùng','ung bướu',16,0),
('bs004','nguyễn văn liệu','thần kinh',13,1),
('bs005','nguyễn viết tiến','phụ khoa',12,1);

insert into appointments
values
('pk001','bn001','bs001','2026-05-13',500000,'completed'),
('pk002','bn002','bs002','2026-04-16',300000,'completed'),
('pk003','bn001','bs003','2026-03-29',700000,'completed'),
('pk004','bn003','bs001','2026-05-13',400000,'pending'),
('pk005','bn004','bs004','2026-04-12',200000,'cancelled'),
('pk006','bn002','bs002','2026-05-08',300000,'completed');

insert into prescriptions
(app_id, pres_medicine_details, pres_total_meds_cost)
values
('pk001','aspirin, beta-blocker',1500000),
('pk002','vitamin c, paracetamol',130000),
('pk003','neurobion, ginkgo biloba',3500000);

-- tăng thêm 50,000 tiền khám cho bác sĩ tim mạch
update appointments a
join doctors d
on a.doctor_id = d.doctor_id
set a.app_cost = a.app_cost + 50000
where d.doctor_specialty = 'tim mạch';

-- thử xóa bác sĩ nguyễn lân việt
delete from doctors
where doctor_name = 'nguyễn lân việt';

-- xóa các phiếu khám của bác sĩ trước
delete from appointments
where doctor_id = 'bs001';

-- sau đó xóa bác sĩ
delete from doctors
where doctor_id = 'bs001';

-- lấy danh sách phiếu khám đã hoàn thành
select app_id, doctor_id, app_date, app_cost
from appointments
where app_status = 'completed'
order by app_date desc;

-- tìm bệnh nhân ở hà nội có số điện thoại bắt đầu bằng 090
select patient_id, patient_phone, patient_name
from patients
where patient_address = 'hà nội'
and patient_phone like '090%';

-- lấy 3 người tiếp theo sau khi bỏ qua 2 người đầu
select patient_id, patient_name, patient_dob
from patients
limit 3 offset 2;

-- tính tổng tiền viện phí
select p.patient_id, p.patient_name, d.doctor_name,
a.app_cost + ifnull(pr.pres_total_meds_cost,0) as total_amount
from appointments a
join patients p
on a.patient_id = p.patient_id
join doctors d
on a.doctor_id = d.doctor_id
left join prescriptions pr
on a.app_id = pr.app_id;

-- thống kê bác sĩ có từ 2 lượt khám trở lên
select d.doctor_id, d.doctor_name,
count(a.app_id) as total_appointments,
sum(
    a.app_cost + ifnull(pr.pres_total_meds_cost,0)
) as total_revenue
from doctors d
join appointments a
on d.doctor_id = a.doctor_id
left join prescriptions pr
on a.app_id = pr.app_id
group by d.doctor_id, d.doctor_name
having count(a.app_id) >= 2;

-- tìm phiếu khám completed nhưng chưa có đơn thuốc
select a.app_id, a.patient_id, a.app_date
from appointments a
left join prescriptions p
on a.app_id = p.app_id
where a.app_status = 'completed'
and p.app_id is null;

-- tìm bác sĩ có kinh nghiệm lớn hơn trung bình
select doctor_id, doctor_name, doctor_experience
from doctors
where doctor_experience > (
    select avg(doctor_experience)
    from doctors
);

-- tìm bệnh nhân có phiếu khám pending
select distinct p.patient_id, p.patient_name, p.patient_phone
from patients p
join appointments a
on p.patient_id = a.patient_id
where a.app_status = 'pending';

-- tìm phiếu khám có chi phí cao nhất
select p.patient_name, d.doctor_name, a.app_date, a.app_cost
from appointments a
join patients p
on a.patient_id = p.patient_id
join doctors d
on a.doctor_id = d.doctor_id
where a.app_cost = (
    select max(app_cost)
    from appointments
);

-- tìm bệnh nhân chi trả nhiều tiền nhất
select p.patient_id, p.patient_name,
p.patient_phone, p.patient_address
from patients p
join appointments a
on p.patient_id = a.patient_id
left join prescriptions pr
on a.app_id = pr.app_id
group by    
    p.patient_id,
    p.patient_name,
    p.patient_phone,
    p.patient_address
having sum(
    a.app_cost + ifnull(pr.pres_total_meds_cost,0)
) = (
    select max(total_spent)
    from (
        select sum(
            a.app_cost + ifnull(pr.pres_total_meds_cost,0)
        ) as total_spent
        from appointments a
        left join prescriptions pr
        on a.app_id = pr.app_id
        group by a.patient_id
    ) as temp_table
);