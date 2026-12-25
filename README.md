# FalconDB

FalconDB is a lightweight, in-memory key-value database server written in Go. It listens for TCP connections and uses the Redis Serialization Protocol (RESP) to receive commands and return responses.

The project is an early-stage implementation focused on the fundamentals of a networked key-value store: accepting client connections, parsing commands, coordinating peer messages, and storing values in memory.

## Features

- TCP server with a configurable listen address.
- RESP-based request parsing using [`github.com/tidwall/resp`](https://github.com/tidwall/resp).
- In-memory key-value storage.
- Concurrent-safe storage operations using `sync.RWMutex`.
- Basic command handling:
  - `SET` — store a value for a key.
  - `GET` — retrieve the value for a key.
  - `HELLO` — return a small server-information map.
  - `CLIENT` — return `OK` for the currently parsed client command.

## Requirements

- Go **1.24.3** or later.
- `make` (optional; you can build and run the server directly with Go).

## Getting started

### 1. Clone the repository

```bash
git clone <repository-url>
cd Falcon-main
```

Replace `<repository-url>` with the URL of your repository.

### 2. Download dependencies

```bash
go mod download
```

### 3. Build

Using Make:

```bash
make build
```

This creates the executable at `bin/FalconDB`.

Or build directly with Go:

```bash
go build -o bin/FalconDB .
```

### 4. Run

Start the server on the default port (`5001`):

```bash
make run
```

You can choose another port with the `PORT` variable:

```bash
make run PORT=6380
```

Alternatively, run the application directly and specify the listen address:

```bash
go run . --listenAddr :6380
```

The server logs a startup message when it begins listening.

## Using FalconDB

Try setting and retrieving a value:

```text
SET language Go
GET language
```

The expected successful responses are:

```text
OK
Go
```

You can also connect using a RESP-compatible client. The server currently implements only a small subset of Redis-style command handling; it is not a complete Redis replacement.

## Supported command handling

| Command | Arguments | Current behavior |
|---|---|---|
| `SET` | `key value` | Stores the value in memory and replies `OK`. |
| `GET` | `key` | Returns the stored value. A missing key currently produces a server-side error. |
| `HELLO` | `protocol-version` | Returns a RESP map containing `server: redis`. |
| `CLIENT` | `...` | Replies `OK` for the currently parsed client command. |

Commands are parsed from RESP arrays. The implementation expects the argument positions shown in the code, so this should be treated as a basic protocol implementation rather than full Redis command compatibility.

## Project structure

```text
Falcon-main/
├── Makefile       # Build and run targets
├── go.mod         # Go module and dependencies
├── go.sum         # Dependency checksums
├── keyval.go      # In-memory key-value store
├── main.go        # Server setup, accept loop, and command handling
├── peer.go        # Client connection and RESP read loop
├── protocol.go    # Command types and RESP map encoding
└── README.md
```

### How it works

1. `main.go` creates the server and starts a TCP listener.
2. Each accepted connection is handled by a `Peer` in its own goroutine.
3. `peer.go` reads RESP values and converts supported commands into Go command types.
4. Parsed messages are sent to the server's message channel.
5. The server loop in `main.go` processes messages and calls the key-value store where needed.
6. `keyval.go` protects the in-memory map with a read/write mutex.

## Storage behavior

All data is stored in process memory. The database does not currently persist data to disk, so stored values are lost when the server stops or restarts.

## Current limitations

FalconDB is a work in progress. The current source does not implement:

- Disk persistence or recovery.
- Data expiration (TTL).
- Deletion, key listing, or other database commands.
- Authentication, authorization, or TLS.
- Full Redis protocol or command compatibility.
- A defined client-facing error response for missing keys and malformed commands.
- Graceful server shutdown and connection lifecycle management.

These limitations are important when evaluating the project: FalconDB is currently a small learning/prototype database server, not a production-ready database.
