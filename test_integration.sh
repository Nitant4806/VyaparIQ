#!/bin/bash
# VyaparIQ Integration Test Runner
# This script runs all tests and verifies the complete flow

set -e

echo "🔧 VyaparIQ Test Suite Runner"
echo "================================"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Check Flutter installation
echo "📋 Checking Flutter environment..."
flutter doctor -v | grep -E "(Flutter|Dart|Android|iOS)" || true

# Get dependencies
echo "📦 Getting dependencies..."
flutter pub get

# Generate code (freezed, json_serializable, riverpod)
echo "🔨 Generating code..."
dart run build_runner build --delete-conflicting-outputs

# Run static analysis
echo "🔍 Running static analysis..."
if dart analyze --fatal-infos; then
    print_status "Static analysis passed"
else
    print_error "Static analysis failed"
    exit 1
fi

# Run unit tests
echo "🧪 Running unit tests..."
if flutter test test/unit/ --coverage; then
    print_status "Unit tests passed"
else
    print_error "Unit tests failed"
    exit 1
fi

# Run widget tests
echo "🎨 Running widget tests..."
if flutter test test/widget/; then
    print_status "Widget tests passed"
else
    print_error "Widget tests failed"
    exit 1
fi

# Generate coverage report
echo "📊 Generating coverage report..."
if command -v lcov &> /dev/null; then
    lcov --remove coverage/lcov.info '*.g.dart' '*.freezed.dart' '*.gr.dart' -o coverage/lcov.filtered.info
    genhtml coverage/lcov.filtered.info -o coverage/html
    print_status "Coverage report generated at coverage/html/index.html"
else
    print_warning "lcov not installed, skipping HTML coverage report"
fi

# Check for integration test device
echo "📱 Checking for connected devices..."
flutter devices

print_status "All tests completed successfully!"
echo ""
echo "To run integration tests on a device:"
echo "  flutter test integration_test/integration_test.dart -d <device_id>"
echo ""
echo "To run with real Supabase credentials:"
echo "  flutter run --dart-define=SUPABASE_URL=your_url --dart-define=SUPABASE_ANON_KEY=your_key"