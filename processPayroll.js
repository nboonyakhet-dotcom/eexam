async function processPayroll(empId, baseSalary, otHours, payPeriod) {
    const base = new Decimal(baseSalary);
    const sso = base.times(0.05);
    const otRate = base.div(30).div(8).times(1.5);
    const gross = base.plus(otRate.times(otHours));
    const net = gross.minus(sso);

    return await db.transaction(async (tx) => {
        await tx.query(
            `INSERT INTO payroll_runs (emp_id, pay_period, net_amount)
             VALUES ($1, $2, $3)`,
            [empId, payPeriod, net.toFixed(2)]
        );

        await tx.query(
            `UPDATE salaries SET balance = balance + $1 WHERE emp_id = $2`,
            [net.toFixed(2), empId]
        );

        return net.toFixed(2);
    });
}