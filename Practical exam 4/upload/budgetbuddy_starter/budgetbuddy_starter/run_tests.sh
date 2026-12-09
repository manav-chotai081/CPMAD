#!/bin/sh
# runs ALL predefined tests and saves the output for the Test Report
flutter test --reporter expanded 2>&1 | tee test_report.txt
