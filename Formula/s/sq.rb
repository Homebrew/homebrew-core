class Sq < Formula
  desc "Data wrangler with jq-like query language"
  homepage "https://sq.io"
  url "https://github.com/neilotoole/sq/archive/refs/tags/v0.63.0.tar.gz"
  sha256 "9f87e8163b77b5f46e01b0cbe9bdec2a98d99555ce80f2c104937864ddfd3610"
  license "MIT"

  bottle do
    manifest_sha256 "da304149272287569954b41ccfd1aedc66e0d4b09a14fe2e776b0fba63cca635"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e0950220b656177d9fa9d5d0156f5a45e694a5c63b4ab8a22485e83f52593ed7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3086c691f2cf05512e30cfc1e96419f9fa7ac2a1ac63565c9fc786743c2262ab"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3faf8066badc09f900afeb59f55be56aae7e00da4448a328837ca765546adca0"
    sha256 cellar: :any,                 arm64_linux:       "32d20271eeb11fbaf52c87ae31a0b5e1c6edbd01a6411f3f7cfae9eac1f14b44"
    sha256 cellar: :any,                 x86_64_linux:      "1b4405328bb751caaa2ae08a08d517de304ef8bb14139b1a3dcf343fa08c0ce6"
  end

  depends_on "go" => :build

  uses_from_macos "sqlite" => :test

  conflicts_with "sequoia-sq", "squirrel-lang", because: "both install `sq` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    pkg = "github.com/neilotoole/sq/cli/buildinfo"
    ldflags = %W[
      -X #{pkg}.Version=v#{version}
      -X #{pkg}.Commit=RELEASE
      -X #{pkg}.Timestamp=#{time.iso8601}
    ]
    tags = %w[
      sqlite_vtable sqlite_stat4 sqlite_fts5 sqlite_introspect
      sqlite_json sqlite_math_functions
    ]
    system "go", "build", *std_go_args(ldflags:, tags:)

    generate_completions_from_executable(bin/"sq", shell_parameter_format: :cobra)
    (man1/"sq.1").write Utils.safe_popen_read(bin/"sq", "man")
  end

  test do
    test_sql = <<~SQL
      create table t(a text, b integer);
      insert into t values ('hello',1),('there',42);
    SQL
    pipe_output("sqlite3 test.db", test_sql, 0)
    out1 = shell_output("#{bin}/sq add --active --handle @tst test.db")
    assert_equal %w[@tst sqlite3 test.db], out1.strip.split(/\s+/)
    out2 = shell_output("#{bin}/sq '@tst.t | .b' 2>&1")
    assert_equal %w[b 1 42], out2.strip.split("\n")
  end
end
