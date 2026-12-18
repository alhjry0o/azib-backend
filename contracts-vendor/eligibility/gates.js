export function evaluateGates(input, rules) {
    const { payload } = input;
    const gates = [];
    const realIncome = !rules.gates.requireRealIncomeSource ||
        (payload.income.incomeSource !== 'none' && payload.income.monthlyIncome > 0);
    gates.push(Object.freeze({
        key: 'real_income_source',
        passed: realIncome,
        reasonKey: realIncome
            ? 'assistance:gates.realIncome.pass'
            : 'assistance:gates.realIncome.fail',
    }));
    // ONLY availableAssets. Restricted assets, relatives' wealth and
    // unreceived inheritance are never part of this gate.
    const notWealthy = payload.assets.availableAssets < rules.gates.availableAssetsThreshold;
    gates.push(Object.freeze({
        key: 'not_wealthy',
        passed: notWealthy,
        reasonKey: notWealthy
            ? 'assistance:gates.notWealthy.pass'
            : 'assistance:gates.notWealthy.fail',
    }));
    const noPrior = input.priorAssistanceCount === 0 || rules.gates.allowPriorAssistanceException;
    gates.push(Object.freeze({
        key: 'no_prior_assistance',
        passed: noPrior,
        reasonKey: noPrior
            ? 'assistance:gates.noPrior.pass'
            : 'assistance:gates.noPrior.fail',
    }));
    const truthful = !rules.gates.requireTruthDeclaration || payload.declarations.truthful === true;
    gates.push(Object.freeze({
        key: 'truth_declaration',
        passed: truthful,
        reasonKey: truthful
            ? 'assistance:gates.truth.pass'
            : 'assistance:gates.truth.fail',
    }));
    return Object.freeze(gates);
}
export function allGatesPassed(gates) {
    return gates.every((gate) => gate.passed);
}
//# sourceMappingURL=gates.js.map