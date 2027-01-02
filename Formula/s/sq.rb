class Sq < Formula
  desc "Data wrangler with jq-like query language"
  homepage "https://sq.io"
  url "https://github.com/neilotoole/sq/archive/refs/tags/v0.63.1.tar.gz"
  sha256 "6046431365b32759541f7514e6f9fb42fa3ada46db625d4f2f7ed15b2de21138"
  license "MIT"

  bottle do
    manifest_sha256 "d86c0977461973640f768a2c04be0f02d6b5818a8b7b239152d257559d2b8839"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "83f88bb0a45712dff469d8cb38418463e366037947483081c9b2ea651666f542"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cb1659e06afdad564040636d348360f05c673ef779f2540af4feeb2653ce529a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bd599e0dcde009f33fedbac8fabc55d44eff1e5adb4b22b1b9c140b81f0e4d6c"
    sha256 cellar: :any,                 arm64_linux:       "810474d41f9f62834b9b79cfb15272ffe460cec7e065d216cf2f05962f716739"
    sha256 cellar: :any,                 x86_64_linux:      "2a5fb460ba7e002b4c73a567cb45997ab6aa17c3897fff9082adbeb246ad380f"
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
