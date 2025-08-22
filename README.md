# Cybersecurity Assessment and Penetration Testing Platform

A comprehensive blockchain-based cybersecurity management system built with Clarity smart contracts for the Stacks blockchain.

## Overview

This platform provides end-to-end cybersecurity assessment capabilities including vulnerability tracking, penetration testing management, remediation planning, and compliance reporting. All security data is stored immutably on-chain with role-based access controls.

## System Architecture

### Core Contracts

1. **Assessment Manager** (`assessment-manager.clar`)
    - Central orchestration of security assessments
    - Role-based access control (Admin, Auditor, Analyst)
    - Assessment lifecycle management

2. **Vulnerability Tracker** (`vulnerability-tracker.clar`)
    - CVSS-based vulnerability scoring and classification
    - Risk categorization and impact assessment
    - Vulnerability lifecycle tracking

3. **Penetration Testing** (`penetration-testing.clar`)
    - Multi-methodology testing support (OWASP, NIST, PTES)
    - Test execution tracking and results management
    - Finding correlation and analysis

4. **Remediation Planner** (`remediation-planner.clar`)
    - Priority-based remediation planning
    - Resource allocation and timeline management
    - Progress tracking and verification

5. **Compliance Reporter** (`compliance-reporter.clar`)
    - Multi-framework compliance tracking (ISO 27001, NIST, SOC 2, PCI DSS, GDPR, HIPAA)
    - Automated compliance scoring
    - Audit trail and reporting

## Key Features

- **Immutable Audit Trail**: All security activities recorded on-chain
- **Role-Based Access**: Granular permissions for different user types
- **CVSS Integration**: Industry-standard vulnerability scoring
- **Multi-Framework Compliance**: Support for major security frameworks
- **Real-Time Analytics**: Live security posture monitoring
- **Automated Workflows**: Streamlined assessment and remediation processes

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js 18+ for testing
- Stacks wallet for deployment

### Installation

\`\`\`bash
# Clone the repository
git clone <repository-url>
cd cybersecurity-assessment

# Install dependencies
npm install

# Run tests
npm test

# Deploy contracts (testnet)
clarinet deploy --testnet
\`\`\`

### Usage

1. **Initialize System**: Deploy contracts and set up admin roles
2. **Create Assessment**: Start new security assessment with defined scope
3. **Track Vulnerabilities**: Log and classify discovered vulnerabilities
4. **Execute Penetration Tests**: Run structured penetration testing
5. **Plan Remediation**: Create prioritized remediation plans
6. **Generate Reports**: Produce compliance and security reports

## Testing

The platform includes comprehensive test coverage using Vitest:

\`\`\`bash
npm test                    # Run all tests
npm run test:watch         # Watch mode
npm run test:coverage      # Coverage report
\`\`\`

## Contract Interactions

### Assessment Manager
- `create-assessment`: Start new security assessment
- `assign-role`: Manage user permissions
- `get-assessment-stats`: Retrieve assessment metrics

### Vulnerability Tracker
- `add-vulnerability`: Log new vulnerability
- `update-status`: Change vulnerability status
- `calculate-risk-score`: Compute risk metrics

### Penetration Testing
- `create-test`: Initialize penetration test
- `add-finding`: Record test findings
- `update-test-status`: Track test progress

### Remediation Planner
- `create-plan`: Generate remediation plan
- `update-progress`: Track remediation progress
- `verify-completion`: Validate remediation

### Compliance Reporter
- `update-compliance`: Update compliance status
- `generate-report`: Create compliance reports
- `get-compliance-score`: Retrieve compliance metrics

## Security Considerations

- All sensitive operations require proper role authorization
- Input validation prevents malicious data injection
- Immutable records ensure audit trail integrity
- Access controls protect sensitive security information

## Contributing

1. Fork the repository
2. Create feature branch
3. Add comprehensive tests
4. Submit pull request

## License

MIT License - see LICENSE file for details
