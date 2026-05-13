CREATE DATABASE ss11_bt6;
USE ss11_bt6;

CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100),
    price DECIMAL(10,2),
    stock INT
);

CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(10,2)
);


INSERT INTO Medicines VALUES
(1, 'Paracetamol', 10000, 50),
(2, 'Vitamin C', 15000, 20),
(3, 'Antibiotic', 50000, 5);

INSERT INTO Patient_Invoices VALUES
(101, 0),
(102, 100000);


DELIMITER //

CREATE PROCEDURE ProcessPrescription(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    IN p_discount_code VARCHAR(50),
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_price DECIMAL(10,2);
    DECLARE v_stock INT;
    DECLARE v_total_amount DECIMAL(10,2);
    DECLARE v_final_amount DECIMAL(10,2);

    -- Bẫy dữ liệu đầu vào
    IF p_quantity <= 0 THEN

        SET p_message =
        'Thất bại: Số lượng không hợp lệ';

    ELSE

        -- Lấy giá và tồn kho
        SELECT price, stock
        INTO v_price, v_stock
        FROM Medicines
        WHERE medicine_id = p_medicine_id;

        -- Kiểm tra tồn kho
        IF v_stock < p_quantity THEN

            SET p_message =
            'Thất bại: Kho không đủ thuốc';

        ELSE

            -- Trừ kho
            UPDATE Medicines
            SET stock = stock - p_quantity
            WHERE medicine_id = p_medicine_id;

            -- Tính tiền gốc
            SET v_total_amount =
            p_quantity * v_price;

            -- Áp dụng mã giảm giá
            IF p_discount_code = 'NV-RIKKEI' THEN

                SET v_final_amount =
                v_total_amount * 0.5;

            ELSE

                SET v_final_amount =
                v_total_amount;

            END IF;

            -- Cộng dồn công nợ
            UPDATE Patient_Invoices
            SET total_due =
                total_due + v_final_amount
            WHERE patient_id = p_patient_id;

            -- Thành công
            SET p_message =
            'Thành công: Đã xử lý đơn thuốc';

        END IF;

    END IF;

END //

DELIMITER ;

-- đơn bình thường
CALL ProcessPrescription(
    101,
    1,
    2,
    NULL,
    @msg
);

SELECT @msg;

-- có mã NV-RIKKEI 
CALL ProcessPrescription(
    101,
    2,
    4,
    'NV-RIKKEI',
    @msg
);

SELECT @msg;


-- vượt tồn kho 
CALL ProcessPrescription(
    101,
    3,
    10,
    NULL,
    @msg
);

SELECT @msg;