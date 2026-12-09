@echo off
rem runs ALL predefined tests and saves the output for the Test Report
flutter test --reporter expanded > test_report.txt 2>&1
type test_report.txt
