# Dart GC Log Parser

A command-line tool for parsing Dart VM GC logs (`gc.log`), structuring them as JSON, and outputting them to standard output.  
This tool supports both configuration/reason lines and GC event lines, making it easy to analyze and process Dart GC activity.

---

## Features

- **Parses Dart VM GC logs**: Supports both config/reason lines and detailed GC event lines.
- **Outputs structured JSON**: Each log entry is output as a JSON object, suitable for further processing or ingestion.
- **Flexible input**: Accepts input from a file (default: `gc.log`) or from standard input (pipe).
- **CLI-friendly**: Simple to use in shell pipelines or as a standalone tool.

---

## Usage

### 1. From a log file

```sh
dart run bin/gc_log_parser.dart gc.log
```

If no argument is given, it defaults to `gc.log` in the current directory.

### 2. From standard input (pipe)

```sh
cat gc.log | dart run bin/gc_log_parser.dart
```

or

```sh
some_command_generating_gc_log | dart run bin/gc_log_parser.dart
```

### 3. Real-time parsing from a running application

```sh
./app 2>&1 | tee /dev/stderr | dart run bin/gc_log_parser.dart
```

### 4. Prebuilt binaries (AOT)

Download the latest binary from GitHub Releases.

Binary name format:
- `gc_log_parser-<os>-<arch>`
- Windows adds `.exe` (example: `gc_log_parser-windows-amd64.exe`)

macOS/Linux:

```sh
chmod +x ./gc_log_parser-macos-arm64
./gc_log_parser-macos-arm64 gc.log
```

Windows (PowerShell):

```powershell
.\gc_log_parser-windows-amd64.exe gc.log
```

---

## Output Example

Each line of output is a JSON object, either for a config/reason line or a GC event line.

### Config/Reason Line

```json
{
  "log_type": "config",
  "isolate": "main",
  "hard_threshold_mb": 8796093022208,
  "soft_threshold_mb": 70,
  "idle_threshold_mb": 1,
  "reason": "initial"
}
```

### GC Event Line

```json
{
  "log_type": "gc_event",
  "isolate": "main",
  "gc_type": "StartCMark",
  "reason": "old space",
  "gc_number": 1,
  "start_sec": 0.55,
  "duration_ms": 0.1,
  "new_gen": {
    "used_before": 0.0,
    "used_after": 0.0,
    "capacity_before": 0.5,
    "capacity_after": 0.5,
    "external_before": 0.0,
    "external_after": 0.0
  },
  "old_gen": {
    "used_before": 38.8,
    "used_after": 38.8,
    "capacity_before": 39.3,
    "capacity_after": 39.3,
    "external_before": 0.0,
    "external_after": 0.0
  },
  "store_buffer": {
    "before": 0,
    "after": 0
  },
  "delta_used": {
    "new": 0.0,
    "old": 0.0
  }
}
```

---

## Design & Implementation

- **Language**: Dart
- **Entry point**: `bin/gc_log_parser.dart`
- **Parsing**:  
  - Config/reason lines are matched with a regular expression.
  - GC event lines are parsed by splitting on commas, making the parser robust to whitespace and formatting variations.
- **Output**: Each parsed log entry is printed as a single-line JSON object to standard output.

---

## Testing

Unit tests are provided in `test/gc_log_parser/parser_test.dart`.  
They verify that both config and GC event lines are parsed and structured correctly.

Run tests with:

```sh
dart test test/gc_log_parser/parser_test.dart
```

---

## Extending

- The parser can be extended to support additional log formats or output schemas.
- Error handling and validation can be enhanced as needed.

---

## License

MIT License

---
