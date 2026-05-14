DROP PROCEDURE IF EXISTS GetPatientDebt;

DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_debt DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_debt DECIMAL(18,2) DEFAULT NULL;

    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_total_debt = 0;
        SET p_message = 'Lỗi: Yêu cầu nhập ID hoặc Số điện thoại để tra cứu';
    ELSE
        IF p_patient_id IS NOT NULL THEN
            SELECT MAX(i.total_due) INTO v_debt
            FROM Patients p
            JOIN Patient_Invoices i ON p.patient_id = i.patient_id
            WHERE p.patient_id = p_patient_id;
        ELSEIF p_phone IS NOT NULL THEN
            SELECT MAX(i.total_due) INTO v_debt
            FROM Patients p
            JOIN Patient_Invoices i ON p.patient_id = i.patient_id
            WHERE p.phone = p_phone;
        END IF;

        IF v_debt IS NULL THEN
            SET p_total_debt = 0;
            SET p_message = 'Không tìm thấy bệnh nhân hoặc chưa có dữ liệu công nợ';
        ELSE
            SET p_total_debt = v_debt;
            SET p_message = 'Tra cứu thành công';
        END IF;
    END IF;

END //

DELIMITER ;

-- 1.Chỉ truyền ID (Bệnh nhân 1 có nợ 1.500.000)
CALL GetPatientDebt(1, NULL, @debt1, @msg1);
SELECT 'Test 1 (ID Only)' AS TestCase, @debt1 AS TotalDebt, @msg1 AS StatusMessage;

-- 2.Chỉ truyền Phone (Bệnh nhân 2 có nợ 0)
CALL GetPatientDebt(NULL, '0912222333', @debt2, @msg2);
SELECT 'Test 2 (Phone Only)' AS TestCase, @debt2 AS TotalDebt, @msg2 AS StatusMessage;

-- 3.Truyền NULL cả 2 (Bị chặn lại)
CALL GetPatientDebt(NULL, NULL, @debt3, @msg3);
SELECT 'Test 3 (Both NULL)' AS TestCase, @debt3 AS TotalDebt, @msg3 AS StatusMessage;

-- 4.Dữ liệu không tồn tại (ID 999)
CALL GetPatientDebt(999, '000000000', @debt4, @msg4);
SELECT 'Test 4 (Not Found)' AS TestCase, @debt4 AS TotalDebt, @msg4 AS StatusMessage;