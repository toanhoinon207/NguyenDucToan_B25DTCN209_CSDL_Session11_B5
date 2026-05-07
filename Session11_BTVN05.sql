use rikkeiclinicdb;

delimiter //
create procedure TransferPatientDepartment(
    in p_patient_id int,
    in p_new_dept_id int,
    out o_message varchar(255)
)
begin
    declare v_current_bed_id INT;
    declare v_new_bed_id INT;
    declare v_patient_status varchar(20);
    declare v_dept_name varchar(100);
    declare v_dept_count int;
    START TRANSACTION;
    select count(*) into v_dept_count
    from Departments
    where dept_id = p_new_dept_id;
    if v_dept_count = 0 then
        set o_message = 'Dept_ID khong ton tai';
        rollback;
    else
        select dept_name into v_dept_name
        from Departments
        where dept_id = p_new_dept_id;
        select status into v_patient_status
        from Appointments
        where patient_id = p_patient_id
        order by appointment_date desc
        limit 1;
        if v_patient_status = 'Completed' then
            SET o_message = 'Tu choi: Benh nhan da xuat vien';
            rollback;
        else
            call FindAvailableBed(
                p_new_dept_id,
                v_new_bed_id
            );
            if v_new_bed_id is null then
                set o_message = concat(
                    'Tu choi: Khoa ',
                    v_dept_name,
                    ' da het giuong'
                );
                rollback;
            else
                select bed_id into v_current_bed_id
                from Beds
                where patient_id = p_patient_id
                limit 1;

                update Beds
                set patient_id = null
                where bed_id = v_current_bed_id;

                update Beds
                set patient_id = p_patient_id
                where bed_id = v_new_bed_id;
                commit;
                set o_message = 'Thanh cong: Da chuyen khoa';
            end if;
        end if;
    end if;
end //
delimiter ;

call TransferPatientDepartment(1, 2, @message);

call TransferPatientDepartment(1, 3, @message);

call TransferPatientDepartment(2, 1, @message);

call TransferPatientDepartment(1, 222, @message);

SELECT @message;