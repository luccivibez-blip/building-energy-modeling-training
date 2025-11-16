# Building Energy Modeling Training

A Clarity smart contract for managing trainer certification programs and continuing education for building energy modeling professionals.

## What This Does

This contract implements a decentralized certification platform where organizations can create training programs with module sequences, trainers can enroll in programs, track their progress through modules, and receive verified certifications on-chain.

## Key Features

- **Program Management**: Create customizable certification programs with configurable module requirements
- **Trainer Enrollment**: Trainers can enroll in programs and track their progress
- **Module Completion**: Track individual module completion for each trainer per program
- **Certification Verification**: Grant verified certifications to trainers who complete all required modules
- **Access Control**: Contract owner can authorize certification grants

## Implementation Details

The contract uses Clarity maps for efficient storage of programs, trainer enrollments, and module information. It implements proper error handling for invalid programs, duplicate enrollments, and authorization checks.
