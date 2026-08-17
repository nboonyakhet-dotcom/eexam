-- 1. พนักงาน
CREATE TABLE employees (
    employee_id     BIGINT PRIMARY KEY,
    full_name       VARCHAR(150) NOT NULL,
    position        VARCHAR(100),
    department_id   BIGINT,
    supervisor_id   BIGINT REFERENCES employees(employee_id),
    is_active       BOOLEAN DEFAULT TRUE
);

-- 2. นิยามประเภทกะ (เวลาเข้า-ออก, อัตราเบี้ยเลี้ยง)
CREATE TABLE shift_types (
    shift_type_id   BIGINT PRIMARY KEY,
    shift_name      VARCHAR(50) NOT NULL,  
    start_time      TIME NOT NULL,
    end_time        TIME NOT NULL,  
);

-- 3. อัตราเบี้ยเลี้ยงกะดึก
CREATE TABLE night_allowance_rules (
    rule_id         BIGINT PRIMARY KEY,
    night_start     TIME NOT NULL DEFAULT '00:00',
    night_end       TIME NOT NULL DEFAULT '08:00',
    rate_per_hour   DECIMAL(10,2) NOT NULL,
    effective_from  DATE NOT NULL,
    effective_to    DATE
);

-- 4. ตารางเวร
CREATE TABLE shift_assignments (
    assignment_id       BIGINT PRIMARY KEY,
    work_date           DATE NOT NULL,
    shift_type_id       BIGINT NOT NULL REFERENCES shift_types(shift_type_id),

    scheduled_employee_id BIGINT NOT NULL REFERENCES employees(employee_id),
    actual_employee_id    BIGINT NOT NULL REFERENCES employees(employee_id),

    status              VARCHAR(20) NOT NULL DEFAULT 'SCHEDULED', -- SCHEDULED / SWAPPED / COMPLETED / CANCELLED
    created_at          TIMESTAMP DEFAULT NOW(),
    updated_at          TIMESTAMP DEFAULT NOW(),

    UNIQUE (work_date, shift_type_id, scheduled_employee_id)
);

-- 5. คำขอสลับกะ
CREATE TABLE shift_swap_requests (
    swap_id                 BIGINT PRIMARY KEY,
    requester_assignment_id BIGINT NOT NULL REFERENCES shift_assignments(assignment_id),
    target_assignment_id    BIGINT REFERENCES shift_assignments(assignment_id),
    requester_employee_id   BIGINT NOT NULL REFERENCES employees(employee_id),
    target_employee_id      BIGINT NOT NULL REFERENCES employees(employee_id),
    reason                  VARCHAR(255),
    status                  VARCHAR(20) NOT NULL DEFAULT 'PENDING', -- PENDING / APPROVED / REJECTED / CANCELLED
    requested_at            TIMESTAMP DEFAULT NOW()
);

-- 6. การอนุมัติจากหัวหน้า
CREATE TABLE shift_swap_approvals (
    approval_id     BIGINT PRIMARY KEY,
    swap_id         BIGINT NOT NULL REFERENCES shift_swap_requests(swap_id),
    approver_id     BIGINT NOT NULL REFERENCES employees(employee_id), -- หัวหน้า
    decision        VARCHAR(20) NOT NULL, -- APPROVED / REJECTED
    comment         VARCHAR(255),
    decided_at      TIMESTAMP DEFAULT NOW()
);